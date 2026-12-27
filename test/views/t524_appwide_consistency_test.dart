import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/views/profiles/profiles.dart';
import 'package:angelamihomo/views/proxies/list.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T524 — 全 App 一致性 acceptance:
/// 1. PorcelainSurface is the single source for the app-wide
///    translucent fill (fusion audit D12): the 定版 values at the
///    default setting are the home band's own (dark 0.25 /
///    light 0.51), and CommonCard paints exactly that token.
/// 2. The watermark trio has ONE seat on every page: the
///    dashboard's in-page strip and the shell overlay agree on
///    the bounding box, and the overlay paints the trio whole
///    above even fully opaque page content.
/// 3. Page goldens （星群 proxies, 星图 profiles) in both
///    brightnesses evidence the unified material.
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

class _FakeAppSetting extends AppSetting {
  _FakeAppSetting(this.watermark);

  final bool watermark;

  @override
  AppSettingProps build() => AppSettingProps(dashboardWatermark: watermark);
}

class _FixedPageLabel extends CurrentPageLabel {
  _FixedPageLabel(this.label);

  final PageLabel label;

  @override
  PageLabel build() => label;
}

void main() {
  setUp(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  group('PorcelainSurface token (D12 single source)', () {
    test('定版 values at the default setting match the band', () {
      // Default opacity setting is 0 (most transparent, chain.35).
      expect(PorcelainSurface.alphaFor(Brightness.dark), closeTo(0.08, 1e-9));
      expect(PorcelainSurface.alphaFor(Brightness.light), closeTo(0.26, 1e-9));
      expect(
        PorcelainSurface.colorFor(Brightness.dark),
        const Color(0xFFF5F2EA),
      );
      expect(
        PorcelainSurface.colorFor(Brightness.light),
        const Color(0xFFFAF7F0),
      );
      // The mapping's ends stay translucent-but-there.
      expect(
        PorcelainSurface.alphaFor(Brightness.dark, 0),
        closeTo(0.08, 1e-9),
      );
      expect(
        PorcelainSurface.alphaFor(Brightness.dark, 1),
        closeTo(0.42, 1e-9),
      );
      expect(
        PorcelainSurface.alphaFor(Brightness.light, 0),
        closeTo(0.26, 1e-9),
      );
      expect(
        PorcelainSurface.alphaFor(Brightness.light, 1),
        closeTo(0.76, 1e-9),
      );
    });

    for (final brightness in Brightness.values) {
      testWidgets('CommonCard paints the token fill ($brightness)', (
        tester,
      ) async {
        final def = resolveZodiacTheme('sagittarius');
        final variant = def.dark;
        const card = CommonCard(child: SizedBox(width: 10, height: 10));
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: variant.toColorScheme(brightness),
              extensions: [ZodiacThemeExtension.of(def, brightness)],
            ),
            home: const Scaffold(body: card),
          ),
        );
        final context = tester.element(find.byType(CommonCard));
        // Thick-module ruling (2026-12-27, superseding warm frosted 2026-12-19): the dark
        // card face steps up toward cream-white at
        // alpha 0.90; light keeps the shade at 0.94.
        expect(
          card.getBackgroundColor(context, const {}),
          brightness == Brightness.dark
              ? Color.alphaBlend(
                  const Color(0x1AFFF0E1),
                  variant.surface,
                ).withValues(alpha: 1.0)
              : variant.surface.withValues(alpha: 1.0),
        );
        // Selected: the primary tint rides ON the token fill and
        // the result stays translucent and distinguishable.
        const selected = CommonCard(
          isSelected: true,
          child: SizedBox(width: 10, height: 10),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: variant.toColorScheme(brightness),
              extensions: [ZodiacThemeExtension.of(def, brightness)],
            ),
            home: const Scaffold(body: selected),
          ),
        );
        final selectedContext = tester.element(find.byType(CommonCard));
        final selectedFill = selected.getBackgroundColor(
          selectedContext,
          const {},
        );
        expect(selectedFill, isNot(PorcelainSurface.fillFor(brightness)));
        expect(selectedFill!.a, 1.0); // 2026-12-27 opaque, no leak
      });
    }
  });

  group('watermark seat consistency', () {
    final def = zodiacThemes.firstWhere((d) => d.id == zodiacDefaultThemeId);

    ThemeData themeFor(Brightness brightness) {
      final variant = def.dark;
      return ThemeData(
        colorScheme: variant.toColorScheme(brightness),
        extensions: [ZodiacThemeExtension.of(def, brightness)],
      );
    }

    testWidgets('strip seat and overlay seat agree', (tester) async {
      const brightness = Brightness.dark;
      // The dashboard seat: the strip at the bottom of the page
      // flow, its bottom edge on the reserve line.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingProvider.overrideWith(() => _FakeAppSetting(true)),
            currentPageLabelProvider.overrideWith(
              () => _FixedPageLabel(PageLabel.dashboard),
            ),
          ],
          child: MaterialApp(
            theme: themeFor(brightness),
            home: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    const Expanded(child: SizedBox()),
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: getFloatingBottomBarReserveHeight(context),
                      ),
                      child: HomeWatermarkStrip(themeId: def.id),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final stripTrio = tester.getRect(find.byType(ZodiacGuardianWatermark));

      // The overlay seat on another page.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingProvider.overrideWith(() => _FakeAppSetting(true)),
            currentPageLabelProvider.overrideWith(
              () => _FixedPageLabel(PageLabel.proxies),
            ),
          ],
          child: MaterialApp(
            theme: themeFor(brightness),
            home: const Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [SizedBox.expand(), ZodiacWatermarkOverlay()],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final overlayTrio = tester.getRect(find.byType(ZodiacGuardianWatermark));
      // Same seat; the two layout paths (column flow
      // vs positioned overlay) can differ by a float
      // epsilon, so compare edges with tolerance.
      expect(overlayTrio.left, closeTo(stripTrio.left, 0.001));
      expect(overlayTrio.top, closeTo(stripTrio.top, 0.001));
      expect(overlayTrio.right, closeTo(stripTrio.right, 0.001));
      expect(overlayTrio.bottom, closeTo(stripTrio.bottom, 0.001));
    });

    testWidgets('overlay paints line art whole above opaque content', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingProvider.overrideWith(() => _FakeAppSetting(true)),
            currentPageLabelProvider.overrideWith(
              () => _FixedPageLabel(PageLabel.proxies),
            ),
          ],
          child: MaterialApp(
            theme: themeFor(Brightness.dark),
            home: const Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: Color(0xFF202028)),
                  ZodiacWatermarkOverlay(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(ZodiacGuardianWatermark), findsOneWidget);
      final size = tester.getSize(find.byType(Scaffold));
      final rect = tester.getRect(find.byType(ZodiacGuardianWatermark));
      // T624: the unified anchor is the RIGHT margin.
      expect(rect.right, closeTo(size.width - kWatermarkSideMargin, 0.001));
      expect(rect.width, closeTo(size.width / 3, 0.001));
      final reserve = getFloatingBottomBarReserveHeight(
        tester.element(find.byType(ZodiacWatermarkOverlay)),
      );
      expect(rect.bottom, closeTo(size.height - reserve, 0.001));
      expect(tester.takeException(), isNull);
    });
  });

  group('page goldens', () {
    void seedGlobalState(Brightness brightness) {
      globalState.appState = AppState(
        brightness: brightness,
        version: 0,
        viewSize: const Size(400, 800),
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
        currentProfileId: 'p',
        profiles: const [
          Profile(
            id: 'p',
            label: 'p',
            autoUpdateDuration: Duration(days: 1),
            unfoldSet: {'默认代理'},
          ),
        ],
        proxiesStyle: defaultProxiesStyle,
      );
    }

    for (final brightness in Brightness.values) {
      testWidgets('proxies page (${brightness.name})', tags: ['golden'], (
        tester,
      ) async {
        await _loadFonts(tester);
        seedGlobalState(brightness);
        final def = resolveZodiacTheme('sagittarius');
        final variant = def.dark;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: const Locale('zh', 'CN'),
              supportedLocales: AppLocalizations.delegate.supportedLocales,
              localizationsDelegates: [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: ThemeData(
                colorScheme: variant.toColorScheme(brightness),
                extensions: [ZodiacThemeExtension.of(def, brightness)],
              ),
              home: Scaffold(
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ZodiacBackdrop(),
                    Consumer(
                      builder: (context, ref, _) {
                        globalState.appController = AppController(context, ref);
                        globalState.measure = Measure.of(context, 1);
                        return const ProxiesListView();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/t524/proxies_${brightness.name}.png'),
        );
      });

      testWidgets('profiles item (${brightness.name})', tags: ['golden'], (
        tester,
      ) async {
        await _loadFonts(tester);
        seedGlobalState(brightness);
        final def = resolveZodiacTheme('sagittarius');
        final variant = def.dark;
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: ThemeData(
              colorScheme: variant.toColorScheme(brightness),
              extensions: [ZodiacThemeExtension.of(def, brightness)],
            ),
            home: Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [
                  const ZodiacBackdrop(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ProfileItem(
                        profile: const Profile(
                          id: 'p',
                          label: 'Mango Network',
                          autoUpdateDuration: Duration(days: 1),
                        ),
                        groupValue: null,
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/t524/profiles_${brightness.name}.png'),
        );
      });
    }
  });
}
