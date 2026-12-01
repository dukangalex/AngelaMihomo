import 'dart:io';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/root_mode_setting.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T459 (user, on-device, root2): the root guide pages'
/// section headers were near-black on the dark ground —
/// root_mode_setting.dart imports flutter/material, whose
/// Theme.of resolves to the fallback LIGHT theme in this
/// app (the app runs on the material_ui fork's Theme), so
/// the title style carried the light theme's near-black
/// text colour. The fix pins the header colour to the app
/// theme's onSurface (read through the common extension,
/// which resolves the fork's theme). These tests pin, in
/// both brightnesses and under the app's real theme
/// construction (zodiac variant scheme + extensions):
/// every section header renders in onSurface, and both
/// header and body clear WCAG AA contrast (4.5) against
/// the page ground (the variant's backgroundBase).
bool _fontLoaded = false;

Future<void> _loadRealFont(WidgetTester tester) async {
  if (_fontLoaded) return;
  _fontLoaded = true;
  await tester.runAsync(() async {
    final bytes = await File(
      'assets/fonts/NotoSansSC-Regular.ttf',
    ).readAsBytes();
    final loader = FontLoader('NotoSansSC')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });
}

double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Future<void> _pumpGuide(
  WidgetTester tester, {
  required Brightness brightness,
}) async {
  await _loadRealFont(tester);
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  final zodiac = resolveZodiacTheme('sagittarius');
  final variant = zodiac.variantFor(brightness);
  final ext = ZodiacThemeExtension.of(zodiac, brightness);
  final scheme = variant.toColorScheme(brightness);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: const [AppLocalizations.delegate],
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: scheme,
          fontFamily: 'NotoSansSC',
          scaffoldBackgroundColor: variant.backgroundBase,
          extensions: [ext, StarRailTokens.forBrightness(brightness)],
        ),
        home: Builder(
          builder: (context) {
            globalState.theme = CommonTheme.of(context, 1);
            globalState.measure = Measure.of(context, 1);
            return const RootModeGuidePage(topic: RootGuideTopic.zygisk);
          },
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(411, 914),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('说明页标题随主题走且对比达标 (${brightness.name})', (tester) async {
      await _pumpGuide(tester, brightness: brightness);
      final zodiac = resolveZodiacTheme('sagittarius');
      final variant = zodiac.variantFor(brightness);
      final scheme = variant.toColorScheme(brightness);
      final ground = variant.backgroundBase;

      final headers = [
        appLocalizations.rootGuidePrereq,
        appLocalizations.rootGuideSteps,
        appLocalizations.rootGuideScenes,
        appLocalizations.rootGuideTroubles,
        appLocalizations.rootGuideNotes,
      ];
      for (final header in headers) {
        final finder = find.text(header);
        expect(finder, findsOneWidget, reason: header);
        final widget = tester.widget<Text>(finder);
        // The pinned colour: the app theme's onSurface, in
        // both brightnesses — never the fallback theme's
        // near-black.
        expect(widget.style?.color, scheme.onSurface, reason: header);
        final ratio = _contrast(scheme.onSurface, ground);
        debugPrint(
          'T459 ${brightness.name} header "$header" contrast='
          '${ratio.toStringAsFixed(2)}',
        );
        expect(ratio, greaterThanOrEqualTo(4.5), reason: header);
      }

      // Body text keeps its ambient colour; record its
      // contrast against the same ground. The page's
      // SelectableText is flutter/material's while this test
      // imports the fork — so locate the body by its text and
      // read the effective colour off its RenderParagraph
      // (rendering is shared by both packages).
      final bodyFinder = find.text(RootGuideTopic.zygisk.prereq);
      expect(bodyFinder, findsOneWidget);
      Element? richElement;
      void visit(Element element) {
        if (richElement != null) return;
        final type = element.widget.runtimeType.toString();
        if (type == 'RichText' || type == 'EditableText') {
          richElement = element;
          return;
        }
        element.visitChildElements(visit);
      }

      visit(tester.element(bodyFinder));
      expect(richElement, isNotNull);
      // Dynamic on purpose: the text widget here is the other
      // package's class (SelectableText over EditableText);
      // only its effective style matters.
      final dynamic richWidget = richElement!.widget;
      Color? bodyColor = richWidget.style?.color as Color?;
      if (bodyColor == null && richWidget.text != null) {
        bodyColor = richWidget.text.style?.color as Color?;
      }
      if (bodyColor == null && richWidget.text != null) {
        void scan(dynamic span) {
          if (bodyColor != null || span == null) return;
          bodyColor = span.style?.color as Color?;
          final children = span.children;
          if (children != null) {
            for (final child in children as List) {
              scan(child);
            }
          }
        }

        scan(richWidget.text);
      }
      bodyColor ??= DefaultTextStyle.of(richElement!).style.color;
      expect(bodyColor, isNotNull);
      final bodyRatio = _contrast(bodyColor!, ground);
      debugPrint(
        'T459 ${brightness.name} body contrast='
        '${bodyRatio.toStringAsFixed(2)} color=$bodyColor',
      );
      expect(bodyRatio, greaterThanOrEqualTo(4.5));
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(RootModeGuidePage),
        matchesGoldenFile('goldens/t459_guide_${brightness.name}.png'),
      );
    });
  }
}
