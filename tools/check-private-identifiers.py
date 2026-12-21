#!/usr/bin/env python3
"""Private-identifier leak gate.

This is a public repository. Real subscription names, node names/hostnames,
personal domains, tailnet addresses, MagicDNS suffixes and email addresses
must never land in code, fixtures, docs or screenshots. The rules below are
generic pattern classes only -- this file deliberately contains none of the
values it protects against.

Usage:
  check-private-identifiers.py              # scan the source tree (text)
  check-private-identifiers.py --base REF   # also OCR images changed vs REF
  check-private-identifiers.py --images a.png b.png   # OCR specific images
  check-private-identifiers.py --all-images # OCR every image in the tree
                                            # (periodic full rescan)

Changed images are OCR'd with tesseract when available (eng+chi_sim
when the chi_sim data is installed, so Chinese subscription names in
screenshots are read too). If images changed but tesseract is
missing, the gate fails closed with instructions instead of silently
skipping the image surface.

T647 batch 5 (M9): the text surface covers the whole tree —
platform directories, assets, services, plugins, snapshots, the
non-vendored core subdirectories and root config files — not only
lib/test/docs. The one registered exclusion is core/Clash.Meta,
the vendored upstream snapshot (its contents are upstream's, and
local changes there are registered in core/VENDORED_PATCHES.md).
"""
import argparse
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TEXT_DIRS = ["lib", "test", "tools", "docs", "readme", ".github", "arb",
             "android", "macos", "windows", "linux", "plugins", "assets",
             "services", "snapshots", "core"]
# Vendored upstream snapshot: excluded by registration (see docstring).
SKIP_DIRS = {"build", ".dart_tool", "__pycache__", ".git", "node_modules",
             "Clash.Meta",
             # Vendored third-party packaging tool; its examples
             # carry upstream maintainer addresses/UUIDs.
             "flutter_distributor"}
TEXT_EXTS = {".dart", ".py", ".md", ".yml", ".yaml", ".sh", ".json", ".txt",
             ".arb", ".svg", ".toml", ".xml", ".kt", ".kts", ".swift", ".go",
             ".gradle", ".properties", ".plist", ".entitlements", ".html",
             ".js", ".ts", ".rs", ".cpp", ".cc", ".h", ".hpp", ".mm", ".m",
             ".cmake", ".css", ".ini", ".cfg", ".conf", ".ps1", ".bat",
             ".mod", ".sum", ".lock"}
TEXT_FILENAMES = {"CMakeLists.txt", "Podfile", "Gemfile", "Makefile",
                  "Dockerfile", ".gitignore", ".gitattributes"}
IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".webp"}
# The gate and its tests necessarily contain pattern-shaped examples.
SELF_FILES = {"tools/check-private-identifiers.py",
              "tools/test_private_identifiers.py"}

GENERIC_NETWORK_WORDS = {"mango", "example", "test", "demo", "sample",
                         "my", "the", "a", "your", "local", "home", "no",
                         "private", "virtual", "public", "work", "office",
                         "mobile", "cellular"}
GENERIC_TSNET_LABELS = {"+", "*", "home", "example", "tailnet",
                        "your-tailnet", "device", "host", "server", "node",
                        # Placeholder suffix in the in-app Tailscale guide
                        # (my-pc.xxx.ts.net), not a real tailnet name.
                        "xxx"}
# Range bounds and long-standing generic fixture addresses. Adding an entry
# here requires reviewer confirmation that the address is not a real host.
# 100.64.0.2/.3/.4 confirmed 2026-12-20: sequential synthetic peer
# addresses in the Tailscale status/entry unit tests, next to the
# already-allowed 100.64.0.1; no real device uses them in the tree.
ALLOWED_TAILNET_IPS = {"100.64.0.0", "100.100.0.0", "100.127.255.255",
                       "100.64.0.1", "100.64.0.2", "100.64.0.3",
                       "100.64.0.4", "100.64.3.2", "100.100.1.1",
                       "100.100.100.100"}
# T647 batch 5 (M9): email detection no longer whitelists TLDs (a
# real address on .cn/.gg/.link slipped through). Only file-extension
# lookalikes (icon@2x.png) are excluded.
EMAIL_NON_TLDS = {"png", "jpg", "jpeg", "gif", "svg", "webp", "dart", "go",
                  "py", "md", "json", "yaml", "yml", "toml", "xml", "html",
                  "js", "ts", "css", "txt", "lock", "arb", "kt", "swift",
                  "rs", "cpp", "h", "mm", "sh", "bat", "ps1",
                  # geosite@cn.mrs rule-set filenames, data files
                  "mrs", "dat", "mmdb", "bin", "zip", "gz", "7z"}
EMAIL_ALLOWED_DOMAINS = {"example.com", "example.invalid",
                         "users.noreply.github.com",
                         "github.com", "gitlab.com", "localhost"}
# Well-known public resolver addresses are infrastructure, not
# private identifiers; they legitimately appear in DNS fixtures.
ALLOWED_PUBLIC_IPS = {
    "8.8.8.8", "8.8.4.4", "1.1.1.1", "1.0.0.1", "9.9.9.9", "149.112.112.112",
    "223.5.5.5", "223.6.6.6", "119.29.29.29", "119.28.28.28", "1.12.12.12",
    "120.53.53.53", "180.76.76.76", "114.114.114.114", "101.226.4.6",
    "218.30.118.6", "123.125.81.6", "140.207.198.6", "1.2.4.8", "210.2.4.8",
}
# Documentation/benchmarking ranges (TEST-NET-1/2/3, 198.18.0.0/15)
# are the generic-fixture ranges and never count as public hosts.
DOC_IP_PREFIXES = ("192.0.2.", "198.51.100.", "203.0.113.", "198.18.",
                   "198.19.")
ALLOWED_UUIDS = {"00000000-0000-0000-0000-000000000000",
                 "123e4567-e89b-12d3-a456-426614174000",
                 # SignPath organization id in build.yaml: a public
                 # signing identifier the workflow must name, not a
                 # credential.
                 "0d3f8e8e-3f4d-4ac8-ab3f-d6c5c110ab0d"}

EMAIL_RE = re.compile(r"\b[A-Za-z0-9._%+-]+@([A-Za-z0-9.-]+\.([A-Za-z]{2,}))\b")
TSNET_RE = re.compile(r"\b([A-Za-z0-9_+*-]+)(?:\.([A-Za-z0-9_-]+))?\.ts\.net\b")
TAILNET_IP_RE = re.compile(
    r"\b100\.(?:6[4-9]|[7-9]\d|1[01]\d|12[0-7])\.\d{1,3}\.\d{1,3}\b")
NETWORK_NAME_RE = re.compile(r"\b([A-Z][A-Za-z]+) Network\b")
# Node-hostname shape copied from a real client: region+index subdomain on a
# non-example domain, e.g. xx1.provider.tld (optionally with :port).
NODE_HOST_RE = re.compile(
    r"\b(?:us|hk|sg|jp|tw|kr|de|uk|ca|au|nl|fr|in|br|ru|tr|ae|vn|th|my|id|ph)"
    r"\d{1,3}\.([a-z0-9-]+\.[a-z]{2,})(?::\d+)?\b", re.IGNORECASE)
# Node-name shape as rendered in screenshots: region code + short host tag.
NODE_NAME_RE = re.compile(
    r"\b(?:US|HK|SG|JP|TW|KR|DE|UK|CA|AU|NL|FR|IN|BR|RU|TR|AE|VN|TH|MY|ID|PH)"
    r" [a-z]\d{2,}\b")
UUID_RE = re.compile(
    r"\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-"
    r"[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b")
# Credential-bearing URL query parameters (subscription links).
TOKEN_QUERY_RE = re.compile(
    r"[?&](?:token|access_token|api_key|apikey|secret|password|auth|key)"
    r"=([A-Za-z0-9_\-]{16,})", re.IGNORECASE)
IPV4_RE = re.compile(r"\b(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})\b")
TOKEN_PLACEHOLDERS = ("example", "test", "demo", "sample", "your", "xxx",
                      "placeholder", "changeme", "redacted", "secret",
                      "value", "dummy", "fake")


def check_text(text, where, fixture_context=False, image_context=False,
               mirrored_context=False):
    """Return list of (rule, masked_match) findings for one text blob."""
    findings = []

    def mask(s):
        return s[:2] + "***" + s[-2:] if len(s) > 6 else "***"

    for m in EMAIL_RE.finditer(text):
        domain, tld = m.group(1).lower(), m.group(2).lower()
        if tld in EMAIL_NON_TLDS:
            continue
        if domain in EMAIL_ALLOWED_DOMAINS or domain.endswith(".example.com") \
                or domain.endswith(".example") \
                or domain.endswith(".example.invalid"):
            continue
        findings.append(("email-address", mask(m.group(0))))
    # UUIDs: fixture files must contain node-shaped data with
    # invented UUIDs, indistinguishable by shape from real ones,
    # so the rule binds code/docs/assets and screenshot OCR —
    # the surfaces where a UUID has no legitimate reason to be
    # invented — and not fixture files.
    if image_context or not fixture_context:
        for m in UUID_RE.finditer(text):
            if m.group(0).lower() in ALLOWED_UUIDS:
                continue
            findings.append(("uuid", mask(m.group(0))))
    for m in TOKEN_QUERY_RE.finditer(text):
        value = m.group(1).lower()
        if any(p in value for p in TOKEN_PLACEHOLDERS):
            continue
        findings.append(("token-in-url-query", mask(m.group(0))))
    for m in TSNET_RE.finditer(text):
        labels = [g for g in m.groups() if g]
        # A real MagicDNS suffix looks like tail<hex>; any non-generic label
        # directly under ts.net is treated as a real tailnet name.
        if any(re.fullmatch(r"tail[0-9a-z]{4,}", g) for g in labels):
            findings.append(("magicdns-suffix", mask(m.group(0))))
        elif labels[-1].lower() not in GENERIC_TSNET_LABELS:
            findings.append(("magicdns-name", mask(m.group(0))))
    for m in TAILNET_IP_RE.finditer(text):
        if m.group(0) not in ALLOWED_TAILNET_IPS:
            findings.append(("tailnet-address", mask(m.group(0))))
    for m in NODE_HOST_RE.finditer(text):
        domain = m.group(1).lower()
        if re.search(r"(^|[.-])example([.-]|$)", domain):
            continue
        findings.append(("node-hostname-shape", mask(m.group(0))))
    if fixture_context:
        # Subscription/node display names only carry leak risk where real
        # account data gets mirrored: fixtures and screenshot OCR. UI copy
        # such as "No Network" in lib/ is not a subscription name.
        for m in NETWORK_NAME_RE.finditer(text):
            if m.group(1).lower() not in GENERIC_NETWORK_WORDS:
                findings.append(("subscription-name-shape", mask(m.group(0))))
        for m in NODE_NAME_RE.finditer(text):
            findings.append(("node-name-shape", mask(m.group(0))))
        # A public IPv4 in a server position in mirrored data
        # (converter fixtures, snapshots, screenshots) is a
        # node-server shape. Unit-test code is exempt: IPs there
        # are test vectors (geo data, boundary addresses), not
        # mirrored account data. CIDR ranges and version strings
        # are exempt everywhere.
        for m in IPV4_RE.finditer(text) if (mirrored_context
                                            or image_context) else ():
            octets = [int(g) for g in m.groups()]
            if any(o > 255 for o in octets):
                continue
            addr = m.group(0)
            a, b = octets[0], octets[1]
            if (a in (0, 10, 127) or (a == 172 and 16 <= b <= 31)
                    or (a == 192 and b == 168) or (a == 169 and b == 254)
                    or (a == 100 and 64 <= b <= 127) or a >= 224
                    or addr in ALLOWED_PUBLIC_IPS
                    or addr.startswith(DOC_IP_PREFIXES)
                    or octets[2:] == [0, 0]
                    or len(set(octets)) == 1
                    or octets == [1, 2, 3, 4]
                    or text[m.end():m.end() + 1] == "/"):
                continue
            before = text[max(0, m.start() - 40):m.start()].lower()
            if not any(k in before for k in
                       ("server", "host", "endpoint", "://", "@", "ip")):
                continue
            findings.append(("public-ipv4-in-fixture", mask(addr)))
    return [(rule, val, where) for rule, val in findings]


def iter_text_files(root):
    for d in TEXT_DIRS:
        base = os.path.join(root, d)
        if not os.path.isdir(base):
            continue
        for dirpath, dirnames, filenames in os.walk(base):
            dirnames[:] = [x for x in dirnames if x not in SKIP_DIRS]
            for name in filenames:
                if os.path.splitext(name)[1] in TEXT_EXTS \
                        or name in TEXT_FILENAMES:
                    yield os.path.join(dirpath, name)
    for name in os.listdir(root):
        path = os.path.join(root, name)
        if os.path.isfile(path) and (
                os.path.splitext(name)[1] in TEXT_EXTS
                or name in TEXT_FILENAMES):
            yield path


def scan_tree(root):
    findings = []
    for path in iter_text_files(root):
        rel = os.path.relpath(path, root)
        if rel in SELF_FILES:
            continue
        try:
            with open(path, encoding="utf-8", errors="ignore") as fh:
                text = fh.read()
        except OSError:
            continue
        fixture = (rel.startswith("test/") or rel.endswith("_test.go")
                   or rel.startswith("snapshots/"))
        mirrored = (rel.startswith("test/fixtures/")
                    or rel.startswith("snapshots/"))
        findings += check_text(text, rel, fixture_context=fixture,
                               mirrored_context=mirrored)
    return findings


def changed_images(root, base):
    out = subprocess.run(
        ["git", "-C", root, "diff", "--name-only", "--diff-filter=AM",
         base, "HEAD"],
        capture_output=True, text=True, check=True).stdout
    return [os.path.join(root, line) for line in out.splitlines()
            if os.path.splitext(line)[1].lower() in IMAGE_EXTS]


def embedded_text(path):
    """Text metadata embedded in an image file.

    Only real metadata carriers are read — PNG tEXt/zTXt/iTXt
    chunks, JPEG COM/APP1 segments, GIF comment extensions, WebP
    EXIF/XMP chunks. Decoding the raw file as text instead would
    match identifier-shaped noise in compressed pixel data
    (T647 batch 5: the first --all-images rescan produced 16
    such false positives and no real findings).
    """
    with open(path, "rb") as fh:
        data = fh.read()
    parts = []
    if data[:8] == b"\x89PNG\r\n\x1a\n":
        pos = 8
        while pos + 8 <= len(data):
            length = int.from_bytes(data[pos:pos + 4], "big")
            ctype = data[pos + 4:pos + 8]
            chunk = data[pos + 8:pos + 8 + length]
            if ctype == b"tEXt":
                parts.append(chunk.decode("latin-1", "ignore"))
            elif ctype == b"zTXt":
                keyword, _, rest = chunk.partition(b"\x00")
                try:
                    import zlib
                    parts.append(keyword.decode("latin-1", "ignore"))
                    parts.append(zlib.decompress(rest[1:]).decode(
                        "latin-1", "ignore"))
                except Exception:
                    pass
            elif ctype == b"iTXt":
                parts.append(chunk.decode("utf-8", "ignore"))
            if ctype == b"IEND":
                break
            pos += 12 + length
    elif data[:2] == b"\xff\xd8":  # JPEG
        pos = 2
        while pos + 4 <= len(data) and data[pos] == 0xFF:
            marker = data[pos + 1]
            if marker in (0xD8, 0x01) or 0xD0 <= marker <= 0xD7:
                pos += 2
                continue
            length = int.from_bytes(data[pos + 2:pos + 4], "big")
            segment = data[pos + 4:pos + 2 + length]
            if marker in (0xFE, 0xE1):  # COM, APP1 (EXIF/XMP)
                parts.append(segment.decode("utf-8", "ignore"))
            if marker == 0xDA:  # start of scan: pixel data follows
                break
            pos += 2 + length
    elif data[:6] in (b"GIF87a", b"GIF89a"):
        # Comment extensions: 21 FE <blocks>; scan for the marker
        # and collect length-prefixed sub-blocks.
        pos = 0
        while True:
            pos = data.find(b"\x21\xfe", pos)
            if pos < 0:
                break
            pos += 2
            while pos < len(data) and data[pos]:
                size = data[pos]
                parts.append(data[pos + 1:pos + 1 + size].decode(
                    "utf-8", "ignore"))
                pos += 1 + size
            pos += 1
    elif data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        pos = 12
        while pos + 8 <= len(data):
            ctype = data[pos:pos + 4]
            length = int.from_bytes(data[pos + 4:pos + 8], "little")
            if ctype in (b"EXIF", b"XMP "):
                parts.append(data[pos + 8:pos + 8 + length].decode(
                    "utf-8", "ignore"))
            pos += 8 + length + (length & 1)
    return "\n".join(parts)


def scan_images(paths):
    """OCR + embedded-text scan. Returns (findings, error_or_None)."""
    findings = []
    existing = [p for p in paths if os.path.isfile(p)]
    if not existing:
        return findings, None
    # Embedded text/metadata chunks are cheap to check without OCR.
    for path in existing:
        findings += check_text(embedded_text(path),
                               os.path.basename(path) + " (embedded)",
                               fixture_context=True, image_context=True)
    tesseract = shutil.which("tesseract")
    if not tesseract:
        return findings, (
            "%d image(s) changed but tesseract is not installed; the image "
            "surface cannot be verified. Install tesseract-ocr, or have a "
            "reviewer confirm the manual screenshot checklist in "
            "CONTRIBUTING.md and record it on the PR." % len(existing))
    # Chinese subscription names need chi_sim; use it when the
    # language data is installed, plain eng otherwise.
    lang = "eng"
    try:
        langs = subprocess.run([tesseract, "--list-langs"],
                               capture_output=True, text=True,
                               timeout=30).stdout
        if "chi_sim" in langs:
            lang = "eng+chi_sim"
    except (OSError, subprocess.TimeoutExpired):
        pass
    for path in existing:
        proc = subprocess.run(
            [tesseract, path, "stdout", "--psm", "6", "-l", lang],
            capture_output=True, text=True)
        if proc.returncode != 0:
            return findings, "OCR failed on %s: %s" % (
                path, proc.stderr.strip()[:200])
        findings += check_text(proc.stdout,
                               os.path.basename(path) + " (OCR)",
                               fixture_context=True, image_context=True)
    return findings, None


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", default=ROOT)
    ap.add_argument("--base", help="git ref; OCR images changed vs it")
    ap.add_argument("--images", nargs="*", default=[],
                    help="specific image files to OCR")
    ap.add_argument("--skip-tree", action="store_true")
    ap.add_argument("--all-images", action="store_true",
                    help="OCR every image in the tree (periodic rescan)")
    args = ap.parse_args(argv)

    findings = [] if args.skip_tree else scan_tree(args.root)
    images = list(args.images)
    if args.all_images:
        for dirpath, dirnames, filenames in os.walk(args.root):
            dirnames[:] = [x for x in dirnames if x not in SKIP_DIRS]
            for name in filenames:
                if os.path.splitext(name)[1].lower() in IMAGE_EXTS:
                    images.append(os.path.join(dirpath, name))
    if args.base:
        images += changed_images(args.root, args.base)
    img_findings, error = scan_images(images)
    findings += img_findings

    for rule, val, where in findings:
        print("PRIVATE-IDENTIFIER [%s] %s in %s" % (rule, val, where))
    if error:
        print("PRIVATE-IDENTIFIER GATE: " + error)
    if findings or error:
        print("Gate failed: %d finding(s). Use generic identifiers "
              "(see CONTRIBUTING.md)." % len(findings))
        return 1
    print("Private-identifier gate: clean "
          "(%d image(s) OCR-checked)." % len(images))
    return 0


if __name__ == "__main__":
    sys.exit(main())
