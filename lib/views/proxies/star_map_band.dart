import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/views/proxies/providers.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'actions.dart';
import 'card.dart';
import 'common.dart';
import 'setting.dart';

/// T371 (星群 · 星图选星): the presenter layer above the star table.
///
/// Three pieces, all presentation only — every tap lands on a path
/// that already existed before this file:
/// - [StarMapBand]: the current group's fastest measured nodes laid
///   on an arc, lowest delay nearest the apex (当前星位). Tapping a
///   star selects it through [changeProxySelection], the exact path
///   a star-table card tap takes.
/// - [CurrentStarRow]: the group's current node in one full row —
///   full name (never ellipsized), type, chain/exit and the measured
///   delay. Tapping opens the same actions sheet a card long-press
///   opens; tapping the delay re-tests through [proxyDelayTest].
/// - [ProxiesToolRow]: search / sort / providers above the star
///   table. Search writes the same [queryProvider] the app-bar
///   search writes; sort opens the existing proxies setting sheet;
///   providers opens the existing providers view.
///
/// Nodes without a measured delay never enter the band (the star
/// table below remains the full fallback); the current node always
/// does, measured or not.

class _StarEntry {
  final Proxy proxy;
  final int? delay;
  final bool isCurrent;

  const _StarEntry({
    required this.proxy,
    required this.delay,
    required this.isCurrent,
  });

  bool get hasDelay => delay != null && delay! > 0;
}

class StarMapBand extends ConsumerWidget {
  final Group group;

  const StarMapBand({super.key, required this.group});

  /// The band only ever shows the delay leaders plus the current
  /// node (CONCEPT: 上百节点不许硬塞，全量由星表兜底).
  static const int maxStars = 24;
  static const double bandHeight = 148;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedName = ref
        .watch(getSelectedProxyNameProvider(group.name))
        .getSafeValue('');
    final entries = <_StarEntry>[];
    for (final proxy in group.all) {
      final delay = ref.watch(
        getDelayProvider(proxyName: proxy.name, testUrl: group.testUrl),
      );
      entries.add(
        _StarEntry(
          proxy: proxy,
          delay: delay,
          isCurrent: proxy.name == selectedName,
        ),
      );
    }
    final measured = entries.where((e) => e.hasDelay).toList()
      ..sort((a, b) => a.delay!.compareTo(b.delay!));
    final stars = measured.take(maxStars).toList();
    final current = entries.where((e) => e.isCurrent).firstOrNull;
    if (current != null && !stars.contains(current)) {
      if (stars.length >= maxStars) {
        stars[stars.length - 1] = current;
      } else {
        stars.add(current);
      }
    }
    if (stars.isEmpty) return const SizedBox.shrink();

    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final tokens = context.starRail;
    // Light: the band's stars turn anchor-blue solid points
    // (StarRailColors.lightCore is the anchor core line token).
    // T524: the band fill is the single-source PorcelainSurface
    // token, like every other panel in the app — the StarRail
    // surfaceContainer step (solid in light, 55% blend in dark)
    // is retired from this surface.
    // T529: unconditional — the scheme-tone fallback is gone.
    final bandColor = contentFillFor(context);
    final arcColor = (tokens?.glowLine ?? colorScheme.outlineVariant)
        .withValues(alpha: isLight ? 0.35 : 0.16);
    final starColor = isLight
        ? StarRailColors.lightCore
        : (tokens?.primary ?? colorScheme.primary);

    return Container(
      height: bandHeight,
      decoration: BoxDecoration(
        color: bandColor,
        borderRadius: BorderRadius.circular(StarRailRadius.card),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.5 : 0.25,
          ),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final others = stars.where((e) => !e.isCurrent).toList()
            ..sort(
              (a, b) => (a.delay ?? 1 << 30).compareTo(b.delay ?? 1 << 30),
            );
          final positions = <_StarEntry, Offset>{};
          if (current != null && stars.contains(current)) {
            positions[current] = Offset(width / 2, 30);
          }
          final maxMag = math.max(1, (others.length + 1) ~/ 2);
          for (var i = 0; i < others.length; i++) {
            final entry = others[i];
            final k = i + 1;
            final magnitude = (k + 1) ~/ 2;
            final side = k.isOdd ? -1.0 : 1.0;
            final fx = magnitude / maxMag;
            final jitter = ((entry.proxy.name.hashCode % 7) - 3).toDouble();
            positions[entry] = Offset(
              width / 2 + side * fx * width * 0.44,
              34 + math.pow(fx, 1.15) * (bandHeight - 66) + jitter,
            );
          }
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _StarArcPainter(
                    color: arcColor,
                    faintColor: arcColor.withValues(
                      alpha: (isLight ? 0.35 : 0.16) * 0.6,
                    ),
                  ),
                ),
              ),
              for (final entry in stars)
                if (positions[entry] != null)
                  Positioned(
                    left: positions[entry]!.dx - 22,
                    top: positions[entry]!.dy - 22,
                    child: _StarPoint(
                      entry: entry,
                      color: starColor,
                      showLabel: entry.isCurrent || others.indexOf(entry) < 2,
                      onTap: () => changeProxySelection(
                        ref,
                        groupName: group.name,
                        groupType: group.type,
                        proxy: entry.proxy,
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _StarPoint extends StatelessWidget {
  final _StarEntry entry;
  final Color color;
  final bool showLabel;
  final VoidCallback onTap;

  const _StarPoint({
    required this.entry,
    required this.color,
    required this.showLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = entry.isCurrent;
    final dot = isCurrent
        ? Container(
            width: 17,
            height: 17,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: color, width: 2.4),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.55),
                  blurRadius: 10,
                  spreadRadius: 1.5,
                ),
              ],
            ),
          )
        : Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          );
    return A11yTapTarget(
      label: entry.hasDelay
          ? '${entry.proxy.name} ${entry.delay} ms'
          : entry.proxy.name,
      selected: isCurrent,
      expandHitArea: true,
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 17, child: Center(child: dot)),
            if (showLabel && entry.hasDelay)
              Text(
                '${entry.delay} ms',
                style: context.textTheme.labelSmall?.copyWith(
                  fontSize: 12.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Two quiet arcs under the stars — the chart the points ride on.
class _StarArcPainter extends CustomPainter {
  final Color color;
  final Color faintColor;

  const _StarArcPainter({required this.color, required this.faintColor});

  @override
  void paint(Canvas canvas, Size size) {
    for (final (dy, arcColor) in [(0.0, color), (15.0, faintColor)]) {
      final paint = Paint()
        ..color = arcColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      final path = Path()
        ..moveTo(-8, size.height * 0.98 + dy)
        ..quadraticBezierTo(
          size.width / 2,
          -size.height * 0.62 + dy,
          size.width + 8,
          size.height * 0.98 + dy,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StarArcPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.faintColor != faintColor;
}

class CurrentStarRow extends ConsumerWidget {
  final Group group;

  const CurrentStarRow({super.key, required this.group});

  Proxy? _findProxy(List<Group> groups, String name) {
    for (final g in groups) {
      for (final proxy in g.all) {
        if (proxy.name == name) return proxy;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedName = ref
        .watch(getSelectedProxyNameProvider(group.name))
        .getSafeValue('');
    if (selectedName.isEmpty) return const SizedBox.shrink();
    final groups = ref.watch(groupsProvider);
    Proxy? foundMember;
    for (final proxy in group.all) {
      if (proxy.name == selectedName) foundMember = proxy;
    }
    final member = foundMember;
    final leafName = ref.watch(getProxyCardStateProvider(group.name)).proxyName;
    final exitName = leafName.isEmpty ? selectedName : leafName;
    final leafProxy = _findProxy(groups, exitName);
    final target = member ?? leafProxy;
    if (target == null) return const SizedBox.shrink();
    final delay = ref.watch(
      getDelayProvider(proxyName: group.name, testUrl: group.testUrl),
    );
    final typeText = leafProxy?.type ?? target.type;
    final viaMember = member != null && member.name != exitName;
    // T374: the names this row displays take the one shared
    // flag-collapse (T362); the raw names above stay untouched
    // — they are lookup keys, not display strings.
    final subtitleParts = [
      typeText,
      viaMember
          ? '${appLocalizations.chainTitle} ${collapseRepeatedLeadingFlag(member.name)}'
          : appLocalizations.direct,
      '${appLocalizations.exit} ${collapseRepeatedLeadingFlag(exitName)}',
    ];
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final accent = isLight
        ? StarRailColors.lightCore
        : (context.starRail?.primary ?? colorScheme.primary);
    final delayText = switch (delay) {
      null => '—',
      0 => '···',
      < 0 => appLocalizations.timeoutLabel,
      _ => '$delay ms',
    };
    return CommonCard(
      radius: StarRailRadius.card,
      subtle: true,
      elevated: false,
      onPressed: () => _openActions(context, ref, target),
      onLongPress: () => _openActions(context, ref, target),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 17,
              height: 17,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: accent, width: 2.4),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.45),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // The current node's full name: this row is the
                  // one surface that never ellipsizes it (it wraps).
                  EmojiText(
                    collapseRepeatedLeadingFlag(exitName),
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  EmojiText(
                    subtitleParts.join(' · '),
                    // T543: exit readings — secondary tier.
                    style: context.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            A11yTapTarget(
              label: '${appLocalizations.speedTest} $delayText',
              expandHitArea: true,
              onTap: member == null
                  ? null
                  : () => proxyDelayTest(member, group.testUrl),
              child: Text(
                delayText,
                style: context.textTheme.titleLarge?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: zodiacDelayColor(context.zodiac?.variant, delay),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openActions(BuildContext context, WidgetRef ref, Proxy proxy) {
    showProxyActions(
      context,
      groupName: group.name,
      groupType: group.type,
      proxy: proxy,
      testUrl: group.testUrl,
      locked:
          group.type.isComputedSelected &&
          ref.read(getProxyNameProvider(group.name)) == proxy.name,
      coreRunning: ref.read(runTimeProvider) != null,
      proxyGroup: ref.read(groupsProvider).getGroup(proxy.name),
      proxyGroupSelected: ref.read(selectedMapProvider)[proxy.name] ?? '',
    );
  }
}

/// Search / sort / providers, sitting directly above the star
/// table. Every control routes to an existing destination; see the
/// file header.
class ProxiesToolRow extends ConsumerStatefulWidget {
  const ProxiesToolRow({super.key});

  @override
  ConsumerState<ProxiesToolRow> createState() => _ProxiesToolRowState();
}

class _ProxiesToolRowState extends ConsumerState<ProxiesToolRow> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(queryProvider));
    // Keep the field in step when the query changes elsewhere (the
    // app-bar search writes the same provider).
    ref.listenManual(queryProvider, (prev, next) {
      if (next != _controller.text) {
        _controller.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _sortLabel(ProxiesSortType type) {
    return switch (type) {
      ProxiesSortType.none => appLocalizations.defaultText,
      ProxiesSortType.delay => appLocalizations.delaySort,
      ProxiesSortType.health => appLocalizations.healthSort,
      ProxiesSortType.name => appLocalizations.nameSort,
    };
  }

  void _openSetting() {
    showSheet(
      context: context,
      props: proxiesSettingSheetProps,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          body: const ProxiesSetting(),
          title: appLocalizations.settings,
        );
      },
    );
  }

  void _openProviders() {
    showExtend(
      context,
      builder: (_, type) {
        return ProvidersView(type: type);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sortType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.sortType),
    );
    final hasProviders = ref.watch(
      providersProvider.select((state) => state.isNotEmpty),
    );
    final colorScheme = context.colorScheme;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            onChanged: (value) {
              ref.read(queryProvider.notifier).value = value;
            },
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: appLocalizations.search,
              prefixIcon: const Icon(Icons.search, size: 18),
              isDense: true,
              filled: true,
              fillColor: colorScheme.surfaceContainerLow,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 9,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(StarRailRadius.pill),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(StarRailRadius.pill),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(StarRailRadius.pill),
                borderSide: BorderSide(color: colorScheme.primary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        CommonChip(
          avatar: const Icon(Icons.sort, size: 16),
          label: _sortLabel(sortType),
          onPressed: _openSetting,
        ),
        if (hasProviders) ...[
          const SizedBox(width: 8),
          CommonChip(
            avatar: const Icon(Icons.poll_outlined, size: 16),
            label: appLocalizations.providers,
            onPressed: _openProviders,
          ),
        ],
      ],
    );
  }
}
