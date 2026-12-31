import 'dart:convert';
import 'dart:io';

/// T472: shared storage codec for the retained log day files
/// (RuntimeLogStore + AppEventLog).
///
/// Day files from past days are stored gzip-compressed: only
/// the bytes on disk shrink, the retention window and the
/// per-day caps are unchanged by the storage form. Today's
/// file is always plain — it is the one being appended to.
/// Readers go through [readLogFileText] / [readLogFileLines],
/// which decode a `.gz` file transparently, so the log page
/// and the export paths never need to know which form a day
/// is stored in.
const logGzipSuffix = '.gz';

/// Black-box retention: a rolling six hours (user decision
/// 2027-01-01, replacing the former three days). Both log
/// stores share this window; entries older than it are pruned
/// on write and filtered out on every read/export, so nothing
/// older than six hours is retained or handed out.
const logRetention = Duration(hours: 6);

/// How often a store re-runs its expiry cleanup on write.
/// Frequent enough that expired lines leave the disk soon
/// after crossing the window, rare enough that pruning a
/// multi-MiB day file never sits on the append hot path.
const logCleanupInterval = Duration(minutes: 15);

DateTime logRetentionCutoff(DateTime now) => now.subtract(logRetention);

/// True when [line] carries a parseable leading ISO timestamp
/// at or after [cutoff]. Both stores lead with the timestamp
/// (runtime: tab-separated, event: space-separated). A line
/// whose age cannot be proven is not retained.
bool logLineRetained(String line, DateTime cutoff) {
  final split = line.indexOf(RegExp(r'[\t ]'));
  final stamp = split < 0 ? line : line.substring(0, split);
  final time = DateTime.tryParse(stamp);
  if (time == null || time.isBefore(cutoff)) return false;
  // Clock-skew guard: a far-future stamp would otherwise be
  // retained forever. Allow small skew only.
  final latest = cutoff.add(logRetention).add(const Duration(minutes: 5));
  return !time.isAfter(latest);
}

/// Atomically replaces [file] with [text], preserving plain/gzip
/// form: temp file + flush + rename, so a kill mid-rewrite leaves
/// either the old complete file or the new complete file.
Future<void> rewriteLogFile(File file, String text) async {
  final temp = File('${file.path}.tmp');
  try {
    if (isCompressedLogFile(file.path)) {
      await temp.writeAsBytes(gzip.encode(utf8.encode(text)), flush: true);
    } else {
      await temp.writeAsString(text, flush: true);
    }
    await temp.rename(file.path);
  } catch (_) {
    try {
      await temp.delete();
    } catch (_) {}
    rethrow;
  }
}

/// Ring-buffer trim: drops oldest lines until [file] fits
/// [maxBytes], keeping the newest (the run-up to a failure).
/// Returns the resulting byte length.
Future<int> trimLogFileToBytes(File file, int maxBytes) async {
  List<String> lines;
  try {
    lines = await readLogFileLines(file);
  } catch (_) {
    return 0;
  }
  var total = lines.fold<int>(0, (a, l) => a + utf8.encode(l).length + 1);
  var start = 0;
  while (start < lines.length && total > maxBytes) {
    total -= utf8.encode(lines[start]).length + 1;
    start++;
  }
  if (start == 0) return total;
  final kept = lines.sublist(start);
  if (kept.isEmpty) {
    try {
      await file.delete();
    } catch (_) {}
    return 0;
  }
  await rewriteLogFile(file, '${kept.join('\n')}\n');
  return total;
}

/// Drops expired lines from [file] in place, preserving its
/// plain/gzip form; deletes the file when nothing survives.
/// No-op when every line is inside the window.
Future<void> pruneExpiredLogLines(File file, DateTime cutoff) async {
  List<String> lines;
  try {
    lines = await readLogFileLines(file);
  } catch (_) {
    return;
  }
  final kept = lines.where((line) => logLineRetained(line, cutoff)).toList();
  if (kept.length == lines.length) return;
  try {
    if (kept.isEmpty) {
      await file.delete();
      return;
    }
    await rewriteLogFile(file, '${kept.join('\n')}\n');
  } catch (_) {}
}

bool isCompressedLogFile(String path) => path.endsWith(logGzipSuffix);

/// The full text of a log day file, gzip-decoded when the
/// file name carries the compressed suffix. Malformed bytes
/// are replaced rather than failing the read: one damaged
/// byte must not take a whole day of flight recorder down.
Future<String> readLogFileText(File file) async {
  final bytes = await file.readAsBytes();
  if (isCompressedLogFile(file.path)) {
    return utf8.decode(gzip.decode(bytes), allowMalformed: true);
  }
  return utf8.decode(bytes, allowMalformed: true);
}

/// [readLogFileText] split into lines (LineSplitter
/// semantics, matching readAsLines).
Future<List<String>> readLogFileLines(File file) async {
  final text = await readLogFileText(file);
  return const LineSplitter().convert(text);
}

/// Compresses [file] to `<path>.gz` in place and removes the
/// plain original. The order is crash-safe: the compressed
/// bytes land in a temp file, are renamed over the final
/// name, and only then is the plain file deleted — a kill
/// anywhere leaves either the plain file or a complete
/// archive, never a half-written one. When an archive
/// already exists (a previous run died between rename and
/// delete), the archive is authoritative and the plain file
/// is simply removed. Returns false when the file could not
/// be archived; the plain file is left untouched then.
Future<bool> archiveLogFile(File file) async {
  final gzFile = File('${file.path}$logGzipSuffix');
  try {
    if (await gzFile.exists()) {
      await file.delete();
      return true;
    }
    final temp = File('${file.path}.gz.tmp');
    try {
      final bytes = await file.readAsBytes();
      await temp.writeAsBytes(gzip.encode(bytes), flush: true);
      await temp.rename(gzFile.path);
    } catch (_) {
      try {
        await temp.delete();
      } catch (_) {}
      return false;
    }
    await file.delete();
    return true;
  } catch (_) {
    return false;
  }
}
