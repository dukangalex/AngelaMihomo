import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/open_container.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import 'card.dart';
import 'scroll.dart' show FloatingBottomBarScope, floatingTopBarReserve;
import 'input.dart';
import 'scaffold.dart';
import 'setting.dart' show CommonSwitch;
import 'sheet.dart';
import 'text.dart' show privacyMaskedWidget;

class Delegate {
  const Delegate();
}

class RadioDelegate<T> extends Delegate {
  final T value;
  final T groupValue;
  final void Function(T?)? onChanged;

  const RadioDelegate({
    required this.value,
    required this.groupValue,
    this.onChanged,
  });
}

class SwitchDelegate<T> extends Delegate {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const SwitchDelegate({required this.value, this.onChanged});
}

class CheckboxDelegate<T> extends Delegate {
  final bool value;
  final ValueChanged<bool?>? onChanged;

  const CheckboxDelegate({this.value = false, this.onChanged});
}

class OpenDelegate extends Delegate {
  final Widget? widget;
  final WidgetBuilder? builder;
  final String title;
  final double? maxWidth;
  final List<Widget> actions;
  final bool blur;
  final bool wrap;
  final bool forceFull;

  const OpenDelegate({
    required this.title,
    this.widget,
    this.builder,
    this.maxWidth,
    this.actions = const [],
    this.blur = false,
    this.wrap = true,
    this.forceFull = true,
  }) : assert(widget != null || builder != null);
}

class NextDelegate extends Delegate {
  final Widget? widget;
  final WidgetBuilder? builder;
  final String title;
  final double? maxWidth;
  final List<Widget> actions;
  final bool blur;
  final bool wrap;
  final bool forceFull;

  const NextDelegate({
    required this.title,
    this.widget,
    this.builder,
    this.maxWidth,
    this.actions = const [],
    this.blur = false,
    this.wrap = true,
    this.forceFull = true,
  }) : assert(widget != null || builder != null);
}

class OptionsDelegate<T> extends Delegate {
  final List<T> options;
  final String title;
  final T value;
  final String Function(T value) textBuilder;
  final String Function(T value)? subtitleBuilder;
  final Function(T? value) onChanged;

  const OptionsDelegate({
    required this.title,
    required this.options,
    required this.textBuilder,
    this.subtitleBuilder,
    required this.value,
    required this.onChanged,
  });
}

class InputDelegate extends Delegate {
  final String title;
  final String value;
  final String? suffixText;
  final String? hintText;
  final Function(String? value)? onChanged;
  final FormFieldValidator<String>? validator;

  final String? resetValue;

  const InputDelegate({
    required this.title,
    required this.value,
    this.suffixText,
    this.hintText,
    required this.onChanged,
    this.resetValue,
    this.validator,
  });
}

abstract interface class HasLeadingWidget {
  bool get hasLeading;
}

/// T196: page-level restyle hook for [ListItem] rows. A page wraps its
/// list in this scope to adopt another page's row look (the Tools page
/// uses it to match the proxy page's group headers: titleMedium title,
/// light labelMedium subtitle, circular tonal chevron) without
/// changing ListItem defaults anywhere else in the app.
class ListItemStyleScope extends InheritedWidget {
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final bool circularTrailing;

  const ListItemStyleScope({
    super.key,
    this.titleStyle,
    this.subtitleStyle,
    this.circularTrailing = false,
    required super.child,
  });

  static ListItemStyleScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ListItemStyleScope>();
  }

  @override
  bool updateShouldNotify(ListItemStyleScope oldWidget) {
    return titleStyle != oldWidget.titleStyle ||
        subtitleStyle != oldWidget.subtitleStyle ||
        circularTrailing != oldWidget.circularTrailing;
  }
}

/// The trailing affordance for navigation rows (next/open delegates):
/// a plain chevron by default, or the proxy page's circular tonal
/// button look inside a [ListItemStyleScope] that asks for it. Purely
/// decorative — the row itself handles the tap.
Widget listItemNavTrailing(BuildContext context) {
  if (ListItemStyleScope.of(context)?.circularTrailing == true) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colorScheme.secondaryContainer,
      ),
      child: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: context.colorScheme.onSecondaryContainer,
      ),
    );
  }
  return Icon(
    Icons.chevron_right_rounded,
    size: 20,
    color: context.colorScheme.onSurfaceVariant.opacity60,
  );
}

class ListItem<T> extends StatelessWidget implements HasLeadingWidget {
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final EdgeInsets padding;
  final ListTileTitleAlignment tileTitleAlignment;
  final bool? dense;
  final Widget? trailing;
  final Delegate delegate;
  final double? horizontalTitleGap;
  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;
  final ShapeBorder? shape;
  final void Function()? onTap;
  final bool subtitleWrap;

  @override
  bool get hasLeading => leading != null;

  const ListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: StarRailSpace.md),
    this.trailing,
    this.horizontalTitleGap,
    this.dense,
    this.onTap,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.shape,
    this.subtitleWrap = true,
    this.tileTitleAlignment = ListTileTitleAlignment.center,
  }) : delegate = const Delegate();

  const ListItem.open({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: StarRailSpace.md),
    this.trailing,
    required OpenDelegate this.delegate,
    this.horizontalTitleGap,
    this.dense,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.shape,
    this.subtitleWrap = true,
    this.tileTitleAlignment = ListTileTitleAlignment.center,
  }) : onTap = null;

  const ListItem.next({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: StarRailSpace.md),
    this.trailing,
    required NextDelegate this.delegate,
    this.horizontalTitleGap,
    this.dense,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.shape,
    this.subtitleWrap = true,
    this.tileTitleAlignment = ListTileTitleAlignment.center,
  }) : onTap = null;

  const ListItem.options({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: StarRailSpace.md),
    this.trailing,
    required OptionsDelegate<T> this.delegate,
    this.horizontalTitleGap,
    this.dense,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.shape,
    this.subtitleWrap = true,
    this.tileTitleAlignment = ListTileTitleAlignment.center,
  }) : onTap = null;

  const ListItem.input({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: StarRailSpace.md),
    this.trailing,
    required InputDelegate this.delegate,
    this.horizontalTitleGap,
    this.dense,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.shape,
    this.subtitleWrap = true,
    this.tileTitleAlignment = ListTileTitleAlignment.center,
  }) : onTap = null;

  const ListItem.checkbox({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.padding = const EdgeInsets.only(left: 16, right: 8),
    required CheckboxDelegate<T> this.delegate,
    this.horizontalTitleGap,
    this.dense,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.shape,
    this.subtitleWrap = true,
    this.tileTitleAlignment = ListTileTitleAlignment.center,
  }) : trailing = null,
       onTap = null;

  const ListItem.switchItem({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.padding = const EdgeInsets.only(left: 16, right: 8),
    required SwitchDelegate<T> this.delegate,
    this.horizontalTitleGap,
    this.dense,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.shape,
    this.subtitleWrap = true,
    this.tileTitleAlignment = ListTileTitleAlignment.center,
  }) : onTap = null;

  const ListItem.radio({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.only(left: 12, right: 16),
    required RadioDelegate<T> this.delegate,
    this.horizontalTitleGap = 8,
    this.dense,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.shape,
    this.subtitleWrap = true,
    this.tileTitleAlignment = ListTileTitleAlignment.center,
  }) : leading = null,
       onTap = null;

  Widget _buildListTile(
    BuildContext context, {
    void Function()? onTap,
    Widget? trailing,
    Widget? leading,
    bool enabled = true,
  }) {
    final effectiveLeading = leading ?? this.leading;
    final styleScope = ListItemStyleScope.of(context);
    final effectiveTitleStyle =
        titleTextStyle ??
        styleScope?.titleStyle ??
        context.textTheme.bodyLarge?.copyWith(
          // combined36: Bettbox skeleton title tier.
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          height: 1.25,
        );
    // T218 (the user's call, as corrected): the small print is
    // always lit — the theme's lit color halved toward onSurface,
    // bright enough to read over the backdrop, softer than a lit
    // switch. Explicit styles and page scopes keep their own tone.
    final effectiveSubtitleStyle =
        subtitleTextStyle ??
        styleScope?.subtitleStyle ??
        context.textTheme.bodyMedium?.copyWith(
          // combined36: meta tier (12.5 floor, weak tone).
          fontSize: StarRailType.microLabelSize,
          color: zodiacSubtitleColor(
            context.colorScheme,
            context.zodiac?.variant,
          ),
          height: 1.35,
        );
    // Layout ruling 2026-12-22: the ⓘ guide prompt sits on the
    // title row, hugging the item name — never in the trailing
    // column — and the subtitle spans the full row width on one
    // line, shrinking to fit instead of wrapping, so long
    // seven-language copy cannot overflow or squeeze the title.
    var effectiveTrailing = trailing ?? this.trailing;
    Widget? infoButton;
    bool isInfoButton(Widget w) {
      if (w.runtimeType.toString().contains('GuideInfoButton')) {
        return true;
      }
      // Plain IconButton form (network settings ⓘ).
      if (w is IconButton && w.icon is Icon) {
        final data = (w.icon as Icon).icon;
        return data == Icons.info_outline || data == Icons.info_outline_rounded;
      }
      return false;
    }

    if (effectiveTrailing != null && isInfoButton(effectiveTrailing)) {
      infoButton = effectiveTrailing;
      effectiveTrailing = null;
    } else if (effectiveTrailing is Row) {
      final rest = <Widget>[];
      for (final child in effectiveTrailing.children) {
        if (infoButton == null && isInfoButton(child)) {
          infoButton = child;
        } else {
          rest.add(child);
        }
      }
      if (infoButton != null) {
        effectiveTrailing = rest.isEmpty
            ? null
            : Row(mainAxisSize: MainAxisSize.min, children: rest);
      }
    }
    Widget oneLine(Widget child, TextStyle? style) {
      final masked = privacyMaskedWidget(child);
      // Full wrap at natural size: the old unbounded
      // FittedBox could shrink a long subtitle below any
      // readable floor with no lower bound.
      return style == null
          ? masked
          : DefaultTextStyle.merge(style: style, child: masked);
    }

    final titleRow = Row(
      children: [
        if (effectiveLeading != null) ...[
          IconTheme(
            data: IconThemeData(
              size: 22,
              color: context.colorScheme.onSurfaceVariant,
            ),
            child: effectiveLeading,
          ),
          SizedBox(width: horizontalTitleGap ?? 14),
        ],
        // Expanded (tight) so the trailing switch/chevron
        // pins to the right edge; the inner row keeps the
        // title and its ⓘ hugging each other on the left.
        // A loose Flexible here shrink-wraps to the title
        // and drags the trailing control in beside it.
        Expanded(
          child: Row(
            children: [
              // Titles wrap at full size too: one-line shrink
              // made long names unreadable (2026-12-23
              // small-print sweep); full display wins.
              Flexible(
                child: DefaultTextStyle.merge(
                  style: effectiveTitleStyle,
                  child: privacyMaskedWidget(title),
                ),
              ),
              ?infoButton,
            ],
          ),
        ),
        if (effectiveTrailing != null) ...[
          const SizedBox(width: 8),
          effectiveTrailing,
        ],
      ],
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        titleRow,
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          // Settings layout ruling 2026-12-24: the
          // explanatory subtitle never occupies the
          // leading identifier slot — it indents to the
          // title's left edge (icon 22 + title gap),
          // so the icon column stays clean down the
          // page. Rows without a leading keep the full
          // width. Long copy wraps at normal size;
          // one-line shrink made it unreadable (2026-12-23).
          Padding(
            padding: EdgeInsets.only(
              left: effectiveLeading != null
                  ? 22 + (horizontalTitleGap ?? 14)
                  : 0,
            ),
            child: subtitleWrap
                ? DefaultTextStyle.merge(
                    style: effectiveSubtitleStyle,
                    child: privacyMaskedWidget(subtitle!),
                  )
                : oneLine(subtitle!, effectiveSubtitleStyle),
          ),
        ],
      ],
    );
    return Material(
      key: key,
      color: Colors.transparent,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        focusColor: context.colorScheme.primary.withValues(alpha: 0.18),
        onTap: onTap == null || !enabled
            ? null
            : () {
                AppHaptics.press();
                onTap();
              },
        child: Opacity(
          opacity: enabled ? 1 : 0.55,
          child: Container(
            // A list row owns the full available width even
            // under a loose-width parent (SectionContainer's
            // start-aligned column): without this the row
            // shrink-wraps to its widest text and the switch
            // hugs the title instead of the right edge
            // (spare-phone screenshot, 2026-12-22).
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 52),
            padding: padding.copyWith(
              top: dense == true ? 6 : 10,
              bottom: dense == true ? 6 : 10,
            ),
            alignment: Alignment.centerLeft,
            child: content,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (delegate is OpenDelegate) {
      final openDelegate = delegate as OpenDelegate;
      Widget buildChild(BuildContext context) {
        return openDelegate.builder?.call(context) ?? openDelegate.widget!;
      }

      return OpenContainer(
        closedBuilder: (_, action) {
          openAction() {
            final isMobile = globalState.appState.viewMode == ViewMode.mobile;
            if (!isMobile || system.isDesktop) {
              showExtend(
                context,
                props: ExtendProps(
                  blur: openDelegate.blur,
                  maxWidth: openDelegate.maxWidth,
                  forceFull: openDelegate.forceFull,
                ),
                builder: (_, type) {
                  final child = buildChild(context);
                  return openDelegate.wrap
                      ? AdaptiveSheetScaffold(
                          actions: openDelegate.actions,
                          type: type,
                          body: child,
                          title: openDelegate.title,
                        )
                      : child;
                },
              );
              return;
            }
            action();
          }

          return _buildListTile(
            context,
            trailing: trailing ?? listItemNavTrailing(context),
            onTap: openAction,
          );
        },
        openBuilder: (context, action) {
          final child = buildChild(context);
          return openDelegate.wrap
              ? CommonScaffold(
                  key: Key(openDelegate.title),
                  title: openDelegate.title,
                  body: child,
                  actions: openDelegate.actions,
                )
              : child;
        },
      );
    }
    if (delegate is NextDelegate) {
      final nextDelegate = delegate as NextDelegate;
      Widget buildChild(BuildContext context) {
        return nextDelegate.builder?.call(context) ?? nextDelegate.widget!;
      }

      return _buildListTile(
        context,
        trailing: trailing ?? listItemNavTrailing(context),
        onTap: () {
          showExtend(
            context,
            props: ExtendProps(
              blur: nextDelegate.blur,
              maxWidth: nextDelegate.maxWidth,
              forceFull: nextDelegate.forceFull,
            ),
            builder: (_, type) {
              final child = buildChild(context);
              return nextDelegate.wrap
                  ? AdaptiveSheetScaffold(
                      actions: nextDelegate.actions,
                      type: type,
                      body: child,
                      title: nextDelegate.title,
                    )
                  : child;
            },
          );
        },
      );
    }
    if (delegate is OptionsDelegate) {
      final optionsDelegate = delegate as OptionsDelegate<T>;
      return _buildListTile(
        context,
        onTap: () async {
          final value = await globalState.showAdaptiveSheet<T>(
            nested: isInBottomSheet(context),
            child: OptionsDialog<T>(
              title: optionsDelegate.title,
              options: optionsDelegate.options,
              textBuilder: optionsDelegate.textBuilder,
              subtitleBuilder: optionsDelegate.subtitleBuilder,
              value: optionsDelegate.value,
            ),
          );
          optionsDelegate.onChanged(value);
        },
      );
    }
    if (delegate is InputDelegate) {
      final inputDelegate = delegate as InputDelegate;
      final isEnabled = inputDelegate.onChanged != null;
      return _buildListTile(
        context,
        enabled: isEnabled,
        onTap: isEnabled
            ? () async {
                final value = await globalState.showCommonDialog<String>(
                  child: InputDialog(
                    title: inputDelegate.title,
                    value: inputDelegate.value,
                    suffixText: inputDelegate.suffixText,
                    hintText: inputDelegate.hintText,
                    resetValue: inputDelegate.resetValue,
                    validator: inputDelegate.validator,
                  ),
                );
                inputDelegate.onChanged!(value);
              }
            : null,
      );
    }
    if (delegate is CheckboxDelegate) {
      final checkboxDelegate = delegate as CheckboxDelegate;
      final isEnabled = checkboxDelegate.onChanged != null;
      return _buildListTile(
        context,
        // A disabled row must not ripple as if the tap
        // did something (same form as switch/input rows).
        enabled: isEnabled,
        onTap: isEnabled
            ? () {
                checkboxDelegate.onChanged!(!checkboxDelegate.value);
              }
            : null,
        trailing: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Icon(
            checkboxDelegate.value
                ? Icons.check_circle_rounded
                : Icons.circle_outlined,
            size: 24,
            color: checkboxDelegate.value
                ? context.colorScheme.primary
                : context.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
        ),
      );
    }
    if (delegate is SwitchDelegate) {
      final switchDelegate = delegate as SwitchDelegate;
      final isEnabled = switchDelegate.onChanged != null;
      return _buildListTile(
        context,
        enabled: isEnabled,
        onTap: isEnabled
            ? () {
                switchDelegate.onChanged!(!switchDelegate.value);
              }
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?trailing,
            CommonSwitch(
              value: switchDelegate.value,
              onChanged: switchDelegate.onChanged,
            ),
          ],
        ),
      );
    }
    if (delegate is RadioDelegate) {
      final radioDelegate = delegate as RadioDelegate<T>;
      final isSelected = radioDelegate.value == radioDelegate.groupValue;
      final isEnabled = radioDelegate.onChanged != null;
      return _buildListTile(
        context,
        enabled: isEnabled,
        onTap: isEnabled
            ? () {
                radioDelegate.onChanged!(radioDelegate.value);
              }
            : null,
        leading: Icon(
          isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 21,
          color: isSelected
              ? context.colorScheme.primary
              : context.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        trailing: trailing,
      );
    }

    return _buildListTile(context, onTap: onTap);
  }
}

bool _itemHasLeading(Widget widget) {
  if (widget is HasLeadingWidget) {
    return (widget as HasLeadingWidget).hasLeading;
  }
  if (widget is ListItem) {
    return widget.leading != null;
  }
  return false;
}

class ListHeader extends StatelessWidget {
  final String title;
  final String? subTitle;
  final List<Widget> actions;
  final EdgeInsets? padding;
  final double? space;

  const ListHeader({
    super.key,
    required this.title,
    this.subTitle,
    this.padding,
    List<Widget>? actions,
    this.space,
  }) : actions = actions ?? const [];

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      padding:
          padding ??
          // Apple inset-grouped rhythm (combined37): the
          // header sits on the card's text edge (16 inset
          // + 16 row padding), a full 24 above for section
          // separation, 6 below so title and card read as
          // one group.
          const EdgeInsets.only(left: 32, right: 16, top: 24, bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  // Apple section-header voice: 13pt semibold
                  // secondary, slight tracking. Long locales
                  // wrap in full — never truncated.
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
                    height: 1.3,
                    letterSpacing: 0.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subTitle != null)
                  Text(
                    subTitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [...genActions(actions, space: space)],
          ),
        ],
      ),
    );
  }
}

class SectionContainer extends StatelessWidget {
  final String? title;
  final List<Widget> items;
  final List<Widget>? actions;
  final bool separated;
  final bool plain;
  final bool isFirst;

  /// T196: render every item as its own card (the proxy page's group
  /// header look) instead of one shared panel with dividers.
  final bool cards;

  const SectionContainer({
    super.key,
    this.title,
    required this.items,
    this.actions,
    this.separated = true,
    this.plain = false,
    this.isFirst = false,
    this.cards = false,
  });

  @override
  Widget build(BuildContext context) {
    final headerPadding = isFirst
        ? const EdgeInsets.only(
            left: 32,
            right: StarRailSpace.md,
            top: StarRailSpace.sm,
            bottom: 6,
          )
        : null;

    if (plain) {
      final genItems = separated
          ? items.separated(const Divider(height: 0))
          : items;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (items.isNotEmpty && title != null)
            ListHeader(title: title!, actions: actions, padding: headerPadding),
          ...genItems,
        ],
      );
    }

    final cleanItems = items.where((widget) => widget is! Divider).toList();
    if (cleanItems.isEmpty) return const SizedBox.shrink();

    if (cards) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            ListHeader(title: title!, actions: actions, padding: headerPadding),
          for (final item in cleanItems)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StarRailSpace.groupInset,
                vertical: StarRailSpace.xs,
              ),
              child: CommonCard(
                radius: StarRailRadius.groupedCard,
                subtle: true,
                type: CommonCardType.filled,
                child: item,
              ),
            ),
        ],
      );
    }

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < cleanItems.length; i++) ...[
          cleanItems[i],
          if (i != cleanItems.length - 1)
            Divider(
              height: 1,
              thickness: 0.6,
              color: context.colorScheme.outlineVariant.withValues(
                alpha: context.colorScheme.brightness == Brightness.light
                    ? 0.4
                    : 0.2,
              ),
              indent: _itemHasLeading(cleanItems[i]) ? 56 : 16,
              endIndent: 16,
            ),
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          ListHeader(title: title!, actions: actions, padding: headerPadding),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StarRailSpace.groupInset,
          ),
          child: CommonCard(
            type: CommonCardType.filled,
            radius: StarRailRadius.groupedCard,
            child: content,
          ),
        ),
      ],
    );
  }
}

/// One-card sections (2027-01-02): several grouped
/// sections inside a single card. Category titles sit
/// inside the card (dot + label, Bettbox grouping
/// voice); rows keep their own seats and hairlines.
class OneCardSections extends StatelessWidget {
  final List<SectionContainer> sections;

  const OneCardSections({super.key, required this.sections});

  @override
  Widget build(BuildContext context) {
    final dividerColor = context.colorScheme.outlineVariant.withValues(
      alpha: context.colorScheme.brightness == Brightness.light ? 0.4 : 0.2,
    );
    Widget hairline({double indent = 16}) => Divider(
      height: 1,
      thickness: 0.6,
      color: dividerColor,
      indent: indent,
      endIndent: 16,
    );
    final children = <Widget>[];
    for (var s = 0; s < sections.length; s++) {
      final section = sections[s];
      final clean = section.items.where((w) => w is! Divider).toList();
      if (clean.isEmpty) continue;
      if (children.isNotEmpty) {
        children.add(hairline());
      }
      if (section.title != null) {
        children.add(
          Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: children.isEmpty ? 14 : 16,
              bottom: 4,
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    section.title!,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                      height: 1.3,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (section.actions != null) ...section.actions!,
              ],
            ),
          ),
        );
      }
      for (var i = 0; i < clean.length; i++) {
        children.add(clean[i]);
        if (section.separated && i != clean.length - 1) {
          children.add(hairline(indent: _itemHasLeading(clean[i]) ? 56 : 16));
        }
      }
    }
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: StarRailSpace.groupInset,
        vertical: StarRailSpace.xs,
      ),
      child: CommonCard(
        type: CommonCardType.filled,
        radius: StarRailRadius.groupedCard,
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class ContinuousListItem extends StatelessWidget {
  final Widget child;
  final int index;
  final int count;
  final bool reversed;

  const ContinuousListItem({
    super.key,
    required this.child,
    required this.index,
    required this.count,
    this.reversed = false,
  });

  @override
  Widget build(BuildContext context) {
    final isFirst = reversed ? index == count - 1 : index == 0;
    final isLast = reversed ? index == 0 : index == count - 1;
    final isLight = context.colorScheme.brightness == Brightness.light;
    final dividerColor = context.colorScheme.outlineVariant.withValues(
      alpha: isLight ? 0.45 : 0.25,
    );

    // Zodiac panels are translucent layers over the light field
    // (design doc 3.4.2/3.4.3, family-wide since the T151 pass).
    // T524: the fill is the single-source PorcelainSurface token —
    // the same porcelain fill as the home band and every card.
    // T529: unconditional — the opaque scheme-tone fallback is
    // retired with every other solid module fill.
    final fill = contentFillFor(context);
    return _ContinuousItemFrame(
      color: fill,
      borderRadius: BorderRadius.vertical(
        top: isFirst
            ? const Radius.circular(StarRailRadius.groupedCard)
            : Radius.zero,
        bottom: isLast
            ? const Radius.circular(StarRailRadius.groupedCard)
            : Radius.zero,
      ),
      dividerColor: isLast ? null : dividerColor,
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class _ContinuousItemFrame extends SingleChildRenderObjectWidget {
  final Color color;
  final BorderRadius borderRadius;
  final Color? dividerColor;

  const _ContinuousItemFrame({
    required this.color,
    required this.borderRadius,
    required this.dividerColor,
    super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderContinuousItemFrame(color, borderRadius, dividerColor);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderContinuousItemFrame renderObject,
  ) {
    renderObject
      ..color = color
      ..borderRadius = borderRadius
      ..dividerColor = dividerColor;
  }
}

class _RenderContinuousItemFrame extends RenderShiftedBox {
  static const _inset = 16.0;
  static const _dividerHeight = 1.0;

  Color _color;
  BorderRadius _borderRadius;
  Color? _dividerColor;

  _RenderContinuousItemFrame(
    this._color,
    this._borderRadius,
    this._dividerColor,
  ) : super(null);

  Color get color => _color;

  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  set borderRadius(BorderRadius value) {
    if (value == _borderRadius) return;
    _borderRadius = value;
    markNeedsPaint();
  }

  set dividerColor(Color? value) {
    if (value == _dividerColor) return;
    _dividerColor = value;
    markNeedsPaint();
  }

  ({Size size, Size child, Offset offset}) _computeLayout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final inner = constraints.deflate(
      const EdgeInsets.symmetric(horizontal: _inset),
    );
    final tight = inner.hasTightHeight;
    final child = this.child;
    final childSize = child == null
        ? Size.zero
        : layoutChild(
            child,
            tight
                ? BoxConstraints(
                    maxWidth: inner.maxWidth,
                    maxHeight: math.max(0, inner.maxHeight - _dividerHeight),
                  )
                : BoxConstraints(maxWidth: inner.maxWidth),
          );
    final width = inner.constrainWidth(
      inner.hasBoundedWidth ? inner.maxWidth : childSize.width,
    );
    final height = tight
        ? inner.maxHeight
        : inner.constrainHeight(childSize.height + _dividerHeight);
    return (
      size: constraints.constrain(Size(width + _inset * 2, height)),
      child: childSize,
      offset: Offset(
        _inset + (width - childSize.width) / 2,
        tight ? (height - _dividerHeight - childSize.height) / 2 : 0,
      ),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    return super.computeMinIntrinsicWidth(height) + _inset * 2;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return super.computeMaxIntrinsicWidth(height) + _inset * 2;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    return super.computeMinIntrinsicHeight(math.max(0, width - _inset * 2)) +
        _dividerHeight;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    return super.computeMaxIntrinsicHeight(math.max(0, width - _inset * 2)) +
        _dividerHeight;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    return _computeLayout(constraints, ChildLayoutHelper.dryLayoutChild).size;
  }

  @override
  void performLayout() {
    final layout = _computeLayout(constraints, ChildLayoutHelper.layoutChild);
    size = layout.size;
    final child = this.child;
    if (child == null) return;
    (child.parentData! as BoxParentData).offset = layout.offset;
  }

  Rect get _frame => Rect.fromLTRB(_inset, 0, size.width - _inset, size.height);

  void _paintContent(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final dividerColor = _dividerColor;
    if (dividerColor == null) return;
    final frame = _frame;
    context.canvas.drawRect(
      Rect.fromLTRB(
        frame.left + _inset,
        frame.bottom - _dividerHeight,
        frame.right - _inset,
        frame.bottom,
      ).shift(offset),
      Paint()..color = dividerColor,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final frame = _frame;
    final paint = Paint()..color = _color;
    if (_borderRadius == BorderRadius.zero) {
      context.canvas.drawRect(frame.shift(offset), paint);
      layer = null;
      _paintContent(context, offset);
      return;
    }
    final rrect = _borderRadius.toRRect(frame);
    context.canvas.drawRRect(rrect.shift(offset), paint);
    layer = context.pushClipRRect(
      needsCompositing,
      offset,
      frame,
      rrect,
      _paintContent,
      oldLayer: layer as ClipRRectLayer?,
    );
  }
}

List<Widget> generateSection({
  String? title,
  required Iterable<Widget> items,
  List<Widget>? actions,
  bool separated = true,
  bool plain = false,
  bool isFirst = false,
}) {
  return [
    SectionContainer(
      title: title,
      items: items.toList(),
      actions: actions,
      separated: separated,
      plain: plain,
      isFirst: isFirst,
    ),
  ];
}

List<Widget> generateInfoSection({
  required Info info,
  required Iterable<Widget> items,
  List<Widget>? actions,
  bool separated = true,
}) {
  final genItems = separated
      ? items.separated(const Divider(height: 0))
      : items;
  return [
    if (items.isNotEmpty) InfoHeader(info: info, actions: actions),
    ...genItems,
  ];
}

Widget generateListView(List<Widget> items, {bool shrinkWrap = false}) {
  return ScrollEdgeRise(
    builder: (context, rise) {
      // Under the phone's floating capsule bar the
      // list runs beneath it, so the bottom inset
      // must clear the bar itself (its reserve
      // height), not just the safe area — otherwise
      // the last item can never scroll out from
      // behind the bar. Sheets have no such scope
      // and keep the plain safe-area inset; the
      // desktop dock reserves its band in the shell's
      // layout flow, so desktop lists need no scope
      // and no extra inset either.
      final bottomPadding = FloatingBottomBarScope.has(context)
          ? getFloatingBottomBarReserveHeight(context)
          : MediaQuery.paddingOf(context).bottom;

      final cleanItems = items.where((widget) => widget is! Divider).toList();
      if (cleanItems.isEmpty) return const SizedBox.shrink();

      // One-card ruling (2027-01-02, user: 能做成整体的
      // 全做成整体): consecutive grouped sections merge
      // into ONE card — section titles move inside the
      // card as category labels (Bettbox grouping voice),
      // hairlines separate rows and categories. Plain /
      // per-item-card sections and non-section items
      // break the run and keep their own presentation.
      final grouped = <Widget>[];
      var run = <SectionContainer>[];
      void flushRun() {
        if (run.isEmpty) return;
        grouped.add(OneCardSections(sections: run));
        run = <SectionContainer>[];
      }

      for (final item in cleanItems) {
        if (item is SectionContainer && !item.plain && !item.cards) {
          run.add(item);
        } else {
          flushRun();
          grouped.add(item);
        }
      }
      flushRun();

      return ListView.builder(
        shrinkWrap: shrinkWrap,
        padding: EdgeInsets.only(
          bottom: 24 + bottomPadding,
          top: 8 + rise + floatingTopBarReserve(context),
        ),
        itemCount: grouped.length,
        itemBuilder: (context, index) {
          final item = grouped[index];

          if (item is SectionContainer) {
            if (index == 0 && !item.isFirst) {
              return SectionContainer(
                title: item.title,
                items: item.items,
                actions: item.actions,
                separated: item.separated,
                plain: item.plain,
                isFirst: true,
              );
            }
            return item;
          }

          if (item is ListHeader) {
            if (index == 0 && item.padding == null) {
              return ListHeader(
                title: item.title,
                subTitle: item.subTitle,
                padding: const EdgeInsets.only(
                  left: StarRailSpace.lg,
                  right: StarRailSpace.sm,
                  top: StarRailSpace.xs,
                  bottom: StarRailSpace.sm,
                ),
                actions: item.actions,
                space: item.space,
              );
            }
            return item;
          }

          if (item is InfoHeader) {
            return item;
          }

          if (item is SizedBox) {
            return item;
          }

          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StarRailSpace.groupInset,
              vertical: StarRailSpace.xs,
            ),
            child: CommonCard(type: CommonCardType.filled, child: item),
          );
        },
      );
    },
  );
}
