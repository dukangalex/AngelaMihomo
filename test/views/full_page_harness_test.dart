import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/general.dart';
import 'package:angelamihomo/views/config/network.dart';
import 'package:angelamihomo/views/other_setting.dart';
import 'package:angelamihomo/views/theme.dart';
import 'package:angelamihomo/views/views.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Combined31 full-page harness: every major page renders
/// without an overflow/layout exception in all seven
/// locales at phone (360) and desktop (1280) widths, plus
/// 430 for the long-copy locales (zh_CN, ru, fa). That is
/// 16 pages x 17 locale/width seats. Height is a tall
/// phone/desktop seat so one-screen pages compose as in
/// production; scrollable pages exercise their first
/// viewport, which is where fixed seats overflow.
void main() {
  const locales = [
    Locale('zh', 'CN'),
    Locale('zh', 'TC'),
    Locale('en'),
    Locale('ru'),
    Locale('fa'),
    Locale('ja'),
    Locale('ko'),
  ];
  const longCopy = {'zh_CN', 'ru', 'fa'};

  final pages = <String, Widget Function()>{
    'dashboard': () => const DashboardView(),
    'proxies': () => const ProxiesView(),
    'profiles': () => const ProfilesView(),
    'toolbox': () => const ToolboxPage(),
    'tools': () => const ToolsView(),
    'resources': () => const ResourcesView(),
    'logs': () => const LogsView(),
    'connections': () => const ConnectionsView(),
    'theme': () => const ThemeView(),
    'about': () => const AboutView(),
    'scripts': () => const ScriptsView(),
    'config': () => const ConfigView(),
    'applicationSetting': () => const ApplicationSettingView(),
    'otherSetting': () => const OtherSettingView(),
    'general': () => const GeneralListView(),
    'network': () => const NetworkListView(),
  };

  ThemeData theme(Brightness brightness) {
    final selection = resolveAppTheme('scorpio');
    return ThemeData(
      brightness: brightness,
      colorScheme: selection.variantFor(brightness).toColorScheme(brightness),
      extensions: [
        ZodiacThemeExtension.of(resolveZodiacTheme('scorpio'), brightness),
        StarRailTokens.forBrightness(brightness),
      ],
    );
  }

  void seed(Size size) {
    globalState.packageInfo = PackageInfo(
      appName: 'AngelaMihomo',
      packageName: 'test',
      version: '0.0.0',
      buildNumber: '0',
    );
    globalState.appState = AppState(
      brightness: Brightness.dark,
      isInit: true,
      version: 0,
      viewSize: size,
      pageLabel: PageLabel.dashboard,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList<Traffic>(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
  }

  for (final entry in pages.entries) {
    testWidgets('harness ${entry.key} x 7 locales x widths', (tester) async {
      addTearDown(tester.view.reset);
      for (final locale in locales) {
        final widths = <double>[
          360,
          if (longCopy.contains(locale.toString())) 430,
          1280,
        ];
        for (final width in widths) {
          final size = Size(width, width < 600 ? 914 : 900);
          seed(size);
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          final container = ProviderContainer();
          final errors = <FlutterErrorDetails>[];
          final previousOnError = FlutterError.onError;
          FlutterError.onError = errors.add;
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: theme(Brightness.dark),
                locale: locale,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                supportedLocales: AppLocalizations.delegate.supportedLocales,
                navigatorKey: globalState.navigatorKey,
                home: Consumer(
                  builder: (context, ref, _) {
                    globalState.theme = CommonTheme.of(context, 1);
                    globalState.measure = Measure.of(context, 1);
                    globalState.appController = AppController(context, ref);
                    return entry.value();
                  },
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 120));
          FlutterError.onError = previousOnError;
          for (final details in errors) {
            debugPrint(
              'HARNESS-DETAIL ${entry.key} $locale at $width\n'
              '${details.toString()}',
            );
          }
          final exception =
              tester.takeException() ??
              (errors.isEmpty ? null : errors.first.exception);
          if (exception != null) {
            // Surface the full diagnostics (overflow creator
            // chain) so a failure names the seat, not just
            // the pixel count.
            debugPrint('HARNESS ${entry.key} $locale at $width: $exception');
            if (exception is FlutterError) {
              debugPrint(exception.toStringDeep());
            }
          }
          expect(
            exception,
            isNull,
            reason: '${entry.key} $locale at $width: $exception',
          );
          // Unmount before the next seat so timers/streams
          // from this page do not leak into the next.
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          // Drain one-shot timers pages schedule on mount
          // (clock/toast ticks) so none outlive the seat.
          dashboardRefreshManager.stop();
          await tester.pump(const Duration(seconds: 31));
        }
      }
    });
  }
}
