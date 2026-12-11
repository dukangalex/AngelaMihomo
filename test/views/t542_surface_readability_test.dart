// T647 batch 7: report-only bench (prints/screenshots, no assertions).
// Tagged 'bench' and excluded from the required regression suite;
// run manually with: flutter test --tags bench <this file>
@Tags(['bench'])
library;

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

/// T542 — page-surface readability bench.
///
/// Renders the profiles （星图） surface stack exactly as production
/// composes it — ZodiacBackdrop, the profiles list sheet (one
/// PorcelainSurface content-tier fill), then CommonCard items (a
/// second content-tier fill; the current profile's chart card adds
/// the selected primary blend and the marker wash) — captures the
/// frames, samples the painted card interiors, and checks the
/// WCAG contrast of the ink colours the surfaces actually carry
/// against those painted interiors.
final _outDir = '${Directory.systemTemp.path}/t542_surface';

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
    // Mirrors the app theme's outlined-button theme
    // (application.dart, T539+T542 独立件③).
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

/// Mean colour of a 9x9 patch centred at ([x], [y]) in raw RGBA bytes.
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

/// The profiles page composition: backdrop, sheet underlay, cards.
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
      // T539+T542: production dropped the list-sheet underlay —
      // the cards sit directly on the backdrop now (one fill).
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

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  setUp(() async {
    await AppLocalizations.load(const Locale('zh'));
    SharedPreferences.setMockInitialValues({});
  });

  for (final brightness in Brightness.values) {
    for (final desktop in [true, false]) {
      final tag = '${brightness.name}-${desktop ? 'desktop' : 'phone'}';
      testWidgets('profiles surface readability ($tag)', (tester) async {
        await _loadFonts(tester);
        final size = desktop ? const Size(1500, 950) : const Size(400, 900);
        _seedGlobalState(brightness, size: size);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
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

        // Capture + sample.
        late ByteData raw;
        late ui.Image image;
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 60));
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          image = await boundary.toImage(pixelRatio: 1.0);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$_outDir/profiles-$tag.png').writeAsBytesSync(
            png!.buffer.asUint8List(),
          );
          raw = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        });
        final w = image.width;
        final scheme = _themeFor(brightness).colorScheme;

        // Sample inside the actual widgets: the chart card's empty
        // top-right padding zone, a spine card's bottom padding
        // strip, the sheet-only separator gap, and the edit
        // OutlinedButton's interior.
        final items = find.byType(ProfileItem);
        final chartRect = tester.getRect(items.first);
        final spineRect = tester.getRect(items.at(1));
        final chartBg = _samplePatch(
          raw,
          w,
          (chartRect.right - 40).toInt(),
          (chartRect.top + 12).toInt(),
        );
        final spineBg = _samplePatch(
          raw,
          w,
          (spineRect.left + 26).toInt(),
          (spineRect.bottom - 7).toInt(),
        );
        final gapBg = _samplePatch(
          raw,
          w,
          (spineRect.left + spineRect.width / 2).toInt(),
          (spineRect.top - 7).toInt(),
        );
        final editBtn = find.widgetWithText(OutlinedButton, '编辑').first;
        Color? btnBg;
        if (editBtn.evaluate().isNotEmpty) {
          final r = tester.getRect(editBtn);
          btnBg = _samplePatch(
            raw,
            w,
            (r.left + 14).toInt(),
            (r.center.dy).toInt(),
          );
        }
        // Text-anchored backgrounds (T539+T542): the patch just
        // outside a real secondary line's glyphs — the local
        // background that text actually sits on. The corner
        // proxies above can land on the backdrop's glow core,
        // where no text ever sits; both reads are reported.
        int clampX(double v, Rect b) =>
            v.clamp(b.left + 6, b.right - 6).toInt();
        int clampY(double v, Rect b) =>
            v.clamp(b.top + 6, b.bottom - 6).toInt();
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
          if (spineRect.overlaps(r.inflate(2))) {
            spineTextBg = _samplePatch(
              raw,
              w,
              clampX(r.center.dx, spineRect),
              clampY(r.top - 7, spineRect),
            );
            break;
          }
        }

        final inkPrimary = scheme.onSurface;
        final inkSecondary = scheme.onSurfaceVariant;
        // toLight: the ink at 80% opacity composited over the bg.
        Color lightened(Color ink, Color bg) =>
            Color.alphaBlend(ink.withValues(alpha: 0.8), bg);
        final report = StringBuffer()
          ..writeln('[$tag] chartBg=${_hex(chartBg)} spineBg=${_hex(spineBg)} '
              'sheetOnly=${_hex(gapBg)} btnBg=${btnBg == null ? '-' : _hex(btnBg)}')
          ..writeln(
            '  primary-on-chart=${contrastRatio(inkPrimary, chartBg).toStringAsFixed(2)} '
            'primary-on-spine=${contrastRatio(inkPrimary, spineBg).toStringAsFixed(2)}',
          )
          ..writeln(
            '  secondary-on-chart=${contrastRatio(inkSecondary, chartBg).toStringAsFixed(2)} '
            'secondary-on-spine=${contrastRatio(inkSecondary, spineBg).toStringAsFixed(2)} '
            'secondaryLight-on-spine=${contrastRatio(lightened(inkSecondary, spineBg), spineBg).toStringAsFixed(2)} '
            'secondaryLight-on-chart=${contrastRatio(lightened(inkSecondary, chartBg), chartBg).toStringAsFixed(2)}',
          )
          ..writeln(
            '  buttonPrimary-on-chart=${contrastRatio(scheme.primary, chartBg).toStringAsFixed(2)} '
            'outline-on-chart=${contrastRatio(scheme.outline, chartBg).toStringAsFixed(2)} '
            'buttonInk-on-chart=${contrastRatio(scheme.onSurface, chartBg).toStringAsFixed(2)} '
            'buttonBorder-on-chart=${contrastRatio(scheme.onSurfaceVariant, chartBg).toStringAsFixed(2)}',
          )
          ..writeln(
            '  anchored: chartTextBg=${chartTextBg == null ? 'n/a' : _hex(chartTextBg)} '
            'secondary=${chartTextBg == null ? 'n/a' : contrastRatio(inkSecondary, chartTextBg).toStringAsFixed(2)} '
            'secondaryLight=${chartTextBg == null ? 'n/a' : contrastRatio(lightened(inkSecondary, chartTextBg), chartTextBg).toStringAsFixed(2)} '
            '| spineTextBg=${spineTextBg == null ? 'n/a' : _hex(spineTextBg)} '
            'secondary=${spineTextBg == null ? 'n/a' : contrastRatio(inkSecondary, spineTextBg).toStringAsFixed(2)} '
            'secondaryLight=${spineTextBg == null ? 'n/a' : contrastRatio(lightened(inkSecondary, spineTextBg), spineTextBg).toStringAsFixed(2)}',
          );
        // ignore: avoid_print
        print(report.toString());
      });
    }
  }
}
