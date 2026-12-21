"""T647 slice6-m6/m7 + slice5-m3/m7 gate tests."""
import importlib.util
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def load_hygiene():
    spec = importlib.util.spec_from_file_location(
        "hygiene", ROOT / "tools" / "check-test-hygiene.py"
    )
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class TestHygieneGateTest(unittest.TestCase):
    def test_current_tree_passes(self):
        hygiene = load_hygiene()
        self.assertEqual(hygiene.check_naming(), [])
        errors, inventory = hygiene.check_skips()
        self.assertEqual(errors, [])
        self.assertTrue(inventory)


class SigningAndDependencyGateTest(unittest.TestCase):
    def test_no_pr_touches_release_signing_material(self):
        build = (ROOT / ".github/workflows/build.yaml").read_text()
        # Every PR (fork or same-repo) uses the ephemeral keystore.
        # Split steps: secrets are not even injected on PRs.
        self.assertIn("Setup Ephemeral Keystore (Android PR)", build)
        self.assertIn(
            "matrix.platform == 'android' && github.event_name != 'pull_request'",
            build,
        )
        self.assertNotIn("IS_FORK_PR", build)
        self.assertNotIn("head.repo.full_name", build)

    def test_dependabot_and_vuln_scan_exist(self):
        dependabot = (ROOT / ".github/dependabot.yml").read_text()
        for ecosystem in ("github-actions", "pub", "gomod", "cargo", "gradle"):
            self.assertIn(f"package-ecosystem: {ecosystem}", dependabot)
        vuln = (ROOT / ".github/workflows/vuln-scan.yml").read_text()
        self.assertIn("govulncheck@v1.11.0", vuln)
        self.assertIn("core/Clash.Meta", vuln)
        self.assertIn("run-govulncheck.py", vuln)

    def test_govulncheck_ratchet_parsing(self):
        spec = importlib.util.spec_from_file_location(
            "govuln", ROOT / "tools" / "run-govulncheck.py"
        )
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        stream = (
            '{"config":{}}\n'
            '{"finding":{"osv":"GO-2026-0001","trace":[{"function":"f"}]}}\n'
            '{"finding":{"osv":"GO-2026-0001","trace":[{"function":"f"}]}}\n'
            '{"finding":{"osv":"GO-2026-0002","trace":[{"function":"g"}]}}\n'
            '{"finding":{"osv":"GO-2026-0003","trace":[{"package":"p"}]}}\n'
        )
        self.assertEqual(
            module.parse_findings(stream),
            {"GO-2026-0001", "GO-2026-0002"},
        )
        # Baseline is empty since T654 cleared the last findings;
        # any entry added back must be a well-formed OSV id.
        for osv_id in module.read_baseline():
            self.assertRegex(osv_id, r"^GO-\d{4}-\d+$")


if __name__ == "__main__":
    unittest.main()
