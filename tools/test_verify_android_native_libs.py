"""Offline tests with synthesized ELF/APK bytes only: no real APK needed."""
import importlib.util
from pathlib import Path
import struct
import tempfile
import unittest
import zipfile

ROOT = Path(__file__).parent

def load(name, file):
    spec = importlib.util.spec_from_file_location(name, ROOT / file)
    module = importlib.util.module_from_spec(spec); spec.loader.exec_module(module)
    return module

verifier = load('verifier', 'verify-android-native-libs.py')

ABI = 'arm64-v8a'
META = f'lib/{ABI}/libmeta.so'
CORE = f'lib/{ABI}/libcore.so'

def make_elf64(names, total_size=None):
    """Build a minimal ELF64 little-endian shared object.

    Layout: ELF header | .dynstr | .dynsym | section headers.
    Sections: 0 = NULL, 1 = .dynsym (link -> 2), 2 = .dynstr.
    Symbol 0 is the mandatory null symbol; each name gets one DEFINED
    symbol (st_shndx = 1).  The file is zero-padded to total_size when
    given (padding after the section headers is inert).
    """
    dynstr = bytearray(b'\x00')
    name_offsets = []
    for name in names:
        name_offsets.append(len(dynstr))
        dynstr += name.encode('ascii') + b'\x00'

    ehsize = 64
    dynstr_off = ehsize
    dynsym_off = dynstr_off + len(dynstr)
    # Align .dynsym to 8 bytes like a real object.
    dynsym_off += (-dynsym_off) % 8
    sym_count = 1 + len(names)
    dynsym_size = sym_count * 24
    shoff = dynsym_off + dynsym_size

    header = struct.pack(
        '<16sHHIQQQIHHHHHH',
        b'\x7fELF' + bytes([2, 1, 1]) + b'\x00' * 9,  # 64-bit, LE, v1
        3,      # ET_DYN
        0xB7,   # EM_AARCH64
        1,      # EV_CURRENT
        0, 0,   # entry, phoff
        shoff,
        0,      # flags
        ehsize, 0, 0,
        64,     # e_shentsize
        3,      # e_shnum
        0,      # e_shstrndx
    )
    assert len(header) == ehsize

    dynsym = bytearray(b'\x00' * 24)  # null symbol
    for offset in name_offsets:
        dynsym += struct.pack('<IBBHQQ', offset, 0x12, 0, 1, 0, 0)

    def sh(name, type_, flags, addr, offset, size, link, info, align, entsize):
        return struct.pack('<IIQQQQIIQQ', name, type_, flags, addr,
                           offset, size, link, info, align, entsize)

    sections = b''.join([
        b'\x00' * 64,
        sh(0, 11, 0, 0, dynsym_off, dynsym_size, 2, 1, 8, 24),  # .dynsym
        sh(0, 3, 0, 0, dynstr_off, len(dynstr), 0, 0, 1, 0),    # .dynstr
    ])

    blob = bytearray(header)
    blob += dynstr
    blob += b'\x00' * (dynsym_off - len(blob))
    blob += dynsym
    blob += sections
    if total_size is not None:
        assert total_size >= len(blob)
        blob += b'\x00' * (total_size - len(blob))
    return bytes(blob)

def good_meta():
    names = [f'go_symbol_{i}' for i in range(25)]
    return make_elf64(names, total_size=10 * 1024 * 1024 + 4096)

def good_core():
    return make_elf64(list(verifier.REQUIRED_LIBCORE_SYMBOLS),
                      total_size=8192)

def stub_core():
    # Right size, but linked as an empty stub: no required exports.
    return make_elf64(['some_unrelated_symbol'], total_size=8192)

def write_apk(directory, entries):
    path = Path(directory) / 'fake.apk'
    with zipfile.ZipFile(path, 'w') as zf:
        for name, data in entries.items():
            zf.writestr(name, data)
    return str(path)

class VerifyAndroidNativeLibsTest(unittest.TestCase):
    def verify(self, entries):
        with tempfile.TemporaryDirectory() as d:
            return verifier.verify_apk(write_apk(d, entries))

    def test_good_apk_passes(self):
        self.assertEqual(self.verify({META: good_meta(), CORE: good_core()}), [])

    def test_missing_libcore_fails(self):
        errors = self.verify({META: good_meta()})
        self.assertTrue(any(CORE in e and 'missing' in e for e in errors), errors)

    def test_stub_libcore_fails(self):
        errors = self.verify({META: good_meta(), CORE: stub_core()})
        self.assertTrue(any('missing required' in e for e in errors), errors)

    def test_missing_libmeta_fails(self):
        errors = self.verify({CORE: good_core()})
        self.assertTrue(any(META in e and 'missing' in e for e in errors), errors)

    def test_undersized_libmeta_fails(self):
        small_meta = make_elf64([f'go_symbol_{i}' for i in range(25)])
        errors = self.verify({META: small_meta, CORE: good_core()})
        self.assertTrue(any(META in e and 'size' in e for e in errors), errors)

    def test_main_exit_codes(self):
        with tempfile.TemporaryDirectory() as d:
            good = write_apk(d, {META: good_meta(), CORE: good_core()})
            self.assertEqual(verifier.main([good]), 0)
            bad = write_apk(d, {META: good_meta()})
            self.assertEqual(verifier.main([bad]), 1)

if __name__ == '__main__': unittest.main()
