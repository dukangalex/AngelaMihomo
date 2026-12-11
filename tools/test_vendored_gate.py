#!/usr/bin/env python3
"""Seed tests for the vendored-test gate selection logic (T647).

The gate is only worth having if it cannot silently shrink:
these prove a reasonless exclusion, a duplicate and a stale
exclusion all fail, and that every non-excluded package runs.
The live breakage proof (seed a failing vendored test, watch
the gate go red) is recorded in the T647 PR.
"""
import importlib.util
import os
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_spec = importlib.util.spec_from_file_location(
    "run_vendored_tests", os.path.join(ROOT, "tools", "run-vendored-tests.py"))
gate = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(gate)


class VendoredGateSelection(unittest.TestCase):
    def test_every_non_excluded_package_runs(self):
        exclusions = gate.parse_exclusions(
            "example.com/a # needs docker\n"
            "module:example.com/other # separate module\n")
        selected = gate.select_packages(
            ["example.com/a", "example.com/b"], exclusions)
        self.assertEqual(selected, ["example.com/b"])

    def test_reasonless_exclusion_fails(self):
        with self.assertRaises(ValueError):
            gate.parse_exclusions("example.com/a\n")
        with self.assertRaises(ValueError):
            gate.parse_exclusions("example.com/a #\n")

    def test_duplicate_exclusion_fails(self):
        with self.assertRaises(ValueError):
            gate.parse_exclusions(
                "example.com/a # one\nexample.com/a # two\n")

    def test_stale_exclusion_fails(self):
        exclusions = gate.parse_exclusions("example.com/gone # was slow\n")
        with self.assertRaises(ValueError):
            gate.select_packages(["example.com/b"], exclusions)

    def test_real_exclusions_file_parses(self):
        with open(gate.EXCLUSIONS) as f:
            exclusions = gate.parse_exclusions(f.read())
        self.assertTrue(exclusions, "exclusions file must document "
                        "at least the separate integration module")


if __name__ == "__main__":
    unittest.main()
