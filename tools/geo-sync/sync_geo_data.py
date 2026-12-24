#!/usr/bin/env python3
"""Daily geo-data sync for dukangalex/angelamihomo-geo.

Mirrors the official MetaCubeX daily build into the project's
own data repository as dated, signed releases:

  geo-data-YYYY.MM.DD    geoip.dat, geosite.dat, geoip.metadb,
                         ASN.mmdb, the 51 .mrs rule files the
                         managed script references, managed.js
  core-bundle-YYYY.MM.DD BundleMRS.7z (official bytes, as-is),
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
    seven = shutil.which("7z") or shutil.which("7za") or shutil.which("7zz")
    if seven is None:
        raise SystemExit(
            "7z not found: install p7zip-full (CI) or 7-Zip to extract "
            "the .mrs set from BundleMRS.7z"
        )
    out = work / "bundle-extract"
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [seven, "x", "-y", f"-o{out}", str(archive), *paths],
        check=True,
        capture_output=True,
        text=True,
    )
    missing = [p for p in paths if not (out / p).is_file()]
    if missing:
        raise SystemExit(f"bundle is missing referenced paths: {missing}")


def load_signing_key(args: argparse.Namespace):
    """Return an Ed25519 private key object, or None for dry runs.

    Accepts a raw 32-byte seed, base64 of a 32-byte seed or
    64-byte keypair, or a PEM PKCS8 key, from --signing-key-file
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
    if raw.startswith(b"-----BEGIN"):
        key = serialization.load_pem_private_key(raw, password=None)
    else:
        seed = raw
        try:
            decoded = base64.b64decode(raw, validate=True)
            if len(decoded) in (32, 64):
                seed = decoded[:32]
        except Exception:
            pass
        if len(seed) != 32:
            raise SystemExit("signing key is not a 32-byte Ed25519 seed")
        key = Ed25519PrivateKey.from_private_bytes(seed)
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
    bundle_files = {"BundleMRS.7z": bundle, "zash.zip": zash}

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
        f"by the managed script's path-in-bundle list). {asn_note} "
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
        f"daily build, mirrored byte-for-byte (sidecar SHA-256 "
        f"verified). zash.zip is the zashboard panel package. "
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
