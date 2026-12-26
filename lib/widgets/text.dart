import 'package:emoji_regex/emoji_regex.dart';
import 'package:angelamihomo/common/privacy_mask.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:material_ui/material_ui.dart';

/// Privacy-mode masking for a display widget (T669): Text and
/// EmojiText leaves are masked, common containers are walked
/// so a title Row of label + value masks the value too.
/// Anything else passes through untouched.
Widget privacyMaskedWidget(Widget widget) {
  return switch (widget) {
    Text(:final data) when data != null => ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (_, _, _) => Text(
        PrivacyMask.mask(data),
        key: widget.key,
        style: widget.style,
        strutStyle: widget.strutStyle,
        textAlign: widget.textAlign,
        textDirection: widget.textDirection,
        locale: widget.locale,
        softWrap: widget.softWrap,
        overflow: widget.overflow,
        textScaler: widget.textScaler,
        maxLines: widget.maxLines,
        semanticsLabel: widget.semanticsLabel == null
            ? null
            : PrivacyMask.mask(widget.semanticsLabel!),
        textWidthBasis: widget.textWidthBasis,
        textHeightBehavior: widget.textHeightBehavior,
        selectionColor: widget.selectionColor,
      ),
    ),
    Row(:final children) => LayoutBuilder(
      builder: (context, constraints) => Row(
        key: widget.key,
        mainAxisAlignment: widget.mainAxisAlignment,
        mainAxisSize: widget.mainAxisSize,
        crossAxisAlignment: widget.crossAxisAlignment,
        textDirection: widget.textDirection,
        verticalDirection: widget.verticalDirection,
        textBaseline: widget.textBaseline,
        spacing: widget.spacing,
        // Title rows are label + value with no flex of their
        // own; in a narrow seat the value must wrap instead
        // of overflowing the row (full-page harness,
        // applicationSetting ru at 360). Text leaves get a
        // loose Flexible; icons/spacers keep natural size.
        // Under an unbounded width (a row nested in a
        // Flexible) flex children are illegal, so the leaves
        // keep natural size there.
        children: [
          for (final child in children)
            if (constraints.maxWidth.isFinite &&
                (child is Text || child is EmojiText || child is MaskedText))
              Flexible(child: privacyMaskedWidget(child))
            else
              privacyMaskedWidget(child),
        ],
      ),
    ),
    Column(:final children) => Column(
      key: widget.key,
      mainAxisAlignment: widget.mainAxisAlignment,
      mainAxisSize: widget.mainAxisSize,
      crossAxisAlignment: widget.crossAxisAlignment,
      textDirection: widget.textDirection,
      verticalDirection: widget.verticalDirection,
      textBaseline: widget.textBaseline,
      spacing: widget.spacing,
      children: [for (final child in children) privacyMaskedWidget(child)],
    ),
    Expanded(:final child) => Expanded(
      key: widget.key,
      flex: widget.flex,
      child: privacyMaskedWidget(child),
    ),
    Flexible(:final child) => Flexible(
      key: widget.key,
      flex: widget.flex,
      fit: widget.fit,
      child: privacyMaskedWidget(child),
    ),
    Padding(:final child) when child != null => Padding(
      key: widget.key,
      padding: widget.padding,
      child: privacyMaskedWidget(child),
    ),
    Align(:final child) when child != null => Align(
      key: widget.key,
      alignment: widget.alignment,
      widthFactor: widget.widthFactor,
      heightFactor: widget.heightFactor,
      child: privacyMaskedWidget(child),
    ),
    _ => widget,
  };
}

/// A node name's leading flag segment, parsed for display
/// de-duplication (T362): the flag emoji, the country code it
/// encodes, and the rune offset where the rest of the name
/// begins (after the flag and an optional immediately following
/// token equal to that same code — a different token is never
/// consumed, so a name like "🇺🇸 HK relay" keeps its text).
({String flag, String code, bool hadCode, int rest})? _leadingFlagOf(
  List<int> runes,
) {
  if (runes.length < 2) return null;
  bool isRegionalIndicator(int rune) => rune >= 0x1F1E6 && rune <= 0x1F1FF;
  if (!isRegionalIndicator(runes[0]) || !isRegionalIndicator(runes[1])) {
    return null;
  }
  final code = String.fromCharCodes([
    0x41 + runes[0] - 0x1F1E6,
    0x41 + runes[1] - 0x1F1E6,
  ]);
  final flag = String.fromCharCodes(runes.sublist(0, 2));
  const separators = {' ', '·', '|', '-', '—', '/', ':', '：', '、'};
  var i = 2;
  while (i < runes.length &&
      separators.contains(String.fromCharCode(runes[i]))) {
    i++;
  }
  // An immediately following two-letter token equal to the
  // flag's own code is part of the flag segment.
  var hadCode = false;
  if (i + 1 < runes.length) {
    final token = String.fromCharCodes(runes.sublist(i, i + 2)).toUpperCase();
    final after = i + 2;
    if (token == code &&
        (after >= runes.length ||
            separators.contains(String.fromCharCode(runes[after])))) {
      hadCode = true;
      i = after;
      while (i < runes.length &&
          separators.contains(String.fromCharCode(runes[i]))) {
        i++;
      }
    }
  }
  return (flag: flag, code: code, hadCode: hadCode, rest: i);
}

/// Splits an optional chain prefix (⛓) off a display name so the
/// flag logic sees the name proper; the prefix is re-attached
/// untouched by the callers of [_withChainPrefix].
///
/// Two prefix shapes exist: the bare "⛓ " form, and the chain
/// overlay's real rename (profile_chain_overlay): a slash, the
/// provider's name token and a space prefixed before the node
/// name. T363: only the bare form was recognised, so on chained
/// providers the flag logic saw a string starting with '/' and
/// never engaged (and the re-attach inserted a stray space).
(String, List<int>) _splitChainPrefix(String name) {
  final runes = name.runes.toList();
  if (runes.isNotEmpty && runes[0] == 0x26D3) {
    var i = 1;
    if (i < runes.length && runes[i] == 0xFE0F) i++;
    if (i < runes.length && runes[i] == 0x2F) {
      // "⛓/..." form: the slash belongs to the prefix. A token
      // right after it is the provider's name and joins the
      // prefix too — unless the token itself starts with a flag,
      // which means the node name begins immediately.
      i++;
      var j = i;
      while (j < runes.length && runes[j] != 0x20) {
        j++;
      }
      bool isRegionalIndicator(int rune) => rune >= 0x1F1E6 && rune <= 0x1F1FF;
      final tokenStartsWithFlag =
          j - i >= 2 &&
          isRegionalIndicator(runes[i]) &&
          isRegionalIndicator(runes[i + 1]);
      if (j > i && !tokenStartsWithFlag) i = j;
    }
    final skipped = i;
    while (i < runes.length && runes[i] == 0x20) {
      i++;
    }
    return (String.fromCharCodes(runes.sublist(0, skipped)), runes.sublist(i));
  }
  return ('', runes);
}

String _withChainPrefix(
  String name,
  String Function(List<int> runes) transform,
) {
  final (prefix, rest) = _splitChainPrefix(name);
  if (rest.isEmpty) return name;
  final body = transform(rest);
  return prefix.isEmpty ? body : '$prefix $body';
}

/// T362, for displays that render ONLY the node name (the hero
/// pill): when the name itself repeats its leading flag segment
/// — "🇺🇸 US 🇺🇸 US snell-v6" — collapse the repeat so the row
/// shows one flag. A single leading flag, a different second
/// flag, or a flag followed by a different code token all pass
/// through untouched; the stored name is never modified, this
/// is display-only.
String collapseRepeatedLeadingFlag(String name) {
  return _withChainPrefix(name, (runes) {
    final first = _leadingFlagOf(runes);
    if (first == null) return String.fromCharCodes(runes);
    final restRunes = runes.sublist(first.rest);
    final second = _leadingFlagOf(restRunes);
    if (second == null || second.code != first.code) {
      return String.fromCharCodes(runes);
    }
    final tail = String.fromCharCodes(restRunes.sublist(second.rest));
    if (tail.isEmpty) return String.fromCharCodes(runes);
    return [
      first.flag,
      if (first.hadCode || second.hadCode) first.code,
      tail,
    ].join(' ');
  });
}

/// T362, for displays that render their OWN flag beside the name
/// (the proxies group header's route icon, the speed-test node
/// title's country flag): strip the name's leading flag segment
/// — flag plus an immediately following token equal to its code
/// — so the row shows one flag, the rendered one. A flag
/// followed by different text is left alone.
String stripLeadingFlagSegment(String name) {
  return _withChainPrefix(name, (runes) {
    final first = _leadingFlagOf(runes);
    if (first == null) return String.fromCharCodes(runes);
    final rest = String.fromCharCodes(runes.sublist(first.rest));
    return rest.isEmpty ? String.fromCharCodes(runes) : rest;
  });
}

/// Selectable readout text that still honours privacy mode
/// (T669): detail dialogs show IPs / locations as
/// SelectableText, which bypassed the mask entirely. The
/// masked glyph is what gets selected/copied while privacy
/// mode is on; off, the exact original is selectable again.
class MaskedSelectableText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  /// Collapse the whole value (location / operator names
  /// that no registry or pattern can know), not just the
  /// pattern-shaped parts of it.
  final bool whole;

  const MaskedSelectableText(
    this.text, {
    super.key,
    this.style,
    this.whole = false,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (_, _, _) => SelectableText(
        whole ? PrivacyMask.maskWhole(text) : PrivacyMask.mask(text),
        style: style,
      ),
    );
  }
}

/// Plain readout text that honours privacy mode
/// (2026-12-21 dual-check: the trajectory log line,
/// the connections target and the chain-path rows
/// rendered sensitive values as bare Text, bypassing
/// the mask EmojiText carries). [whole] collapses
/// the entire value (group / node / process names
/// no registry can guarantee); otherwise the
/// pattern-and-registry mask applies (domains, IPs,
/// registered names inside a longer line).
class MaskedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final bool? softWrap;
  final bool whole;

  const MaskedText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.softWrap,
    this.whole = false,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (_, _, _) => Text(
        whole ? PrivacyMask.maskWhole(text) : PrivacyMask.mask(text),
        style: style,
        maxLines: maxLines,
        overflow: overflow,
        textAlign: textAlign,
        softWrap: softWrap,
      ),
    );
  }
}

class TooltipText extends StatelessWidget {
  final Widget text;

  const TooltipText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    // Privacy mode (2026-12-21 dual-check): the child
    // itself must render masked, not only the tooltip
    // message — a plain-Text child (the connections
    // target row) showed the raw host/IP while the
    // long-press tooltip was already masked. The
    // listenable rebuilds the row the moment the
    // switch flips, in both directions.
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (context, _, _) => LayoutBuilder(
        builder: (context, container) {
          final maxWidth = container.maxWidth;
          Text? textWidget;
          String? message;
          Widget display = text;
          if (text is Text) {
            textWidget = text as Text;
            message = PrivacyMask.mask(textWidget.data ?? '');
            display = privacyMaskedWidget(text);
          } else if (text is EmojiText) {
            final emojiText = text as EmojiText;
            textWidget = Text(
              PrivacyMask.mask(emojiText.text),
              style: emojiText.style,
              maxLines: emojiText.maxLines,
              overflow: emojiText.overflow,
            );
            message = PrivacyMask.mask(emojiText.text);
          }
          if (textWidget != null && maxWidth.isFinite) {
            // Self-contained measurement: TooltipText must work in any
            // subtree (including tests and early frames) without the
            // app-global Measure being initialised first — depending on
            // it crashed every profile card in harnesses that pump the
            // card standalone.
            final painter = TextPainter(
              text: TextSpan(
                text: message ?? textWidget.data,
                style: textWidget.style ?? DefaultTextStyle.of(context).style,
              ),
              maxLines: textWidget.maxLines,
              textScaler: MediaQuery.textScalerOf(context),
              textDirection:
                  textWidget.textDirection ?? Directionality.of(context),
            )..layout();
            final textWidth = painter.size.width;
            painter.dispose();
            if (maxWidth < textWidth) {
              return Tooltip(
                triggerMode: TooltipTriggerMode.longPress,
                preferBelow: false,
                message: message,
                child: display,
              );
            }
          }
          return display;
        },
      ),
    );
  }
}

class EmojiText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final bool? softWrap;

  static final _emojiRegex = emojiRegex();
  static final _emojiFontStyle = TextStyle(
    fontFamily: FontFamily.twEmoji.value,
    fontFamilyFallback: [FontFamily.twEmoji.value],
  );
  static const _maxCachedSegments = 1024;
  static final _segmentCache = <String, List<({int end, bool emoji})>>{};

  const EmojiText(
    this.text, {
    super.key,
    this.maxLines,
    this.overflow,
    this.style,
    this.textAlign,
    this.softWrap,
  });

  static List<({int end, bool emoji})> _segmentsOf(String text) {
    final cached = _segmentCache.remove(text);
    if (cached != null) {
      _segmentCache[text] = cached;
      return cached;
    }
    final segments = _emojiRegex.hasMatch(text)
        ? _splitSegments(text)
        : const <({int end, bool emoji})>[];
    if (_segmentCache.length >= _maxCachedSegments) {
      _segmentCache.remove(_segmentCache.keys.first);
    }
    _segmentCache[text] = segments;
    return segments;
  }

  static List<({int end, bool emoji})> _splitSegments(String text) {
    final segments = <({int end, bool emoji})>[];
    var index = 0;
    bool? current;
    for (final char in text.characters) {
      final isEmoji = _emojiRegex.hasMatch(char);
      if (current != null && current != isEmoji) {
        segments.add((end: index, emoji: current));
      }
      current = isEmoji;
      index += char.length;
    }
    if (current != null) {
      segments.add((end: text.length, emoji: current));
    }
    return segments;
  }

  static bool hasEmoji(String text) {
    if (text.isEmpty) return false;
    return _segmentsOf(text).isNotEmpty;
  }

  static List<TextSpan> buildSpans(String text, TextStyle style) {
    if (text.isEmpty) {
      return const [];
    }

    final segments = _segmentsOf(text);
    if (segments.isEmpty) {
      return [TextSpan(text: text, style: style)];
    }

    final emojiStyle = style.merge(_emojiFontStyle);
    final spans = <TextSpan>[];
    var start = 0;
    for (final (:end, :emoji) in segments) {
      spans.add(
        TextSpan(
          text: text.substring(start, end),
          style: emoji ? emojiStyle : style,
        ),
      );
      start = end;
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context).style;

    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (_, _, _) => Text.rich(
        TextSpan(
          children: buildSpans(
            PrivacyMask.mask(text),
            defaultStyle.merge(style),
          ),
        ),
        textAlign: textAlign ?? TextAlign.start,
        maxLines: maxLines,
        softWrap: softWrap,
        overflow: overflow ?? TextOverflow.clip,
      ),
    );
  }
}
