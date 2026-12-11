#!/usr/bin/env python3
"""Run the vendored Clash.Meta (mihomo) Go tests as a required gate.

T647: core/Clash.Meta is a vendored fork whose patches carry real
behaviour (chain landing, DNS posture, provider health), yet its
own test suite never ran in PR CI -- only the thin core/ wrapper
tests did. This runner executes every package of the vendored
module except the explicit exclusions in
tools/vendored-test-exclusions.txt. Each exclusion must carry a
reason, must still exist, and any package that appears in the
module is covered automatically, so a new upstream package can
never silently fall out of the gate.

Offline contract: tests run with GOPROXY=off after `go mod
download` in CI has populated the module cache from go.sum; a
test that needs the public internet, Docker, root or a TUN device
belongs in the exclusions file with that reason, not in the gate.
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VENDORED = os.path.join(ROOT, "core", "Clash.Meta")
EXCLUSIONS = os.path.join(ROOT, "tools", "vendored-test-exclusions.txt")


def parse_exclusions(text):
    """Return {package: reason}; raise ValueError on a bad line."""
    exclusions = {}
    for lineno, raw in enumerate(text.splitlines(), 1):
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        package, sep, reason = line.partition("#")
        package, reason = package.strip(), reason.strip()
        if not package or not sep or not reason:
            raise ValueError(
                f"vendored-test-exclusions.txt:{lineno}: "
                "every exclusion needs '<package> # <reason>'")
        if package in exclusions:
            raise ValueError(
                f"vendored-test-exclusions.txt:{lineno}: "
                f"duplicate exclusion {package}")
        exclusions[package] = reason
    return exclusions


def select_packages(all_packages, exclusions):
    """Packages to test; raise ValueError on a stale exclusion.

    Entries prefixed 'module:' document a whole separate module
    (not listed by `go list ./...` in the vendored module) and are
    exempt from the stale check; every other exclusion must name
    a package that still exists, so the list cannot rot into a
    blanket waiver.
    """
    stale = [p for p in exclusions
             if not p.startswith("module:") and p not in all_packages]
    if stale:
        raise ValueError(
            "stale vendored-test exclusions (package gone, remove "
            f"the line): {sorted(stale)}")
    return [p for p in all_packages if p not in exclusions]


def main():
    with open(EXCLUSIONS) as f:
        exclusions = parse_exclusions(f.read())
    env = dict(os.environ, GOFLAGS="-mod=readonly", CGO_ENABLED="1")
    listed = subprocess.run(
        ["go", "list", "./..."], cwd=VENDORED, env=env,
        capture_output=True, text=True)
    if listed.returncode != 0:
        sys.stderr.write(listed.stderr)
        return listed.returncode
    all_packages = listed.stdout.split()
    try:
        selected = select_packages(all_packages, exclusions)
    except ValueError as e:
        print(f"::error::{e}", file=sys.stderr)
        return 1
    excluded = [p for p in all_packages if p not in selected]
    print(f"vendored gate: {len(selected)} packages run, "
          f"{len(excluded)} excluded:")
    for package in excluded:
        print(f"  excluded {package} # {exclusions[package]}")
    for package, reason in sorted(exclusions.items()):
        if package.startswith("module:"):
            print(f"  excluded {package} # {reason}")
    if not selected:
        print("::error::vendored gate selected no packages",
              file=sys.stderr)
        return 1
    # GOPROXY=off proves the set is offline: module downloads are
    # a separate, explicit CI step, never a test side effect.
    env["GOPROXY"] = "off"
    # The VMess interop tests download and build an external v2ray
    # binary at runtime (go get .../v2ray-core), which the offline
    # contract forbids; upstream provides SKIP_INTEROP_TEST for
    # exactly this. Every other test in listener/inbound still
    # runs. Observed on PR #248: without this the three interop
    # tests fail on module lookup, not on behaviour.
    env["SKIP_INTEROP_TEST"] = "1"
    print("vendored gate: SKIP_INTEROP_TEST=1 (interop tests fetch "
          "an external v2ray binary; offline contract)")
    result = subprocess.run(
        ["go", "test", "-count=1", "-timeout=15m"] + selected,
        cwd=VENDORED, env=env)
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
