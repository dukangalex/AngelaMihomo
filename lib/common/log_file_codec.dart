import 'dart:convert';
import 'dart:io';

/// T472: shared storage codec for the retained log day files
/// (RuntimeLogStore + AppEventLog).
///
/// Day files from past days are stored gzip-compressed: the
/// retention window (today plus the three days before it) and
/// the per-day caps stay exactly as they were, only the bytes
/// on disk shrink (the audit's estimate puts the two stores'
/// combined ceiling at ~160 MiB of plain text, ~47 MiB
/// compressed). Today's file is always plain — it is the one
/// being appended to. Readers go through [readLogFileText] /
/// [readLogFileLines], which decode a `.gz` file
/// transparently, so the log page and the export paths never
/// need to know which form a day is stored in.
const logGzipSuffix = '.gz';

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
