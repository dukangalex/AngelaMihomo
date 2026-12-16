// T625: the global toast anchors at the TOP (below the status bar
// and header band) instead of covering page content at the bottom,
// and raw core/exception text is shown as a plain-language summary
// with the original expandable/copyable — never dumped whole.
// Bench frames (phone light/dark + desktop) render only with
// --dart-define=BENCH=true; CI runs the assertions.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/failure_notice.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/manager/message_manager.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _bench = bool.fromEnvironment('BENCH', defaultValue: false);

const _screenshotPayload =
    '(Cloudflare WARP) connect to server: node.example.com:443 '
    'connect error: dns resolve failed: all DNS requests failed, '
    'first error: requesting https://doh.pub:443/***: '
    'Get "https://doh.pub:443/***": dial tcp 1.12.12.12:443: '
    'tun lifecycle is transitioning (resErr:<nil>)';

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

Widget _stationPage(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return Scaffold(
    backgroundColor: dark ? const Color(0xFF2E2E1F) : const Color(0xFFF2F0E4),
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Text(
              '独立节点',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (dark ? Colors.white : Colors.black).withValues(
                alpha: 0.08,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cloudflare WARP',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 6),
                Text('WIREGUARD    前置代理：美国'),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Future<MessageManagerState> _pump(
  WidgetTester tester, {
  required Size size,
  Brightness brightness = Brightness.dark,
  double topPadding = 47,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        brightness: brightness,
        fontFamily: 'NotoSansSC',
        useMaterial3: true,
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(padding: EdgeInsets.only(top: topPadding)),
        child: child!,
      ),
      home: RepaintBoundary(
        key: const ValueKey('bench-root'),
        child: MessageManager(child: _stationPage(brightness)),
      ),
    ),
  );
  return tester.state<MessageManagerState>(find.byType(MessageManager));
}

Future<void> _settleEnter(WidgetTester tester) async {
  for (var i = 0; i < 7; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  if (!_bench) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('bench-root')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory(
      '../../goals/angelamihomo-bettbox-mihomo/hidden_files/t625-bench',
    );
    await dir.create(recursive: true);
    await File('${dir.path}/$name').writeAsBytes(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  group('coreErrorNoticeParts', () {
    test('screenshot payload: tun-transition DNS summary + detail', () {
      final parts = coreErrorNoticeParts(_screenshotPayload);
      expect(parts.summary, contains('Cloudflare WARP'));
      expect(parts.summary, contains('隧道切换中'));
      expect(parts.summary, contains('DNS 解析未完成'));
      expect(parts.summary, isNot(contains('connect to server')));
      expect(parts.detail, contains('tun lifecycle is transitioning'));
    });

    test('plain DNS failure, timeout, refused, TLS, generic connect', () {
      expect(
        coreErrorNoticeParts('(A) dns resolve failed: no such host').summary,
        contains('DNS 解析失败'),
      );
      expect(
        coreErrorNoticeParts('(A) dial tcp 1.2.3.4:443: i/o timeout').summary,
        contains('超时'),
      );
      expect(
        coreErrorNoticeParts('(A) dial tcp: connection refused').summary,
        contains('拒绝'),
      );
      expect(
        coreErrorNoticeParts('(A) tls handshake failure').summary,
        contains('TLS'),
      );
      expect(
        coreErrorNoticeParts('(A) connect to server: x:443 boom').summary,
        contains('无法连上服务器'),
      );
    });

    test('MASQUE tunnel closed mid-write gets plain wording', () {
      final parts = coreErrorNoticeParts(
        '(WARP MASQUE) connection closed while writing to IP '
        'connection: use of closed network connection',
      );
      expect(parts.summary, contains('MASQUE（WARP）隧道连接已断开'));
      expect(parts.summary, isNot(contains('原因未能识别')));
      expect(parts.detail, contains('use of closed network connection'));
    });

    test('WireGuard handshake failure gets one plain sentence', () {
      final parts = coreErrorNoticeParts(
        '(WgExit) peer(abcd) - Failed to send handshake initiation: '
        'x:443 connect error: dial tcp x: tun lifecycle is transitioning',
      );
      expect(parts.summary, contains('WireGuard 出口握手未完成'));
      expect(parts.summary, isNot(contains('UDP')));
      expect(parts.summary, isNot(contains('Route64')));
      expect(parts.detail, contains('Failed to send handshake'));
      expect(parts.summary, isNot(contains('原因未能识别')));
    });

    test('unknown cause says so plainly, detail attached', () {
      final parts = coreErrorNoticeParts('something entirely new broke');
      expect(parts.summary, contains('原因未能识别'));
      expect(parts.detail, 'something entirely new broke');
    });

    test('generic failure: summary + redacted detail, no raw dump', () {
      final parts = failureNoticePartsOf(Exception('weird raw failure'));
      expect(parts.summary, contains('原因未能识别'));
      expect(parts.detail, contains('weird raw failure'));
    });
  });

  group('toast top anchor (T625)', () {
    testWidgets('phone: below status bar + title band, not at bottom', (
      tester,
    ) async {
      await _loadFonts(tester);
      final state = await _pump(tester, size: const Size(390, 844));
      final parts = coreErrorNoticeParts(_screenshotPayload);
      await state.message(
        parts.summary,
        kind: ToastKind.error,
        detail: parts.detail,
      );
      await _settleEnter(tester);
      final rect = tester.getRect(find.textContaining('隧道切换中'));
      // 47 status bar + 56 title bar + 8 gap = 111 anchor.
      expect(rect.top, greaterThanOrEqualTo(111));
      expect(rect.top, lessThan(220));
      expect(rect.bottom, lessThan(844 - 300));
      await _capture(tester, 't625-phone-dark.png');
    });

    testWidgets('phone light bench frame', (tester) async {
      await _loadFonts(tester);
      final state = await _pump(
        tester,
        size: const Size(390, 844),
        brightness: Brightness.light,
      );
      final parts = coreErrorNoticeParts(_screenshotPayload);
      await state.message(
        parts.summary,
        kind: ToastKind.error,
        detail: parts.detail,
      );
      await _settleEnter(tester);
      expect(find.textContaining('隧道切换中'), findsOneWidget);
      await _capture(tester, 't625-phone-light.png');
    });

    testWidgets('desktop: below window header band', (tester) async {
      await _loadFonts(tester);
      final state = await _pump(
        tester,
        size: const Size(1280, 800),
        topPadding: 0,
      );
      final parts = coreErrorNoticeParts(_screenshotPayload);
      await state.message(
        parts.summary,
        kind: ToastKind.error,
        detail: parts.detail,
      );
      await _settleEnter(tester);
      final rect = tester.getRect(find.textContaining('隧道切换中'));
      expect(rect.top, greaterThanOrEqualTo(40));
      expect(rect.top, lessThan(160));
      await _capture(tester, 't625-desktop-dark.png');
    });

    testWidgets('detail expands, copies, and pauses the countdown', (
      tester,
    ) async {
      await _loadFonts(tester);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final state = await _pump(tester, size: const Size(390, 844));
      final parts = coreErrorNoticeParts(_screenshotPayload);
      await state.message(
        parts.summary,
        kind: ToastKind.error,
        detail: parts.detail,
      );
      await _settleEnter(tester);
      // Collapsed: raw text is not on screen.
      expect(find.textContaining('tun lifecycle'), findsNothing);
      await tester.tap(find.text('查看原始信息'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('tun lifecycle'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.copy_outlined));
      await tester.pump();
      expect(copied, contains('tun lifecycle is transitioning'));
      // Detail open pauses auto-dismiss well past 4.5s.
      await tester.pump(const Duration(seconds: 10));
      expect(find.textContaining('隧道切换中'), findsOneWidget);
      // Closing detail resumes the countdown.
      await tester.tap(find.text('收起原始信息'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(seconds: 6));
      expect(find.textContaining('隧道切换中'), findsNothing);
    });

    testWidgets('queue order and manual close intact at top', (tester) async {
      final state = await _pump(tester, size: const Size(390, 844));
      await state.message('甲');
      await state.message('乙');
      await _settleEnter(tester);
      // Front （乙） sits above the tucked-behind 甲.
      expect(
        tester.getRect(find.text('乙')).top,
        lessThan(tester.getRect(find.text('甲')).top),
      );
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('乙'), findsNothing);
      expect(find.text('甲'), findsOneWidget);
    });
  });
}
