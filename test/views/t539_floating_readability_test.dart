// T647 batch 7: report-only bench (prints/screenshots, no assertions).
// Tagged 'bench' and excluded from the required regression suite;
// run manually with: flutter test --tags bench <this file>
@Tags(['bench'])
library;

import 'dart:async';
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
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T539 — floating-layer readability bench.
///
/// Opens the production floating layers exactly as the app opens
/// them — showCommonDialog (AlertDialog on the app dialogTheme),
/// showSheet in desktop mode (ModalSideSheetRoute +
/// AdaptiveSheetScaffold) and in mobile mode (modal bottom sheet +
/// _ExpandableBottomSheet), the CommonPopupMenu surface, and
/// showDetentSheet — over the busiest page composition (the T542
/// profiles stack) and over a bright custom-background stand-in,
/// captures the frames, samples the painted layer interiors, and
/// checks the WCAG contrast of the ink colours those layers carry.
final _outDir = '${Directory.systemTemp.path}/t539_floating';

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

/// The bench theme: the zodiac scheme plus the floating-layer
/// themes copied from application.dart's _buildTheme (the T524
/// floating group) so the layers paint with production fills.
ThemeData _themeFor(Brightness brightness) {
  final def = resolveZodiacTheme('sagittarius');
  final variant = brightness == Brightness.dark ? def.dark : def.light;
  final colorScheme = variant.toColorScheme(brightness);
  final isLight = brightness == Brightness.light;
  return ThemeData(
    colorScheme: colorScheme,
    fontFamily: 'NotoSansSC',
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [
      ZodiacThemeExtension.of(def, brightness),
      StarRailTokens.forBrightness(brightness),
    ],
    dialogTheme: DialogThemeData(
      backgroundColor: PorcelainSurface.sheetFillFor(brightness),
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: isLight ? 0.3 : 0.6),
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(StarRailRadius.dialog),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.6 : 0.5,
          ),
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: PorcelainSurface.sheetFillFor(brightness),
      modalBarrierColor: isLight
          ? const Color(0x99000000)
          : const Color(0xCC000000),
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(StarRailRadius.sheet),
        ),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: PorcelainSurface.sheetFillFor(brightness),
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(StarRailRadius.menu)),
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

/// The busiest page composition (same stack as the T542 bench):
/// backdrop, the profiles list sheet (content tier), cards.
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

/// A bright custom-background stand-in: a light photo-like field
/// with dark print on it — the worst field a floating layer can
/// sit on when its barrier is thin or absent.
Widget _brightScene() {
  return SizedBox.expand(
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF7F3E8), Color(0xFFCFE4F7), Color(0xFFF3D9E8)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 9; i++) ...[
              Text(
                '自定义背景上的页面文字 ${'内容' * (i + 2)}',
                style: const TextStyle(color: Color(0xFF1A1A2E), fontSize: 17),
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Sample ink lines used inside every floating layer: title ink,
/// body ink, secondary ink, and the toLight secondary ink.
Widget _inkLines(BuildContext context) {
  final theme = Theme.of(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('版面设置标题', style: theme.textTheme.titleLarge),
      const SizedBox(height: 10),
      Text('正文一行，交代这个开关的作用。', style: theme.textTheme.bodyMedium),
      const SizedBox(height: 6),
      Text(
        '次要说明一行，补充细节。',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        '再次要说明一行，经 toLight 衰减。',
        style: theme.textTheme.bodySmall
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant)
            .toLight,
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

  Future<({ByteData raw, int width})> capture(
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
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_outDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      raw = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      width = image.width;
    });
    return (raw: raw, width: width);
  }

  void reportInks(String tag, ColorScheme scheme, Color bg) {
    final inkPrimary = scheme.onSurface;
    final inkSecondary = scheme.onSurfaceVariant;
    Color lightened(Color ink) => Color.alphaBlend(ink.withValues(alpha: 0.8), bg);
    final report = StringBuffer()
      ..writeln('[$tag] bg=${_hex(bg)}')
      ..writeln(
        '  primary=${contrastRatio(inkPrimary, bg).toStringAsFixed(2)} '
        'secondary=${contrastRatio(inkSecondary, bg).toStringAsFixed(2)} '
        'secondaryLight=${contrastRatio(lightened(inkSecondary), bg).toStringAsFixed(2)}',
      );
    // ignore: avoid_print
    print(report.toString());
  }

  Widget appShell({
    required Brightness brightness,
    required bool desktop,
    required Widget under,
    required GlobalKey boundaryKey,
  }) {
    // The capture boundary wraps the whole app: pushed routes live
    // in the Navigator overlay, above `home`, so a boundary inside
    // home would capture the page alone and miss the layers.
    return RepaintBoundary(
      key: boundaryKey,
      child: ProviderScope(
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: _themeFor(brightness),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                globalState.measure = Measure.of(context, 1);
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(desktop ? 1.0 : 1.4),
                  ),
                  child: under,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  for (final brightness in Brightness.values) {
    for (final bright in [false, true]) {
      final tag =
          '${brightness.name}${bright ? '-brightbg' : ''}-desktop';
      testWidgets('dialog over page ($tag)', (tester) async {
        await _loadFonts(tester);
        const size = Size(1500, 950);
        _seedGlobalState(brightness, size: size);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          appShell(
            brightness: brightness,
            desktop: true,
            under: bright ? _brightScene() : _profilesScene(brightness, desktop: true),
            boundaryKey: key,
          ),
        );
        await tester.pumpAndSettle();
        unawaited(
          globalState.showCommonDialog(
            child: AlertDialog(
              title: const Text('版面设置标题'),
              content: Builder(builder: _inkLines),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final shot = await capture(tester, key, 'dialog-$tag');
        // The AlertDialog box spans the inset area; the painted
        // panel is the Material inside it.
        final panelRect = tester.getRect(
          find
              .descendant(
                of: find.byType(AlertDialog),
                matching: find.byType(Material),
              )
              .first,
        );
        final bg = _samplePatch(
          shot.raw,
          shot.width,
          (panelRect.right - 26).toInt(),
          (panelRect.bottom - 26).toInt(),
        );
        reportInks('dialog-$tag', _themeFor(brightness).colorScheme, bg);
      });

      testWidgets('side sheet over page ($tag)', (tester) async {
        await _loadFonts(tester);
        const size = Size(1500, 950);
        _seedGlobalState(brightness, size: size);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          appShell(
            brightness: brightness,
            desktop: true,
            under: bright ? _brightScene() : _profilesScene(brightness, desktop: true),
            boundaryKey: key,
          ),
        );
        await tester.pumpAndSettle();
        final navContext = globalState.navigatorKey.currentContext!;
        unawaited(
          showSheet(
            context: navContext,
            builder: (context, type) => AdaptiveSheetScaffold(
              type: type,
              title: '版面设置',
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Builder(builder: _inkLines),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final shot = await capture(tester, key, 'sidesheet-$tag');
        final sheetRect = tester.getRect(find.byType(AdaptiveSheetScaffold));
        final bg = _samplePatch(
          shot.raw,
          shot.width,
          (sheetRect.right - 24).toInt(),
          (sheetRect.bottom - 60).toInt(),
        );
        reportInks('sidesheet-$tag', _themeFor(brightness).colorScheme, bg);
      });
    }

    final mtag = '${brightness.name}-phone';
    testWidgets('bottom sheet over page ($mtag)', (tester) async {
      await _loadFonts(tester);
      const size = Size(400, 900);
      _seedGlobalState(brightness, size: size);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        appShell(
          brightness: brightness,
          desktop: false,
          under: _profilesScene(brightness, desktop: false),
          boundaryKey: key,
        ),
      );
      await tester.pumpAndSettle();
      final navContext = globalState.navigatorKey.currentContext!;
      unawaited(
        showSheet(
          context: navContext,
          builder: (context, type) => AdaptiveSheetScaffold(
            type: type,
            title: '版面设置',
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Builder(builder: _inkLines),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shot = await capture(tester, key, 'bottomsheet-$mtag');
      // The sheet's painted ground is its BackdropFilter layer (the
      // sheet stops above the floating bar's reserve line, so the
      // scaffold box's bottom is not inside the sheet).
      final groundRect = tester.getRect(
        find
            .descendant(
              of: find.byType(AdaptiveSheetScaffold),
              matching: find.byType(BackdropFilter),
            )
            .first,
      );
      final bg = _samplePatch(
        shot.raw,
        shot.width,
        (groundRect.center.dx).toInt(),
        (groundRect.bottom - 30).toInt(),
      );
      reportInks('bottomsheet-$mtag', _themeFor(brightness).colorScheme, bg);
    });

    testWidgets('popup menu over page ($mtag)', (tester) async {
      await _loadFonts(tester);
      const size = Size(400, 900);
      _seedGlobalState(brightness, size: size);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        appShell(
          brightness: brightness,
          desktop: false,
          under: Stack(
            fit: StackFit.expand,
            children: [
              _profilesScene(brightness, desktop: false),
              Positioned(
                top: 120,
                right: 24,
                child: Builder(
                  builder: (context) => CommonPopupMenu.surface(
                    context,
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Builder(builder: _inkLines),
                    ),
                  ),
                ),
              ),
            ],
          ),
          boundaryKey: key,
        ),
      );
      await tester.pumpAndSettle();
      final shot = await capture(tester, key, 'popupmenu-$mtag');
      final menuFinder = find.byWidgetPredicate(
        (w) => w is Material && w.elevation == 8,
      );
      final menuRect = tester.getRect(menuFinder.first);
      final bg = _samplePatch(
        shot.raw,
        shot.width,
        (menuRect.right - 16).toInt(),
        (menuRect.bottom - 16).toInt(),
      );
      reportInks('popupmenu-$mtag', _themeFor(brightness).colorScheme, bg);
    });

    testWidgets('detent sheet over page ($mtag)', (tester) async {
      await _loadFonts(tester);
      const size = Size(400, 900);
      _seedGlobalState(brightness, size: size);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        appShell(
          brightness: brightness,
          desktop: false,
          under: _profilesScene(brightness, desktop: false),
          boundaryKey: key,
        ),
      );
      await tester.pumpAndSettle();
      final navContext = globalState.navigatorKey.currentContext!;
      unawaited(
        showDetentSheet(
          context: navContext,
          header: const Padding(
            padding: EdgeInsets.all(12),
            child: Text('订阅信息'),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Builder(builder: _inkLines),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shot = await capture(tester, key, 'detent-$mtag');
      final sheetRect = tester.getRect(find.byType(DetentSheet));
      final bg = _samplePatch(
        shot.raw,
        shot.width,
        (sheetRect.center.dx).toInt(),
        (sheetRect.bottom - 40).toInt(),
      );
      reportInks('detent-$mtag', _themeFor(brightness).colorScheme, bg);
    });
  }
}
