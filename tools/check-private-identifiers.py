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

Changed images are OCR'd with tesseract when available. If images changed
but tesseract is missing, the gate fails closed with instructions instead of
silently skipping the image surface.
"""
import argparse
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TEXT_DIRS = ["lib", "test", "tools", "docs", "readme", ".github", "arb"]
TEXT_EXTS = {".dart", ".py", ".md", ".yml", ".yaml", ".sh", ".json", ".txt",
             ".arb", ".svg", ".toml", ".xml", ".kt", ".kts", ".swift", ".go"}
IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".webp"}
# The gate and its tests necessarily contain pattern-shaped examples.
SELF_FILES = {"tools/check-private-identifiers.py",
              "tools/test_private_identifiers.py"}

GENERIC_NETWORK_WORDS = {"mango", "example", "test", "demo", "sample",
                         "my", "the", "a", "your", "local", "home", "no",
                         "private", "virtual", "public", "work", "office",
                         "mobile", "cellular"}
GENERIC_TSNET_LABELS = {"+", "*", "home", "example", "tailnet",
                        "your-tailnet", "device", "host", "server", "node"}
# Range bounds and long-standing generic fixture addresses. Adding an entry
# here requires reviewer confirmation that the address is not a real host.
ALLOWED_TAILNET_IPS = {"100.64.0.0", "100.100.0.0", "100.127.255.255",
                       "100.64.0.1", "100.64.3.2", "100.100.1.1",
                       "100.100.100.100"}
EMAIL_TLDS = {"com", "net", "org", "io", "dev", "app", "me", "cc", "info",
              "xyz", "top", "site", "online", "cloud", "gmail", "qq"}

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


def check_text(text, where, fixture_context=False):
    """Return list of (rule, masked_match) findings for one text blob."""
    findings = []

    def mask(s):
        return s[:2] + "***" + s[-2:] if len(s) > 6 else "***"

    for m in EMAIL_RE.finditer(text):
        domain, tld = m.group(1).lower(), m.group(2).lower()
        if tld not in EMAIL_TLDS:
            continue
        if domain == "example.com" or domain.endswith(".example.com") \
                or domain.endswith(".example") \
                or domain == "users.noreply.github.com":
            continue
        findings.append(("email-address", mask(m.group(0))))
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
    return [(rule, val, where) for rule, val in findings]


def iter_text_files(root):
    for d in TEXT_DIRS:
        base = os.path.join(root, d)
        if not os.path.isdir(base):
            continue
        for dirpath, dirnames, filenames in os.walk(base):
            dirnames[:] = [x for x in dirnames
                           if x not in ("build", ".dart_tool", "__pycache__")]
            for name in filenames:
                if os.path.splitext(name)[1] in TEXT_EXTS:
                    yield os.path.join(dirpath, name)
    for name in os.listdir(root):
        if name.endswith(".md"):
            yield os.path.join(root, name)
    core = os.path.join(root, "core")
    if os.path.isdir(core):
        for name in os.listdir(core):
            if name.endswith(".go"):
                yield os.path.join(core, name)
    snap = os.path.join(root, "snapshots")
    if os.path.isdir(snap):
        for name in os.listdir(snap):
            if name.endswith(".svg"):
                yield os.path.join(snap, name)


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
        fixture = rel.startswith("test/") or rel.endswith("_test.go")
        findings += check_text(text, rel, fixture_context=fixture)
    return findings


def changed_images(root, base):
    out = subprocess.run(
        ["git", "-C", root, "diff", "--name-only", "--diff-filter=AM",
         base, "HEAD"],
        capture_output=True, text=True, check=True).stdout
    return [os.path.join(root, line) for line in out.splitlines()
            if os.path.splitext(line)[1].lower() in IMAGE_EXTS]


def scan_images(paths):
    """OCR + embedded-text scan. Returns (findings, error_or_None)."""
    findings = []
    existing = [p for p in paths if os.path.isfile(p)]
    if not existing:
        return findings, None
    # Embedded text/metadata chunks are cheap to check without OCR.
    for path in existing:
        with open(path, "rb") as fh:
            blob = fh.read().decode("utf-8", errors="ignore")
        findings += check_text(blob, os.path.basename(path) + " (embedded)",
                               fixture_context=True)
    tesseract = shutil.which("tesseract")
    if not tesseract:
        return findings, (
            "%d image(s) changed but tesseract is not installed; the image "
            "surface cannot be verified. Install tesseract-ocr, or have a "
            "reviewer confirm the manual screenshot checklist in "
            "CONTRIBUTING.md and record it on the PR." % len(existing))
    for path in existing:
        proc = subprocess.run([tesseract, path, "stdout", "--psm", "6"],
                              capture_output=True, text=True)
        if proc.returncode != 0:
            return findings, "OCR failed on %s: %s" % (
                path, proc.stderr.strip()[:200])
        findings += check_text(proc.stdout,
                               os.path.basename(path) + " (OCR)",
                               fixture_context=True)
    return findings, None


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", default=ROOT)
    ap.add_argument("--base", help="git ref; OCR images changed vs it")
    ap.add_argument("--images", nargs="*", default=[],
                    help="specific image files to OCR")
    ap.add_argument("--skip-tree", action="store_true")
    args = ap.parse_args(argv)

    findings = [] if args.skip_tree else scan_tree(args.root)
    images = list(args.images)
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
