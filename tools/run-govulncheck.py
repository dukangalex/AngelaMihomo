#!/usr/bin/env python3
"""T647 slice5-m7: govulncheck ratchet gate.

Runs govulncheck (JSON mode) over one Go module and fails only on
vulnerabilities that are NOT in tools/govulncheck_baseline.txt.
The baseline exists because every currently-known finding's fix
requires the Go 1.26 toolchain / module versions that require it
(verified 2026-12-11: x/net, gobwas/ws, brotli, klauspost/compress
fixed versions all declare go >= 1.26, and the remaining findings
are standard-library), while the shipped build matrix still pins
Go 1.25.x (and 1.24.x for the compatible legs). Upgrading the
toolchain is a product decision for the compatible builds, not
something a scan gate should force by staying permanently red.

The ratchet still bites: a newly disclosed vulnerability in any
pinned dependency turns the gate red until it is fixed or
explicitly baselined with a reason. Baseline entries that no
longer reproduce are reported as stale so the list only shrinks.
"""
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BASELINE = ROOT / "tools" / "govulncheck_baseline.txt"


def read_baseline(path=BASELINE):
    ids = set()
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            ids.add(line.split()[0])
    return ids


def parse_findings(stream_text):
    """govulncheck -json emits a stream of JSON objects; collect
    the OSV ids of findings that reach called code."""
    ids = set()
    decoder = json.JSONDecoder()
    text = stream_text.strip()
    index = 0
    while index < len(text):
        while index < len(text) and text[index].isspace():
            index += 1
        if index >= len(text):
            break
        obj, index = decoder.raw_decode(text, index)
        finding = obj.get("finding") if isinstance(obj, dict) else None
        if finding and finding.get("osv"):
            # JSON mode also reports package/module-level findings
            # whose vulnerable code is never called; those carry a
            # trace with no function frame. The gate ratchets on
            # reachable (called) vulnerabilities, matching the
            # text report's headline count.
            trace = finding.get("trace") or []
            if any(frame.get("function") for frame in trace):
                ids.add(finding["osv"])
    return ids


def main(argv):
    if len(argv) != 2:
        print("usage: run-govulncheck.py <module-dir>", file=sys.stderr)
        return 2
    module_dir = argv[1]
    proc = subprocess.run(
        ["govulncheck", "-json", "./..."],
        cwd=module_dir,
        capture_output=True,
        text=True,
    )
    # govulncheck exits 3 when vulnerabilities are found; that is
    # the ratchet's input, not a tool failure. Anything else with
    # no parseable output is a real failure.
    try:
        found = parse_findings(proc.stdout)
    except (ValueError, AttributeError) as error:
        print(f"govulncheck output unparseable: {error}", file=sys.stderr)
        print(proc.stderr[-2000:], file=sys.stderr)
        return 1
    if proc.returncode not in (0, 3):
        print(f"govulncheck failed rc={proc.returncode}", file=sys.stderr)
        print(proc.stderr[-2000:], file=sys.stderr)
        return 1
    baseline = read_baseline()
    new = sorted(found - baseline)
    stale = sorted(baseline - found)
    print(f"{module_dir}: {len(found)} known vulnerabilities, "
          f"{len(found & baseline)} baselined, {len(new)} new")
    for osv in stale:
        print(f"::warning::baseline entry {osv} no longer reproduces "
              f"in {module_dir}; remove it from the baseline")
    if new:
        for osv in new:
            print(f"::error::new vulnerability {osv} in {module_dir} "
                  f"(https://pkg.go.dev/vuln/{osv}): fix it or "
                  "baseline it with a reason")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
