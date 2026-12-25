import 'dart:async';
import 'dart:math' as math;

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/card.dart';
import 'package:angelamihomo/views/proxies/common.dart';
import 'package:angelamihomo/views/proxies/providers.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shared profile-surface helpers and components: subscription
/// refresh and the group member sheet, plus the usage segment
/// bar and the zodiac-wheel update icon the star-rail hero's
/// subscription card renders. (T337: these two components lived
/// in the merged profile/mode card until that card was retired
/// into the hero; they moved here unchanged — same rendering,
/// same behaviour.)
///
/// T390 deleted the profile switch sheet that lived
/// here; the 2026-12-21 ruling restored the picker as
/// the subscription card's tap, rebuilt in
/// profile_picker_sheet.dart on the same switch path
/// the profiles page uses.
Future<void> _updateProfile(Profile profile) async {
  final appController = globalState.appController;
  try {
    appController.setProfile(profile.copyWith(isUpdating: true));
    final changed = await appController.updateProfile(
      profile,
      applyUnchanged: false,
    );
    if (changed != null) {
      globalState.showNotifier(
        changed
            ? appLocalizations.providerUpdated(profile.label ?? profile.id)
            : appLocalizations.providerVerifiedLatest(
                profile.label ?? profile.id,
              ),
        kind: ToastKind.success,
      );
    }
  } on Object catch (e) {
    appController.setProfile(profile.copyWith(isUpdating: false));
    final parts = profileUpdateFailurePartsOf(
      profile.label ?? profile.id,
      e,
      automatic: false,
    );
    globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: parts.summary),
      detail: parts.detail,
      cancelable: false,
    );
  }
}

Future<void> refreshProfileSubscription(
  BuildContext context,
  WidgetRef ref,
  Profile profile,
) async {
  if (profile.type == ProfileType.bundle) {
    final appController = globalState.appController;
    // Batch B: bundle sync success gets the same toast as a
    // URL profile (safeRun<void> cannot distinguish success
    // from the failure dialog it already showed, hence bool).
    final ok = await appController.safeRun<bool>(() async {
      await appController.generateBundle(profile.id, refresh: true);
      return true;
    }, silence: false);
    if (ok == true) {
      globalState.showNotifier(
        appLocalizations.providerUpdated(profile.label ?? profile.id),
        kind: ToastKind.success,
      );
    }
    return;
  }
  if (profile.providerSubscriptions.isNotEmpty) {
    await updateExternalProviders(ref, context, type: 'Proxy');
  }
  if (profile.type != ProfileType.url || !context.mounted) return;
  await _updateProfile(ref.read(currentProfileProvider) ?? profile);
}

void showGroupProxySheet(BuildContext context, String groupName) {
  // Lucian UX/UI Prompt #336 · MIT License — on mobile the group
  // detail opens as the three-detent bottom sheet (collapsed /
  // half / full, spring snap with fling velocity); larger form
  // factors keep the adaptive sheet.
  final isMobile =
      utils.getViewMode(MediaQuery.sizeOf(context).width) == ViewMode.mobile;
  if (isMobile) {
    showDetentSheet(
      context: context,
      header: _GroupSheetHeader(groupName: groupName),
      child: _DetentGroupBody(groupName: groupName),
    );
    return;
  }
  showSheet(
    context: context,
    builder: (_, type) => _GroupProxySheet(type: type, groupName: groupName),
  );
}

class _GroupProxySheet extends ConsumerWidget {
  final SheetType type;
  final String groupName;

  const _GroupProxySheet({required this.type, required this.groupName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(getProxyNameProvider(groupName), (previous, next) {
      if (previous == next || !context.mounted) return;
      Navigator.of(context).pop();
    });
    return AdaptiveSheetScaffold(
      type: type,
      title: groupName,
      actions: [_GroupDelayTestButton(groupName: groupName)],
      body: _GroupProxyGrid(groupName: groupName),
    );
  }
}

/// Header of the detent group sheet: the grab area carries the
/// group name and its node count, mirroring the spec's sheet head.
class _GroupSheetHeader extends ConsumerWidget {
  final String groupName;

  const _GroupSheetHeader({required this.groupName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count =
        ref.watch(sortedGroupProxiesProvider('', groupName))?.length ?? 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              // T492: the sheet header's group name wraps in
              // full instead of ellipsizing.
              groupName,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          _GroupDelayTestButton(groupName: groupName),
        ],
      ),
    );
  }
}

/// Whole-group delay test for the group member sheet (user
/// 2026-12-12): one tap measures every node in this group through
/// the shared [delayTest] path — real core probes, per-node
/// readouts update as results land, failures stay visible as
/// timeouts. While any delay test runs the button shows progress
/// for this group and stays disabled, matching the proxies list.
class _GroupDelayTestButton extends StatelessWidget {
  final String groupName;

  const _GroupDelayTestButton({required this.groupName});

  Future<void> _run() async {
    final currentGroups = globalState.appController.getCurrentGroups();
    final group = currentGroups.getGroup(groupName);
    // Batch B: a gone/empty/plumbing-only group must answer
    // the tap visibly instead of silently doing nothing.
    if (group == null ||
        !delayTestHasTargets(
          group.all.map((p) => (name: p.name, type: p.type)),
        )) {
      globalState.showNotifier(
        appLocalizations.mediaBatchNoNodes,
        kind: ToastKind.info,
      );
      return;
    }
    await delayTest(group.all, testUrl: group.testUrl, groupName: group.name);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: delayTestCoordinator,
      builder: (_, _) {
        final isTestingThisGroup = delayTestCoordinator.isTestingGroup(
          groupName,
        );
        return PressScale(
          enabled: !delayTestCoordinator.isTesting,
          child: SizedBox(
            width: 44,
            height: 36,
            child: IconButton(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              icon: isTestingThisGroup
                  ? const RepaintBoundary(
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : const Icon(Icons.network_ping),
              onPressed: delayTestCoordinator.isTesting ? null : _run,
              tooltip: appLocalizations.startTest,
            ),
          ),
        );
      },
    );
  }
}

class _DetentGroupBody extends ConsumerWidget {
  final String groupName;

  const _DetentGroupBody({required this.groupName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(getProxyNameProvider(groupName), (previous, next) {
      if (previous == next || !context.mounted) return;
      Navigator.of(context).pop();
    });
    return _GroupProxyGrid(groupName: groupName);
  }
}

class _GroupProxyGrid extends ConsumerWidget {
  final String groupName;

  const _GroupProxyGrid({required this.groupName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(
      groupsProvider.select((groups) => groups.getGroup(groupName)),
    );
    final proxies = ref.watch(sortedGroupProxiesProvider('', groupName)) ?? [];
    final (cardType, layout) = ref.watch(
      proxiesStyleSettingProvider.select(
        (state) => (state.cardType, state.layout),
      ),
    );
    if (group == null || proxies.isEmpty) {
      return Center(child: NullStatus(label: appLocalizations.noData));
    }
    return LayoutBuilder(
      builder: (_, constraints) => GridView.builder(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: math.max(
            1,
            utils.getProxiesColumns(constraints.maxWidth, layout),
          ),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: getItemHeight(cardType),
        ),
        itemCount: proxies.length,
        itemBuilder: (_, index) => ProxyCard(
          key: ValueKey(proxies[index].name),
          testUrl: group.testUrl,
          groupType: group.type,
          type: cardType,
          proxy: proxies[index],
          groupName: group.name,
        ),
      ),
    );
  }
}

/// T301 (user 2026-11-25, supersedes the T300 Earth–Moon look as
/// "not tech-feeling enough"): the update button as a zodiac
/// astrolabe wheel, after the user's reference of a golden zodiac
/// star-disc — an outer ring divided into twelve sign sectors with
/// their glyphs and gem dots on the rim, an inner eight-point
/// compass star, drawn in the active color scheme's metal tones so
/// it belongs to the 星辰大海 interface in every theme. While
/// [updating] the glyph ring turns one way and the star counter-
/// turns, like an instrument at work; when the update ends both
/// finish their current revolution and park. [dimmed] renders the
/// wheel at disabled strength.
class ZodiacWheelUpdateIcon extends StatefulWidget {
  final bool updating;
  final bool dimmed;

  const ZodiacWheelUpdateIcon({
    super.key,
    required this.updating,
    this.dimmed = false,
  });

  @override
  State<ZodiacWheelUpdateIcon> createState() => _ZodiacWheelUpdateIconState();
}

class _ZodiacWheelUpdateIconState extends State<ZodiacWheelUpdateIcon>
    with TickerProviderStateMixin {
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 9000),
  );
  late final AnimationController _star = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  /// Batch D: under reduced motion the ring and star
  /// never turn — the wheel parks at phase zero and
  /// the surrounding status text carries the update
  /// news, as the helm wheel already does.
  void _syncMotion() {
    if (context.reducedMotion) {
      _ring.stop();
      _star.stop();
      _ring.value = 0;
      _star.value = 0;
    } else if (widget.updating) {
      if (!_ring.isAnimating) _ring.repeat();
      if (!_star.isAnimating) _star.repeat();
    }
  }

  @override
  void didUpdateWidget(ZodiacWheelUpdateIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.updating == oldWidget.updating) return;
    if (widget.updating) {
      _syncMotion();
    } else if (context.reducedMotion) {
      _syncMotion();
    } else {
      // Finish the current revolution on both layers, then park.
      for (final (controller, periodMs) in [(_ring, 9000), (_star, 6000)]) {
        final remaining = (1 - controller.value) * periodMs;
        controller
            .animateTo(1, duration: Duration(milliseconds: remaining.round()))
            .whenComplete(() {
              if (mounted && !widget.updating) controller.value = 0;
            });
      }
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    _star.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return AnimatedBuilder(
      animation: Listenable.merge([_ring, _star]),
      builder: (_, _) => CustomPaint(
        size: const Size.square(26),
        painter: _ZodiacWheelPainter(
          ringAngle: _ring.value * 2 * math.pi,
          starAngle: -_star.value * 2 * math.pi,
          deep: colorScheme.primary,
          light: colorScheme.secondary,
          dimmed: widget.dimmed,
        ),
      ),
    );
  }
}

/// The twelve signs in zodiac order, one per wheel sector
/// (ids as in zodiac_themes_data; the figures themselves
/// are [ZodiacGlyphs]' vector paths, T549 B2).
const List<String> _zodiacSignIds = [
  'aries',
  'taurus',
  'gemini',
  'cancer',
  'leo',
  'virgo',
  'libra',
  'scorpio',
  'sagittarius',
  'capricorn',
  'aquarius',
  'pisces',
];

class _ZodiacWheelPainter extends CustomPainter {
  final double ringAngle;
  final double starAngle;
  final Color deep;
  final Color light;
  final bool dimmed;

  const _ZodiacWheelPainter({
    required this.ringAngle,
    required this.starAngle,
    required this.deep,
    required this.light,
    required this.dimmed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fade = dimmed ? 0.38 : 1.0;
    final center = Offset(size.width / 2, size.height / 2);
    const rimRadius = 12.3;
    const bandInner = 8.7;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // --- Glyph ring (rotates) ---
    canvas.save();
    canvas.rotate(ringAngle);
    canvas.drawCircle(
      Offset.zero,
      rimRadius,
      Paint()
        ..color = deep.withValues(alpha: 0.85 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      Offset.zero,
      bandInner,
      Paint()
        ..color = deep.withValues(alpha: 0.7 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    final dividerPaint = Paint()
      ..color = deep.withValues(alpha: 0.55 * fade)
      ..strokeWidth = 0.7;
    for (var i = 0; i < 12; i++) {
      final a = (i * 30 + 15) * math.pi / 180;
      canvas.drawLine(
        Offset(math.cos(a), math.sin(a)) * bandInner,
        Offset(math.cos(a), math.sin(a)) * rimRadius,
        dividerPaint,
      );
      // Gem dot seated on the rim at each divider.
      canvas.drawCircle(
        Offset(math.cos(a), math.sin(a)) * rimRadius,
        0.55,
        Paint()..color = light.withValues(alpha: 0.9 * fade),
      );
    }
    for (var i = 0; i < 12; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 6);
      canvas.translate(0, -10.5);
      // T549 B2: the wheel's glyphs are the same vector
      // line work as the home chips ([ZodiacGlyphs]),
      // not text — the TextPainter version inherited
      // whichever symbol font the platform offered, so
      // the wheel's figures changed with the OS.
      const glyphBox = Rect.fromLTWH(-1.7, -1.7, 3.4, 3.4);
      canvas.drawPath(
        ZodiacGlyphs.pathFor(_zodiacSignIds[i], glyphBox),
        Paint()
          ..color = deep.withValues(alpha: 0.9 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = ZodiacGlyphs.strokeWidthFor(glyphBox)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }
    canvas.restore();

    // --- Inner machinery ring + compass star (counter-rotates) ---
    canvas.save();
    canvas.rotate(starAngle);
    canvas.drawCircle(
      Offset.zero,
      5.6,
      Paint()
        ..color = deep.withValues(alpha: 0.5 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawCircle(
        Offset(math.cos(a), math.sin(a)) * 5.6,
        0.4,
        Paint()..color = deep.withValues(alpha: 0.5 * fade),
      );
    }
    final star = Path();
    for (var k = 0; k < 16; k++) {
      final a = k * math.pi / 8;
      final r = k.isOdd ? 1.75 : (k % 4 == 0 ? 4.9 : 3.6);
      final point = Offset(math.cos(a), math.sin(a)) * r;
      if (k == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    star.close();
    canvas.drawPath(
      star,
      Paint()
        ..shader = LinearGradient(
          colors: [
            light.withValues(alpha: fade),
            deep.withValues(alpha: fade),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTWH(-5, -5, 10, 10)),
    );
    canvas.drawPath(
      star,
      Paint()
        ..color = deep.withValues(alpha: 0.65 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );
    canvas.drawCircle(
      Offset.zero,
      1.2,
      Paint()..color = light.withValues(alpha: fade),
    );
    canvas.drawCircle(
      Offset.zero,
      0.55,
      Paint()..color = deep.withValues(alpha: fade),
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(_ZodiacWheelPainter oldDelegate) =>
      ringAngle != oldDelegate.ringAngle ||
      starAngle != oldDelegate.starAngle ||
      deep != oldDelegate.deep ||
      light != oldDelegate.light ||
      dimmed != oldDelegate.dimmed;
}

/// Subscription usage segment bar, shared with the profile switch
/// sheet's items.
class UsageSegmentBar extends StatelessWidget {
  final List<double> segments;
  final double height;

  const UsageSegmentBar({
    super.key,
    required this.segments,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (index, segment) in segments.indexed) ...[
          if (index > 0) const SizedBox(width: 3),
          Expanded(
            child: _UsageBar(value: segment, height: height),
          ),
        ],
      ],
    );
  }
}

class _UsageBar extends StatelessWidget {
  final double value;
  final double height;

  const _UsageBar({required this.value, required this.height});

  // Lucian UX/UI Prompt #299 · MIT License — the spec's warning
  // orange and limit red for a usage meter nearing its cap.
  static const warningColor = Color(0xFFF59E0B);
  static const criticalColor = Color(0xFFE11D48);

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    final radius = BorderRadius.circular(height / 2);
    final level = usageWarningLevel(value);
    final targetColor = switch (level) {
      UsageWarningLevel.normal => primary,
      UsageWarningLevel.warning => warningColor,
      UsageWarningLevel.critical => criticalColor,
    };
    // Spec motion: the fill grows over 600ms on
    // cubic-bezier(.3,1,.4,1) and its colour cross-fades over
    // 400ms when a threshold is crossed.
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        height: height,
        alignment: Alignment.centerLeft,
        color: primary.withValues(alpha: 0.15),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: value),
          duration: const Duration(milliseconds: 600),
          curve: const Cubic(0.3, 1, 0.4, 1),
          builder: (context, animatedValue, _) {
            return TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: targetColor),
              duration: const Duration(milliseconds: 400),
              builder: (context, animatedColor, _) {
                return FractionallySizedBox(
                  widthFactor: animatedValue.clamp(0.0, 1.0),
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: animatedColor ?? targetColor,
                      borderRadius: radius,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Today's total traffic (bytes) over the same stats query the
/// traffic-stats page runs for its current-day range. Null when
/// nothing is recorded for today or the core cannot answer:
/// readers show a dash instead of inventing a number. (T337:
/// shared by the today-traffic tile; it lived inside the hero
/// while the hero carried the readouts.)
///
/// T366: this must not gate on the statistics feature switch.
/// The core collector records day totals regardless of the
/// switch (its setting copy promises 关闭后只记总量); the
/// switch gates only the per-host detail breakdown. Gating
/// here made the readout a permanent dash for everyone who
/// never opened the statistics page.
/// T649: the day total with its down/up split — the
/// today-traffic tile's footnote reads the split
/// (↓down ↑up) under the total, as the approved
/// desktop sample seats it.
///
/// The readout re-queries on a timer while it is watched.
/// A one-shot fetch froze whatever the first homepage build
/// saw — typically 0.00 B fetched right at connect, before
/// any traffic was recorded — for the whole session, and
/// never rolled over at midnight. Each re-query also makes
/// the core sample live connections, so long-lived flows
/// land in the day total without waiting for them to close
/// or for the collector's flush tick.
/// Clock seam for [todayTrafficProvider] so tests can cross
/// midnight without waiting for it.
final todayTrafficClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Fetch seam for [todayTrafficProvider] so tests can script
/// the core's answers (first read 0, second read non-zero).
final todayTrafficFetcherProvider =
    Provider<
      Future<TrafficStatsResult> Function({
        required String start,
        required String end,
        required int top,
      })
    >(
      (ref) =>
          ({required start, required end, required top}) =>
              clashCore.getTrafficStats(start: start, end: end, top: top),
    );

final todayTrafficProvider =
    FutureProvider.autoDispose<
      ({int total, int down, int up, List<double> hourly})?
    >((ref) async {
      // Schedule the next read only after this one settles,
      // so a slow core answer can never stack up re-queries.
      //
      // Background gate: while the app is backgrounded
      // (backgroundMode — mobile pause/hidden and desktop
      // minimise/hide both land there) the 15s re-query
      // does not re-arm and an armed timer is cancelled, so
      // an unseen tile stops waking the core. Returning to
      // the foreground invalidates immediately instead of
      // waiting out a fresh interval. The foreground 15s
      // cadence itself is unchanged — it is what keeps the
      // readout from freezing at its first fetch.
      Timer? timer;
      var fetchSettled = false;
      var refreshOwedOnSettle = false;
      void scheduleRefresh() {
        // The fetch can settle after disposal; a timer
        // armed then would never be cancelled.
        if (!ref.mounted) return;
        fetchSettled = true;
        if (globalState.backgroundMode.value) return;
        if (refreshOwedOnSettle) {
          // The app returned to the foreground while this
          // fetch was in flight; its answer predates the
          // return, so re-read now instead of arming.
          refreshOwedOnSettle = false;
          ref.invalidateSelf();
          return;
        }
        timer?.cancel();
        timer = Timer(const Duration(seconds: 15), () {
          // Fired in the same moment as backgrounding: the
          // resume listener below owes the refresh instead.
          if (globalState.backgroundMode.value) return;
          ref.invalidateSelf();
        });
      }

      void onBackgroundModeChanged() {
        if (globalState.backgroundMode.value) {
          timer?.cancel();
          timer = null;
          return;
        }
        // Back in the foreground: refresh now. A fetch
        // still in flight is left to settle, and owes an
        // immediate re-read when it does.
        if (!ref.mounted) return;
        if (fetchSettled) {
          ref.invalidateSelf();
        } else {
          refreshOwedOnSettle = true;
        }
      }

      globalState.backgroundMode.addListener(onBackgroundModeChanged);
      ref.onDispose(() {
        timer?.cancel();
        globalState.backgroundMode.removeListener(onBackgroundModeChanged);
      });

      final now = ref.read(todayTrafficClockProvider)();
      String two(int value) => value.toString().padLeft(2, '0');
      final day = '${now.year}-${two(now.month)}-${two(now.day)}';
      try {
        // Only the totals and the hourly series are read
        // here; top: 1 keeps the core from building the
        // full per-host breakdown for a homepage tile.
        final result = await ref.read(todayTrafficFetcherProvider)(
          start: day,
          end: day,
          top: 1,
        );
        scheduleRefresh();
        return (
          total: result.total,
          down: result.down,
          up: result.up,
          // The desktop trend card's hourly totals ride the
          // same query — no second fetch, no invented curve.
          hourly: [
            for (final point in result.series)
              (point.up + point.down).toDouble(),
          ],
        );
      } catch (_) {
        // Core not up yet (first build can race core init):
        // show the dash and retry on the same cadence
        // instead of pinning the dash for the session.
        scheduleRefresh();
        return null;
      }
    });

class MiniReadout extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;

  const MiniReadout({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          // T492: tile values are readouts — full display.
          value,
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: content,
    );
  }
}

/// The switch tile in the star-rail language (T342 dashboard
/// pass): the same glass card as every other tile on the page,
/// a text-only label line, then the status text and the switch.
/// It replaces the upstream Info-header switch cards (IPv6,
/// wakelock, sniffer / NTP override) — each tile keeps its own
/// tap behaviour (toggle, dialog or settings sheet) and its own
/// provider write; only the shell is shared.
class SwitchTileCard extends StatelessWidget {
  final String label;
  final String statusText;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTap;

  const SwitchTileCard({
    super.key,
    required this.label,
    required this.statusText,
    required this.value,
    required this.onChanged,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    return SizedBox(
      height: getWidgetHeight(context, 1),
      child: CommonCard(
        radius: commonCardRadius,
        onPressed: onTap,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Full-display rule: shrink elastically,
            // never ellipsise.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: context.textTheme.labelSmall?.copyWith(
                  color:
                      tokens?.textSecondary ??
                      context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      statusText,
                      maxLines: 1,
                      softWrap: false,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color:
                            tokens?.textPrimary ??
                            context.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                Switch(
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  value: value,
                  onChanged: onChanged,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
