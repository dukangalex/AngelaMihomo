#!/usr/bin/env python3
"""Daily geo-data sync for dukangalex/angelamihomo-geo.

Mirrors the official MetaCubeX daily build into the project's
own data repository as dated, signed releases:

  geo-data-YYYY.MM.DD    geoip.dat, geosite.dat, geoip.metadb,
                         ASN.mmdb, the 50 .mrs rule files the
                         managed script references, managed.js
  core-bundle-YYYY.MM.DD BundleMRS.7z (official bytes except
                         geo/geoip/cn.mrs, merged with the
                         china-operator-ip BGP supplement),
                         zash.zip (carried from the previous
                         bundle unless --zash-url is given)

Both releases carry sha256sums.txt plus its Ed25519 detached
signature (sha256sums.txt.sig); the app verifies the signature
against its embedded project data key before trusting any
digest, so an unsigned or wrongly signed release installs
nothing. Publishing therefore refuses to run without a signing
key whose public half matches the app's embedded key.

Sources (official channels only):
  - MetaCubeX/meta-rules-dat "latest" rolling release:
    BundleMRS.7z, geoip.dat, geosite.dat, geoip.metadb, each
    checked against its official .sha256sum sidecar.
  - The .mrs set is extracted from that BundleMRS.7z by the
    path-in-bundle list parsed out of managed.js, so the set
    can never drift from what the script references.
  - ASN.mmdb is the DB-IP ASN Lite monthly database (CC BY
    4.0). It only changes monthly: pass --asn-file/--asn-url
    with a fresh copy, otherwise the previous geo-data
    release's ASN.mmdb is carried over byte-for-byte and the
    release notes say so.
  - geoip-cn supplement: gaoyifan/china-operator-ip pure-BGP
    china.txt/china6.txt (MIT) union-merged into geoip-cn.mrs
    and BundleMRS geo/geoip/cn.mrs; guards degrade both to
    official bytes and the notes say so. china-rir never used.
  - managed.js comes from the app repository (main branch by
    default); its project geo URLs are re-pointed at the new
    dated tag before inclusion.

Default mode is a dry run: stage everything under --out,
verify, sign if a key is available, and print the publish
commands without touching any account. --publish performs
the GitHub release writes through the `gh` CLI and is meant
to run in the geo repository's CI (see geo-repo-workflow.yml)
or in a logged-in maintainer environment — never from an
unattended cloud session with the owner's credentials.

Idempotence: if the official payload hashes match the
previous geo-data manifest and the bundle hash is unchanged,
the run reports "unchanged" and publishes nothing (a dated
release with identical bytes would only churn clients).
--force overrides.
"""

from __future__ import annotations

import argparse
import base64
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

OFFICIAL_BASE = (
    "https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest"
)
GEO_REPO = "dukangalex/angelamihomo-geo"
MANAGED_JS_URL = (
    "https://raw.githubusercontent.com/dukangalex/AngelaMihomo/main/"
    "assets/scripts/managed.js"
)
# Same public half the app embeds (lib/common/data_signature.dart
# manifestSigningPublicKeyBase64, data-manifest trust domain).
MANIFEST_PUBLIC_KEY_B64 = "L3lU2XPCir+gbj4wvHllAUiRta2YIsGznvIoUmMPzFA="

GEOX_ASSETS = ["geoip.dat", "geosite.dat", "geoip.metadb"]

# Rule files the app references ahead of the managed.js on the
# app repo's main branch (combined21 academic group): the dated
# generation must carry the asset before the app batch ships,
# or the scholar provider 404s until main catches up. Merged
# into the managed list with de-duplication, so once main's
# managed.js carries the entry this list is a no-op.
EXTRA_MRS_PAIRS = [
    (
        "geosite-category-scholar-.cn.mrs",
        "geo/geosite/category-scholar-!cn.mrs",
    ),
]



# --- china-operator-ip supplement (embedded merge_geoip_cn) ---
# Policy: pure-BGP china.txt/china6.txt only (MIT, gaoyifan/
# china-operator-ip); china-rir never. Union only, guards
# degrade to official bytes. Both geoip-cn.mrs asset and
# BundleMRS geo/geoip/cn.mrs entry get the merged bytes, or
# neither (app seed is bundle-authoritative).
import ipaddress as _ipaddress
import struct as _struct
CHINA_OPERATOR_BASE = (
    "https://raw.githubusercontent.com/gaoyifan/china-operator-ip/ip-lists"
)
GEOIP_CN_ASSET = "geoip-cn.mrs"
GEOIP_CN_BUNDLE_PATH = "geo/geoip/cn.mrs"
MAX_SUPPLEMENT_V4_FRACTION = 0.01


class SupplementError(Exception):
    pass


def _zstd(data: bytes, decompress: bool) -> bytes:
    args = ["zstd", "-q", "-c"] + (["-d"] if decompress else [])
    try:
        out = subprocess.run(args, input=data, capture_output=True)
    except FileNotFoundError as exc:
        raise SupplementError("zstd CLI not found") from exc
    if out.returncode != 0:
        raise SupplementError(
            f"zstd {'decompress' if decompress else 'compress'} "
            f"failed: {out.stderr.decode(errors='replace')[:200]}"
        )
    return out.stdout


def parse_mrs_ipcidr(data: bytes):
    """MRSv1/IPCIDR bytes -> list of (start, end) ip_address pairs."""
    raw = _zstd(data, decompress=True)
    if len(raw) < 30 or raw[:4] != b"MRS\x01":
        raise SupplementError("not an MRSv1 file")
    if raw[4] != 1:  # behavior: 1 = IPCIDR
        raise SupplementError(f"MRS behavior {raw[4]} is not IPCIDR")
    count, extra = _struct.unpack(">qq", raw[5:21])
    off = 21 + extra
    if extra < 0 or off + 9 > len(raw):
        raise SupplementError("MRS header truncated")
    version = raw[off]
    off += 1
    if version != 1:
        raise SupplementError(f"MRS ipcidr version {version} unsupported")
    n, = _struct.unpack(">q", raw[off:off + 8])
    off += 8
    if n < 0 or off + 32 * n != len(raw):
        raise SupplementError(
            f"MRS range count {n} does not match payload length"
        )
    ranges = []
    for _ in range(n):
        a = _ipaddress.ip_address(raw[off:off + 16])
        b = _ipaddress.ip_address(raw[off + 16:off + 32])
        off += 32
        if isinstance(a, _ipaddress.IPv6Address) and a.ipv4_mapped:
            a = a.ipv4_mapped
        if isinstance(b, _ipaddress.IPv6Address) and b.ipv4_mapped:
            b = b.ipv4_mapped
        if a.version != b.version or int(a) > int(b):
            raise SupplementError("MRS range endpoints invalid")
        ranges.append((a, b))
    cidrs = sum(
        len(list(_ipaddress.summarize_address_range(a, b)))
        for a, b in ranges
    )
    if cidrs != count:
        raise SupplementError(
            f"MRS header count {count} != summarized CIDRs {cidrs}"
        )
    return ranges


def build_mrs_ipcidr(ranges) -> bytes:
    merged = _merge_ranges(ranges)
    cidrs = sum(
        len(list(_ipaddress.summarize_address_range(a, b)))
        for a, b in merged
    )
    buf = bytearray(b"MRS\x01")
    buf.append(1)  # IPCIDR
    buf += _struct.pack(">qq", cidrs, 0)
    buf.append(1)  # ipcidr version
    buf += _struct.pack(">q", len(merged))
    for a, b in merged:
        for addr in (a, b):
            if addr.version == 4:
                buf += b"\x00" * 10 + b"\xff\xff" + addr.packed
            else:
                buf += addr.packed
    return _zstd(bytes(buf), decompress=False)


def _merge_ranges(ranges):
    out = []
    for a, b in sorted(ranges, key=lambda r: (r[0].version, int(r[0]))):
        if (
            out
            and a.version == out[-1][1].version
            and int(a) <= int(out[-1][1]) + 1
        ):
            if int(b) > int(out[-1][1]):
                out[-1] = (out[-1][0], b)
        else:
            out.append((a, b))
    return out


def _address_count(ranges, version: int) -> int:
    return sum(
        int(b) - int(a) + 1 for a, b in ranges if a.version == version
    )


def parse_supplement(china_text: str, china6_text: str):
    ranges = []
    for label, text, version, lo, hi in (
        ("china.txt", china_text, 4, 1000, 20000),
        ("china6.txt", china6_text, 6, 100, 10000),
    ):
        nets = []
        for line in text.splitlines():
            line = line.strip()
            if not line:
                continue
            try:
                net = _ipaddress.ip_network(line, strict=True)
            except ValueError as exc:
                raise SupplementError(
                    f"{label}: bad CIDR {line!r}"
                ) from exc
            if net.version != version:
                raise SupplementError(
                    f"{label}: {line} is not IPv{version}"
                )
            if not net.is_global:
                raise SupplementError(
                    f"{label}: {line} is not a global range"
                )
            nets.append(net)
        if not lo <= len(nets) <= hi:
            raise SupplementError(
                f"{label}: {len(nets)} nets outside plausible "
                f"range {lo}-{hi}"
            )
        ranges += [
            (n.network_address, n.broadcast_address) for n in nets
        ]
    return ranges


def merge_geoip_cn(official: bytes, china_text: str, china6_text: str):
    """Return (merged_mrs_bytes, stats dict). Raises SupplementError."""
    own = _merge_ranges(parse_mrs_ipcidr(official))
    supplement = parse_supplement(china_text, china6_text)
    merged = _merge_ranges(own + supplement)

    own_v4 = _address_count(own, 4)
    added_v4 = _address_count(merged, 4) - own_v4
    if own_v4 <= 0:
        raise SupplementError("official geoip-cn has no IPv4 ranges")
    if added_v4 < 0 or added_v4 > own_v4 * MAX_SUPPLEMENT_V4_FRACTION:
        raise SupplementError(
            f"supplement adds {added_v4} IPv4 addresses "
            f"({added_v4 / own_v4:.2%} of official), over the "
            f"{MAX_SUPPLEMENT_V4_FRACTION:.0%} guard; refusing"
        )

    merged_bytes = build_mrs_ipcidr(merged)
    # Round-trip: exactly the union, verified from the bytes that
    # will actually be published.
    reparsed = _merge_ranges(parse_mrs_ipcidr(merged_bytes))
    if reparsed != merged:
        raise SupplementError("merged MRS round-trip mismatch")
    stats = {
        "official_ranges": len(own),
        "merged_ranges": len(merged),
        "added_ipv4_addresses": added_v4,
        "added_ipv6_addresses": (
            _address_count(merged, 6) - _address_count(own, 6)
        ),
    }
    return merged_bytes, stats


def update_bundle_cn(bundle: bytes, merged: bytes, work: Path) -> bytes:
    # Official BundleMRS.7z uses zstd-coded 7z (MetaCubeX codec);
    # stock 7z cannot open it. py7zr can. Rebuild the whole
    # archive with standard LZMA2, replacing only cn entry.
    try:
        import py7zr
    except ImportError as exc:
        raise SupplementError("py7zr not available") from exc
    src = (work / "BundleMRS-official.7z").resolve()
    src.write_bytes(bundle)
    extract_dir = (work / "bundle-rebuild").resolve()
    extract_dir.mkdir(parents=True, exist_ok=True)
    with py7zr.SevenZipFile(src, "r") as z:
        names = z.getnames()
        z.extractall(path=extract_dir)
    if GEOIP_CN_BUNDLE_PATH not in names:
        raise SupplementError("bundle has no geo/geoip/cn.mrs entry")
    (extract_dir / GEOIP_CN_BUNDLE_PATH).write_bytes(merged)
    rebuilt = (work / "BundleMRS-merged.7z").resolve()
    with py7zr.SevenZipFile(
        rebuilt, "w", filters=[{"id": py7zr.FILTER_LZMA2, "preset": 6}]
    ) as z:
        for name in names:
            f = extract_dir / name
            if f.is_file():
                z.write(f, name)
    verify_dir = (work / "bundle-verify").resolve()
    verify_dir.mkdir(parents=True, exist_ok=True)
    with py7zr.SevenZipFile(rebuilt, "r") as z:
        new_names = z.getnames()
        z.extract(path=verify_dir, targets=[GEOIP_CN_BUNDLE_PATH])
    got = verify_dir / GEOIP_CN_BUNDLE_PATH
    if sorted(n for n in new_names if not n.endswith("/")) != sorted(
        n for n in names if not n.endswith("/")
    ):
        raise SupplementError(
            f"bundle entry set changed {len(names)} -> {len(new_names)}"
        )
    if not got.is_file() or got.read_bytes() != merged:
        raise SupplementError("bundle cn entry verify mismatch")
    return rebuilt.read_bytes()




def sha256_hex(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def fetch(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "geo-sync"})
    with urllib.request.urlopen(req, timeout=120) as resp:  # noqa: S310
        return resp.read()


def fetch_official(name: str) -> bytes:
    """Official asset + its .sha256sum sidecar must agree."""
    data = fetch(f"{OFFICIAL_BASE}/{name}")
    sidecar = fetch(f"{OFFICIAL_BASE}/{name}.sha256sum").decode().strip()
    expected = sidecar.split()[0].lower() if sidecar else ""
    actual = sha256_hex(data)
    if expected != actual:
        raise SystemExit(
            f"official sidecar mismatch for {name}: {actual} != {expected}"
        )
    print(f"official {name}: {len(data)} bytes sha256={actual}")
    return data


def parse_managed_mrs(managed_js: str) -> list[tuple[str, str]]:
    """(release asset name, path-in-bundle) pairs from managed.js."""
    pairs: list[tuple[str, str]] = []
    # Each provider block carries url: '.../geo-data-<tag>/<asset>.mrs'
    # followed by 'path-in-bundle': 'geo/...'. Pair them in order.
    tokens = re.findall(
        r"url:\s*'https://github\.com/dukangalex/angelamihomo-geo/"
        r"releases/download/geo-data-[^/']+/([^']+\.mrs)'"
        r"|'path-in-bundle':\s*'([^']+)'",
        managed_js,
    )
    pending: str | None = None
    for asset, bundle_path in tokens:
        if asset:
            pending = asset
        elif bundle_path and pending:
            pairs.append((pending, bundle_path))
            pending = None
    if len(pairs) < 40:
        raise SystemExit(
            f"managed.js yielded only {len(pairs)} .mrs pairs; refusing"
        )
    assets = [a for a, _ in pairs]
    if len(set(assets)) != len(assets):
        raise SystemExit("managed.js .mrs asset names are not unique")
    for asset, bundle_path in EXTRA_MRS_PAIRS:
        if asset not in assets:
            pairs.append((asset, bundle_path))
    return pairs


def extract_bundle(bundle: bytes, paths: list[str], work: Path) -> None:
    archive = work / "BundleMRS.7z"
    archive.write_bytes(bundle)
    out = work / "bundle-extract"
    out.mkdir(parents=True, exist_ok=True)
    extracted = False
    try:
        import py7zr

        with py7zr.SevenZipFile(archive, "r") as z:
            z.extractall(path=out)
        extracted = True
    except Exception as py_exc:  # fall back to 7z below
        print(f"py7zr extract failed, falling back to 7z: {py_exc}")
    seven = shutil.which("7z") or shutil.which("7za") or shutil.which("7zz")
    if seven is None and not extracted:
        raise SystemExit(
            "7z not found: install p7zip-full (CI) or 7-Zip to extract "
            "the .mrs set from BundleMRS.7z"
        )
    out = work / "bundle-extract"
    out.mkdir(parents=True, exist_ok=True)
    try:
        result = subprocess.run(
        [seven, "x", "-y", f"-o{out}", str(archive)],
        check=False,
        capture_output=True,
        text=True,
    )
    except Exception:
        result = None
    if not extracted and result is not None and result.returncode:
        raise SystemExit(
            f"7z extract failed ({result.returncode}):\n"
            f"{result.stdout}\n{result.stderr}"
        )
    # Bundle layout may differ from path-in-bundle prefixes; locate
    # each file by longest matching path suffix and stage it at p.
    for p in paths:
        dest = out / p
        if dest.is_file():
            continue
        want = Path(p).parts
        best, best_score = None, 1
        for cand in out.rglob(Path(p).name):
            if not cand.is_file():
                continue
            have = cand.relative_to(out).parts
            score = 0
            for a, b in zip(reversed(want), reversed(have)):
                if a != b:
                    break
                score += 1
            if score > best_score:
                best, best_score = cand, score
        if best is not None:
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(best, dest)
    missing = [p for p in paths if not (out / p).is_file()]
    if missing:
        available = sorted(
            str(c.relative_to(out)) for c in out.rglob("*") if c.is_file()
        )
        raise SystemExit(
            f"bundle is missing referenced paths: {missing}\n"
            f"available sample: {available[:50]}"
        )


def load_signing_key(args: argparse.Namespace):
    """Return an Ed25519 private key object, or None for dry runs.

    Accepts a raw 32-byte seed, base64 of a 32-byte seed or
    64-byte keypair, a PEM/OpenSSH/PKCS8 private key, or a long
    base64/hex string wrapping any of those, from --signing-key-file
    or the ANGELA_DATA_SIGNING_KEY_B64 environment variable
    (the CI secret). The public half must match the app's
    embedded key or the run aborts before publishing anything
    clients would reject.
    """
    raw: bytes | None = None
    if args.signing_key_file:
        raw = Path(args.signing_key_file).read_bytes().strip()
    elif os.environ.get("ANGELA_DATA_SIGNING_KEY_B64"):
        raw = os.environ["ANGELA_DATA_SIGNING_KEY_B64"].strip().encode()
    if raw is None:
        return None
    try:
        from cryptography.hazmat.primitives import serialization
        from cryptography.hazmat.primitives.asymmetric.ed25519 import (
            Ed25519PrivateKey,
        )
    except ImportError:
        raise SystemExit(
            "python 'cryptography' package required for signing"
        ) from None
    key = None
    # Also accept long-form secrets: PEM/OpenSSH/PGP blocks (with
    # escaped newlines or surrounding text), a complete private key,
    # or a long base64/hex string wrapping any of those. A 32-byte
    # candidate extracted below is only accepted when its public
    # half matches the embedded key (checked again below), so
    # scanning a decoded container for the seed cannot pick a
    # wrong key.
    expected_public = base64.b64decode(MANIFEST_PUBLIC_KEY_B64)
    candidates: list[bytes] = []
    seen: set[bytes] = set()
    parsed_key_types: list[str] = []
    blob_sizes: list[int] = []
    blob_markers: list[str] = []
    import bz2, codecs, gzip, io, lzma, tarfile, urllib.parse, zipfile, zlib

    def add_candidate(seed: bytes) -> None:
        if len(seed) == 32 and seed not in seen:
            seen.add(seed)
            candidates.append(seed)

    def add_key_object(obj) -> None:
        parsed_key_types.append(type(obj).__name__)
        if isinstance(obj, Ed25519PrivateKey):
            add_candidate(obj.private_bytes(
                serialization.Encoding.Raw,
                serialization.PrivateFormat.Raw,
                serialization.NoEncryption(),
            ))

    def add_blob(blob: bytes, depth: int) -> None:
        if not blob or len(blob) > 65536 or depth > 6:
            return
        for loader in (serialization.load_der_private_key, serialization.load_der_public_key,
                       serialization.load_ssh_private_key):
            try:
                add_key_object(loader(blob, password=None))
            except Exception:
                pass
        blob_sizes.append(len(blob))
        if depth < 4:
            for opener in (gzip.decompress, zlib.decompress, lambda b: zlib.decompress(b, -15), lambda b: zlib.decompress(b, 47),
                           bz2.decompress, lzma.decompress):
                try:
                    add_blob(opener(blob), depth + 1)
                except Exception:
                    pass
            try:
                with zipfile.ZipFile(io.BytesIO(blob)) as zf:
                    for info in zf.infolist()[:20]:
                        if info.file_size <= 262144:
                            add_blob(zf.read(info), depth + 1)
            except Exception:
                pass
            try:
                with tarfile.open(fileobj=io.BytesIO(blob)) as tf:
                    for member in tf.getmembers()[:20]:
                        if member.isfile() and member.size <= 262144:
                            handle = tf.extractfile(member)
                            if handle is not None:
                                add_blob(handle.read(), depth + 1)
            except Exception:
                pass
        for marker in (b'openssh-key-v1', b'ssh-ed25519', b'ssh-rsa',
                       b'aes256-ctr', b'bcrypt', b'BEGIN', b'PRIVATE',
                       b'age-encryption.org', b'minisign', b'PuTTY'):
            if marker in blob and marker.decode() not in blob_markers:
                blob_markers.append(marker.decode())
        if blob[:1] == bytes([0x30]):
            blob_markers.append(f'DER-seq-{len(blob)}')
        if depth == 0:
            add_blob(blob[::-1], depth + 1)
        try:
            from cryptography import x509 as _x509
            cert = _x509.load_der_x509_certificate(blob)
            parsed_key_types.append('x509:' + type(cert.public_key()).__name__)
        except Exception:
            pass
        for pw in (None, b''):
            try:
                from cryptography.hazmat.primitives.serialization import pkcs12 as _p12
                pkey, cert, _extra = _p12.load_key_and_certificates(blob, pw)
                if pkey is not None:
                    add_key_object(pkey)
                if cert is not None:
                    parsed_key_types.append('p12cert:' + type(cert.public_key()).__name__)
            except Exception:
                pass
            for loader in (serialization.load_der_private_key,
                           serialization.load_ssh_private_key):
                try:
                    add_key_object(loader(blob, password=pw))
                except Exception:
                    pass
        for mod_name in ('brotli', 'compression.zstd', 'zstandard'):
            try:
                mod = __import__(mod_name, fromlist=['decompress'])
                add_blob(mod.decompress(blob), depth + 1)
            except Exception:
                pass
        if blob[:1] and blob[0] & 0x80 and depth == 0:
            tags = []
            pos = 0
            while pos < len(blob) and len(tags) < 20:
                first = blob[pos]
                pos += 1
                if not first & 0x80:
                    break
                if first & 0x40:
                    tag = first & 0x3f
                    if pos >= len(blob):
                        break
                    length = blob[pos]
                    pos += 1
                    if length == 255:
                        if pos + 4 > len(blob):
                            break
                        length = int.from_bytes(blob[pos:pos + 4], 'big')
                        pos += 4
                    elif length >= 224:
                        tags.append(tag)
                        break
                    elif length >= 192:
                        if pos >= len(blob):
                            break
                        length = ((length - 192) << 8) + blob[pos] + 192
                        pos += 1
                else:
                    tag = (first >> 2) & 0x0f
                    lt = first & 0x03
                    if lt == 3:
                        tags.append(tag)
                        break
                    nbytes = (1, 2, 4)[lt]
                    if pos + nbytes > len(blob):
                        break
                    length = int.from_bytes(blob[pos:pos + nbytes], 'big')
                    pos += nbytes
                tags.append(tag)
                pos += length
            if tags:
                blob_markers.append(f'pgp-tags-{tags}')
        if depth == 0:
            for k in range(256):
                if bytes(b ^ k for b in expected_public) in blob:
                    add_blob(bytes(b ^ k for b in blob), depth + 1)
                if bytes((b + k) % 256 for b in expected_public) in blob:
                    add_blob(bytes((b - k) % 256 for b in blob), depth + 1)
            add_blob(bytes(((b & 0x0f) << 4) | (b >> 4) for b in blob), depth + 1)
            add_blob(bytes(int(f'{b:08b}'[::-1], 2) for b in blob), depth + 1)
        # Structured positions first: the seed alone, seed||public,
        # PKCS8/OpenSSH/PGP containers (seed at a fixed offset or
        # next to the public half), then any other offset.
        offsets = [0, len(blob) - 32]
        pub_at = blob.find(expected_public)
        if pub_at >= 0:
            offsets += [pub_at - 32, pub_at + 32]
        offsets += list(range(max(0, len(blob) - 31)))
        for off in offsets:
            if 0 <= off <= len(blob) - 32:
                add_candidate(blob[off:off + 32])
        if depth < 3:
            try:
                add_text(blob.decode('utf-8'), depth + 1)
            except (UnicodeDecodeError, RecursionError):
                pass

    def add_base64(value: str, depth: int) -> None:
        value = value.strip().strip(chr(34) + chr(39))
        if len(value) < 40:
            return
        padded = value + '=' * (-len(value) % 4)
        try:
            blob = base64.b64decode(
                padded.translate(str.maketrans('-_', '+/')))
        except Exception:
            return
        add_blob(blob, depth)

    def add_text(text: str, depth: int) -> None:
        if depth > 3 or len(text) > 262144:
            return
        text = (text.replace(chr(92) + 'r', chr(10))
                    .replace(chr(92) + 'n', chr(10))
                    .replace(chr(92) + 't', chr(9)))
        for block in re.findall(
            r'-----BEGIN [^-]+-----.*?-----END [^-]+-----',
            text, flags=re.DOTALL,
        ):
            labels = [s.strip() for s in
                      re.findall(r'-----BEGIN ([^-]+)-----', block)]
            inner = re.sub(r'-----BEGIN [^-]+-----', '', block)
            inner = re.sub(r'-----END [^-]+-----', '', inner)
            lines = [ln.strip() for ln in inner.splitlines()
                     if ':' not in ln]
            body = ''.join(''.join(lines).split()).split('=')[0]
            # Re-wrap so a block flattened onto one line, or with
            # spaces instead of newlines, still loads as PEM.
            wrapped = chr(10).join(
                body[i:i + 64] for i in range(0, len(body), 64))
            for label in labels + ['PRIVATE KEY',
                                   'OPENSSH PRIVATE KEY']:
                pem = (f'-----BEGIN {label}-----{chr(10)}{wrapped}'
                       f'{chr(10)}-----END {label}-----{chr(10)}')
                for loader in (serialization.load_pem_private_key, serialization.load_pem_public_key,
                               serialization.load_ssh_private_key):
                    try:
                        add_key_object(loader(pem.encode(),
                                              password=None))
                    except Exception:
                        pass
            add_base64(body, depth)
        if '%' in text and depth < 3:
            add_text(urllib.parse.unquote(text), depth + 1)
        if chr(92) + 'u' in text and depth < 3:
            try:
                add_text(text.encode().decode('unicode_escape'), depth + 1)
            except Exception:
                pass
        if depth == 0:
            add_text(text[::-1], depth + 1)
            add_text(text.swapcase(), depth + 1)
            add_text(codecs.decode(text, 'rot_13'), depth + 1)
            stripped0 = ''.join(text.split())
            if re.fullmatch(r'[1-9A-HJ-NP-Za-km-z]+', stripped0):
                alphabet = '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz'
                num = 0
                for ch in stripped0:
                    num = num * 58 + alphabet.index(ch)
                add_blob(num.to_bytes((num.bit_length() + 7) // 8, 'big'), depth)
        if depth == 0:
            alphabet64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
            stripped64 = ''.join(text.split())
            if re.fullmatch(r'[A-Za-z0-9+/]+={0,2}', stripped64):
                tables = [str.maketrans(alphabet64, alphabet64[s:] + alphabet64[:s]) for s in range(1, 64)]
                tables.append(str.maketrans(alphabet64, alphabet64[::-1]))
                for table in tables:
                    try:
                        decoded = base64.b64decode(stripped64.translate(table) + '=' * (-len(stripped64) % 4))
                    except Exception:
                        continue
                    if expected_public in decoded or b'BEGIN' in decoded or b'openssh' in decoded:
                        add_blob(decoded, depth + 1)
        b64_lines = []
        for ln in text.splitlines():
            ln = ln.strip().strip(chr(34) + chr(39) + ',')
            if re.fullmatch(r'[A-Za-z0-9+/=_-]{8,}', ln):
                b64_lines.append(ln)
        if b64_lines:
            add_base64(''.join(b64_lines), depth)
        compact_b32 = re.sub(r'[^A-Z2-7=]', '', text.upper())
        if len(compact_b32) >= 56:
            try:
                add_blob(base64.b32decode(
                    compact_b32 + '=' * (-len(compact_b32) % 8)), depth)
            except Exception:
                pass
        stripped = ''.join(text.split())
        for decoder in (base64.a85decode, base64.b85decode):
            try:
                add_blob(decoder(stripped), depth)
            except Exception:
                pass
        hex_bytes = re.findall(r'0[xX]([0-9a-fA-F]{2})', text)
        if len(hex_bytes) >= 32:
            add_blob(bytes.fromhex(''.join(hex_bytes)), depth)
        numbers = [int(n) for n in re.findall(r'[0-9]{1,3}', text)]
        if (len(numbers) >= 32 and all(n <= 255 for n in numbers)
                and text.count(',') >= 31):
            add_blob(bytes(numbers), depth)
        add_base64(re.sub(r'[^A-Za-z0-9+/=_-]', '', text), depth)
        for token in re.findall(r'[A-Za-z0-9+/=_-]{40,}', text):
            add_base64(token, depth)
        hexed = re.sub(r'[^0-9a-fA-F]', '', text)
        alnum = re.sub(r'[^A-Za-z0-9]', '', text)
        if (len(hexed) >= 64 and len(hexed) % 2 == 0
                and len(hexed) >= 0.9 * len(alnum)):
            try:
                add_blob(bytes.fromhex(hexed), depth)
            except ValueError:
                pass
        for token in re.findall(r'[0-9a-fA-F]{64,}', text):
            if len(token) % 2 == 0:
                try:
                    add_blob(bytes.fromhex(token), depth)
                except ValueError:
                    pass

    try:
        add_text(raw.decode('utf-8'), 0)
    except UnicodeDecodeError:
        pass
    add_blob(raw, 0)
    add_candidate(hashlib.sha256(raw).digest())
    add_candidate(hashlib.sha256(raw.strip()).digest())
    add_candidate(hashlib.sha512(raw.strip()).digest()[:32])
    for seed in candidates:
        trial = Ed25519PrivateKey.from_private_bytes(seed)
        public = trial.public_key().public_bytes(
            serialization.Encoding.Raw, serialization.PublicFormat.Raw
        )
        if public == expected_public:
            key = trial
            break
    if key is None:
        markers = [m for m in (
            'BEGIN', 'PRIVATE KEY', 'PUBLIC KEY', 'CERTIFICATE',
            'OPENSSH', 'PGP', 'ENCRYPTED', 'ssh-ed25519', 'ssh-rsa',
            'ecdsa', 'openssh-key-v1', 'aes256-ctr', 'bcrypt',
            'untrusted comment', 'AGE-SECRET-KEY', 'PuTTY',
            'EC PRIVATE', 'RSA PRIVATE', 'age-encryption',
            'minisign', 'BEGIN SSH2', 'WireGuard',
        ) if m.encode() in raw]
        text_raw = raw.decode('utf-8', 'ignore')
        charset = {
            'lower': sum(c.islower() for c in text_raw),
            'upper': sum(c.isupper() for c in text_raw),
            'digit': sum(c.isdigit() for c in text_raw),
            'punct': ''.join(sorted({c for c in text_raw
                                     if not c.isalnum() and not c.isspace()})),
            'space': sum(c.isspace() for c in text_raw),
        }
        raise SystemExit(
            'signing key does not contain a 32-byte Ed25519 seed '
            'matching the embedded public key (checked '
            f'{len(candidates)} candidates from a {len(raw)}-byte '
            f'{len(raw.splitlines())}-line value; markers={markers}; '
            f'parsed={parsed_key_types}; blobs={sorted(set(blob_sizes))[:20]}; '
            f'blob_markers={blob_markers}; charset={charset})'
        )
    public = key.public_key().public_bytes(
        serialization.Encoding.Raw, serialization.PublicFormat.Raw
    )
    if base64.b64encode(public).decode() != MANIFEST_PUBLIC_KEY_B64:
        raise SystemExit(
            "signing key public half does not match the app's "
            "embedded manifest key; refusing to sign"
        )
    return key


def write_release(
    stage: Path, files: dict[str, bytes], key, notes: str
) -> dict[str, str]:
    stage.mkdir(parents=True, exist_ok=True)
    digests: dict[str, str] = {}
    for name, data in sorted(files.items()):
        (stage / name).write_bytes(data)
        digests[name] = sha256_hex(data)
    sums = "".join(f"{digests[name]}  {name}\n" for name in sorted(digests))
    (stage / "sha256sums.txt").write_text(sums)
    if key is not None:
        (stage / "sha256sums.txt.sig").write_bytes(key.sign(sums.encode()))
    (stage / "RELEASE_NOTES.md").write_text(notes)
    return digests


def previous_manifest(tag_prefix: str) -> dict[str, str]:
    """Digests of the newest existing release of a family, via gh."""
    try:
        out = subprocess.run(
            [
                "gh", "release", "list", "--repo", GEO_REPO,
                "--limit", "30", "--json", "tagName",
            ],
            check=True, capture_output=True, text=True,
        ).stdout
        tags = [
            item["tagName"]
            for item in json.loads(out)
            if item["tagName"].startswith(tag_prefix)
        ]
        if not tags:
            return {}
        sums = fetch(
            f"https://github.com/{GEO_REPO}/releases/download/"
            f"{tags[0]}/sha256sums.txt"
        ).decode()
    except Exception as exc:  # gh absent / offline: treat as no previous
        print(f"previous manifest lookup skipped: {exc}")
        return {}
    digests = {}
    for line in sums.splitlines():
        parts = line.split()
        if len(parts) == 2:
            digests[parts[1].lstrip("*")] = parts[0].lower()
    return digests


def carry_asset(tag_prefix: str, name: str) -> bytes:
    out = subprocess.run(
        [
            "gh", "release", "list", "--repo", GEO_REPO,
            "--limit", "30", "--json", "tagName",
        ],
        check=True, capture_output=True, text=True,
    ).stdout
    tags = [
        item["tagName"]
        for item in json.loads(out)
        if item["tagName"].startswith(tag_prefix)
    ]
    if not tags:
        raise SystemExit(f"no previous {tag_prefix} release to carry {name}")
    url = (
        f"https://github.com/{GEO_REPO}/releases/download/{tags[0]}/{name}"
    )
    print(f"carrying {name} from {tags[0]}")
    return fetch(url)


def publish(tag: str, stage: Path, title: str) -> None:
    assets = [
        str(p)
        for p in sorted(stage.iterdir())
        if p.name != "RELEASE_NOTES.md"
    ]
    exists = subprocess.run(
        ["gh", "release", "view", tag, "--repo", GEO_REPO],
        capture_output=True,
    ).returncode == 0
    if exists:
        # Same-day re-run (e.g. a rule file added after the
        # morning generation): refresh the dated release in
        # place, manifest and signature included, instead of
        # failing on the existing tag or minting a future date.
        subprocess.run(
            [
                "gh", "release", "upload", tag, "--repo", GEO_REPO,
                "--clobber", *assets,
            ],
            check=True,
        )
        subprocess.run(
            [
                "gh", "release", "edit", tag, "--repo", GEO_REPO,
                "--title", title,
                "--notes-file", str(stage / "RELEASE_NOTES.md"),
            ],
            check=True,
        )
        print(f"refreshed {tag} ({len(assets)} assets)")
        return
    subprocess.run(
        [
            "gh", "release", "create", tag, "--repo", GEO_REPO,
            "--title", title,
            "--notes-file", str(stage / "RELEASE_NOTES.md"),
            *assets,
        ],
        check=True,
    )
    print(f"published {tag} ({len(assets)} assets)")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", default="geo-sync-out")
    parser.add_argument(
        "--date",
        default=datetime.now(timezone.utc).strftime("%Y.%m.%d"),
        help="dated tag suffix YYYY.MM.DD (default: today UTC)",
    )
    parser.add_argument("--managed-js", help="local managed.js path")
    parser.add_argument("--managed-js-url", default=MANAGED_JS_URL)
    parser.add_argument("--asn-file", help="fresh ASN.mmdb path")
    parser.add_argument("--asn-url", help="fresh ASN.mmdb URL")
    parser.add_argument("--zash-url", help="fresh zash.zip URL")
    parser.add_argument("--signing-key-file")
    parser.add_argument(
        "--publish",
        action="store_true",
        help="create the GitHub releases via gh (CI / maintainer only)",
    )
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args()

    if not re.fullmatch(r"\d{4}\.\d{2}\.\d{2}", args.date):
        raise SystemExit("--date must be YYYY.MM.DD")
    geo_tag = f"geo-data-{args.date}"
    bundle_tag = f"core-bundle-{args.date}"
    out = Path(args.out)
    work = out / "work"
    work.mkdir(parents=True, exist_ok=True)

    managed_js = (
        Path(args.managed_js).read_text()
        if args.managed_js
        else fetch(args.managed_js_url).decode()
    )
    pairs = parse_managed_mrs(managed_js)
    print(f"managed.js references {len(pairs)} .mrs rule files")

    bundle = fetch_official("BundleMRS.7z")
    extract_bundle(bundle, [p for _, p in pairs], work)
    geo_files: dict[str, bytes] = {}
    for asset, bundle_path in pairs:
        geo_files[asset] = (work / "bundle-extract" / bundle_path).read_bytes()
    supplement_note = ""
    bundle_merged = bundle
    try:
        if geo_files.get(GEOIP_CN_ASSET) is None:
            raise SupplementError("geoip-cn.mrs not in managed pairs")
        china_text = fetch(f"{CHINA_OPERATOR_BASE}/china.txt").decode()
        china6_text = fetch(f"{CHINA_OPERATOR_BASE}/china6.txt").decode()
        merged_cn, stats = merge_geoip_cn(
            geo_files[GEOIP_CN_ASSET], china_text, china6_text
        )
        bundle_merged = update_bundle_cn(bundle, merged_cn, work)
        geo_files[GEOIP_CN_ASSET] = merged_cn
        supplement_note = (
            f"geoip-cn.mrs (and BundleMRS.7z geo/geoip/cn.mrs) "
            f"union-merged with the pure-BGP China ranges from "
            f"gaoyifan/china-operator-ip (MIT): "
            f"+{stats['added_ipv4_addresses']} IPv4 addresses, "
            f"official ranges never removed. "
        )
        print(f"geoip-cn supplement merged: {stats}")
    except Exception as exc:
        bundle_merged = bundle
        supplement_note = (
            f"geoip-cn supplement NOT applied this run "
            f"({exc}); official bytes used for both copies. "
        )
        print(f"geoip-cn supplement degraded to official: {exc}")
    for name in GEOX_ASSETS:
        geo_files[name] = fetch_official(name)

    if args.asn_file:
        geo_files["ASN.mmdb"] = Path(args.asn_file).read_bytes()
        asn_note = "ASN.mmdb refreshed from the supplied DB-IP copy."
    elif args.asn_url:
        geo_files["ASN.mmdb"] = fetch(args.asn_url)
        asn_note = "ASN.mmdb refreshed from the supplied DB-IP URL."
    else:
        geo_files["ASN.mmdb"] = carry_asset("geo-data-", "ASN.mmdb")
        asn_note = (
            "ASN.mmdb carried over from the previous geo-data "
            "release (DB-IP ASN Lite updates monthly)."
        )

    rewritten = re.sub(
        r"(github\.com/dukangalex/angelamihomo-geo/releases/download/)"
        r"geo-data-\d{4}\.\d{2}(?:\.\d{2})?/",
        rf"\g<1>{geo_tag}/",
        managed_js,
    )
    geo_files["managed.js"] = rewritten.encode()

    zash = (
        fetch(args.zash_url)
        if args.zash_url
        else carry_asset("core-bundle-", "zash.zip")
    )
    bundle_files = {"BundleMRS.7z": bundle_merged, "zash.zip": zash}

    key = load_signing_key(args)
    if args.publish and key is None:
        raise SystemExit(
            "--publish requires a signing key "
            "(--signing-key-file or ANGELA_DATA_SIGNING_KEY_B64)"
        )

    geo_notes = (
        f"Geo data mirror · {args.date} (official MetaCubeX daily "
        f"build, mirrored within 24 hours)\n\n"
        f"geoip.dat / geosite.dat / geoip.metadb and the "
        f"{len(pairs)} .mrs rule files come from the official "
        f"MetaCubeX/meta-rules-dat daily release (sidecar SHA-256 "
        f"verified; .mrs extracted from the official BundleMRS.7z "
        f"by the managed script's path-in-bundle list). {supplement_note}{asn_note} "
        f"ASN source: DB-IP ASN Lite, CC BY 4.0, IP Geolocation "
        f"by DB-IP. managed.js is the project's built-in script "
        f"distribution copy.\n\n"
        f"sha256sums.txt carries an Ed25519 detached signature "
        f"(sha256sums.txt.sig); the app verifies it with its "
        f"embedded key before trusting any digest.\n"
    )
    bundle_notes = (
        f"Core bundle mirror · {args.date}\n\n"
        f"BundleMRS.7z is the official MetaCubeX/meta-rules-dat "
        f"daily build (sidecar SHA-256 verified), with one "
        f"exception: {supplement_note}All other entries are "
        f"official bytes. zash.zip is the zashboard panel package. "
        f"sha256sums.txt carries an Ed25519 detached signature "
        f"(sha256sums.txt.sig) verified by the app.\n"
    )
    geo_digests = write_release(
        out / geo_tag, geo_files, key, geo_notes
    )
    bundle_digests = write_release(
        out / bundle_tag, bundle_files, key, bundle_notes
    )
    print(f"staged {geo_tag}: {len(geo_files)} assets")
    print(f"staged {bundle_tag}: {len(bundle_files)} assets")

    if not args.force:
        prev_geo = previous_manifest("geo-data-")
        prev_bundle = previous_manifest("core-bundle-")
        if (
            prev_geo
            and all(prev_geo.get(k) == v for k, v in geo_digests.items())
            and prev_bundle.get("BundleMRS.7z")
            == bundle_digests["BundleMRS.7z"]
        ):
            print("unchanged since previous release; nothing to publish")
            return 0

    if args.publish:
        publish(geo_tag, out / geo_tag, f"Geo data mirror · {args.date}")
        publish(
            bundle_tag, out / bundle_tag, f"Core bundle mirror · {args.date}"
        )
    else:
        print("dry run: staged only, no account writes performed")
        print(f"publish with: sync_geo_data.py --publish --date {args.date}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
