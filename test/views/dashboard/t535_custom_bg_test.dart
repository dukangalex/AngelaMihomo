// T535 bench for the custom home background:
// the v7 field recording showed the first picked
// image sticking forever — later picks in the
// system picker never replaced it. This bench
// drives the real settings view + the real
// HomeBackgroundLayer through pick A -> pick B
// (same .png extension, the field case) -> clear,
// sampling the layer's rendered pixels at each
// step, and checks the background row's layout at
// textScaler 1.4.
//
// Screenshots land in <systemTemp>/t535_custom_bg/.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/home_layout_settings.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

final _outDir = '${Directory.systemTemp.path}/t535_custom_bg';

// Dark, far-apart colours so a sampled pixel can
// never be ambiguous between the two picks.
const _colorA = Color(0xFF7A1010); // dark red
const _colorB = Color(0xFF0B4F4A); // dark teal

class _FakePicker extends ImagePickerPlatform {
  String? nextPath;

  @override
  Future<PickedFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    final path = nextPath;
    if (path == null) return null;
    return PickedFile(path);
  }

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    final path = nextPath;
    if (path == null) return null;
    return XFile(path);
  }
}

bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    final icons = await File(
      'test/fixtures/fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
}

Future<File> _writePng(Directory dir, String name, Color color) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 96, 96));
  canvas.drawRect(const Rect.fromLTWH(0, 0, 96, 96), Paint()..color = color);
  final image = await recorder.endRecording().toImage(96, 96);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(bytes!.buffer.asUint8List());
  return file;
}

void _seedState() {
  globalState.appState = AppState(
    brightness: Brightness.dark,
    isInit: true,
    version: 0,
    viewSize: const Size(411, 914),
    pageLabel: PageLabel.dashboard,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList<Traffic>(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.dark),
    currentProfileId: null,
    profiles: const [],
    proxiesStyle: defaultProxiesStyle,
  );
}

/// Mirrors the production composition: the layer
/// fills the page behind, driven by the stored
/// name (dashboard.dart), and the settings view
/// sits in a bottom sheet over it.
class _Harness extends ConsumerWidget {
  const _Harness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(
      appSettingProvider.select((s) => s.homeBackgroundName),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        if (name != null) HomeBackgroundLayer(name: name),
        const Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            height: 560,
            child: Material(child: HomeLayoutSettingsView()),
          ),
        ),
      ],
    );
  }
}

/// Samples until the layer paints (image decode
/// is real-async) or the attempts run out; returns
/// the last sample either way.
Future<Color> _sampleLayerPixelSettled(
  WidgetTester tester,
  GlobalKey boundaryKey, {
  required bool Function(Color) until,
}) async {
  var pixel = const Color(0x00000000);
  for (var i = 0; i < 12; i++) {
    pixel = await _sampleLayerPixel(tester, boundaryKey);
    if (until(pixel)) return pixel;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
  }
  return pixel;
}

Future<Color> _sampleLayerPixel(
  WidgetTester tester,
  GlobalKey boundaryKey,
) async {
  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  late Color sampled;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    final height = image.height;
    // Sample high in the frame: layer only, above
    // the 560dp settings sheet.
    final x = width ~/ 2;
    final y = height ~/ 8;
    final i = (y * width + x) * 4;
    sampled = Color.fromARGB(
      data!.getUint8(i + 3),
      data.getUint8(i),
      data.getUint8(i + 1),
      data.getUint8(i + 2),
    );
  });
  return sampled;
}

bool _closeTo(Color a, Color b) {
  return (a.r - b.r).abs() < 0.08 &&
      (a.g - b.g).abs() < 0.08 &&
      (a.b - b.b).abs() < 0.08;
}

Future<void> _shot(WidgetTester tester, GlobalKey key, String name) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$_outDir/$name').writeAsBytes(bytes!.buffer.asUint8List());
  });
}

Future<void> _settleIo(WidgetTester tester) async {
  // Let the real file IO in the pick/clear paths
  // finish, then render the outcome.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Finder _text(String text) => find.text(text, skipOffstage: false);

/// Polls with real-async turns until [condition]
/// holds: the pick/clear handlers are
/// fire-and-forget futures doing real file IO,
/// so the bench waits for quiescence instead of
/// guessing a fixed delay.
Future<void> _waitFor(
  WidgetTester tester,
  bool Function() condition, {
  int attempts = 20,
}) async {
  for (var i = 0; i < attempts; i++) {
    if (condition()) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump();
  }
}

Future<void> _tapVisible(WidgetTester tester, String text) async {
  final finder = _text(text);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

void main() {
  late Directory dataDir;
  late Directory pickDir;
  late File fileA;
  late File fileB;
  late _FakePicker picker;
  final boundaryKey = GlobalKey();

  setUpAll(() async {
    Directory(_outDir).createSync(recursive: true);
    dataDir = await Directory.systemTemp.createTemp('t535_data_');
    pickDir = await Directory.systemTemp.createTemp('t535_pick_');
    if (!appPath.dataDir.isCompleted) {
      appPath.dataDir.complete(dataDir);
    }
    picker = _FakePicker();
    ImagePickerPlatform.instance = picker;
    // Load zh_CN once, in the real-async setUpAll
    // zone: inside testWidgets the intl loader
    // deadlocks against the fake-async clock.
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
  });

  setUp(() async {
    for (final entity in dataDir.listSync()) {
      try {
        entity.deleteSync(recursive: true);
      } catch (_) {
        // Windows may still hold a previous test's
        // background file open; an orphan must not
        // cascade into every following test.
      }
    }
    fileA = await _writePng(pickDir, 'pick_a.png', _colorA);
    fileB = await _writePng(pickDir, 'pick_b.png', _colorB);
    picker.nextPath = null;
    _seedState();
  });

  Future<ProviderContainer> pumpHarness(
    WidgetTester tester, {
    double textScale = 1.0,
  }) async {
    await _loadFonts(tester);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(411 * 2, 914 * 2);
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark, fontFamily: 'NotoSansSC'),
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            countryCode: 'CN',
          ),
          supportedLocales: const [
            Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            fl.GlobalMaterialLocalizations.delegate,
            fl.GlobalCupertinoLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: RepaintBoundary(key: boundaryKey, child: const _Harness()),
          ),
        ),
      ),
    );
    await tester.pump();
    // Drain the one startup locale-delegate
    // warning (material_ui's delegates do not
    // claim zh_CN) so later takeException checks
    // only see exceptions from the flow itself.
    tester.takeException();
    return container;
  }

  List<FileSystemEntity> stored() => dataDir
      .listSync()
      .where((e) => e.path.contains('home_background'))
      .toList();

  testWidgets('pick A -> pick B (same ext) -> clear: state and files', (
    tester,
  ) async {
    final container = await pumpHarness(tester);
    expect(_text('选择图片'), findsOneWidget);

    // --- pick A ---
    picker.nextPath = fileA.path;
    await _tapVisible(tester, '选择图片');
    await _settleIo(tester);
    final nameA = container.read(appSettingProvider).homeBackgroundName;
    expect(nameA, isNotNull, reason: 'pick A must store a name');
    expect(stored(), hasLength(1), reason: 'pick A must copy one file');
    final storedBytesA = await tester.runAsync(
      () => File(stored().first.path).readAsBytes(),
    );
    final pickBytesA = await tester.runAsync(() => fileA.readAsBytes());
    expect(storedBytesA, pickBytesA, reason: 'stored copy must be image A');

    // --- pick B, same extension (the field case) ---
    picker.nextPath = fileB.path;
    await _tapVisible(tester, '选择图片');
    await _settleIo(tester);
    await _waitFor(
      tester,
      () => container.read(appSettingProvider).homeBackgroundName != nameA,
    );
    final nameB = container.read(appSettingProvider).homeBackgroundName;
    expect(
      stored(),
      hasLength(1),
      reason: 'pick B must leave exactly one stored file',
    );
    final storedBytesB = await tester.runAsync(
      () => File(stored().first.path).readAsBytes(),
    );
    final pickBytesB = await tester.runAsync(() => fileB.readAsBytes());
    expect(storedBytesB, pickBytesB, reason: 'stored copy must now be image B');
    expect(
      nameB,
      isNot(nameA),
      reason:
          'the stored name must change on every pick, otherwise the '
          'watching layer never rebuilds and FileImage serves the '
          'cached first image for the unchanged path',
    );

    // --- clear ---
    await _tapVisible(tester, '清除');
    await _settleIo(tester);
    await _waitFor(
      tester,
      () => container.read(appSettingProvider).homeBackgroundName == null,
    );
    expect(
      container.read(appSettingProvider).homeBackgroundName,
      isNull,
      reason: 'clear must null the stored name',
    );
    expect(stored(), isEmpty, reason: 'clear must delete the stored file');
    expect(_text('清除'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('layer renders A, then B after re-pick, then nothing', (
    tester,
  ) async {
    await pumpHarness(tester);

    picker.nextPath = fileA.path;
    await _tapVisible(tester, '选择图片');
    await _settleIo(tester);
    var pixel = await _sampleLayerPixelSettled(
      tester,
      boundaryKey,
      until: (c) => _closeTo(c, _colorA),
    );
    expect(
      _closeTo(pixel, _colorA),
      isTrue,
      reason: 'after pick A the layer must show A, got $pixel',
    );
    await _shot(tester, boundaryKey, '01-pick-a.png');

    picker.nextPath = fileB.path;
    await _tapVisible(tester, '选择图片');
    await _settleIo(tester);
    pixel = await _sampleLayerPixelSettled(
      tester,
      boundaryKey,
      until: (c) => _closeTo(c, _colorB),
    );
    expect(
      _closeTo(pixel, _colorB),
      isTrue,
      reason: 'after pick B the layer must show B, got $pixel',
    );
    await _shot(tester, boundaryKey, '02-pick-b.png');

    await _tapVisible(tester, '清除');
    await _settleIo(tester);
    pixel = await _sampleLayerPixelSettled(
      tester,
      boundaryKey,
      until: (c) => !_closeTo(c, _colorA) && !_closeTo(c, _colorB),
    );
    expect(
      _closeTo(pixel, _colorA) || _closeTo(pixel, _colorB),
      isFalse,
      reason: 'after clear the layer must be gone, got $pixel',
    );
    await _shot(tester, boundaryKey, '03-cleared.png');
    expect(tester.takeException(), isNull);
  });

  testWidgets('background row layout at textScaler 1.4', (tester) async {
    final container = await pumpHarness(tester, textScale: 1.4);
    picker.nextPath = fileA.path;
    await _tapVisible(tester, '选择图片');
    await _settleIo(tester);
    expect(container.read(appSettingProvider).homeBackgroundName, isNotNull);
    expect(tester.takeException(), isNull, reason: 'no overflow at 1.4');

    final surface = tester.getRect(find.byType(HomeLayoutSettingsView));
    await tester.ensureVisible(_text('清除'));
    await tester.pump();
    final clearRect = tester.getRect(_text('清除'));
    final pickRect = tester.getRect(_text('选择图片'));
    expect(
      clearRect.right,
      lessThanOrEqualTo(surface.right + 0.5),
      reason: 'clear button must stay inside the sheet',
    );
    expect(
      clearRect.overlaps(pickRect),
      isFalse,
      reason: 'clear and pick controls must not overlap',
    );
    final thumb = find.byType(Image);
    if (thumb.evaluate().isNotEmpty) {
      final thumbRect = tester.getRect(thumb.first);
      expect(thumbRect.overlaps(pickRect), isFalse);
      expect(thumbRect.left, greaterThanOrEqualTo(surface.left - 0.5));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('stored background survives a relaunch', (tester) async {
    // Pick A in one container, then simulate a
    // cold start: the persisted config (the name
    // is part of AppSettingProps) is re-read by a
    // fresh container, exactly the provider build
    // path an app restart takes.
    final container = await pumpHarness(tester);
    picker.nextPath = fileA.path;
    await _tapVisible(tester, '选择图片');
    await _settleIo(tester);
    await _waitFor(
      tester,
      () => container.read(appSettingProvider).homeBackgroundName != null,
    );
    final name = container.read(appSettingProvider).homeBackgroundName;
    expect(name, isNotNull);
    globalState.config = globalState.config.copyWith(
      appSetting: globalState.config.appSetting.copyWith(
        homeBackgroundName: name,
      ),
    );
    container.dispose();

    final container2 = ProviderContainer();
    addTearDown(container2.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container2,
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark, fontFamily: 'NotoSansSC'),
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            countryCode: 'CN',
          ),
          supportedLocales: const [
            Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            fl.GlobalMaterialLocalizations.delegate,
            fl.GlobalCupertinoLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
          ],
          home: Scaffold(
            body: RepaintBoundary(key: boundaryKey, child: const _Harness()),
          ),
        ),
      ),
    );
    await tester.pump();
    tester.takeException();
    expect(container2.read(appSettingProvider).homeBackgroundName, name);
    final pixel = await _sampleLayerPixelSettled(
      tester,
      boundaryKey,
      until: (c) => _closeTo(c, _colorA),
    );
    expect(
      _closeTo(pixel, _colorA),
      isTrue,
      reason: 'after relaunch the layer must render the stored image',
    );
    expect(tester.takeException(), isNull);
    // Unmount and run the clock out so the
    // autoDispose scheduler timers of both
    // containers drain before the test ends.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('picker cancel leaves state untouched', (tester) async {
    final container = await pumpHarness(tester);
    picker.nextPath = fileA.path;
    await _tapVisible(tester, '选择图片');
    await _settleIo(tester);
    final nameA = container.read(appSettingProvider).homeBackgroundName;
    expect(nameA, isNotNull);

    picker.nextPath = null; // user backs out of the picker
    await _tapVisible(tester, '选择图片');
    await _settleIo(tester);
    expect(
      container.read(appSettingProvider).homeBackgroundName,
      nameA,
      reason: 'cancelling the picker must not change the setting',
    );
    expect(stored(), hasLength(1));
    expect(tester.takeException(), isNull);
  });
}
