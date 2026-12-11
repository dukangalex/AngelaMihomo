#!/usr/bin/env python3
"""T647 slice6-m6/m7 gate: test naming + skip inventory.

Scope: Dart suite (test/) and the app Go module (core/, excluding
the vendored Clash.Meta module, whose exclusions live in
tools/vendored-test-exclusions.txt).

Naming (m6): new Dart test files are named after the module under
test, with the task number in the file header comment — not
`tNNN_..._test.dart`. The 68 pre-existing T-numbered files are
grandfathered in tools/test_naming_baseline.txt; renaming them
wholesale would churn every in-flight batch for no signal. This
gate fails when a T-numbered test file appears that is not in the
baseline (and when a baseline entry goes stale, so the list only
shrinks).

Skips (m7): every platform/env skip in the Dart and Go suites must
be inventoried in tools/test_skip_inventory.txt with its reason,
so "CI green" is never misread as "this ran". The gate prints the
inventory on every run (explicit gate reporting) and fails on an
unregistered skip or a stale inventory entry.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
T_NUMBERED = re.compile(r"^t\d+.*_test\.dart$")
DART_SKIP = re.compile(r"skip:\s*([^,\)]+)")
GO_SKIP = re.compile(r"\bt\.Skip(?:f)?\(")


def read_lines(path):
    if not path.exists():
        return []
    return [
        line.strip()
        for line in path.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.strip().startswith("#")
    ]


def check_naming(root=ROOT):
    baseline = set(read_lines(root / "tools" / "test_naming_baseline.txt"))
    found = {
        str(p.relative_to(root))
        for p in (root / "test").rglob("*_test.dart")
        if T_NUMBERED.match(p.name)
    }
    errors = []
    for path in sorted(found - baseline):
        errors.append(
            f"new T-numbered test file {path}: name tests after the "
            "module and put the task number in the header comment "
            "(T647 slice6-m6)"
        )
    for path in sorted(baseline - found):
        errors.append(
            f"stale baseline entry {path}: remove it from "
            "tools/test_naming_baseline.txt"
        )
    return errors


def collect_skips(root=ROOT):
    """Inventory keys: '<path>: <skip expression>' per skip site."""
    keys = []
    for p in sorted((root / "test").rglob("*.dart")):
        for match in DART_SKIP.finditer(p.read_text(encoding="utf-8", errors="ignore")):
            keys.append(f"{p.relative_to(root)}: skip: {match.group(1).strip()}")
    # App Go module, all packages (second-pass audit: the old
    # top-level glob missed core/toolbox skips). The vendored
    # Clash.Meta module is governed by
    # tools/vendored-test-exclusions.txt, not this inventory.
    for p in sorted((root / "core").rglob("*_test.go")):
        if "Clash.Meta" in p.parts:
            continue
        for _ in GO_SKIP.finditer(p.read_text(encoding="utf-8", errors="ignore")):
            keys.append(f"{p.relative_to(root)}: t.Skip")
    return keys


def check_skips(root=ROOT):
    inventory = read_lines(root / "tools" / "test_skip_inventory.txt")
    # Inventory lines are '<key> -- <reason>'; compare on the key.
    registered = [line.split(" -- ")[0].strip() for line in inventory]
    found = collect_skips(root)
    errors = []
    remaining = list(registered)
    for key in found:
        if key in remaining:
            remaining.remove(key)
        else:
            errors.append(
                f"unregistered skip {key}: add it to "
                "tools/test_skip_inventory.txt with the reason it "
                "cannot run in CI (T647 slice6-m7)"
            )
    for key in remaining:
        errors.append(f"stale skip inventory entry {key}: remove it")
    return errors, inventory


def main():
    errors = check_naming()
    skip_errors, inventory = check_skips()
    errors += skip_errors
    print("Skip inventory (tests that do NOT run in the Linux CI legs):")
    for line in inventory:
        print(f"  {line}")
    if errors:
        for error in errors:
            print(f"::error::{error}", file=sys.stderr)
        return 1
    print("test hygiene gate: naming baseline and skip inventory OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
