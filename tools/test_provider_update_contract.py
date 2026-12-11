#!/usr/bin/env python3
"""Manual-update outcome markers must agree across Go and Dart.

T647: the core answers a manual provider update with exactly
"changed" / "unchanged" or an error message, and the app parses
that into a typed ProviderUpdateResult (empty counts as a
failure, never as changed). The marker strings live in two
languages; this test fails if either side drifts, which would
silently turn every successful update into a reported failure
(or worse, back into a fake "updated").
"""
import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(*parts):
    with open(os.path.join(ROOT, *parts)) as f:
        return f.read()


class ProviderUpdateContract(unittest.TestCase):
    def test_markers_match_across_languages(self):
        go = read("core", "hub.go")
        dart = read("lib", "views", "proxies", "providers.dart")
        for name in ("providerUpdateChanged", "providerUpdateUnchanged"):
            go_value = re.search(rf'{name}\s*=\s*"([^"]+)"', go)
            dart_value = re.search(rf"const {name} = '([^']+)';", dart)
            self.assertIsNotNone(go_value, f"Go constant {name} missing")
            self.assertIsNotNone(dart_value, f"Dart constant {name} missing")
            self.assertEqual(
                go_value.group(1), dart_value.group(1),
                f"{name} drifted: Go={go_value.group(1)!r} "
                f"Dart={dart_value.group(1)!r}")

    def test_empty_answer_is_not_changed(self):
        dart = read("lib", "views", "proxies", "providers.dart")
        # The legacy empty-counts-as-changed branch must not return.
        self.assertNotIn("message.isEmpty || message == providerUpdateChanged",
                         dart)
        self.assertIn("ProviderUpdateResult.parse", dart)


if __name__ == "__main__":
    unittest.main()
