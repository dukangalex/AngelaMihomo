#!/usr/bin/env python3
"""Verify the native libraries inside Android APKs.

CI already verifies APK signatures, but never the native libraries inside
the APK.  A past incident produced an APK with libmeta.so missing and
libcore.so linked as an empty stub; the app hung forever on the splash
screen and only a manual side-by-side package comparison caught it.  This
tool closes that hole.

Pure Python standard library only (zipfile/struct/sys/argparse): no
external tools such as readelf, so it runs identically locally and on any
runner.

Usage: verify-android-native-libs.py APK [APK ...]
Exit status is 0 only if every APK passes.
"""

import argparse
import struct
import sys
import zipfile

# Required defined dynamic exports of libcore.so.
#
# Source of truth: android/core/src/main/cpp/core.cpp (the JNI shim built
# by the :core Gradle module).  Every Java_app_angelamihomo_core_Core_*
# function defined there, plus JNI_OnLoad, must appear as a DEFINED symbol
# in libcore.so's .dynsym; an empty-stub link drops them all.
REQUIRED_LIBCORE_SYMBOLS = (
    "Java_app_angelamihomo_core_Core_purgeMemory",
    "Java_app_angelamihomo_core_Core_startTun",
    "Java_app_angelamihomo_core_Core_beginTunTransition",
    "Java_app_angelamihomo_core_Core_stopTunEpoch",
    "Java_app_angelamihomo_core_Core_stopTun",
    "Java_app_angelamihomo_core_Core_getTraffic",
    "Java_app_angelamihomo_core_Core_suspend",
    "Java_app_angelamihomo_core_Core_networkChanged",
    "Java_app_angelamihomo_core_Core_setScreenState",
    "JNI_OnLoad",
)

LIBMETA_MIN_SIZE = 10 * 1024 * 1024      # real libmeta.so is ~69 MiB
LIBMETA_MAX_SIZE = 512 * 1024 * 1024
LIBMETA_MIN_DEFINED_SYMBOLS = 20

LIBCORE_MIN_SIZE = 4 * 1024              # real libcore.so is ~8 KiB
LIBCORE_MAX_SIZE = 4 * 1024 * 1024

SHT_DYNSYM = 11
SHN_UNDEF = 0


class ElfError(ValueError):
    """Raised when bytes are not a well-formed ELF object."""


def _unpack(fmt, data, offset, what):
    size = struct.calcsize(fmt)
    if offset < 0 or offset + size > len(data):
        raise ElfError(f"truncated ELF: cannot read {what} at offset {offset}")
    return struct.unpack_from(fmt, data, offset)


def parse_defined_dynamic_symbols(data):
    """Return the names of DEFINED symbols in the ELF dynamic symbol table.

    Handles ELFCLASS64 and ELFCLASS32, little- and big-endian.
    Raises ElfError on non-ELF or truncated input.
    """
    if len(data) < 16 or data[:4] != b"\x7fELF":
        raise ElfError("not an ELF file (bad magic)")
    elf_class = data[4]
    encoding = data[5]
    if encoding == 1:
        endian = "<"
    elif encoding == 2:
        endian = ">"
    else:
        raise ElfError(f"unknown ELF data encoding {encoding}")

    if elf_class == 2:  # ELFCLASS64
        fields = _unpack(
            endian + "HHIQQQIHHHHHH", data, 16, "ELF64 header")
        e_shoff = fields[5]
        e_shentsize = fields[10]
        e_shnum = fields[11]
        sh_fmt = endian + "IIQQQQIIQQ"
        sym_fmt = endian + "IBBHQQ"
    elif elf_class == 1:  # ELFCLASS32
        fields = _unpack(
            endian + "HHIIIIIHHHHHH", data, 16, "ELF32 header")
        e_shoff = fields[5]
        e_shentsize = fields[10]
        e_shnum = fields[11]
        sh_fmt = endian + "IIIIIIIIII"
        sym_fmt = endian + "IIIBBH"
    else:
        raise ElfError(f"unknown ELF class {elf_class}")

    sh_size = struct.calcsize(sh_fmt)
    if e_shentsize and e_shentsize < sh_size:
        raise ElfError(
            f"section header entry size {e_shentsize} smaller than {sh_size}")
    if e_shoff == 0 or e_shnum == 0:
        raise ElfError("ELF has no section headers; no .dynsym found")

    def read_section(index):
        offset = e_shoff + index * (e_shentsize or sh_size)
        values = _unpack(sh_fmt, data, offset, f"section header {index}")
        if elf_class == 2:
            return {
                "type": values[1], "offset": values[4], "size": values[5],
                "link": values[6], "entsize": values[9],
            }
        return {
            "type": values[1], "offset": values[4], "size": values[5],
            "link": values[6], "entsize": values[9],
        }

    def section_bytes(section, what):
        start = section["offset"]
        end = start + section["size"]
        if start < 0 or end > len(data):
            raise ElfError(f"truncated ELF: {what} extends past end of file")
        return data[start:end]

    dynsym = None
    for index in range(e_shnum):
        section = read_section(index)
        if section["type"] == SHT_DYNSYM:
            dynsym = section
            break
    if dynsym is None:
        raise ElfError("no .dynsym section (SHT_DYNSYM) found")
    if dynsym["link"] >= e_shnum:
        raise ElfError(
            f".dynsym string table link {dynsym['link']} out of range")

    strtab = section_bytes(read_section(dynsym["link"]), ".dynstr")
    symtab = section_bytes(dynsym, ".dynsym")
    sym_size = struct.calcsize(sym_fmt)
    entsize = dynsym["entsize"] or sym_size
    if entsize < sym_size:
        raise ElfError(
            f".dynsym entry size {entsize} smaller than {sym_size}")

    names = set()
    for offset in range(0, len(symtab) - sym_size + 1, entsize):
        values = struct.unpack_from(sym_fmt, symtab, offset)
        if elf_class == 2:
            st_name, _info, _other, st_shndx = (
                values[0], values[1], values[2], values[3])
        else:
            st_name, st_shndx = values[0], values[5]
        if st_shndx == SHN_UNDEF or st_name == 0:
            continue
        if st_name >= len(strtab):
            raise ElfError(
                f"symbol name offset {st_name} outside .dynstr")
        end = strtab.find(b"\x00", st_name)
        if end < 0:
            raise ElfError("unterminated symbol name in .dynstr")
        name = strtab[st_name:end].decode("utf-8", errors="replace")
        if name:
            names.add(name)
    return names


def _check_library(label, data, min_size, max_size, errors):
    """Check size bounds and parse the ELF; return defined symbols or None."""
    size = len(data)
    if size < min_size or size > max_size:
        errors.append(
            f"{label}: size {size} bytes outside allowed range "
            f"[{min_size}, {max_size}]")
    try:
        return parse_defined_dynamic_symbols(data)
    except ElfError as exc:
        errors.append(f"{label}: {exc}")
        return None


def verify_apk(path):
    """Return a list of error strings for one APK; empty means it passes."""
    errors = []
    try:
        archive = zipfile.ZipFile(path)
    except (OSError, zipfile.BadZipFile) as exc:
        return [f"cannot open as zip/APK: {exc}"]
    with archive:
        names = set(archive.namelist())
        abis = set()
        for name in names:
            parts = name.split("/")
            if (len(parts) == 3 and parts[0] == "lib" and parts[1]
                    and parts[2] in ("libmeta.so", "libcore.so")):
                abis.add(parts[1])
        if not abis:
            return ["no ABI found: no lib/<abi>/libmeta.so or "
                    "lib/<abi>/libcore.so entries"]
        for abi in sorted(abis):
            meta_name = f"lib/{abi}/libmeta.so"
            core_name = f"lib/{abi}/libcore.so"
            for entry in (meta_name, core_name):
                if entry not in names:
                    errors.append(f"missing {entry}")
            if meta_name in names:
                symbols = _check_library(
                    meta_name, archive.read(meta_name),
                    LIBMETA_MIN_SIZE, LIBMETA_MAX_SIZE, errors)
                if symbols is not None and (
                        len(symbols) < LIBMETA_MIN_DEFINED_SYMBOLS):
                    errors.append(
                        f"{meta_name}: only {len(symbols)} defined dynamic "
                        f"symbols, expected at least "
                        f"{LIBMETA_MIN_DEFINED_SYMBOLS} "
                        f"(missing or stub library?)")
            if core_name in names:
                symbols = _check_library(
                    core_name, archive.read(core_name),
                    LIBCORE_MIN_SIZE, LIBCORE_MAX_SIZE, errors)
                if symbols is not None:
                    missing = [s for s in REQUIRED_LIBCORE_SYMBOLS
                               if s not in symbols]
                    if missing:
                        errors.append(
                            f"{core_name}: missing required defined "
                            f"dynamic symbols: {', '.join(missing)} "
                            f"(empty-stub link?)")
    return errors


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Verify libmeta.so / libcore.so inside Android APKs.")
    parser.add_argument("apks", nargs="+", metavar="APK",
                        help="APK file(s) to verify")
    args = parser.parse_args(argv)
    ok = True
    for path in args.apks:
        errors = verify_apk(path)
        if errors:
            ok = False
            for error in errors:
                print(f"ERROR: {path}: {error}")
        else:
            print(f"OK: {path}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
