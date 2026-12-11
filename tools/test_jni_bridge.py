#!/usr/bin/env python3
"""Three-way JNI contract: Kotlin external <-> C++ binding <-> Go export.

T645: T641 added Core.markTunRestartExpected() plus the Go export
but missed the C++ JNI bridge in core.cpp. The first subscription
switch (restartExpected=true) threw UnsatisfiedLinkError and
crashed the process. The original test pinned Kotlin <-> JNI.

T647 extends it to the third side: every Go symbol core.cpp
calls must exist as a `//export` in core/*.go (a renamed or
deleted export otherwise breaks only at native link time, which
no PR gate exercised), and every Kotlin external must resolve
through JNI to its Go export — except the explicitly native-only
ones. The reconciliation is a pure function of the three texts,
and the seed tests below prove it catches a deleted binding on
each side.
"""
import glob
import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORE_KT = os.path.join(
    ROOT, "android/core/src/main/java/app/angelamihomo/core/Core.kt")
CORE_CPP = os.path.join(ROOT, "android/core/src/main/cpp/core.cpp")

# Kotlin externals implemented purely in C++, with no Go export.
# purgeMemory only calls mallopt(M_PURGE). Anything added here
# must genuinely not touch the Go core.
NATIVE_ONLY = {"purgeMemory"}

# Kotlin external -> Go export name, where they differ.
GO_NAME_OVERRIDES = {"startTun": "startTUN"}

# Go exports core.cpp calls outside a Kotlin external's own body
# (JNI_OnLoad registration, string ownership).
CPP_EXTRA_GO_CALLS = {"registerCallbacks", "freeCString"}


def kotlin_externals(text):
    return set(re.findall(r"external\s+fun\s+(\w+)\s*\(", text))


def jni_bindings(text):
    return set(re.findall(
        r"Java_app_angelamihomo_core_Core_(\w+)\s*\(", text))


def go_exports(texts):
    exports = set()
    for text in texts:
        exports |= set(re.findall(r"^//export\s+(\w+)\s*$", text, re.M))
    return exports


def cpp_called_go_symbols(cpp_text, exports):
    """Go exports actually invoked from core.cpp.

    A call is the export name followed by '('; the JNI binding
    names (Java_..._Core_<name>) are excluded by requiring the
    name not be preceded by a word character or underscore.
    """
    called = set()
    for name in exports:
        if re.search(rf"(?<![\w]){re.escape(name)}\s*\(", cpp_text):
            called.add(name)
    return called


def reconcile(kt_text, cpp_text, go_texts):
    """Return a list of contract violations (empty = complete)."""
    problems = []
    externals = kotlin_externals(kt_text)
    bindings = jni_bindings(cpp_text)
    exports = go_exports(go_texts)

    for name in sorted(externals - bindings):
        problems.append(f"Kotlin external without JNI binding: {name}")
    for name in sorted(bindings - externals):
        problems.append(f"JNI binding without Kotlin external: {name}")

    called = cpp_called_go_symbols(cpp_text, exports)
    for name in sorted(externals - NATIVE_ONLY):
        go_name = GO_NAME_OVERRIDES.get(name, name)
        if go_name not in exports:
            problems.append(
                f"Kotlin external {name} has no Go export {go_name}")
        elif go_name not in called:
            problems.append(
                f"JNI binding for {name} never calls Go export {go_name}")

    for name in sorted(NATIVE_ONLY & externals):
        go_name = GO_NAME_OVERRIDES.get(name, name)
        if go_name in called:
            problems.append(
                f"{name} is declared native-only but calls Go {go_name}")

    for name in sorted(CPP_EXTRA_GO_CALLS):
        if name not in exports:
            problems.append(f"core.cpp calls missing Go export: {name}")
        elif name not in called:
            problems.append(f"core.cpp no longer calls Go export: {name}")

    return problems


def load_texts():
    with open(CORE_KT) as f:
        kt = f.read()
    with open(CORE_CPP) as f:
        cpp = f.read()
    go_texts = []
    for path in sorted(glob.glob(os.path.join(ROOT, "core", "*.go"))):
        if path.endswith("_test.go"):
            continue
        with open(path) as f:
            go_texts.append(f.read())
    return kt, cpp, go_texts


class JniBridgeCompleteness(unittest.TestCase):
    def test_three_way_contract_complete(self):
        kt, cpp, go_texts = load_texts()
        self.assertEqual(reconcile(kt, cpp, go_texts), [])

    def test_seed_deleted_jni_binding_is_caught(self):
        kt, cpp, go_texts = load_texts()
        broken = cpp.replace(
            "Java_app_angelamihomo_core_Core_markTunRestartExpected",
            "Java_app_angelamihomo_core_Core_markTunRestartExpectedGone")
        problems = reconcile(kt, broken, go_texts)
        self.assertTrue(
            any("markTunRestartExpected" in p for p in problems), problems)

    def test_seed_deleted_go_export_is_caught(self):
        kt, cpp, go_texts = load_texts()
        broken = [t.replace("//export markTunRestartExpected",
                             "// markTunRestartExpected") for t in go_texts]
        problems = reconcile(kt, cpp, broken)
        self.assertTrue(
            any("markTunRestartExpected" in p for p in problems), problems)

    def test_seed_deleted_kotlin_external_is_caught(self):
        kt, cpp, go_texts = load_texts()
        broken = kt.replace("external fun markTunRestartExpected()",
                             "// removed")
        problems = reconcile(broken, cpp, go_texts)
        self.assertTrue(
            any("markTunRestartExpected" in p for p in problems), problems)


if __name__ == "__main__":
    unittest.main()
