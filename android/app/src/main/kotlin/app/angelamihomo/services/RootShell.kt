package app.angelamihomo.services

import android.util.Log
import java.util.concurrent.TimeUnit

/**
 * T441: minimal root shell gateway for the root run modes.
 *
 * T453: probes and failures report stable reason CODES
 * (see [RootReasons]), never user-facing prose — the Dart
 * side maps codes to localized strings. Raw command output
 * is kept for the Android log only, so no native English
 * error text can leak into the UI.
 */
object RootShell {

    private const val TAG = "RootShell"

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

    /** Returns (granted, reasonCodeWhenDenied). */
    fun probeRoot(): Pair<Boolean, String?> {
        val result = exec("id", 15)
        return when {
            result.exitCode == 0 && result.output.contains("uid=0") -> true to null
            result.exitCode == -2 -> {
                Log.w(TAG, "probeRoot: no su (${result.output.take(200)})")
                false to RootReasons.NO_SU
            }
            result.exitCode != 0 -> {
                Log.w(TAG, "probeRoot: su denied, exit ${result.exitCode}: ${result.output.take(200)}")
                false to RootReasons.SU_DENIED
            }
            else -> {
                Log.w(TAG, "probeRoot: su without uid=0: ${result.output.take(200)}")
                false to RootReasons.SU_NOT_UID0
            }
        }
    }

    /** Returns (supported, reasonCodeWhenUnsupported). */
    fun probeEbpf(): Pair<Boolean, String?> {
        val result = exec("[ -d /sys/fs/bpf ] && echo yes || echo no", 15)
        return if (result.exitCode == 0 && result.output.contains("yes")) {
            true to null
        } else {
            false to RootReasons.EBPF_MISSING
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

/**
 * T453: stable reason codes shared with the Dart side
 * (rootStartErrorCodes / RootProbe codes in
 * lib/common/root_mode.dart). Codes are the only failure
 * information that crosses the channel as text.
 */
object RootReasons {
    const val NO_SU = "no_su"
    const val SU_DENIED = "su_denied"
    const val SU_NOT_UID0 = "su_not_uid0"
    const val EBPF_MISSING = "ebpf_missing"
    const val CORE_EXEC_MISSING = "core_exec_missing"
    const val CORE_LAUNCH_FAILED = "core_launch_failed"
    const val RULES_APPLY_FAILED = "rules_apply_failed"
    const val HEV_MISSING = "hev_missing"
    const val HEV_START_FAILED = "hev_start_failed"
    const val BPF_MISSING = "bpf_missing"
    const val BPF_START_FAILED = "bpf_start_failed"
    const val SERVICE_UNAVAILABLE = "service_unavailable"
    const val START_FAILED = "start_failed"
}
