import 'dart:io';

import 'package:angelamihomo/clash/core.dart';
import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/profile_chain.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profile_chain.dart';
import 'package:angelamihomo/widgets/list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ChainValidator extends ClashHandlerInterface {
  String message = '';
  SetupParams? received;
  @override
  Future<String> validateConfig(
    String data, {
    String? ageSecretKey,
    SetupParams? setup,
    bool report = false,
  }) async {
    received = setup;
    return message;
  }

  @override
  Future<Result> getConfig(
    String path, {
    String? ageSecretKey,
    List<String> disabledGroups = const [],
    bool snippet = false,
  }) async {
    return Result.success(<String, dynamic>{
      'proxies': [
        {'name': 'Entry', 'type': 'http', 'server': '127.0.0.1', 'port': 10001},
        {'name': 'Exit', 'type': 'http', 'server': '127.0.0.1', 'port': 10002},
      ],
      'proxy-groups': [
        {
          'name': 'Group',
          'type': 'select',
          'proxies': ['Entry'],
        },
      ],
      'rule': <String>[],
    });
  }

  @override
  Future<bool> preload() async => true;
  @override
  void reStart() {}
  @override
  bool destroy() => true;
  @override
  Future<Object?> sendMessage(String message) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory home;
  final handler = _ChainValidator();
  const profile = Profile(
    id: 'chain-page',
    autoUpdateDuration: Duration(hours: 1),
  );
  const exitProfile = Profile(
    id: 'exit-profile',
    autoUpdateDuration: Duration(hours: 1),
  );
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // T602 F-13: loading a stored profile now goes through the
    // encrypted-at-rest store; mock the platform secure storage
    // that holds the per-install key.
    FlutterSecureStorage.setMockInitialValues({});
    utils.resetSecretKeyCache();
    await AppLocalizations.load(const Locale('en'));
    ClashCore.setHandlerForTesting(handler);
    home = await Directory.systemTemp.createTemp('angelamihomo_chain_page_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => home.path,
        );
    final path = await appPath.getProfilePath(profile.id);
    await File(path).parent.create(recursive: true);
    await File(path).writeAsString(
      'proxies:\n  - {name: Entry, type: http, server: 127.0.0.1, port: 10001}\n  - {name: Exit, type: http, server: 127.0.0.1, port: 10002}\n',
    );
    await ProfileChainStore.instance.ensureLoaded();
  });
  tearDownAll(() => home.delete(recursive: true));
  setUp(() {
    handler.message = '';
    handler.received = null;
    ProfileChainStore.instance.byProfile.clear();
    globalState.config = Config(
      themeProps: defaultThemeProps,
      profiles: [profile, exitProfile],
      currentProfileId: profile.id,
    );
    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 0,
      viewSize: Size.zero,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });
  Future<void> open(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: [AppLocalizations.delegate],
            home: ProfileChainPage(profile: profile),
          ),
        ),
      );
      // T602 F-13: the page load now reads the stored profile
      // through the encrypted-at-rest store (real file I/O and a
      // secure-storage key fetch on first use), so the real-async
      // settle window is wider than the old direct read's.
      await Future<void>.delayed(const Duration(milliseconds: 2000));
    });
    await tester.pump(const Duration(milliseconds: 100));
  }

  void enable(WidgetTester tester, bool value) {
    final item = tester.widget<ListItem>(
      find.byWidgetPredicate(
        (w) => w is ListItem && w.delegate is SwitchDelegate,
      ),
    );
    (item.delegate as SwitchDelegate).onChanged!(value);
  }

  testWidgets('incomplete selection is explained and remains disabled', (
    tester,
  ) async {
    await open(tester);
    enable(tester, true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.text('Choose both an entry and an exit before enabling the chain.'),
      findsOneWidget,
    );
    expect(ProfileChainStore.instance.of(profile.id).enabled, isFalse);
    expect(handler.received, isNull);
  });
  testWidgets(
    'cycle validation error is visible and last saved choice survives',
    (tester) async {
      final original = ProfileChain(
        entry: 'Entry',
        landing: 'Exit',
        landingProfileId: exitProfile.id,
      );
      ProfileChainStore.instance.byProfile[profile.id] = original;
      handler.message = 'circular dialer-proxy fixture';
      await open(tester);
      // T602 F-13: validation now materializes the encrypted stored
      // profile for the core first (real file I/O), so the real-async
      // settle window is wider than the old in-memory path's.
      await tester.runAsync(() async {
        enable(tester, true);
        await Future<void>.delayed(const Duration(milliseconds: 2000));
      });
      await tester.pump(const Duration(milliseconds: 100));
      // T630 M4: the unclassified fallback leads with the localised
      // summary; the original reason follows as detail in the same text.
      expect(
        find.textContaining('circular dialer-proxy fixture'),
        findsOneWidget,
      );
      expect(ProfileChainStore.instance.of(profile.id), same(original));
      final chainPolicy = handler.received?.patch?['chain-policy'] as Map?;
      expect(chainPolicy?['enabled'], isTrue);
      expect(chainPolicy?['entry'], 'Entry');
      expect(chainPolicy?['landing'], 'Exit');
      expect(chainPolicy?['entry-kind'], 'proxy');
      expect(chainPolicy?['landing-kind'], 'proxy');
      handler.message = '';
      await tester.runAsync(() async {
        enable(tester, true);
        await Future<void>.delayed(const Duration(milliseconds: 2000));
      });
      await tester.pump(const Duration(milliseconds: 100));
      expect(ProfileChainStore.instance.of(profile.id).enabled, isTrue);
      expect(
        find.textContaining('circular dialer-proxy fixture'),
        findsNothing,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('profile_chain_v1'), contains('"enabled":true'));
    },
  );
  testWidgets(
    'new candidate is validated without rebuilding an invalid saved chain',
    (tester) async {
      final old = ProfileChain(
        enabled: true,
        entry: 'Entry',
        landing: 'Removed',
        landingProfileId: 'gone-profile',
      );
      final candidate = ProfileChain(
        enabled: true,
        entry: 'Entry',
        landing: 'Exit',
        landingProfileId: exitProfile.id,
      );
      ProfileChainStore.instance.byProfile[profile.id] = old;
      SetupParams? setup;
      await tester.runAsync(() async {
        setup = await globalState.buildSetupParams(
          patchConfig: globalState.config.patchClashConfig,
          profile: profile,
          chainOverride: candidate,
        );
      });
      final policy = setup?.patch?['chain-policy'] as Map?;
      final targets = policy?['external-targets'] as List?;
      expect(targets, hasLength(1));
      expect(targets?.single['external-profile-id'], exitProfile.id);
      expect(targets?.single['external-target'], '⛓Exit');
      expect(policy?['landing'], 'Exit');
      expect(ProfileChainStore.instance.of(profile.id), same(old));
    },
  );

  testWidgets(
    'removed nodes are explained and the chain can still be disabled',
    (tester) async {
      ProfileChainStore.instance.byProfile[profile.id] = ProfileChain(
        enabled: true,
        entry: 'Entry',
        landing: 'Removed',
        landingProfileId: exitProfile.id,
      );
      await open(tester);
      expect(
        find.textContaining(
          'A selected proxy, group, or profile is unavailable.',
        ),
        findsOneWidget,
      );
      await tester.runAsync(() async {
        enable(tester, false);
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump(const Duration(milliseconds: 100));
      expect(ProfileChainStore.instance.of(profile.id).enabled, isFalse);
      expect(handler.received, isNull);
    },
  );
}
