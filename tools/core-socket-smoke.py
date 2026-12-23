#!/usr/bin/env python3
"""Desktop-core socket smoke test (combined21, Bug 1 regression gate).

The Linux/macOS desktop core is a cgo+coreexec executable; before
combined21 its first action result went through the Dart-port
send() with the Dart API never initialised and the process
SIGSEGV'd, while every CI leg stayed green because nothing ever
ran the built core. This script is that missing gate: it listens
on a loopback port, launches the core the way the app does
(CORE_SOCKET_TOKEN env + port argv), checks the auth frame, sends
one initClash action, and requires a result frame back with the
process still alive.

Usage: core-socket-smoke.py <path-to-AngelaMihomoCore>
Exit 0 on success, 1 on any failure (crash, timeout, bad frame).
"""

import json
import os
import socket
import struct
import subprocess
import sys
import tempfile
import time

TOKEN = "core-socket-smoke-token"
DEADLINE_S = 30.0


def read_frame(conn, deadline):
    buf = b""
    while len(buf) < 4:
        chunk = conn.recv(4 - len(buf))
        if not chunk:
            raise EOFError("core closed the connection")
        buf += chunk
        if time.monotonic() > deadline:
            raise TimeoutError("frame header deadline")
    (length,) = struct.unpack("<I", buf)
    if length > 32 * 1024 * 1024:
        raise ValueError(f"implausible frame length {length}")
    data = b""
    while len(data) < length:
        chunk = conn.recv(length - len(data))
        if not chunk:
            raise EOFError("core closed mid-frame")
        data += chunk
        if time.monotonic() > deadline:
            raise TimeoutError("frame body deadline")
    return data


def write_frame(conn, payload):
    conn.sendall(struct.pack("<I", len(payload)) + payload)


def main():
    if len(sys.argv) != 2:
        print("usage: core-socket-smoke.py <AngelaMihomoCore>", file=sys.stderr)
        return 1
    core = sys.argv[1]
    if not os.access(core, os.X_OK):
        print(f"core not executable: {core}", file=sys.stderr)
        return 1

    listener = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    listener.bind(("127.0.0.1", 0))
    listener.listen(1)
    listener.settimeout(DEADLINE_S)
    port = listener.getsockname()[1]

    env = dict(os.environ, CORE_SOCKET_TOKEN=TOKEN)
    # initClash takes the app home directory; give it a throwaway.
    with tempfile.TemporaryDirectory(prefix="core-smoke-") as home:
        proc = subprocess.Popen(
            [core, str(port)],
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        try:
            conn, _ = listener.accept()
            conn.settimeout(DEADLINE_S)
            deadline = time.monotonic() + DEADLINE_S
            with conn:
                auth = json.loads(read_frame(conn, deadline))
                if auth.get("coreSocketAuth") != TOKEN:
                    print(f"bad auth frame: {auth!r}", file=sys.stderr)
                    return 1
                action = {
                    "id": "smoke-1",
                    "method": "initClash",
                    # The app sends InitParams as a JSON string.
                    "data": json.dumps({"home-dir": home, "version": 0}),
                }
                write_frame(conn, json.dumps(action).encode())
                # The result for our action id must come back; log /
                # message frames may interleave, skip those.
                while True:
                    # Result frames are "<header json>\n<payload>".
                    raw = read_frame(conn, deadline)
                    header, _, payload = raw.partition(b"\n")
                    frame = json.loads(header)
                    if frame.get("id") == "smoke-1":
                        frame["payload"] = payload.decode("utf-8", "replace")
                        break
                if proc.poll() is not None:
                    print(
                        f"core exited (rc={proc.returncode}) during smoke",
                        file=sys.stderr,
                    )
                    return 1
                print(
                    "core socket smoke OK: auth + initClash result "
                    f"(code={frame.get('code')}, payload={frame['payload']!r})"
                )
                return 0
        except Exception as exc:  # crash surfaces as EOF/reset here
            rc = proc.poll()
            print(f"core socket smoke FAILED: {exc!r} (core rc={rc})",
                  file=sys.stderr)
            if rc is not None and proc.stdout is not None:
                tail = proc.stdout.read()[-2000:]
                if tail:
                    print(f"--- core output tail ---\n{tail}", file=sys.stderr)
            return 1
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
            listener.close()


if __name__ == "__main__":
    sys.exit(main())
