package app.angelamihomo.services

import java.util.concurrent.TimeUnit

/**
 * T441: minimal root shell gateway for the root run modes.
 * Every failure carries a concrete reason so the Dart side
 * can surface cause + remedy instead of a bare failure.
 */
object RootShell {

    data class Result(val exitCode: Int, val output: String)

    fun exec(script: String, timeoutSeconds: Long = 30): Result {
        return try {
            val process = ProcessBuilder("su", "-c", script)
                .redirectErrorStream(true)
                .start()
            val output = StringBuilder()
            val reader = Thread {
                try {
                    process.inputStream.bufferedReader().forEachLine { line ->
                        synchronized(output) { output.appendLine(line) }
                    }
                } catch (_: Exception) {
                }
            }
            reader.isDaemon = true
            reader.start()
            val finished = process.waitFor(timeoutSeconds, TimeUnit.SECONDS)
            if (!finished) {
                process.destroyForcibly()
                return Result(-1, "root command timed out after ${timeoutSeconds}s")
            }
            reader.join(1000)
            Result(process.exitValue(), output.toString().trim())
        } catch (e: Exception) {
            Result(-2, e.message ?: "su not available")
        }
    }

    /** Returns (granted, reasonWhenDenied). */
    fun probeRoot(): Pair<Boolean, String?> {
        val result = exec("id", 15)
        return when {
            result.exitCode == 0 && result.output.contains("uid=0") -> true to null
            result.exitCode == -2 ->
                false to "No su binary found: this device does not appear to be rooted. Root a device with Magisk, KernelSU or APatch first, or keep using VPN mode."
            result.exitCode != 0 ->
                false to "Root was not granted (su exited ${result.exitCode}: ${result.output.take(200)}). Allow this app in your root manager's superuser list, then try again."
            else ->
                false to "su answered without uid=0 (${result.output.take(120)}): grant this app superuser rights in your root manager, then try again."
        }
    }

    /** Returns (supported, reasonWhenUnsupported). */
    fun probeEbpf(): Pair<Boolean, String?> {
        val result = exec("[ -d /sys/fs/bpf ] && echo yes || echo no", 15)
        return if (result.exitCode == 0 && result.output.contains("yes")) {
            true to null
        } else {
            false to "This kernel does not expose eBPF (/sys/fs/bpf missing), so BPF2SOCKS cannot run. Pick TPROXY or TUN (Root) instead, or use a kernel built with eBPF support."
        }
    }

    fun probeZygisk(): Boolean {
        val result = exec(
            "magisk -v >/dev/null 2>&1 && { ls /data/adb/modules 2>/dev/null; ls -d /data/adb/zygisk* 2>/dev/null; } | grep -i zygisk | head -1",
            15,
        )
        return result.exitCode == 0 && result.output.isNotBlank()
    }

    fun magiskVersion(): String {
        val result = exec("magisk -v", 10)
        return if (result.exitCode == 0) result.output.lineSequence().firstOrNull()?.trim() ?: "" else ""
    }
}
