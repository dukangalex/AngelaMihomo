import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/profiles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T543 — Apple-style surface follow-up bench.
///
/// Three things are measured on the profiles （星图） surface,
/// composed exactly as production composes it:
///
/// 1. The current profile's chart card on its new emphasis
///    (thick) tier: the secondary ink's contrast at the real
///    text anchor of the upgraded 「无用量统计」 line must clear
///    the 4.4 floor in every quadrant (dark/light ×
///    desktop/phone). The spine cards keep the content tier;
///    their upgraded bottom line is measured and printed (the
///    content tier's own cap, adjudicated in T539+T542, is
///    reported, not re-litigated here).
/// 2. The same scene under a simulated system high-contrast
///    request: content surfaces must thicken toward solid —
///    the sampled card backgrounds move toward the deep violet
///    (dark) / near-opaque porcelain (light) and the secondary
///    ink's contrast rises.
/// 3. The tertiary ink resolver (toLightFor): full strength
///    under high contrast, 80% otherwise.
///
/// Captures land in a scratch folder under the system temp dir
/// (same convention as the t539/t542 benches; never a hard-coded
/// developer-machine path, so CI runners can create it too).
final _outDir = '${Directory.systemTemp.path}/t543_apple_followup';

bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    final sym = await File(
      'test/fixtures/fonts/NotoSansSymbols-Regular.ttf',
    ).readAsBytes();
    await (FontLoader(
      'NotoSansSymbols',
    )..addFont(Future.value(ByteData.view(sym.buffer)))).load();
    final icons = await File(
      'test/fixtures/fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
}

ThemeData _themeFor(Brightness brightness) {
  final def = resolveZodiacTheme('sagittarius');
  final variant = brightness == Brightness.dark ? def.dark : def.light;
  final colorScheme = variant.toColorScheme(brightness);
  return ThemeData(
    colorScheme: colorScheme,
    fontFamily: 'NotoSansSC',
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [
      ZodiacThemeExtension.of(def, brightness),
      StarRailTokens.forBrightness(brightness),
    ],
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(colorScheme.onSurface),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return BorderSide(
              color: colorScheme.onSurface.withValues(alpha: 0.12),
            );
          }
          return BorderSide(color: colorScheme.onSurfaceVariant);
        }),
      ),
    ),
  );
}

void _seedGlobalState(Brightness brightness, {Size size = const Size(400, 900)}) {
  globalState.appState = AppState(
    brightness: brightness,
    version: 0,
    viewSize: size,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    groups: [
      Group(
        type: GroupType.Selector,
        name: '默认代理',
        now: 'node0-0',
        all: [
          for (var i = 0; i < 4; i++)
            Proxy(name: 'node0-$i', type: 'Shadowsocks'),
        ],
      ),
    ],
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    currentProfileId: 'sub',
    profiles: const [
      Profile(
        id: 'sub',
        label: 'sub',
        autoUpdateDuration: Duration(days: 1),
        unfoldSet: {'默认代理'},
      ),
    ],
    proxiesStyle: defaultProxiesStyle.copyWith(type: ProxiesType.list),
  );
}

double _luminance(Color c) {
  double lin(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
}

double contrastRatio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Color _samplePatch(ByteData data, int width, int x, int y) {
  var r = 0, g = 0, b = 0, n = 0;
  for (var dy = -4; dy <= 4; dy++) {
    for (var dx = -4; dx <= 4; dx++) {
      final i = ((y + dy) * width + (x + dx)) * 4;
      r += data.getUint8(i);
      g += data.getUint8(i + 1);
      b += data.getUint8(i + 2);
      n++;
    }
  }
  return Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
}

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

Profile _noUsageProfile() => Profile(
  id: 'sub',
  label: 'sub',
  url: 'https://example.com/sub',
  autoUpdateDuration: const Duration(days: 1),
  lastUpdateDate: DateTime.now().subtract(const Duration(hours: 10)),
);

Profile _usageProfile(String id, String label) => Profile(
  id: id,
  label: label,
  url: 'https://example.com/$id',
  autoUpdateDuration: const Duration(days: 1),
  lastUpdateDate: DateTime.now().subtract(const Duration(hours: 10)),
  subscriptionInfo: SubscriptionInfo(
    upload: 2 * 1024 * 1024 * 1024,
    download: 71 * 1024 * 1024 * 1024,
    total: 1024 * 1024 * 1024 * 1024,
    expire:
        DateTime.now().add(const Duration(days: 351)).millisecondsSinceEpoch ~/
        1000,
  ),
);

Widget _profilesScene(Brightness brightness, {required bool desktop}) {
  final current = _noUsageProfile();
  final items = <Widget>[
    ProfileItem(profile: current, groupValue: 'sub', onChanged: (_) {}),
    const SizedBox(height: 14),
    if (desktop)
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ProfileItem(
              profile: _usageProfile('k1', 'Mango Network SUB(1)'),
              groupValue: 'sub',
              onChanged: (_) {},
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ProfileItem(
              profile: _usageProfile('k2', 'Hneko云'),
              groupValue: 'sub',
              onChanged: (_) {},
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ProfileItem(
              profile: _noUsageProfile().copyWith(id: 'o1', label: 'outsub'),
              groupValue: 'sub',
              onChanged: (_) {},
            ),
          ),
        ],
      )
    else ...[
      ProfileItem(
        profile: _usageProfile('k1', 'Mango Network SUB(1)'),
        groupValue: 'sub',
        onChanged: (_) {},
      ),
      const SizedBox(height: 14),
      ProfileItem(
        profile: _noUsageProfile().copyWith(id: 'o1', label: 'outsub'),
        groupValue: 'sub',
        onChanged: (_) {},
      ),
    ],
  ];
  return Stack(
    fit: StackFit.expand,
    children: [
      const ZodiacBackdrop(),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: items,
        ),
      ),
    ],
  );
}

Future<({ByteData raw, int width})> _capture(
  WidgetTester tester,
  GlobalKey key,
  String name,
) async {
  late ByteData raw;
  late int width;
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    width = image.width;
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    raw = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  });
  return (raw: raw, width: width);
}

Future<void> _pumpScene(
  WidgetTester tester, {
  required Brightness brightness,
  required bool desktop,
  required bool highContrast,
  required GlobalKey key,
}) async {
  await _loadFonts(tester);
  final size = desktop ? const Size(1500, 950) : const Size(400, 900);
  _seedGlobalState(brightness, size: size);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: _themeFor(brightness),
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(desktop ? 1.0 : 1.4),
                    highContrast: highContrast,
                  ),
                  child: _profilesScene(brightness, desktop: desktop),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

({Color chartBg, Color? chartTextBg, Color? spineTextBg}) _measure(
  WidgetTester tester,
  ByteData raw,
  int w,
) {
  final items = find.byType(ProfileItem);
  final chartRect = tester.getRect(items.first);
  final chartBg = _samplePatch(
    raw,
    w,
    (chartRect.right - 40).toInt(),
    (chartRect.top + 12).toInt(),
  );
  int clampX(double v, Rect b) => v.clamp(b.left + 6, b.right - 6).toInt();
  int clampY(double v, Rect b) => v.clamp(b.top + 6, b.bottom - 6).toInt();
  Color? chartTextBg;
  final noUsage = find.text('无用量统计');
  if (noUsage.evaluate().isNotEmpty) {
    final r = tester.getRect(noUsage.first);
    chartTextBg = _samplePatch(
      raw,
      w,
      clampX(r.center.dx, chartRect),
      clampY(r.bottom + 7, chartRect),
    );
  }
  Color? spineTextBg;
  for (final e in find.text('10 小时前').evaluate()) {
    final r = tester.getRect(find.byWidget(e.widget));
    // The anchor may sit in any spine card (on desktop the
    // no-usage spine is the third item, not the second) — but
    // never the chart card itself, whose own bottom line
    // carries the same reading.
    for (final item in items.evaluate().skip(1)) {
      final itemRect = tester.getRect(find.byWidget(item.widget));
      if (itemRect.overlaps(r.inflate(2))) {
        spineTextBg = _samplePatch(
          raw,
          w,
          clampX(r.center.dx, itemRect),
          clampY(r.top - 7, itemRect),
        );
        break;
      }
    }
    if (spineTextBg != null) break;
  }
  return (chartBg: chartBg, chartTextBg: chartTextBg, spineTextBg: spineTextBg);
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  setUp(() async {
    await AppLocalizations.load(const Locale('zh'));
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('slot ink probe (what the upgraded points land on)', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final theme = _themeFor(brightness);
      final tt = theme.textTheme;
      final scheme = theme.colorScheme;
      String slot(String name, Color? c) =>
          '$name=${c == null ? 'null' : _hex(c)}';
      // ignore: avoid_print
      print(
        '[probe-${brightness.name}] onSurface=${_hex(scheme.onSurface)} '
        'onSurfaceVariant=${_hex(scheme.onSurfaceVariant)} | '
        '${slot('bodyLarge', tt.bodyLarge?.color)} '
        '${slot('bodyMedium', tt.bodyMedium?.color)} '
        '${slot('bodySmall', tt.bodySmall?.color)} '
        '${slot('labelLarge', tt.labelLarge?.color)} '
        '${slot('labelMedium', tt.labelMedium?.color)} '
        '${slot('labelSmall', tt.labelSmall?.color)}',
      );
    }
  });

  for (final brightness in Brightness.values) {
    for (final desktop in [true, false]) {
      final tag = '${brightness.name}-${desktop ? 'desktop' : 'phone'}';
      testWidgets('current card emphasis tier ($tag)', (tester) async {
        final key = GlobalKey();
        await _pumpScene(
          tester,
          brightness: brightness,
          desktop: desktop,
          highContrast: false,
          key: key,
        );
        final cap = await _capture(tester, key, 'profiles-$tag');
        final m = _measure(tester, cap.raw, cap.width);
        final scheme = _themeFor(brightness).colorScheme;
        final inkPrimary = scheme.onSurface;
        final inkSecondary = scheme.onSurfaceVariant;
        // ignore: avoid_print
        print(
          '[$tag] chartBg=${_hex(m.chartBg)} '
          'chartTextBg=${m.chartTextBg == null ? 'n/a' : _hex(m.chartTextBg!)} '
          'spineTextBg=${m.spineTextBg == null ? 'n/a' : _hex(m.spineTextBg!)}',
        );
        // ignore: avoid_print
        print(
          '[$tag] current-card anchored: primary='
          '${m.chartTextBg == null ? 'n/a' : contrastRatio(inkPrimary, m.chartTextBg!).toStringAsFixed(2)} '
          'secondary='
          '${m.chartTextBg == null ? 'n/a' : contrastRatio(inkSecondary, m.chartTextBg!).toStringAsFixed(2)} '
          '| spine anchored secondary='
          '${m.spineTextBg == null ? 'n/a' : contrastRatio(inkSecondary, m.spineTextBg!).toStringAsFixed(2)} '
          'spine anchored rendered (slot ink)='
          '${m.spineTextBg == null ? 'n/a' : contrastRatio(inkPrimary, m.spineTextBg!).toStringAsFixed(2)}',
        );
        // The current card's upgraded secondary line must clear
        // the floor in every quadrant — that is item 2's point.
        expect(m.chartTextBg, isNotNull);
        expect(
          contrastRatio(inkSecondary, m.chartTextBg!),
          greaterThanOrEqualTo(4.4),
          reason: 'current-card secondary ink must pass on the thick tier',
        );
        expect(
          contrastRatio(inkPrimary, m.chartTextBg!),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  }

  for (final brightness in Brightness.values) {
    final tag = '${brightness.name}-desktop-hc';
    testWidgets('high-contrast linkage ($tag)', (tester) async {
      final key = GlobalKey();
      await _pumpScene(
        tester,
        brightness: brightness,
        desktop: true,
        highContrast: true,
        key: key,
      );
      final cap = await _capture(tester, key, 'profiles-$tag');
      final m = _measure(tester, cap.raw, cap.width);
      final scheme = _themeFor(brightness).colorScheme;
      final inkSecondary = scheme.onSurfaceVariant;
      // ignore: avoid_print
      print(
        '[$tag] chartBg=${_hex(m.chartBg)} '
        'chartTextBg=${m.chartTextBg == null ? 'n/a' : _hex(m.chartTextBg!)} '
        'secondary-on-anchor='
        '${m.chartTextBg == null ? 'n/a' : contrastRatio(inkSecondary, m.chartTextBg!).toStringAsFixed(2)} '
        'secondary-on-chartBg=${contrastRatio(inkSecondary, m.chartBg).toStringAsFixed(2)} '
        'spineTextBg=${m.spineTextBg == null ? 'n/a' : _hex(m.spineTextBg!)} '
        'spine-secondary='
        '${m.spineTextBg == null ? 'n/a' : contrastRatio(inkSecondary, m.spineTextBg!).toStringAsFixed(2)}',
      );
      expect(m.chartTextBg, isNotNull);
      expect(
        contrastRatio(inkSecondary, m.chartTextBg!),
        greaterThanOrEqualTo(4.4),
      );
    });
  }

  testWidgets('toLightFor resolves full-strength under high contrast', (
    tester,
  ) async {
    const base = TextStyle(color: Color(0xFFA79FD1), fontSize: 12);
    Future<Color?> resolve(bool hc) async {
      late BuildContext captured;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(highContrast: hc),
            child: Builder(
              builder: (context) {
                captured = context;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return base.toLightFor(captured).color;
    }

    final normal = await resolve(false);
    final boosted = await resolve(true);
    expect(normal, const Color(0xFFA79FD1).withValues(alpha: 0.8));
    expect(boosted, const Color(0xFFA79FD1));
  });
}
