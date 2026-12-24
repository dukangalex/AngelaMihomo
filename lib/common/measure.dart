import 'package:angelamihomo/common/common.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

class Measure {
  final TextScaler _textScaler;
  final BuildContext context;
  final Map<String, dynamic> _measureMap;
  final Map<(String?, TextStyle?, int?, TextDirection?), Size> _textSizeCache;

  static const _maxCachedTextSizes = 512;

  Measure.of(this.context, double textScaleFactor)
    : _measureMap = {},
      _textSizeCache = {},
      _textScaler = TextScaler.linear(textScaleFactor);

  /// Heavy-text pre-measure cache (report batch 3):
  /// bounded at [_maxCachedTextSizes] entries, evicting
  /// the OLDEST entry (insertion order) instead of
  /// clearing the whole cache — a long log/proxy scroll
  /// keeps its hot measurements instead of re-measuring
  /// everything after every cap hit. Long names' elastic
  /// shrink reads sizes from here, never re-measuring in
  /// the scroll hot path.
  int get cachedTextSizeCount => _textSizeCache.length;

  Size cachedTextSize(Text text) {
    final key = (text.data, text.style, text.maxLines, text.textDirection);
    final cached = _textSizeCache.remove(key);
    if (cached != null) {
      // Re-insert as most-recently-used.
      return _textSizeCache[key] = cached;
    }
    while (_textSizeCache.length >= _maxCachedTextSizes) {
      _textSizeCache.remove(_textSizeCache.keys.first);
    }
    return _textSizeCache[key] = computeTextSize(text);
  }

  Size computeTextSize(Text text, {double maxWidth = double.infinity}) {
    final textPainter = TextPainter(
      text: TextSpan(text: text.data, style: text.style),
      maxLines: text.maxLines,
      textScaler: _textScaler,
      textDirection: text.textDirection ?? TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    final size = textPainter.size;
    textPainter.dispose();
    return size;
  }

  double get bodyMediumHeight {
    return _measureMap.updateCacheValue(
      'bodyMediumHeight',
      () => computeTextSize(
        Text('X', style: context.textTheme.bodyMedium),
      ).height,
    );
  }

  double get bodyLargeHeight {
    return _measureMap.updateCacheValue(
      'bodyLargeHeight',
      () =>
          computeTextSize(Text('X', style: context.textTheme.bodyLarge)).height,
    );
  }

  double get bodySmallHeight {
    return _measureMap.updateCacheValue(
      'bodySmallHeight',
      () =>
          computeTextSize(Text('X', style: context.textTheme.bodySmall)).height,
    );
  }

  double get labelSmallHeight {
    return _measureMap.updateCacheValue(
      'labelSmallHeight',
      () => computeTextSize(
        Text('X', style: context.textTheme.labelSmall),
      ).height,
    );
  }

  double get labelMediumHeight {
    return _measureMap.updateCacheValue(
      'labelMediumHeight',
      () => computeTextSize(
        Text('X', style: context.textTheme.labelMedium),
      ).height,
    );
  }

  double get titleLargeHeight {
    return _measureMap.updateCacheValue(
      'titleLargeHeight',
      () => computeTextSize(
        Text('X', style: context.textTheme.titleLarge),
      ).height,
    );
  }

  double get titleMediumHeight {
    return _measureMap.updateCacheValue(
      'titleMediumHeight',
      () => computeTextSize(
        Text('X', style: context.textTheme.titleMedium),
      ).height,
    );
  }
}
