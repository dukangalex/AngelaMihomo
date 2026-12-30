import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/views/config/tailscale_common.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// combined52: Tailscale lives in the launch card as a
// full-width row (mark + name + phase + switch); the top
// bar keeps only title and nine-grid. Name and phase must
// render in full, without overflow, at phone and desktop
// widths.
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
        body: Padding(
          padding: const EdgeInsets.all(18),
          child: TailscaleHomeSwitch(onOpen: () {}, unit: 0.92),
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
        // The mark rides with the name （带标）.
        expect(find.byType(TailscaleMarkIcon), findsOneWidget);
        expect(find.byType(Switch), findsOneWidget);
      });
    }
  }
}
