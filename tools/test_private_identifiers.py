#!/usr/bin/env python3
"""Tests for the private-identifier leak gate.

Seeded violations use invented values with the same shapes as real leaks;
no real identifier appears here.
"""
import importlib.util
import os
import stat
import tempfile
import struct
import zlib
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location(
    "gate", os.path.join(HERE, "check-private-identifiers.py"))
gate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gate)


def rules(text, fixture=True):
    return {r for r, _, _ in gate.check_text(
        text, "seed", fixture, mirrored_context=fixture)}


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

    def test_email_unusual_tld(self):
        # T647 batch 5 (M9): no TLD whitelist any more.
        self.assertIn("email-address", rules("mail someone@realmail.cn"))
        self.assertIn("email-address", rules("mail someone@realmail.gg"))

    def test_uuid(self):
        self.assertIn(
            "uuid",
            rules("id 3f9a1c2e-7b4d-4e8a-9c1f-2d5e6a7b8c9d here",
                  fixture=False))

    def test_token_in_url_query(self):
        self.assertIn(
            "token-in-url-query",
            rules("https://example.com/sub?token=abcdef0123456789abcdef"))

    def test_public_ipv4_in_fixture(self):
        self.assertIn("public-ipv4-in-fixture",
                      rules("server: 45.67.89.9"))


class GenericIdentifiersPass(unittest.TestCase):
    def test_generic_fixture_text(self):
        text = ("'Mango Network Premium Plus (1)' node.example.com:443 "
                "us1.example-node.com:443 user@example.com "
                "home.ts.net +.ts.net 100.64.0.0/10 100.100.100.100 "
                "synth@example.invalid synth@node.example.invalid")
        self.assertEqual(rules(text), set())

    def test_ui_copy_not_subscription_name(self):
        self.assertEqual(
            rules("No Network / Private Network", fixture=False), set())

    def test_generic_shapes_pass(self):
        text = ("icon@2x.png git@github.com "
                "00000000-0000-0000-0000-000000000000 "
                "https://example.com/sub?token=example-token-value-1234 "
                "dns 223.5.5.5 and 8.8.8.8 doc 192.0.2.1 198.51.100.7")
        self.assertEqual(rules(text), set())

    def test_guide_placeholder_and_sequential_peers_pass(self):
        # In-app guide placeholder suffix and the sequential synthetic
        # peer addresses used by the Tailscale unit tests.
        text = "my-pc.xxx.ts.net 100.64.0.2 100.64.0.3 100.64.0.4"
        self.assertEqual(rules(text), set())

    def test_public_ip_only_in_fixture_context(self):
        self.assertEqual(rules("endpoint 45.67.89.10", fixture=False),
                         set())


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


class EmbeddedTextTest(unittest.TestCase):
    def _png(self, chunks):
        out = b"\x89PNG\r\n\x1a\n"
        for ctype, payload in chunks:
            out += struct.pack(">I", len(payload)) + ctype + payload
            out += struct.pack(">I", zlib.crc32(ctype + payload) & 0xFFFFFFFF)
        return out

    def test_png_text_chunk_read_pixel_noise_ignored(self):
        png = self._png([
            (b"tEXt", b"Comment\x00owner@example.org"),
            (b"IDAT", b"noise someone@realmail.com noise"),
            (b"IEND", b""),
        ])
        with tempfile.NamedTemporaryFile(suffix=".png",
                                         delete=False) as fh:
            fh.write(png)
            path = fh.name
        try:
            text = gate.embedded_text(path)
        finally:
            os.unlink(path)
        self.assertIn("owner@example.org", text)
        self.assertNotIn("realmail", text)
