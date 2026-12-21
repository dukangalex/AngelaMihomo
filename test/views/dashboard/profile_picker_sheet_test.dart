// Home subscription card profile picker (2026-12-21
// ruling): tapping the current-subscription area opens
// a bottom sheet listing every profile — radio circle,
// full name, usage / expiry — with the current one
// marked and a manage exit at the title's right end;
// picking another profile switches through the same
// currentProfileId write the profiles page uses and
// closes the sheet. Privacy mode masks the names and
// long names wrap in full. Generic sample data only.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/profile_picker_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _longName =
    'Example Very Long Subscription Name That Must Wrap In Full '
    'Without Any Ellipsis At Phone Width';

Profile _profile(
  String id,
  String label, {
  SubscriptionInfo? subscriptionInfo,
}) => Profile(
  id: id,
  label: label,
  autoUpdateDuration: const Duration(hours: 24),
  subscriptionInfo: subscriptionInfo,
);

void _seedState(Size viewSize) {
  globalState.appState = AppState(
    brightness: Brightness.dark,
    isInit: true,
    version: 0,
    viewSize: viewSize,
    pageLabel: PageLabel.dashboard,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList<Traffic>(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    profiles: [
      _profile(
        'p1',
        'Example Plan',
        subscriptionInfo: const SubscriptionInfo(
          upload: 1073741824,
          download: 9663676416,
          total: 107374182400,
          expire: 1798761600,
        ),
      ),
      _profile('p2', _longName),
      _profile('p3', 'Example Backup'),
    ],
    proxiesStyle: defaultProxiesStyle,
  );
}

Widget _bench() => ProviderScope(
  child: MaterialApp(
    locale: const Locale('zh', 'CN'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.delegate.supportedLocales,
    theme: ThemeData(brightness: Brightness.dark),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: ElevatedButton(
            onPressed: () => showProfilePickerSheet(context),
            child: const Text('open-picker'),
          ),
        ),
      ),
    ),
  ),
);

Future<void> _open(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _seedState(size);
  await tester.pumpWidget(_bench());
  await tester.pump();
  await tester.tap(find.text('open-picker'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));
  tearDown(() => PrivacyMask.resetForTest());

  testWidgets('opens listing every profile, current marked, '
      'usage and no-usage lines shown', (tester) async {
    await _open(tester, const Size(411, 914));
    final l10n = appLocalizations;
    expect(find.text(l10n.profile), findsOneWidget);
    expect(find.byTooltip(l10n.profileManage), findsOneWidget);
    expect(find.text('Example Plan'), findsOneWidget);
    expect(find.text(_longName), findsOneWidget);
    expect(find.text('Example Backup'), findsOneWidget);
    // Current profile: in-use word beside it, exactly once.
    expect(find.text(l10n.inUse), findsOneWidget);
    // Usage + expiry for p1; no-usage wording for the rest.
    expect(find.textContaining(l10n.usageUsedLabel), findsOneWidget);
    expect(find.textContaining(l10n.usageExpiryLabel), findsOneWidget);
    expect(find.text(l10n.noUsageData), findsNWidgets(2));
    // Long name wraps in full: no ellipsis anywhere.
    final longText = tester.widget<Text>(find.text(_longName));
    expect(longText.overflow, isNot(TextOverflow.ellipsis));
    expect(longText.softWrap, isTrue);
    expect(longText.maxLines, isNull);
  });

  testWidgets('picking another profile switches and closes', (tester) async {
    await _open(tester, const Size(411, 914));
    await tester.tap(find.byKey(const ValueKey('profile-picker-p3')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(globalState.config.currentProfileId, 'p3');
    expect(find.text('Example Backup'), findsNothing);
    expect(find.text('open-picker'), findsOneWidget);
  });

  testWidgets('picking the current profile just closes', (tester) async {
    await _open(tester, const Size(411, 914));
    await tester.tap(find.byKey(const ValueKey('profile-picker-p1')));
    await tester.pumpAndSettle();
    expect(globalState.config.currentProfileId, 'p1');
    expect(find.text('open-picker'), findsOneWidget);
  });

  testWidgets('privacy mode masks every profile name', (tester) async {
    PrivacyMask.enabled.value = true;
    await _open(tester, const Size(411, 914));
    expect(find.text('Example Plan'), findsNothing);
    expect(find.text(_longName), findsNothing);
    expect(find.text('Example Backup'), findsNothing);
    expect(find.text(PrivacyMask.maskGlyph), findsNWidgets(3));
  });

  testWidgets('wide screen opens the width-capped centred dialog', (
    tester,
  ) async {
    await _open(tester, const Size(1600, 900));
    expect(find.text('Example Plan'), findsOneWidget);
    final listWidth = tester.getSize(find.byType(ProfilePickerList)).width;
    expect(listWidth, lessThanOrEqualTo(520));
    // Centred: left and right margins match.
    final rect = tester.getRect(find.byType(ProfilePickerList));
    expect(rect.left, closeTo(1600 - rect.right, 1));
  });

  testWidgets('list callback carries the picked id', (tester) async {
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Scaffold(
          body: ProfilePickerList(
            items: const [
              ProfilePickerItem(id: 'a', name: 'Alpha', detail: 'detail-a'),
              ProfilePickerItem(id: 'b', name: 'Beta', detail: 'detail-b'),
            ],
            currentId: 'a',
            emptyLabel: 'empty',
            onSelect: (id) => picked = id,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Beta'));
    expect(picked, 'b');
  });
}
