#!/usr/bin/env python3
"""Tests for the private-identifier leak gate.

Seeded violations use invented values with the same shapes as real leaks;
no real identifier appears here.
"""
import importlib.util
import os
import stat
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location(
    "gate", os.path.join(HERE, "check-private-identifiers.py"))
gate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gate)


def rules(text, fixture=True):
    return {r for r, _, _ in gate.check_text(text, "seed", fixture)}


class SeededViolations(unittest.TestCase):
    def test_email(self):
        self.assertIn("email-address", rules("contact someone@realmail.com"))

    def test_magicdns_suffix(self):
        self.assertIn("magicdns-suffix",
                      rules("host.taila1b2c3.ts.net"))

    def test_magicdns_name(self):
        self.assertIn("magicdns-name", rules("nas.myhouse.ts.net"))

    def test_tailnet_address(self):
        self.assertIn("tailnet-address", rules("dial 100.99.12.34:8080"))

    def test_subscription_name_shape(self):
        self.assertIn("subscription-name-shape",
                      rules("'Zebra Network Premium Plus (1)'"))

    def test_node_hostname_shape(self):
        self.assertIn("node-hostname-shape",
                      rules("connect us7.someprovider.com:443"))

    def test_node_name_shape(self):
        self.assertIn("node-name-shape", rules("selected US q123 node"))


class GenericIdentifiersPass(unittest.TestCase):
    def test_generic_fixture_text(self):
        text = ("'Mango Network Premium Plus (1)' node.example.com:443 "
                "us1.example-node.com:443 user@example.com "
                "home.ts.net +.ts.net 100.64.0.0/10 100.100.100.100")
        self.assertEqual(rules(text), set())

    def test_ui_copy_not_subscription_name(self):
        self.assertEqual(
            rules("No Network / Private Network", fixture=False), set())


class ImageSurface(unittest.TestCase):
    def _fake_tesseract(self, tmp, ocr_text):
        bindir = os.path.join(tmp, "bin")
        os.makedirs(bindir)
        stub = os.path.join(bindir, "tesseract")
        with open(stub, "w") as fh:
            fh.write("#!/bin/sh\ncat <<'EOF'\n%s\nEOF\n" % ocr_text)
        os.chmod(stub, os.stat(stub).st_mode | stat.S_IEXEC)
        return bindir

    def test_seeded_image_fails_via_ocr(self):
        with tempfile.TemporaryDirectory() as tmp:
            img = os.path.join(tmp, "shot.png")
            with open(img, "wb") as fh:
                fh.write(b"\x89PNG fake")
            bindir = self._fake_tesseract(
                tmp, "Zebra Network Premium Plus\nUS q123")
            old = os.environ["PATH"]
            os.environ["PATH"] = bindir + os.pathsep + old
            try:
                findings, error = gate.scan_images([img])
            finally:
                os.environ["PATH"] = old
            self.assertIsNone(error)
            found = {r for r, _, _ in findings}
            self.assertIn("subscription-name-shape", found)
            self.assertIn("node-name-shape", found)

    def test_clean_image_passes_via_ocr(self):
        with tempfile.TemporaryDirectory() as tmp:
            img = os.path.join(tmp, "shot.png")
            with open(img, "wb") as fh:
                fh.write(b"\x89PNG fake")
            bindir = self._fake_tesseract(tmp, "Mango Network\nnode.example.com")
            old = os.environ["PATH"]
            os.environ["PATH"] = bindir + os.pathsep + old
            try:
                findings, error = gate.scan_images([img])
            finally:
                os.environ["PATH"] = old
            self.assertIsNone(error)
            self.assertEqual(findings, [])

    def test_missing_ocr_fails_closed(self):
        with tempfile.TemporaryDirectory() as tmp:
            img = os.path.join(tmp, "shot.png")
            with open(img, "wb") as fh:
                fh.write(b"\x89PNG fake")
            old = os.environ["PATH"]
            os.environ["PATH"] = tmp  # no tesseract here
            try:
                _, error = gate.scan_images([img])
            finally:
                os.environ["PATH"] = old
            self.assertIsNotNone(error)


if __name__ == "__main__":
    unittest.main()
