// T590 (user, 2026-12-08): the whole app is one continuous
// horizontal page chain. Every section contributes its face plus
// its first-level pages, in the order they appear in the UI, and
// the sections follow the bottom-bar order:
//
//   首页 → 测速 → 流量统计 → 解锁检测 → 工具箱 → 代理 → 提供者 →
//   高级设置 → 订阅 → 独立节点 → 连接 → 日志 → 设置 → 主题 →
//   基本配置 → 其他设置 → 访问控制 → 资源 → 脚本 → 备份与恢复 →
//   应用设置 → 关于
//
// One swipe moves one station; swiping again keeps walking the
// chain, in either direction. Taps still jump straight to any
// station (the chain position follows). This file is the chain's
// single source of truth: the station inventory, the pager
// adapters the shell drives for in-face pagers （配置's
// subscriptions/nodes slide, 轨迹's connections/logs tabs), and
// the registry that lets a station page pushed through the normal
// entry points recognise itself as a chain station.
//
// A page is a station only when it can be entered with no item
// argument, no result contract and no unsaved-changes guard — a
// swipe has no item context. Editors, forms, scanners, previews
// and per-item pages stay deep pages: they keep the T537
// swipe-back-to-opener and are listed in the T590 report.
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/pages/media_unlock_page.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/views/about.dart';
import 'package:angelamihomo/views/access.dart';
import 'package:angelamihomo/views/application_setting.dart';
import 'package:angelamihomo/views/backup_and_recovery.dart';
import 'package:angelamihomo/views/config/config.dart';
import 'package:angelamihomo/views/other_setting.dart';
import 'package:angelamihomo/views/profiles/scripts.dart';
import 'package:angelamihomo/views/proxies/advanced_settings.dart';
import 'package:angelamihomo/views/proxies/providers.dart';
import 'package:angelamihomo/views/resources.dart';
import 'package:angelamihomo/views/theme.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/widgets/sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TabController;

/// Settle animation for chain-driven route controllers: the same
/// dropped-swipe duration the framework's back gesture uses
/// (mirrored by the T537 controller), so a chain swipe and a plain
/// back swipe feel identical.
const kChainRouteSettleDuration = Duration(milliseconds: 350);

/// Settle animation for chain-driven pagers and faces — the house
/// tab-scroll duration used by every programmatic page move.
const kChainPagerSettleDuration = Duration(milliseconds: 300);

/// Fling threshold for chain gestures, in screen widths per
/// second — the framework back gesture's own threshold.
const kChainFlingVelocity = 1.0;

/// T592: the deliberate-swipe floor, as a fraction of the page
/// width. A release whose travel is under this floor never
/// completes a chain move on velocity alone — a short flick is
/// not a page turn; below the floor (and under half travel) the
/// move settles back. Standard pagers behave the same way: the
/// framework's own page physics will not cross to the next page
/// for a sub-tolerance nudge either.
const kChainFlingMinProgress = 0.1;

/// T592: the travel, as a fraction of the page width, at which a
/// chain move that must PUSH a route (the face layer entering a
/// station page, a station page replacing itself with its
/// neighbour) commits and pushes. The push cannot happen at the
/// first sign of horizontal intent: Navigator.push cancels the
/// active pointer (NavigatorState._cancelActivePointers — the
/// framework's answer to flutter#4770), so the drag dies the
/// instant the guest route lands and the settle decision is
/// taken with whatever progress and velocity exist at that
/// moment. Settling at a few pixels of travel meant the move
/// was decided by whatever the velocity tracker happened to
/// hold at that instant: a flick that had barely crossed the
/// decide threshold completed the push on speed alone, while a
/// deliberate slow drag — whose tracker reads near zero — died
/// at the decide point and sprang back, at both the face layer
/// (station entry) and the route layer (station replace).
/// Gating the push on a third of the page — plus a floored
/// fling at drag end — makes both moves deliberate: under the
/// gate nothing is pushed and nothing moves; past it the move
/// commits.
const kChainPushCommitProgress = 1 / 3;

/// The bottom-bar section order the chain walks.
const chainSectionOrder = <PageLabel>[
  PageLabel.dashboard,
  PageLabel.proxies,
  PageLabel.profiles,
  PageLabel.connections,
  PageLabel.tools,
];

enum ChainStationKind { face, pager, route }

class ChainStation {
  const ChainStation({
    required this.id,
    required this.section,
    required this.kind,
    required this.name,
    this.pagerIndex = 0,
    this.routeType,
    this.routeBuilder,
  });

  /// Stable identity, e.g. `dashboard`, `dashboard.toolbox`.
  final String id;
  final PageLabel section;
  final ChainStationKind kind;

  /// Human-readable station name (report and tests).
  final String name;

  /// For [ChainStationKind.pager]: the page index inside the
  /// section's in-face pager (the face itself is page 0).
  final int pagerIndex;

  /// For [ChainStationKind.route]: the pushed page's widget type,
  /// used to recognise the station when it is pushed through its
  /// normal entry point.
  final Type? routeType;

  /// For [ChainStationKind.route]: builds the page exactly as its
  /// normal entry point presents it (same scaffold wrap, same
  /// arguments — stations are argument-free by definition).
  final WidgetBuilder? routeBuilder;

  bool get isFace => kind == ChainStationKind.face;

  @override
  String toString() => 'ChainStation($id)';
}

/// Drives one section's in-face pager （配置's slide pages,
/// 轨迹's tab bar view) from the chain's gesture layers. The
/// pager's owner registers its adapter while it is alive.
abstract class ChainPagerAdapter {
  /// Current fractional page (integer when settled).
  double get page;

  int get pageCount;

  /// Follow-the-finger positioning during a chain drag.
  void dragTo(double page);

  /// Instant repositioning (used to pre-stage the neighbouring
  /// section's pager before a cross-section drag reveals it).
  void jumpToPage(int page);

  /// Animated settle to [page] after a chain drag ends.
  Future<void> settleTo(int page);
}

class PageControllerChainPagerAdapter implements ChainPagerAdapter {
  PageControllerChainPagerAdapter(this.controller, {required this.pageCount});

  final PageController controller;

  @override
  final int pageCount;

  @override
  double get page => controller.hasClients
      ? (controller.page ?? controller.initialPage.toDouble())
      : controller.initialPage.toDouble();

  @override
  void dragTo(double page) {
    if (!controller.hasClients) return;
    final position = controller.position;
    final pixels = page * position.viewportDimension;
    position.jumpTo(
      pixels.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  @override
  void jumpToPage(int page) {
    if (!controller.hasClients) return;
    controller.jumpToPage(page);
  }

  @override
  Future<void> settleTo(int page) async {
    if (!controller.hasClients) return;
    await controller.animateToPage(
      page,
      duration: kChainPagerSettleDuration,
      curve: AppCurves.easeOut,
    );
  }
}

class TabControllerChainPagerAdapter implements ChainPagerAdapter {
  TabControllerChainPagerAdapter(this.controller);

  final TabController controller;

  @override
  double get page => controller.index + controller.offset;

  @override
  int get pageCount => controller.length;

  @override
  void dragTo(double page) {
    if (controller.indexIsChanging) return;
    final offset = (page - controller.index).clamp(-1.0, 1.0);
    if (offset != controller.offset) {
      controller.offset = offset;
    }
  }

  @override
  void jumpToPage(int page) {
    if (controller.index == page) return;
    controller.index = page;
  }

  @override
  Future<void> settleTo(int page) async {
    controller.animateTo(
      page,
      duration: kChainPagerSettleDuration,
      curve: AppCurves.easeOut,
    );
  }
}

/// The face layer's handle for the route layer: a chain route
/// swiping forward into the next section pre-jumps the face
/// PageView under the (opaque) route, so the pop that ends the
/// gesture reveals the right face.
abstract class ChainFaceDriver {
  /// The section the face layer currently shows.
  PageLabel? get currentSection;

  /// Instantly shows [section]'s face (no animation — the caller
  /// is covered by a route or mid-drag).
  void jumpToSection(PageLabel section);
}

class PageChainController {
  final Map<PageLabel, ChainPagerAdapter> _pagers = {};

  /// Registered by the shell's face layer while it is alive.
  ChainFaceDriver? faceDriver;

  /// Test seam: when set, [fullChain] and the neighbour lookups
  /// walk this list instead of the production inventory, so the
  /// chain mechanics can be exercised with lightweight pages.
  /// Production code never sets it.
  @visibleForTesting
  List<ChainStation>? debugChainOverride;

  final Map<PageLabel, int> _stagedPagerJumps = {};

  void registerPager(PageLabel section, ChainPagerAdapter adapter) {
    _pagers[section] = adapter;
    // A cross-section chain drag may have staged a landing page
    // for this section before its face was first built (faces are
    // paged in lazily); apply it the moment the pager exists.
    final staged = _stagedPagerJumps.remove(section);
    if (staged != null) {
      adapter.jumpToPage(staged);
    }
  }

  void unregisterPager(PageLabel section, ChainPagerAdapter adapter) {
    if (_pagers[section] == adapter) {
      _pagers.remove(section);
    }
  }

  ChainPagerAdapter? pagerFor(PageLabel section) => _pagers[section];

  /// Lands [section]'s pager on [page] now if the pager is alive,
  /// or the moment it registers.
  void stagePagerJump(PageLabel section, int page) {
    final adapter = _pagers[section];
    if (adapter != null) {
      adapter.jumpToPage(page);
    } else {
      _stagedPagerJumps[section] = page;
    }
  }

  /// Drops a staged jump staged earlier (a cancelled drag), when
  /// it is still the staged value.
  void clearStagedPagerJump(PageLabel section, int page) {
    if (_stagedPagerJumps[section] == page) {
      _stagedPagerJumps.remove(section);
    }
  }

  /// The flattened chain over [sections] (bottom-bar order).
  List<ChainStation> stationsFor(List<PageLabel> sections) {
    final override = debugChainOverride;
    if (override != null) {
      return [
        for (final station in override)
          if (sections.contains(station.section)) station,
      ];
    }
    return [for (final section in sections) ...sectionStations(section)];
  }

  /// The full production chain, in bottom-bar order.
  List<ChainStation> get fullChain =>
      debugChainOverride ?? stationsFor(chainSectionOrder);

  ChainStation? stationById(String id) {
    for (final station in fullChain) {
      if (station.id == id) return station;
    }
    return null;
  }

  ChainStation? previousOf(ChainStation station, [List<ChainStation>? chain]) {
    final list = chain ?? fullChain;
    final index = list.indexWhere((item) => item.id == station.id);
    return index > 0 ? list[index - 1] : null;
  }

  ChainStation? nextOf(ChainStation station, [List<ChainStation>? chain]) {
    final list = chain ?? fullChain;
    final index = list.indexWhere((item) => item.id == station.id);
    return index >= 0 && index < list.length - 1 ? list[index + 1] : null;
  }

  /// Recognises a station page pushed through its normal entry
  /// point: the pushed [child] itself, or — when the entry wraps
  /// the page in an [AdaptiveSheetScaffold] — the scaffold's body.
  /// Only stations of the section the user is currently in can be
  /// recognised — the same page type pushed from somewhere else
  /// (a toolbox entry, a search hit) stays a deep page.
  ChainStation? stationForPushedWidget(Widget child, PageLabel section) {
    Type? bodyType;
    if (child is AdaptiveSheetScaffold) {
      bodyType = child.body.runtimeType;
    }
    for (final station in sectionStations(section)) {
      if (station.kind != ChainStationKind.route) continue;
      if (station.routeType == child.runtimeType ||
          station.routeType == bodyType) {
        return station;
      }
    }
    return null;
  }

  List<ChainStation> sectionStations(PageLabel section) {
    final override = debugChainOverride;
    if (override != null) {
      // The override replaces the chain wholesale: every lookup
      // (current station, neighbours, entry recognition) must
      // speak about the same station set, or a station derived
      // here would not be found by id in the active chain.
      return [
        for (final station in override)
          if (station.section == section) station,
      ];
    }
    return switch (section) {
      PageLabel.dashboard => _dashboardStations,
      PageLabel.proxies => _proxiesStations,
      PageLabel.profiles => _profilesStations,
      PageLabel.connections => _connectionsStations,
      PageLabel.tools => _toolsStations,
      _ => [ChainStation(id: section.name, section: section, kind: ChainStationKind.face, name: section.name)],
    };
  }
}

final pageChain = PageChainController();

ChainStation _face(PageLabel section, String name) => ChainStation(
  id: section.name,
  section: section,
  kind: ChainStationKind.face,
  name: name,
);

ChainStation _route(
  PageLabel section,
  String suffix,
  String name,
  Type type,
  WidgetBuilder builder,
) => ChainStation(
  id: '${section.name}.$suffix',
  section: section,
  kind: ChainStationKind.route,
  name: name,
  routeType: type,
  routeBuilder: builder,
);

Widget _sheetPage(String title, Widget body) {
  return AdaptiveSheetScaffold(
    type: SheetType.page,
    title: title,
    body: body,
  );
}

final _dashboardStations = <ChainStation>[
  _face(PageLabel.dashboard, '首页'),
  _route(PageLabel.dashboard, 'speedTest', '测速', SpeedTestPage, (_) => const SpeedTestPage()),
  _route(PageLabel.dashboard, 'trafficStats', '流量统计', TrafficStatsPage, (_) => const TrafficStatsPage()),
  _route(PageLabel.dashboard, 'mediaUnlock', '解锁检测', MediaUnlockPage, (_) => const MediaUnlockPage()),
  _route(PageLabel.dashboard, 'toolbox', '工具箱', ToolboxPage, (_) => const ToolboxPage()),
];

final _proxiesStations = <ChainStation>[
  _face(PageLabel.proxies, '代理'),
  _route(PageLabel.proxies, 'providers', '提供者', ProvidersView, (_) => const ProvidersView(type: SheetType.page)),
  _route(
    PageLabel.proxies,
    'advancedSettings',
    '高级设置',
    ProxiesAdvancedSettings,
    (_) => _sheetPage(appLocalizations.advancedSettings, const ProxiesAdvancedSettings()),
  ),
];

final _profilesStations = <ChainStation>[
  _face(PageLabel.profiles, '订阅'),
  const ChainStation(
    id: 'profiles.nodes',
    section: PageLabel.profiles,
    kind: ChainStationKind.pager,
    name: '独立节点',
    pagerIndex: 1,
  ),
];

final _connectionsStations = <ChainStation>[
  _face(PageLabel.connections, '连接'),
  const ChainStation(
    id: 'connections.logs',
    section: PageLabel.connections,
    kind: ChainStationKind.pager,
    name: '日志',
    pagerIndex: 1,
  ),
];

final _toolsStations = <ChainStation>[
  _face(PageLabel.tools, '设置'),
  _route(PageLabel.tools, 'palace', '主题', PalaceView, (_) => const PalaceView()),
  _route(PageLabel.tools, 'config', '基本配置', ConfigView, (_) => _sheetPage(appLocalizations.basicConfig, const ConfigView())),
  _route(PageLabel.tools, 'otherSetting', '其他设置', OtherSettingView, (_) => _sheetPage(appLocalizations.otherSettings, const OtherSettingView())),
  if (system.isAndroid)
    _route(PageLabel.tools, 'access', '访问控制', AccessView, (_) => _sheetPage(appLocalizations.appAccessControl, const AccessView())),
  _route(PageLabel.tools, 'resources', '资源', ResourcesView, (_) => const ResourcesView()),
  _route(PageLabel.tools, 'scripts', '脚本', ScriptsView, (_) => const ScriptsView()),
  _route(PageLabel.tools, 'backup', '备份与恢复', BackupAndRecovery, (_) => _sheetPage(appLocalizations.backupAndRecovery, const BackupAndRecovery())),
  _route(PageLabel.tools, 'application', '应用设置', ApplicationSettingView, (_) => _sheetPage(appLocalizations.application, const ApplicationSettingView())),
  _route(PageLabel.tools, 'about', '关于', AboutView, (_) => _sheetPage(appLocalizations.about, const AboutView())),
];
