import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/views/config/tailscale_common.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// 2026-12-20: the header Tailscale switch carried only the
// phase word, so with the home page scrolled it was mistaken
// for the core start switch. The name now sits above the
// phase word; both must render in full, without overflow,
// at phone and desktop widths.
class _FakeAppSetting extends AppSetting {
  @override
  AppSettingProps build() => const AppSettingProps();
}

class _FakeCurrentProfileId extends CurrentProfileId {
  @override
  String? build() => null;
}

class _FakeRunTime extends RunTime {
  @override
  int? build() => null;
}

void main() {
  Widget bench(Locale locale) => ProviderScope(
    overrides: [
      appSettingProvider.overrideWith(_FakeAppSetting.new),
      currentProfileIdProvider.overrideWith(_FakeCurrentProfileId.new),
      runTimeProvider.overrideWith(_FakeRunTime.new),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Angela Mihomo'),
          actions: [TailscaleHomeSwitch(onOpen: () {})],
        ),
      ),
    ),
  );

  for (final (name, size) in [
    ('phone 360dp', const Size(360, 640)),
    ('desktop 1280dp', const Size(1280, 800)),
  ]) {
    for (final locale in [const Locale('zh', 'CN'), const Locale('en')]) {
      testWidgets('label + phase fully shown, $name, $locale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(bench(locale));
        await tester.pump();
        expect(tester.takeException(), isNull);
        final l10n = await AppLocalizations.load(locale);
        expect(find.text(l10n.tailscale), findsOneWidget);
        expect(find.text(l10n.tailscaleStatusOff), findsOneWidget);
        // Off reads white (user ruling 2026-12-17).
        final label = tester.widget<Text>(find.text(l10n.tailscale));
        expect(label.style?.color, const Color(0xFFFFFFFF));
        expect(find.byType(Switch), findsOneWidget);
      });
    }
  }
}
