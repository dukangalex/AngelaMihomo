#!/usr/bin/env python3
"""Every Kotlin `external fun` in Core.kt must have a JNI binding.

T645: T641 added Core.markTunRestartExpected() plus the Go export but
missed the C++ JNI bridge in core.cpp. The first subscription switch
(restartExpected=true) threw UnsatisfiedLinkError and crashed the
process. This test pins the three-way contract: Kotlin external <->
JNI symbol in core.cpp.
"""
import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORE_KT = os.path.join(
    ROOT, "android/core/src/main/java/app/angelamihomo/core/Core.kt")
CORE_CPP = os.path.join(ROOT, "android/core/src/main/cpp/core.cpp")


def kotlin_externals():
    text = open(CORE_KT).read()
    return set(re.findall(r"external\s+fun\s+(\w+)\s*\(", text))


def jni_bindings():
    text = open(CORE_CPP).read()
    return set(re.findall(
        r"Java_app_angelamihomo_core_Core_(\w+)\s*\(", text))


class JniBridgeCompleteness(unittest.TestCase):
    def test_every_external_has_jni_binding(self):
        missing = kotlin_externals() - jni_bindings()
        self.assertEqual(
            missing, set(),
            f"Kotlin externals without JNI binding (crash on call): {missing}")

    def test_no_orphan_jni_bindings(self):
        orphan = jni_bindings() - kotlin_externals()
        self.assertEqual(
            orphan, set(),
            f"JNI bindings without Kotlin external: {orphan}")


if __name__ == "__main__":
    unittest.main()
