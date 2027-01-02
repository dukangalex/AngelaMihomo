/// T528 (production, 2026-12-04): the block home —
/// the dashboard hero as an interlocking set of
/// rounded blocks, replacing the ribbon figure-8
/// (user ruling 2026-12-04 22:08: the panel switches
/// directly to the block layout, the tetris-panel-
/// samples8 v8 set is the design authority).
///
/// Geometry, palette and translucency tokens port
/// the sample generator (tetris-panel-samples8/
/// gen.py + the samples7 token table) one for one:
/// superellipse corners (control inset 0.36r),
/// tongue-and-groove knobs chained along the
/// reading direction on the invisible grid lines,
/// per-block two-stop gradients over a translucent
/// backing, top/bottom rim light and a two-layer
/// drop shadow. The phone layout is a 411-wide
/// design space; the desktop layout is the samples'
/// 2220-wide three-column design space, drawn by
/// the same pieces reflowed — one component set,
/// one logic path.
///
/// Nothing here owns business logic: [BlockHomeHero]
/// wires the panel to the exact provider paths the
/// ribbon hero (and the orbit hero before it) used —
/// start/stop, the VPN/TUN and system-proxy toggles,
/// node selection and delay test, the subscription
/// refresh, the zodiac theme switch and every
/// readout tap land where they always landed (user
/// 2026-12-03 20:39, carried over: only the figure
/// differs). The layout settings （版面设置） act on
/// the blocks as the follow-up ruling redefines
/// them: opacity drives the block-face alpha tokens,
/// the font scale and label colour ride along, and
/// the new module-gap setting scales the gaps
/// between blocks; the retired track width is gone.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/media_unlock_page.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/tailscale.dart';
import 'package:angelamihomo/views/config/tailscale_common.dart';
import 'package:angelamihomo/views/profiles/add_profile.dart';
import 'package:angelamihomo/views/proxies/common.dart' as proxies_common;
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
// TextDirection is hidden from intl: the layout uses
// dart:ui's (via the framework exports), intl's
// same-named bidi class would shadow it.
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import 'profile_info.dart';
import 'profile_picker_sheet.dart';
import 'quick_options.dart';
import 'core_status_dialog.dart';
import 'intranet_ip.dart';
import 'block_home_palette.dart';
import 'power_button.dart';
import 'tile.dart';

export 'block_home_palette.dart';
export 'power_button.dart';

import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/views/connection/connections.dart';

/// The readings that advance on their own clocks —
/// the run duration and the live rates on the 1 s
/// tick, the connection / memory readouts on the
/// 2 s poll, the subscription's updated-ago line
/// with them. Production hands the panel a
/// [ValueListenable] of these (see
/// [BlockHomeData.liveValues]) so a tick rebuilds
/// only the text slots that read them, never the
/// whole hero; fixtures omit it and the plain
/// fields below are the whole story.
typedef BlockHomeLiveValues = ({
  String? durationText,
  String downRate,
  String upRate,
  String updatedAgo,
  String connectionsValue,
  String connectionsFootnote,
  String memoryValue,
});

/// All home entries plus interaction state for the
/// block panel. [BlockHomeHero] fills this from the
/// live providers; tests drive the same widget with
/// fixture data. Labels and values travel separately
/// (the ribbon's merged "label value" strings are
/// split) because the blocks set them in different
/// type slots.
class BlockHomeData {
  /// The live readings channel (batch D): when set,
  /// the duration / rates / updated-ago / connection
  /// / memory slots read from it and rebuild alone
  /// on a tick; the matching plain fields carry the
  /// same values at build time (the seat measurement
  /// and the scope-less fallback read those). Null
  /// in fixtures and previews.
  final ValueListenable<BlockHomeLiveValues>? liveValues;
  // Hero block — core state.
  final String statusLabel; // 连接状态
  final String statusValue; // 已连接 / service-ready line
  final bool statusLit; // status check badge lit (connected)

  /// The power well's honest motion state. Null =
  /// derive from [statusLit] (fixtures / previews);
  /// production passes the real lifecycle state.
  final PowerButtonState? powerState;
  final String durationLabel; // 连接时长
  final String? durationText; // elapsed run time, if running
  final String powerHint; // footer hint line

  // T605 batch 5 (v6 cluster composition): the
  // control cabin's mode row presents the outbound
  // mode as a full-capsule segmented display — the
  // three segment labels and the selected index.
  // 2026-12-12 (user ruling): tapping a segment
  // selects that mode directly (see
  // [BlockHomeData.onModeSelect]); the mode sheet
  // with its descriptions stays reachable from the
  // row outside the capsule, a long-press on a
  // segment, and tapping the already-selected
  // segment. Empty = fall back to the plain entry
  // row.
  final List<String> modeSegments;
  final int modeIndex;

  /// T605 batch 5: the 'in use' badge on the
  /// subscription card's header row (null = no
  /// badge — no current profile).
  final String? subscriptionBadge;

  /// T605 batch 5: the subscription chain's header
  /// label ('当前订阅'), seated left on the header
  /// row beside the badge. Empty = no label.
  final String subscriptionLabel;

  /// T605 batch 5: the data tiles' footnotes, seated
  /// at the label row's right end (phone) / on their
  /// own line under the value (desktop). Empty = the
  /// tile carries no footnote; the reserved line
  /// keeps the tile's rhythm either way.
  final String trafficFootnote;
  final String connectionsFootnote;
  final String memoryFootnote;
  final String intranetFootnote;

  // Switch / entry row.
  final String modeLabel;
  final String tunLabel; // desktop form （虚拟网卡）
  final String tunCompactLabel; // phone form (VPN)
  final bool tunOn;
  final String sysProxyLabel;
  final bool sysProxyOn;

  // No ⓘ symbols on the start card (2026-12-25 user
  // ruling: the front page stays clean). The both-on
  // guide lives on the settings/sheet items instead —
  // TUNItem, SystemProxyItem, VPNItem and
  // VpnSystemProxyItem each carry its ⓘ trailing, and
  // tapping a switch row's body opens that sheet.
  final String unlockLabel;
  final String toolboxLabel;

  // Node group + intranet.
  final String groupLabel; // 节点选择
  final String groupName;
  final String groupLocation;
  final String intranetLabel;
  final String intranetValue; // half-masked, as production shows it

  // Small statistics.
  final String connectionsLabel;
  final String connectionsValue;
  final String todayTrafficLabel;
  final String todayTrafficValue;
  final String memoryLabel;
  final String memoryValue;

  // Node line (name + delay + speed-test button).
  final String nodeName;
  final String? nodeDelay; // bare value text ('230 ms'); null = no reading
  final String speedTestLabel; // word printed beside the latency ('当前节点')

  /// A delay probe for the current node is in flight
  /// (T532): the delay store's in-flight placeholder
  /// (value 0, the same signal the proxy cards read).
  /// The speed-test button animates while this is set,
  /// and since T555 the delay slot itself carries the
  /// news too: [testingLabel] pulses in the slot the
  /// reading vacated, so a linked test (subscription
  /// update, node switch) never reads as a silent
  /// number swap.
  final bool nodeTesting;

  /// The word the delay slot shows while [nodeTesting]
  /// is set (the shared globalDelayTesting string, the
  /// same word the proxies page and the status light
  /// use). Empty in scope-less fixtures, which then
  /// fall back to the bare pulsing slot.
  final String testingLabel;

  // Zodiac strip.
  final String zodiacLabel; // 主题 (T568: shortened from 星座主题）
  final String activeZodiac;
  final void Function(String signId) onZodiacTap;

  // Subscription block. The usage pieces are
  // nullable: a profile without usage data (or no
  // profile at all) simply omits them.
  final String subscriptionName;
  final String updatedLabel; // 更新时间
  final String updatedAgo;
  final String? remainingLabel;
  final String? remainingValue;
  final String? totalLabel;
  final String? totalValue;
  final String? expiryLabel;
  final String? expiryValue; // '2027-11-22'
  final String? usedLabel;
  final String? usedValue; // '927.72 GB (90.6%)'
  final String? remainingText; // '剩余 96.28 GB (9.4%)'
  final String? remainingPctText; // '剩余 9.4%' (desktop form)

  /// T649: the usage bar's fill — the REMAINING
  /// fraction (0..1), as the approved desktop
  /// sample draws it (856.20 of 1024.00 GB fills
  /// 84% of the track). Null (no usage data, or an
  /// unlimited plan) seats no bar; the stats row
  /// keeps its rhythm either way.
  final double? usageRemainingFraction;
  final String downLabel; // 下行速率
  final String upLabel; // 上行速率
  final String? downRate;
  final String? upRate;

  /// The subscription refresh button's live state:
  /// it spins while a refresh runs and dims when the
  /// current profile cannot refresh; its tap
  /// refreshes the subscription (null = inert).
  final bool wheelUpdating;
  final bool wheelEnabled;
  final VoidCallback? onWheelTap;

  // The home layout settings （版面设置）, resolved by
  // the production wrapper from the persisted
  // AppSettingProps; fixtures take the defaults,
  // which are the shipped presentation.
  // [opacitySetting] is the stored 0..1 value
  // (PorcelainSurface scale); [labelColor] null =
  // the default ink; [customBackgroundActive] only
  // turns on the text halo that keeps labels
  // readable over a user-picked background image.
  final double opacitySetting;
  final double gapScale; // module-gap setting (1.0 = standard)
  final double fontScale;
  final Color? labelColor;
  final bool customBackgroundActive;

  final VoidCallback onPower;
  final VoidCallback? onPowerLongPress;

  /// Desktop hover hints for the hidden long-presses
  /// (2026-12-22). Carried as data because the panel
  /// benches pump without localizations loaded;
  /// empty means no hint.
  final String powerLongPressHint;
  final String groupLongPressHint;
  final String modeLongPressHint;
  final VoidCallback onSelectNode;
  final VoidCallback? onGroupLongPress;
  final VoidCallback onTestNode;

  /// T538: the node line body's tap — the current exit
  /// IP's full detail. Only the round speed-test
  /// button at the row's right end keeps [onTestNode].
  final VoidCallback onNodeInfo;

  /// The mode row outside the segmented capsule —
  /// opens the mode sheet (descriptions + picker).
  final VoidCallback onMode;

  /// 2026-12-12 (user ruling): a tap on segment
  /// [index] of the mode capsule selects that mode
  /// immediately, through the same real switch path
  /// the sheet uses. Null (previews / fixtures)
  /// keeps the whole row on [onMode].
  final ValueChanged<int>? onModeSelect;
  final VoidCallback onToggleTun;

  /// T570: the VPN block's body tap — it opens the
  /// VPN settings sheet (the sheet the block's
  /// long-press used to open). The switch keeps
  /// [onToggleTun] alone, through the detector on
  /// the painted switch: body taps never toggle and
  /// switch taps never open the sheet.
  final VoidCallback? onTunSettings;
  final VoidCallback onToggleSysProxy;

  /// T570: the system-proxy block's body tap — it
  /// opens the system-proxy settings sheet (the
  /// sheet the block's long-press used to open).
  /// The switch keeps [onToggleSysProxy] alone,
  /// through its own hit zone.
  final VoidCallback? onSysProxySettings;
  final VoidCallback onUnlock;
  final VoidCallback onToolbox;

  /// combined52: the Tailscale row inside the launch
  /// card (moved out of the top bar; the top bar keeps
  /// only the title and the nine-grid). Null in
  /// previews/fixtures renders the row's static form.
  final VoidCallback? onOpenTailscale;

  /// The subscription card's body taps (centre/name
  /// and the usage row): both open the profile picker
  /// sheet (2026-12-21 ruling). The refresh wheel,
  /// the rates' speed-test seat and every other card
  /// control keep their own detectors above these.
  final VoidCallback onLowerCentre;
  final VoidCallback onLowerSelect;
  final VoidCallback onMemory;
  final VoidCallback onIntranetIp;
  final VoidCallback onTodayTraffic;
  final VoidCallback onConnections;
  final VoidCallback onSpeedTest;

  /// Desktop wide bottom row (2026-12-19 sample): today's
  /// traffic trend beside the theme card. [trendValues] are
  /// the day's hourly totals (bytes, up+down); empty renders
  /// the honest empty line, never an invented curve.
  final String trendLabel;
  final List<double> trendValues;
  final String trendEmptyLabel;
  final String trendNowLabel;
  final VoidCallback? onTrendTap;

  const BlockHomeData({
    this.liveValues,
    this.modeSegments = const [],
    this.modeIndex = 0,
    this.subscriptionBadge,
    this.subscriptionLabel = '',
    this.trafficFootnote = '',
    this.connectionsFootnote = '',
    this.memoryFootnote = '',
    this.intranetFootnote = '',
    required this.statusLabel,
    required this.statusValue,
    required this.statusLit,
    this.powerState,
    required this.durationLabel,
    required this.durationText,
    required this.powerHint,
    required this.modeLabel,
    required this.tunLabel,
    required this.tunCompactLabel,
    required this.tunOn,
    required this.sysProxyLabel,
    required this.sysProxyOn,
    required this.unlockLabel,
    required this.toolboxLabel,
    required this.groupLabel,
    required this.groupName,
    required this.groupLocation,
    required this.intranetLabel,
    required this.intranetValue,
    required this.connectionsLabel,
    required this.connectionsValue,
    required this.todayTrafficLabel,
    required this.todayTrafficValue,
    required this.memoryLabel,
    required this.memoryValue,
    required this.nodeName,
    required this.nodeDelay,
    required this.speedTestLabel,
    this.nodeTesting = false,
    this.testingLabel = '',
    required this.zodiacLabel,
    required this.activeZodiac,
    required this.onZodiacTap,
    required this.subscriptionName,
    required this.updatedLabel,
    required this.updatedAgo,
    required this.remainingLabel,
    required this.remainingValue,
    required this.totalLabel,
    required this.totalValue,
    required this.expiryLabel,
    required this.expiryValue,
    required this.usedLabel,
    required this.usedValue,
    required this.remainingText,
    required this.remainingPctText,
    this.usageRemainingFraction,
    required this.downLabel,
    required this.upLabel,
    required this.downRate,
    required this.upRate,
    this.wheelUpdating = false,
    this.wheelEnabled = false,
    this.onWheelTap,
    this.opacitySetting = PorcelainSurface.defaultSetting,
    this.gapScale = 1.0,
    this.fontScale = 1.0,
    this.labelColor,
    this.customBackgroundActive = false,
    required this.onPower,
    this.onPowerLongPress,
    this.powerLongPressHint = '',
    this.groupLongPressHint = '',
    this.modeLongPressHint = '',
    required this.onSelectNode,
    this.onGroupLongPress,
    required this.onTestNode,
    required this.onNodeInfo,
    required this.onMode,
    this.onModeSelect,
    required this.onToggleTun,
    this.onTunSettings,
    required this.onToggleSysProxy,
    this.onSysProxySettings,
    required this.onUnlock,
    required this.onToolbox,
    this.onOpenTailscale,
    required this.onLowerCentre,
    required this.onLowerSelect,
    required this.onMemory,
    required this.onIntranetIp,
    required this.onTodayTraffic,
    required this.onConnections,
    required this.onSpeedTest,
    this.trendLabel = '',
    this.trendValues = const [],
    this.trendEmptyLabel = '',
    this.trendNowLabel = '',
    this.onTrendTap,
  });
}

/// The homepage token table: the one module-surface
/// gradient pair, the single translucency ladder
/// (backing / main / secondary / zodiac alphas),
/// the structural inks and the rim/shadow values.
/// Dark and light carry the same structure; only
/// the values differ, exactly as the samples ship.
///
/// T532 re-derivation of the ladder (user ruling
/// 2026-12-05: the v6 build read SOLID on the real
/// phone): the samples' numbers composite backing +
/// gradient to ≈0.87 opaque on the main tier — tuned
/// against the samples' bright nebula, where a 13%
/// show-through still carried texture. The production
/// backdrop is a smooth gradient: the same 13%
/// carries nothing and the blocks read as flat solids,
/// and the opacity-ratio path could push the gradient
/// alpha into its 0.97 clamp at high user settings —
/// literally solid. The ladder now targets the
/// COMPOSITE (backing + gradient): main ≈0.68 dark /
/// ≈0.70 light, sub ≈0.60/0.63, zodiac ≈0.57/0.60 —
/// a genuine third of the field shows through — and
/// the painter clamps the composite itself to
/// [0.30, 0.88] at any user opacity setting, so no
/// setting can ever make a block solid or invisible.
///
/// T557 retune (2026-12-06, the user's 「看起来是平的」):
/// the composite ladder above is untouched — what
/// changed is the MODELING inside each piece. The tier
/// gradients' top→bottom lightness step roughly
/// tripled (hue and saturation kept), the top sheen
/// now covers every tier (see [_sheenAlpha]), and the
/// two exterior shadows plus the top rim carry more
/// alpha. Same pass structure, no new blur anywhere,
/// PorcelainSurface untouched: the pieces read as
/// bodies with volume instead of flat decals at the
/// same size, so the T554 fit account is unaffected.
class BlockPalette {
  final Brightness brightness;
  final Color backFill;
  final double backAlpha;
  final double mainAlpha;
  final double subAlpha;
  final double zodiacAlpha;

  /// The ONE homepage module-surface token set.
  /// Every outer module (subscription chain, status
  /// hub, meter/tool tiles and dock, theme card)
  /// reads [moduleGradient]; nested surfaces (the
  /// status hub's control cabin and the refresh
  /// wheel's disc) step to [moduleInsetGradient].
  /// Representative-colour edition (2026-12-14): both
  /// shades derive from the active sign's surface /
  /// surfaceVariant tokens — the background's own hue
  /// stepped down, matte, borderless — resolved in
  /// [BlockHomePanel] through [withThemeColors].
  final (Color, Color) moduleGradient;
  final (Color, Color) moduleInsetGradient;
  final double moduleInsetAlpha;

  /// T620 (user direction 2026-12-10: 「所有模块加点
  /// 光泽，像瓷器表面那种光泽」): the static
  /// porcelain-glaze sheen's peak alpha, worn by
  /// EVERY homepage module over the unified surface
  /// tokens. A broad, soft specular band — glaze,
  /// not mirror or plastic — painted under the
  /// content so text contrast never pays for it.
  final double glazeOp;
  final Color title;
  final Color aux;
  final Color off;
  final Color icon;
  final Color accent;

  /// The dynamic-value colour (T532, user ruling
  /// 2026-12-05: 「开关配色跟随主题，包括首页能变动的
  /// 数值」 — the hard-coded bright green is deleted).
  /// Resolved by [BlockHomePanel] from the active
  /// zodiac theme's accent slot — the single theme
  /// authority — so every live number (duration,
  /// delay, traffic, rates, subscription figures) and
  /// the lit status faces repaint the moment the theme
  /// changes. The const palettes below carry only the
  /// no-zodiac fallback (the skeleton accent); production
  /// always has a zodiac in scope.
  /// T568: the plump dome's sheen and shade strengths
  /// for the sub-tier pieces (the control cluster and
  /// the data tiles — the finalized sample's two
  /// plump families). The dome is a single vertical
  /// gradient: a bright crown fading through the
  /// piece's own face into a soft bottom shade, so
  /// the card reads as a rounded solid in both
  /// themes — the light face carries the fullness
  /// too (the user's explicit call on the sample).
  final double plumpSheenOp;
  final double plumpShadeOp;

  final Color valueColor;

  /// The switch track's lit colour (T532): resolved by
  /// [BlockHomePanel] from the app-wide switch theme
  /// (zodiacSwitchTheme — the one styling source every
  /// Material switch in the app reads), so the block
  /// switches wear the same lit face as every other
  /// switch. Fallback: [valueColor].
  final Color switchTrack;

  /// The switch thumb's lit colour (T588): resolved the
  /// same way as [switchTrack] — the switch theme's
  /// selected thumb (the selected gradient's end, the
  /// secondary for solid faces) — so the whole lit
  /// switch, track and thumb, wears the active theme.
  /// Before T588 the block thumb was a hard-coded white
  /// and only the track followed the theme. Fallback:
  /// white, the const palettes' value.
  final Color switchThumb;
  final double glowOp;
  final Color divider;
  final Color chipFill;
  final Color track;

  const BlockPalette._({
    required this.brightness,
    required this.backFill,
    required this.backAlpha,
    required this.mainAlpha,
    required this.subAlpha,
    required this.zodiacAlpha,
    required this.moduleGradient,
    required this.moduleInsetGradient,
    required this.moduleInsetAlpha,
    required this.glazeOp,
    required this.title,
    required this.aux,
    required this.off,
    required this.icon,
    required this.accent,
    required this.plumpSheenOp,
    required this.plumpShadeOp,
    required this.valueColor,
    required this.switchTrack,
    required this.switchThumb,
    required this.glowOp,
    required this.divider,
    required this.chipFill,
    required this.track,
  });

  // T565 (user amendment 2026-12-07, 模块再加点饱满）:
  // both palettes carry a touch more body than the
  // approved sample — tier fills a step denser, the
  // top rim and the soft shadows a step stronger.
  // Presence, not decoration: the fills stay
  // translucent (the T532 show-through ranges hold)
  // and no colour is added. 2026-12-16 (user:
  // 模块要厚实、圆润、悬浮） one more step the same
  // way in both brightnesses — tier/inset fills
  // denser, glaze and foot shade stronger; every hue
  // and the layout stay exactly as they were.
  // 2026-12-27 (user: 模块饱满厚实去漏光、加强悬浮感）:
  // the decisive step — tier fills 0.84–0.92 so the
  // backdrop no longer leaks through the module body,
  // inset/glaze/sheen/foot-shade all a step stronger,
  // and the grounding back shade deepens so the raised
  // body separates from the field. Hues and layout
  // unchanged; float is still lightness, no shadow.
  static const BlockPalette dark = BlockPalette._(
    brightness: Brightness.dark,
    backFill: Color(0xFF03050A),
    backAlpha: 0.30,
    mainAlpha: 1.0,
    subAlpha: 1.0,
    zodiacAlpha: 1.0,
    // Representative-colour edition: the no-zodiac
    // fallback is the default sign's (sagittarius royal
    // purple) module shade — surface 1F1B27 stepped
    // lighter at the crown, darker at the foot; inset
    // likewise from surfaceVariant 2C2538. Production
    // always resolves the active sign's own shades
    // through withThemeColors.
    moduleGradient: (Color(0xFF35323D), Color(0xFF1C1823)),
    moduleInsetGradient: (Color(0xFF413B4C), Color(0xFF282132)),
    moduleInsetAlpha: 1.0,
    glazeOp: 0.05,
    title: Color(0xFFF4F3F6),
    aux: Color(0xFFDDDBE1),
    off: Color(0xFF9A94A8),
    icon: Color(0xFFDDDBE1),
    accent: Color(0xFFA28CCF),
    plumpSheenOp: 0.10,
    plumpShadeOp: 0.14,
    valueColor: Color(0xFFA28CCF),
    switchTrack: Color(0xFFA28CCF),
    switchThumb: Color(0xFFFFFFFF),
    glowOp: 0.16,
    divider: Color(0x21C8D7EB),
    chipFill: Color(0x0DFFFFFF),
    track: Color(0x24FFFFFF),
  );

  static const BlockPalette light = BlockPalette._(
    brightness: Brightness.light,
    backFill: Color(0xFFFFFFFF),
    backAlpha: 0.26,
    mainAlpha: 1.0,
    subAlpha: 1.0,
    zodiacAlpha: 1.0,
    // Representative-colour edition: sagittarius light
    // module F9F9F9 (near-porcelain lift) and inner
    // EBEAEE, crown/foot stepped as the dark pair.
    moduleGradient: (Color(0xFFFAFAFA), Color(0xFFE0E0E0)),
    moduleInsetGradient: (Color(0xFFECEBF0), Color(0xFFD4D3D6)),
    moduleInsetAlpha: 1.0,
    glazeOp: 0.05,
    title: Color(0xFF262130),
    aux: Color(0xFF464054),
    off: Color(0xFF7A7388),
    icon: Color(0xFF464054),
    accent: Color(0xFF4F3681),
    plumpSheenOp: 0.12,
    plumpShadeOp: 0.08,
    valueColor: Color(0xFF4F3681),
    switchTrack: Color(0xFF4F3681),
    switchThumb: Color(0xFFFFFFFF),
    glowOp: 0.38,
    divider: Color(0x21172B42),
    chipFill: Color(0x0D172B42),
    track: Color(0x1F172B42),
  );

  static BlockPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// The theme-resolved copy (T532; representative-
  /// colour edition 2026-12-14): every structural value
  /// stays the const palette's; the theme-derived
  /// colours — dynamic values, switch track/thumb, the
  /// module/inset surface shades and the title/aux/icon
  /// inks — are swapped in from the active sign. The accent rides the same
  /// constellation slot as [valueColor]; the const
  /// palettes' blue is only the no-zodiac fallback, so
  /// the group/intranet/node-line icons repaint with
  /// the theme instead of staying fixed blue.
  BlockPalette withThemeColors({
    required Color valueColor,
    required Color switchTrack,
    required Color switchThumb,
    (Color, Color)? moduleGradient,
    (Color, Color)? moduleInsetGradient,
    Color? title,
    Color? aux,
    Color? icon,
  }) {
    return BlockPalette._(
      brightness: brightness,
      backFill: backFill,
      backAlpha: backAlpha,
      mainAlpha: mainAlpha,
      subAlpha: subAlpha,
      zodiacAlpha: zodiacAlpha,
      moduleGradient: moduleGradient ?? this.moduleGradient,
      moduleInsetGradient: moduleInsetGradient ?? this.moduleInsetGradient,
      moduleInsetAlpha: moduleInsetAlpha,
      glazeOp: glazeOp,
      title: title ?? this.title,
      aux: aux ?? this.aux,
      off: off,
      icon: icon ?? this.icon,
      accent: valueColor,
      plumpSheenOp: plumpSheenOp,
      plumpShadeOp: plumpShadeOp,
      valueColor: valueColor,
      switchTrack: switchTrack,
      switchThumb: switchThumb,
      glowOp: glowOp,
      divider: divider,
      chipFill: chipFill,
      track: track,
    );
  }

  /// Desktop polish (2026-12-20, user: 桌面端没手机端
  /// 顺眼): on desktop-class surfaces the same face
  /// reads washed out — the card is far larger, the
  /// backdrop glow shows through a wider translucent
  /// field, and the white glaze lifts the whole face
  /// toward the background until card and ground
  /// merge. The phone stack keeps the palette above
  /// untouched; every desktop kind (wide/duo/trio)
  /// deepens the module face toward black (hue kept,
  /// saturation eased), raises the tier alphas so
  /// less glow bleeds through, and quiets the glaze,
  /// so the card stands off the muted ground the way
  /// the phone's does. Light faces deepen a step the
  /// same way. No hue is invented and no ink moves.
  BlockPalette forDesktop() {
    final dark = brightness == Brightness.dark;
    (Color, Color) deepen((Color, Color) pair, double crown, double foot) {
      Color step(Color c, double t) {
        final hsl = HSLColor.fromColor(c);
        final eased = hsl
            .withSaturation(hsl.saturation * (dark ? 0.88 : 0.94))
            .toColor();
        return Color.lerp(eased, const Color(0xFF000000), t)!;
      }

      return (step(pair.$1, crown), step(pair.$2, foot));
    }

    return BlockPalette._(
      brightness: brightness,
      backFill: backFill,
      backAlpha: backAlpha,
      mainAlpha: 1.0,
      subAlpha: 1.0,
      zodiacAlpha: 1.0,
      moduleGradient: deepen(
        moduleGradient,
        dark ? 0.22 : 0.05,
        dark ? 0.30 : 0.09,
      ),
      moduleInsetGradient: deepen(
        moduleInsetGradient,
        dark ? 0.14 : 0.04,
        dark ? 0.20 : 0.07,
      ),
      moduleInsetAlpha: 1.0,
      glazeOp: glazeOp * 0.55,
      title: title,
      aux: aux,
      off: off,
      icon: icon,
      accent: accent,
      plumpSheenOp: plumpSheenOp,
      plumpShadeOp: plumpShadeOp + 0.06,
      valueColor: valueColor,
      switchTrack: switchTrack,
      switchThumb: switchThumb,
      glowOp: glowOp,
      divider: divider,
      chipFill: chipFill,
      track: track,
    );
  }
}

enum _BlockTier { main, sub, zodiac }

/// T620: the only surface choices a homepage layout
/// may make — the shared module surface, or its
/// nested inset step. There is deliberately no
/// per-module surface identity to select.
enum _ModuleSurface { module, inset }

enum BlockPiece {
  hero,
  mode,
  tun,
  tailscale,
  toolbox,
  sysProxy,
  unlock,
  group,
  intranet,
  connections,
  todayTraffic,
  memory,
  nodeLine,
  zodiac,
  subscription,
  trend,
}

/// One tongue/groove on one edge of a piece.
/// [edge]: 0 top, 1 right, 2 bottom, 3 left (the
/// traversal order of the outline); [dir]: +1 a
/// tongue out, −1 a groove in; [s]: the knob
/// centre's fraction along the edge's corner-free
/// segment, in traversal direction.
class _PieceLayout {
  final BlockPiece piece;
  final Rect rect;
  final double radius;
  final double knobH;
  final double kwCap;
  final _ModuleSurface surface;
  final _BlockTier tier;

  /// T605 batch 5 (v6 cluster composition): a bare
  /// piece paints no body of its own — it lives
  /// inside a cluster shell (see [_ShellLayout]) and
  /// only its content and hit zones ride the panel.
  /// Every callback and hit target is unchanged; the
  /// merge is presentation only.
  final bool bare;

  /// A sub-rect of this piece where a nested piece
  /// (the phone start card's short switch row inside
  /// the hero seat) owns the tap instead of this
  /// piece's whole-piece overlay. The overlay is
  /// split around it, never painted over it.
  final Rect? tapExclusion;

  const _PieceLayout(
    this.piece,
    this.rect, {
    required this.radius,
    required this.knobH,
    required this.kwCap,
    this.surface = _ModuleSurface.module,
    required this.tier,
    this.bare = false,
    this.tapExclusion,
  });
}

/// T605 batch 5: a cluster shell — the card body
/// painted UNDER a group of bare pieces (the status
/// hub, the subscription chain, the tool dock, the
/// theme card) or the inset control cabin inside the
/// status hub. Shells carry the same body treatment
/// as pieces (backing, tier gradient, sheen, stroke,
/// rim, exterior shadow); a cabin shell is the
/// inset-gradient fill with its own inner radius and no
/// shadow of its own.
class _ShellLayout {
  final Rect rect;
  final double radius;
  final _ModuleSurface surface;
  final _BlockTier tier;
  final bool cabin;
  const _ShellLayout(
    this.rect, {
    required this.radius,
    this.surface = _ModuleSurface.module,
    required this.tier,
    this.cabin = false,
  });

  _PieceLayout asPiece() => _PieceLayout(
    BlockPiece.hero,
    rect,
    radius: radius,
    knobH: 0,
    kwCap: 0,
    surface: surface,
    tier: tier,
  );
}

/// A hairline divider inside a cluster card, in
/// panel design coordinates: horizontal segment from
/// (x0, y) to (x1, y), or — combined52, the six-tile
/// card cut by lines — vertical segment from (x0, y)
/// to (x0, x1) when [vertical] (x1 then carries the
/// segment's bottom).
class _DividerLayout {
  final double x0;
  final double x1;
  final double y;
  final bool vertical;
  const _DividerLayout(this.x0, this.x1, this.y) : vertical = false;
  const _DividerLayout.vertical(double x, double top, double bottom)
    : x0 = x,
      x1 = bottom,
      y = top,
      vertical = true;
}

/// The piece outline, ported from gen.py's piece():
/// a superellipse-ish rounded rect (corner cubics
/// with the control inset at 0.36r) whose edges may
/// detour into one tongue or groove — the knob
/// profile is the generator's knob_edge verbatim
/// (half-width min(0.17·segment, cap), tip pinch
/// 0.40, soft S transitions).
Path _piecePath(_PieceLayout p) {
  final rect = p.rect;
  final x = rect.left, y = rect.top, w = rect.width, h = rect.height;
  final r = p.radius;
  // T605 batch 5: per-corner radii when the piece
  // carries them (the 2x2 tile block); each corner
  // keeps the same 0.36 control inset of its own
  // radius, so a uniform piece is byte-identical to
  // the old path. (The tongue-and-groove knob
  // detours retired by T568 are gone with the
  // cluster merge — no layout passes knobs any
  // more, so the outline is the plain rounded rect.)
  final rtl = r, rtr = r, rbr = r, rbl = r;
  final ctl = rtl * 0.36, ctr = rtr * 0.36;
  final cbr = rbr * 0.36, cbl = rbl * 0.36;
  final path = Path()..moveTo(x + rtl, y);
  path.lineTo(x + w - rtr, y);
  path.cubicTo(x + w - ctr, y, x + w, y + ctr, x + w, y + rtr);
  path.lineTo(x + w, y + h - rbr);
  path.cubicTo(x + w, y + h - cbr, x + w - cbr, y + h, x + w - rbr, y + h);
  path.lineTo(x + rbl, y + h);
  path.cubicTo(x + cbl, y + h, x, y + h - cbl, x, y + h - rbl);
  path.lineTo(x, y + rtl);
  path.cubicTo(x, y + ctl, x + ctl, y, x + rtl, y);
  path.close();
  return path;
}

class _PanelLayout {
  final Size size;
  final List<_PieceLayout> pieces;
  final List<_ShellLayout> shells;
  final List<_DividerLayout> dividers;
  const _PanelLayout(
    this.size,
    this.pieces, {
    this.shells = const [],
    this.dividers = const [],
  });

  _PieceLayout of(BlockPiece piece) =>
      pieces.firstWhere((p) => p.piece == piece);
}

/// The phone layout (411-wide design space): rows of
/// blocks in the user's numbered reading order
/// (T563, user ruling 2026-12-06) — 1 hero, 2 mode,
/// 3 VPN, 4 system proxy, 5 subscription, 6 node
/// selection, 7 current node, 8 traffic,
/// 9 connections, 10 memory, 11 intranet, 12 unlock,
/// 13 toolbox, 14 zodiac — top to bottom, left to
/// right, each cluster unbroken.
///
/// T565 (user ruling 2026-12-07, sample approved):
/// the order gains one deliberate exception — the
/// system proxy (4) and the node selection (6) are
/// shortened into ONE side-by-side pair row at the
/// system proxy's seat, above the subscription, so
/// the stack reads 4, 6 before 5. The pair keeps the
/// switch cluster in one piece; the subscription
/// follows it, and the current-node strip seats
/// directly beneath the subscription (a 6-unit story
/// gap) as the tail of the same story. The design
/// language follows the approved sample's three
/// tiers: the hero is the one strong card and now
/// spans the full row width (every module shares
/// the one left/right grid edge); the subscription
/// is the only other large card, clean-rounded; the
/// statistics and network tiles and the zodiac
/// strip are clean. The height the dissolved
/// full-width rows free (the system proxy's and the
/// selection's separate seats plus one row gap) is
/// spent on fullness — taller pieces with fuller
/// seats — never on text: at the standard gap the
/// stack stands 730 units tall (T563: 726), the
/// user's phone stays width-bound at 0.9221, and
/// the T554 account — gap pass-through, budget
/// filled, no dead band — holds.
/// T568 (finalized sample, user 样图定版）: the
/// control cluster's tongue seams are retired —
/// the four controls are independent cards in a
/// strict 2×2 (equal halves, equal 68-unit rows,
/// one shared split line), plump-rounded at radius
/// 30 with the painter's dome treatment; the six
/// data cells form a strict equal 3×2 at radius
/// 27. The taller switch row is paid for out of
/// the vertical gaps, so the stack still stands
/// 730.
/// T608 density steps (FlClash responsive study,
/// user-sanctioned 2026-12-09): when the phone
/// viewport's height budget is short, the stack
/// steps its TYPE SCALE and ROW HEIGHTS down in
/// discrete steps BEFORE the solver presses the
/// global scale — the fit is bought with density
/// first, scale second. Three steps, concrete
/// values (design units at gapScale 1; the stack
/// heights are 858 / 810 / 771):
///   step 0 (natural): hero 92, cabin rows 38,
///     subscription 178, group row 52, node row 48,
///     tiles 54, theme card 146, type factor 1.00.
///   step 1 (compact): hero 84, cabin rows 35,
///     subscription 168, group 49, node 45,
///     tiles 51, theme 140, type factor 0.96.
///   step 2 (dense): hero 78, cabin rows 33,
///     subscription 160, group 47, node 43,
///     tiles 48, theme 134, type factor 0.92.
/// At an enlarged system text scale (> 1.0) the
/// subscription chain's heights hold at the
/// natural values in every step (its content seats
/// collide otherwise — §6.1, bench-proven at 1.4),
/// so the stepped stack heights then read
/// 858 / 824 / 799 instead.
/// HARD GUARD (the study's other half is forbidden):
/// no step ever drops content — every label,
/// footnote slot, reading and entry renders at
/// every step; only sizes step. The user's gap
/// setting is never a step variable (T551 doctrine
/// stands: it passes through untouched).
/// The solver (solveBlockHomeFit) advances steps
/// only while the fit is height-bound below the
/// 0.92 target scale, and stops at the first step
/// that reaches it.
double homeDensityTypeFactor(int density) => switch (density) {
  1 => 0.96,
  2 => 0.92,
  _ => 1.0,
};

/// Bench hook (T608): the phone stack's design
/// height at a density step, for the fit
/// comparison table.
double homePhoneStackHeight(
  int density,
  double gapScale, {
  double textScaler = 1.0,
}) => _phoneLayout(
  gapScale,
  density: density,
  textScaler: textScaler,
).size.height;

/// Combined24 (2026-12-23, user: 首页模块横向占屏比
/// 稍加大): the modules' share of the window grows a
/// restrained step on every surface, by margins and
/// aspect alone — never by stretching or shrinking
/// content. The phone stack's side margin trims
/// 12 -> 8 (cards 387 -> 395 of the 411 design width),
/// the duo/trio reflows' 18 -> 12, and the wide
/// layout's design width grows 2242 -> 2336 at the
/// same 1096 height, so a height-bound desktop window
/// (the common 1920x1080 case, where the fit scale is
/// set by height) paints its modules ~4% wider at the
/// identical type scale, the extra width landing in
/// the seats' breathing room and long-name room. With
/// the dashboard scroll's side padding at 12 (was 16)
/// and the content cap at 2464 (was 2400), module
/// width stands at ~90% of a 390 phone (was ~86%),
/// ~94% of a 1920 desktop window (was ~91%) and ~95%
/// of a 2560 window (was ~93%); side margins stay a
/// calm ~19dp on the phone and ~54dp at 1920. Heights,
/// gaps (the user's slider passes through untouched),
/// the watermark seat and the bottom-bar reserves are
/// all unchanged, so the one-screen fit account holds
/// exactly as before.
const double homePhoneDesignWidth = 411.0;
const double homePhoneModuleMarginX = 8.0;
const double homeReflowModuleMarginX = 12.0;
const double homeWideDesignWidth = 2336.0;

_PanelLayout _phoneLayout(
  double gapScale, {
  int density = 0,
  double textScaler = 1.0,
  double extraHeight = 0,
}) {
  // The step table: (hero, cabin row, subscription,
  // group row, node row, tile, theme card) heights.
  var step = switch (density) {
    // T623 refinement: the subscription zone gives
    // back 8 units (the duplicate used/remaining
    // line is gone) and the theme card gains 6;
    // the wider gaps below spend the rest.
    // 2026-12-12 start-module reference layout: the
    // status hub is one row (large power circle |
    // status + duration | mode segmented over the
    // VPN / system-proxy toggles), so heroH is now
    // the whole hub height and the ~92 units the old
    // hero-over-cabin stack spent are re-spent on
    // the theme card, tiles and subscription chain.
    // 2026-12-25 start-card sample: the hub grows
    // 26 (switch row short at the left, power well
    // enlarged beside it, mode row at the foot),
    // funded by the tile/theme/group/node seats so
    // the panel stands only ~4 taller and the
    // one-screen account holds.
    // pre2 (mobile only): the theme card leaves the
    // phone home; its seat (themeH + one row gap)
    // moves into the subscription chain — the
    // subscription zone and the two-line group /
    // node rows stand taller. themeH stays as the
    // freed-height account so the six-card band
    // below keeps its exact height. Duo / trio /
    // wide (desktop) keep the theme card.
    1 => (
      heroH: 210.0,
      subH: 194.0,
      groupH: 77.0,
      nodeH: 81.0,
      tileH: 54.0,
      themeH: 108.0,
    ),
    2 => (
      heroH: 204.0,
      subH: 184.0,
      groupH: 75.0,
      nodeH: 79.0,
      tileH: 51.0,
      themeH: 104.0,
    ),
    _ => (
      heroH: 218.0,
      subH: 206.0,
      groupH: 80.0,
      nodeH: 84.0,
      tileH: 57.0,
      themeH: 112.0,
    ),
  };
  // §6.1 font-scale isolation (T608 bench-proven):
  // at an enlarged system text scale the
  // subscription chain's content seats no longer
  // fit a stepped-down chain — at textScaler 1.4
  // with worst-case data the stats row strikes the
  // rates zone at step 1 and step 2, while step 0
  // stays clean. The chain's three heights
  // therefore HOLD at their natural values
  // whenever the text scale is above the design
  // reference; the other rows (flow + shrink-net
  // content, font-independent arc geometry) still
  // step. The solver prices the held heights in
  // automatically — it builds its candidate
  // layouts through this same function.
  if (textScaler > 1.0) {
    step = (
      heroH: step.heroH,
      subH: 206.0,
      groupH: 80.0,
      nodeH: 84.0,
      tileH: step.tileH,
      themeH: step.themeH,
    );
  }
  // T605 batch 5 (v6 sealed composition): the phone
  // stack is FIVE cluster cards, not loose pieces —
  // the status hub (hero + inset control cabin), the
  // subscription chain (subscription + default-proxy
  // row + current-node row in one card), the 2x2
  // meter block, the tool dock (two list rows in one
  // card) and the theme card. Pieces keep their own
  // content and hit zones; the cluster shells carry
  // the card bodies (see _ShellLayout). Heights are
  // the v6 phone rhythm rebalanced for the app's
  // fuller inventory (the subscription keeps its
  // three usage stats and its rates block, the hero
  // keeps its hint line): the stack stands 852 tall
  // at the standard gap and the fit solver buys the
  // one-screen fit with scale alone, as always.
  // T608 (user ruling 2026-12-09): the phone modules
  // widen (side margin 18 -> 12, every card gains 12
  // units of width); the meter block and the tool
  // dock merge into ONE uniform 2x3 tile grid (the
  // four data tiles and the two tool entries at one
  // size, see section 3 below); the height the dock
  // card spent goes entirely to the theme card
  // (113 -> 146, section 4). The stack still stands
  // 858 tall — the freed height is spent on the
  // theme card, not on the solver's scale.
  gapScale = gapScale.clamp(0.2, 1.75);
  // Combined24: side margin 12 -> 8 (see
  // homePhoneModuleMarginX) — cards 395 wide.
  const marginX = homePhoneModuleMarginX;
  const innerW = homePhoneDesignWidth - 2 * marginX;
  // Representative-colour edition (user 2026-12-14):
  // plump rounded modules — panel 34, inset 26, the
  // six row cards 22 (sample 40/30/26 at sample
  // pixels, scaled to the 411-wide phone design);
  // stepped up 2026-12-16 （厚实、圆润、悬浮） to
  // 38/29/25 with the HomeRadius family.
  const r = 26.0;
  const rInner = 18.0;
  const rBlock = 20.0;
  const knobH = 10.5;
  const kwCap = 23.0;
  // Margin rhythm (2026-12-26, user: 边距是否一致):
  // one 18-unit content line inside every wide
  // card (hero, switch pair, mode cabin,
  // subscription chain, theme), 8-unit top/bottom
  // insets on the start and subscription cards,
  // inter-card air 8, the tile gutter's own 8.
  // The six small cards keep 12: at 14 their long
  // footnotes wrap and the tile scales down
  // (bench-proven), breaking title alignment.
  // Fullness stretch (2026-12-22, lower quarter blank
  // on a tall phone): when the fit is width-bound the
  // solver hands the surplus height here and every
  // band grows in proportion — modules fill the
  // screen instead of pooling blank under the theme
  // card. Text scale is untouched; seats just stand
  // taller and their centred / spacer content
  // redistributes. Shares sum to the whole surplus.
  final extra = extraHeight.clamp(0.0, 240.0);
  if (extra > 0) {
    // Sample v2 (2026-12-31): the six-cell composite
    // stands exactly as tall as the launch card, so
    // the hero share is spent twice (launch +
    // composite); 0.23*2 + 0.42 + 0.04 + 0.04 + the
    // two row gaps' 0.04 still sums to the surplus.
    step = (
      heroH: step.heroH + extra * 0.23,
      subH: step.subH + extra * 0.42,
      groupH: step.groupH + extra * 0.04,
      nodeH: step.nodeH + extra * 0.04,
      tileH: step.tileH,
      themeH: step.themeH,
    );
  }
  final rowGap = 8 * gapScale + extra * 0.04 / 2;
  final pieces = <_PieceLayout>[];
  final shells = <_ShellLayout>[];
  final dividers = <_DividerLayout>[];
  var y = 0.0;

  _PieceLayout bare(BlockPiece piece, Rect rect, {required _BlockTier tier}) =>
      _PieceLayout(
        piece,
        rect,
        radius: rInner,
        knobH: knobH,
        kwCap: kwCap,
        tier: tier,
        bare: true,
      );

  // 1 — Status hub (start card) on top (user ruling
  // 2026-12-17: 启动卡放到最上面), subscription below it.
  // Sample form (user-approved 2026-12-25, swapping
  // the 2026-12-19 rows): status with the duration
  // under it and the enlarged power well after the
  // words, the VPN / system-proxy pair short at the
  // left below the hint, the outbound mode segmented
  // full width at the foot. Mode labels keep their
  // whole full-width seat in every language; the
  // switch labels shrink-fit their short seats.
  final hubTop = y;
  final hubH = step.heroH;
  // combined52: heroH carries +40 over the old stack
  // (funded by the merged six-card) for the enlarged
  // status/power seat and the Tailscale row between
  // the switch pair and the mode cabin.
  // 1 — Status hub
  // row moves above the mode row and runs short at
  // the left inside the hero seat, the enlarged
  // power well stands at the right spanning the
  // status and switch rows, and the mode segmented
  // row sinks to the foot full width in its own
  // inset cabin. Margins on every side — the well
  // and the words never touch the card edge.
  // Space-use pass (user ruling 2026-12-25): the
  // mode cabin trims 38 -> 36 and the switch row
  // drops 4 units, handing the status column a
  // taller seat to fill (bigger status/duration
  // type, wider row rhythm) instead of pooling
  // blank under the hint. The switch seats split
  // 112/138 so the VPN label stops shrink-fitting
  // to a whisper beside its switch.
  const cabinH = 36.0;
  final heroHgt = hubH - cabinH - 8 - 40;
  final switchY = hubTop + heroHgt - 36;
  final switchRect = Rect.fromLTWH(marginX + 14, switchY, 250, 34);
  pieces.add(
    _PieceLayout(
      BlockPiece.hero,
      Rect.fromLTWH(marginX, hubTop, innerW, heroHgt),
      radius: rInner,
      knobH: knobH,
      kwCap: kwCap,
      tier: _BlockTier.main,
      bare: true,
      tapExclusion: switchRect,
    ),
  );
  final tunW = 112.0;
  pieces.add(
    bare(
      BlockPiece.tun,
      Rect.fromLTWH(switchRect.left, switchY, tunW, 34),
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    bare(
      BlockPiece.sysProxy,
      Rect.fromLTWH(
        switchRect.left + tunW,
        switchY,
        switchRect.width - tunW,
        34,
      ),
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    bare(
      BlockPiece.tailscale,
      Rect.fromLTWH(marginX + 18, switchY + 38, innerW - 36, 36),
      tier: _BlockTier.sub,
    ),
  );
  final cabinRect = Rect.fromLTWH(
    marginX + 18,
    hubTop + hubH - cabinH - 8,
    innerW - 36,
    cabinH,
  );
  shells.add(
    _ShellLayout(
      cabinRect,
      radius: rInner,
      tier: _BlockTier.sub,
      surface: _ModuleSurface.inset,
      cabin: true,
    ),
  );
  pieces.add(
    bare(
      BlockPiece.mode,
      Rect.fromLTWH(cabinRect.left, cabinRect.top + 2, cabinRect.width, 32),
      tier: _BlockTier.sub,
    ),
  );
  y += hubH + rowGap;
  // One-card seam (2027-01-02): hairline where the
  // launch card used to end.
  dividers.add(
    _DividerLayout(
      marginX + 18,
      marginX + innerW - 18,
      hubTop + hubH + rowGap / 2,
    ),
  );

  // 2 — Subscription chain (below the start card,
  // user ruling 2026-12-17; seat heights unchanged): the subscription zone,
  // the default-proxy (group) row and the
  // current-node row in ONE card, hairline-divided.
  final subTop = y;
  final subRect = Rect.fromLTWH(marginX, subTop, innerW, step.subH);
  pieces.add(bare(BlockPiece.subscription, subRect, tier: _BlockTier.main));
  dividers.add(
    _DividerLayout(marginX + 18, marginX + innerW - 18, subTop + step.subH),
  );
  final groupRect = Rect.fromLTWH(
    marginX,
    subTop + step.subH + 1,
    innerW,
    step.groupH,
  );
  pieces.add(bare(BlockPiece.group, groupRect, tier: _BlockTier.sub));
  dividers.add(
    _DividerLayout(
      marginX + 18,
      marginX + innerW - 18,
      subTop + step.subH + 1 + step.groupH,
    ),
  );
  final nodeRect = Rect.fromLTWH(
    marginX,
    subTop + step.subH + step.groupH + 2,
    innerW,
    step.nodeH,
  );
  pieces.add(bare(BlockPiece.nodeLine, nodeRect, tier: _BlockTier.main));
  final subChainH = step.subH + step.groupH + step.nodeH + 2;
  y += subChainH + rowGap;
  dividers.add(
    _DividerLayout(
      marginX + 18,
      marginX + innerW - 18,
      subTop + subChainH + rowGap / 2,
    ),
  );

  // 3+4 — Six small cards + theme (user ruling
  // 2026-12-17, reference form): the six cards
  // (today traffic / connections / memory / intranet
  // / unlock / toolbox) stand as six vertical narrow
  // cards in one row, and the theme card spans the
  // full width at the bottom. The band keeps the old
  // two-column band's total height (six-row stack),
  // split six-card row + gap + theme card, so the
  // one-screen fit account is unchanged.
  // Sample v2 (user-approved 2026-12-31): the
  // six-cell composite card as a whole stands
  // exactly as tall as the launch card (218 at
  // density 0, was 150; each cell 75 -> 109), still
  // one card cut 3 columns x 2 rows by hairlines.
  // The stack grows by that difference; the fit
  // solver absorbs it with density steps first and
  // scale second, and the launch + subscription
  // cards stay on the first screen. The merged cell
  // stands 131.7 wide, so the horizontal-tile
  // form's width gate reads 140.
  final sixH = hubH;
  // pre2: no theme card under the six cards; the
  // band is the six-card card alone.
  final bandH = sixH;
  // combined52 (real-device screenshot): the six
  // tiles merge into ONE card cut by hairlines —
  // 3 columns x 2 rows, no gaps, no per-tile bodies;
  // every cell keeps its content and tap seat, the
  // band height and outer edges are unchanged, and
  // the shell wears the panel radius/tier/translucency
  // of the cards above and below it.
  final tileW = innerW / 3;
  final tileH = sixH / 2;
  _PieceLayout tile(BlockPiece piece, int i) => _PieceLayout(
    piece,
    Rect.fromLTWH(
      marginX + (i % 3) * tileW,
      y + (i ~/ 3) * tileH,
      tileW,
      tileH,
    ),
    radius: rBlock,
    knobH: knobH,
    kwCap: kwCap,
    tier: _BlockTier.main,
    bare: true,
  );
  // One card (2027-01-02, user: 三个模块做成一个整体):
  // launch + subscription chain + six-cell composite
  // share ONE shell; seams are hairlines above.
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(marginX, 0, innerW, y + sixH),
      radius: r,
      tier: _BlockTier.main,
    ),
  );
  dividers.add(_DividerLayout(marginX + 14, marginX + innerW - 14, y + tileH));
  for (var c = 1; c < 3; c++) {
    dividers.add(
      _DividerLayout.vertical(marginX + c * tileW, y + 12, y + sixH - 12),
    );
  }
  pieces.add(tile(BlockPiece.todayTraffic, 0));
  pieces.add(tile(BlockPiece.connections, 1));
  pieces.add(tile(BlockPiece.memory, 2));
  pieces.add(tile(BlockPiece.intranet, 3));
  pieces.add(tile(BlockPiece.unlock, 4));
  pieces.add(tile(BlockPiece.toolbox, 5));
  y += bandH;

  return _PanelLayout(
    Size(homePhoneDesignWidth, y),
    pieces,
    shells: shells,
    dividers: dividers,
  );
}

/// T559: the two-column reflow for mid-size surfaces
/// (portrait tablets, narrow tall windows) — the
/// phone-proportioned pieces in two columns over a
/// full-width zodiac band. T563 (user ruling
/// 2026-12-06): the columns carry the user's numbered
/// order column by column — the left reads 1–5
/// (hero, the switch pair, system proxy, the
/// subscription), the right 6–13 (node selection,
/// current node, the statistics in the user's order,
/// intranet IP, unlock/toolbox) — and the zodiac
/// band closes the page at 14. The subscription
/// rides the left column at column width; its phone
/// content is fluid across the seat (the rates block
/// shrink-fits its box, as it does on the phone).
/// T565: the pair row rides the left column under
/// the switch pair (system proxy + node selection
/// side by side, the stack's 4,6-before-5 exception
/// in column form), the right column opens with the
/// current node, and the non-cluster seams are gone
/// here too; the stack's fullness heights carry
/// over (hero 92, switches 58, pair 68, subscription
/// 190, node 54, tiles 72, band 100), so the duo
/// stands 556 tall at the standard gap (was 523).
/// T568: the cluster takes the stack's strict
/// construction (equal halves, both rows 68, seams
/// retired, plump radii) and the band trims to 90
/// to pay for the switch row's growth — the duo
/// still stands 556.
_PanelLayout _duoLayout(double gapScale, {double extraHeight = 0}) {
  // Fullness stretch (combined46): surplus height on a
  // width-bound surface grows the bands instead of
  // pooling as blank under the panel — band 1 (hero /
  // subscription seats, whose content centres or
  // spacer-absorbs) takes 52%, the theme band 45%
  // (its ring scales with the seat), and the six-card
  // row only 3% so its seat stays under the 115
  // horizontal-form line and no tile content is
  // net-scaled down. Text scale is untouched.
  final extra = extraHeight.clamp(0.0, 273.0);
  final band1Extra = extra * 0.52;
  // 2026-12-12 (user ruling): four equal blocks in a
  // 2x2 grid — subscription chain, status hub, the
  // six small cards tiled together (each still its
  // own independent card), and the theme card, every
  // block the start card's size. Band 1 adopts the
  // equal-height line's 262 (subscription seat 166,
  // group 48, node 46; hero 106, cabin rows 40) so
  // the chain and the hub stand level with no blank
  // Spacer pool; band 2 matches it exactly.
  gapScale = gapScale.clamp(0.2, 1.75);
  // Combined24: side margin 18 -> 12 (see
  // homeReflowModuleMarginX).
  const marginX = homeReflowModuleMarginX;
  const width = 764.0;
  const r = HomeRadius.panelLarge;
  const rInner = HomeRadius.innerLarge;
  const knobH = 10.5;
  const kwCap = 23.0;
  final rowGap = 12 * gapScale;
  final colGap = 14 * gapScale;
  final colW = (width - 2 * marginX - colGap) / 2;
  final lx = marginX;
  final rx = marginX + colW + colGap;
  final pieces = <_PieceLayout>[];
  final shells = <_ShellLayout>[];
  final dividers = <_DividerLayout>[];

  _PieceLayout bare(BlockPiece piece, Rect rect, {required _BlockTier tier}) =>
      _PieceLayout(
        piece,
        rect,
        radius: rInner,
        knobH: knobH,
        kwCap: kwCap,
        tier: tier,
        bare: true,
      );

  // Start card first (user ruling 2026-12-17): band 1
  // seats the status hub on the left, subscription
  // chain on the right.
  final subX = rx;
  final hubX = lx;
  final blockH = 262.0 + band1Extra;

  // Band 1 — the subscription chain and the status
  // hub share ONE height (2026-12-12, user: the
  // desktop subscription card carried too much blank
  // and should stand level with the start card). The
  // subscription seat trims 190 -> 166 (its Spacer
  // was absorbing ~60 units of blank over the rates
  // row; 166 still seats a two-line name), the group
  // and node rows trim to 48/46, and the hub grows
  // 238 -> 262 to meet the chain: hero 106, cabin
  // rows 40. The band stands 262 (was 292); the
  // freed 30 goes to the fit solver's scale.
  // Band 1, left — status hub (start card), three
  // rows (2026-12-19): status + duration on one
  // line, outbound mode full width, VPN and system
  // proxy side by side at the foot (40/60 split,
  // the system-proxy label is the long one).
  pieces.add(
    bare(
      BlockPiece.hero,
      Rect.fromLTWH(hubX, 6, colW, 106 + band1Extra),
      tier: _BlockTier.main,
    ),
  );
  final cabinRect = Rect.fromLTWH(hubX + 18, 118 + band1Extra, colW - 36, 134);
  shells.add(
    _ShellLayout(
      cabinRect,
      radius: rInner,
      tier: _BlockTier.sub,
      surface: _ModuleSurface.inset,
      cabin: true,
    ),
  );
  // combined52: the cabin seats three switch rows —
  // VPN/system-proxy pair, Tailscale, mode — inside
  // the same cabin height.
  pieces.add(
    bare(
      BlockPiece.mode,
      Rect.fromLTWH(cabinRect.left, cabinRect.top + 90, cabinRect.width, 42),
      tier: _BlockTier.sub,
    ),
  );
  dividers.add(
    _DividerLayout(
      cabinRect.left + 18,
      cabinRect.right - 18,
      cabinRect.top + 89,
    ),
  );
  final tunW = cabinRect.width * 0.40;
  pieces.add(
    bare(
      BlockPiece.tun,
      Rect.fromLTWH(cabinRect.left, cabinRect.top + 2, tunW, 46),
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    bare(
      BlockPiece.sysProxy,
      Rect.fromLTWH(
        cabinRect.left + tunW,
        cabinRect.top + 2,
        cabinRect.width - tunW,
        46,
      ),
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    bare(
      BlockPiece.tailscale,
      Rect.fromLTWH(
        cabinRect.left + 8,
        cabinRect.top + 50,
        cabinRect.width - 16,
        38,
      ),
      tier: _BlockTier.sub,
    ),
  );
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(hubX, 0, colW, blockH),
      radius: r,
      tier: _BlockTier.main,
    ),
  );

  // Band 1, right — subscription chain.
  pieces.add(
    bare(
      BlockPiece.subscription,
      Rect.fromLTWH(subX, 0, colW, 166 + band1Extra),
      tier: _BlockTier.main,
    ),
  );
  dividers.add(_DividerLayout(subX + 18, subX + colW - 18, 166 + band1Extra));
  pieces.add(
    bare(
      BlockPiece.group,
      Rect.fromLTWH(subX, 167 + band1Extra, colW, 48),
      tier: _BlockTier.sub,
    ),
  );
  dividers.add(_DividerLayout(subX + 18, subX + colW - 18, 215 + band1Extra));
  pieces.add(
    bare(
      BlockPiece.nodeLine,
      Rect.fromLTWH(subX, 216 + band1Extra, colW, 46),
      tier: _BlockTier.main,
    ),
  );
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(subX, 0, colW, blockH),
      radius: r,
      tier: _BlockTier.main,
    ),
  );

  // Band 2 — six vertical cards in one row over the
  // theme card full width at the bottom (user ruling
  // 2026-12-17, phone reference form adapted; the
  // band keeps blockH so the fit account is unchanged).
  final b2 = blockH + rowGap;
  final innerW = width - 2 * marginX;
  // combined52: one card cut by hairlines (see the
  // phone stack); the six seats share the full width.
  final tileW = innerW / 6;
  // Desktop sample (2026-12-19): at narrow-desktop widths the
  // six cards take the horizontal form (icon + title on one
  // line, never folded two-glyphs-a-line) and the freed height
  // goes to the theme card, whose keys stood too small under
  // the watermark. 106 < 115 seats the horizontal form.
  final sixH = 106.0 + extra * 0.03;
  _PieceLayout tile(BlockPiece piece, int i) => _PieceLayout(
    piece,
    Rect.fromLTWH(lx + i * tileW, b2, tileW, sixH),
    radius: HomeRadius.blockLarge,
    knobH: knobH,
    kwCap: kwCap,
    tier: _BlockTier.main,
    bare: true,
  );
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(lx, b2, innerW, sixH),
      radius: r,
      tier: _BlockTier.main,
    ),
  );
  for (var c = 1; c < 6; c++) {
    dividers.add(
      _DividerLayout.vertical(lx + c * tileW, b2 + 12, b2 + sixH - 12),
    );
  }
  pieces.add(tile(BlockPiece.todayTraffic, 0));
  pieces.add(tile(BlockPiece.connections, 1));
  pieces.add(tile(BlockPiece.memory, 2));
  pieces.add(tile(BlockPiece.intranet, 3));
  pieces.add(tile(BlockPiece.unlock, 4));
  pieces.add(tile(BlockPiece.toolbox, 5));
  final zodiacRect = Rect.fromLTWH(
    lx,
    b2 + sixH + rowGap,
    innerW,
    262.0 - 106.0 - rowGap + extra * 0.45,
  );
  pieces.add(bare(BlockPiece.zodiac, zodiacRect, tier: _BlockTier.zodiac));
  shells.add(_ShellLayout(zodiacRect, radius: r, tier: _BlockTier.zodiac));

  return _PanelLayout(
    Size(width, b2 + 262.0 + extra * 0.48),
    pieces,
    shells: shells,
    dividers: dividers,
  );
}

/// T559: the three-column reflow for short wide
/// surfaces (landscape tablets, short desktop
/// windows) — phone-proportioned pieces in three
/// columns. T563 (user ruling 2026-12-06): the
/// columns carry the user's numbered order column
/// by column — A reads 1–4 (hero, the switch pair,
/// system proxy), B 5–7 (subscription, node
/// selection, current node), C 8–14 (the statistics
/// in the user's order, intranet, unlock, toolbox,
/// zodiac). The zodiac closes the third column
/// instead of spanning a band: at trio widths its
/// glyph grid fits the column, the columns' staggered
/// feet are the reflow's own rhythm, and the total
/// height (336 at the standard gap) keeps the trio
/// surfaces width-bound exactly as before.
/// T565: the pair row closes column A (system proxy
/// + node selection side by side — the 4,6-before-5
/// exception in column form), column B is the
/// subscription over the current node, column C
/// keeps 8–14 with the stack's fuller tile heights;
/// the non-cluster seams are gone here too. The
/// total stands 346 at the standard gap.
_PanelLayout _trioLayout(double gapScale, {double extraHeight = 0}) {
  // Fullness stretch (combined46): surplus height
  // grows every column by the same total — the hub /
  // subscription seats take the whole extra (centred /
  // spacer-absorbing content), column C splits it
  // between its three tile rows (54%) and the theme
  // card (46%). Text scale is untouched.
  final extra = extraHeight.clamp(0.0, 225.0);
  // T605 batch 5 (v6 sealed composition): the
  // short-wide reflow keeps three columns, now read
  // as clusters — column A the subscription chain,
  // column B the status hub, column C the six small
  // cards tiled together over the theme card
  // (2026-12-12: independent cards, tiled, never
  // merged; the chain adopts the equal-height
  // line's 262 so A and B stand level).
  gapScale = gapScale.clamp(0.2, 1.75);
  // Combined24: side margin 18 -> 12 (see
  // homeReflowModuleMarginX).
  const marginX = homeReflowModuleMarginX;
  const width = 1156.0;
  const r = HomeRadius.panelLarge;
  const rInner = HomeRadius.innerLarge;
  const knobH = 10.5;
  const kwCap = 23.0;
  final rowGap = 12 * gapScale;
  final colGap = 14 * gapScale;
  final colW = (width - 2 * marginX - 2 * colGap) / 3;
  final ax = marginX;
  final bx = marginX + colW + colGap;
  final cx = bx + colW + colGap;
  final pieces = <_PieceLayout>[];
  final shells = <_ShellLayout>[];
  final dividers = <_DividerLayout>[];

  _PieceLayout bare(BlockPiece piece, Rect rect, {required _BlockTier tier}) =>
      _PieceLayout(
        piece,
        rect,
        radius: rInner,
        knobH: knobH,
        kwCap: kwCap,
        tier: tier,
        bare: true,
      );

  // Start card first (user ruling 2026-12-17):
  // column A the status hub, column B the
  // subscription chain, column C unchanged (the
  // short-wide reflow keeps its columns; reading
  // order is hub, subscription, six cards, theme).
  final subX = bx;
  final hubX = ax;

  // Column A — status hub (start card), three rows
  // (2026-12-19): status + duration on one line,
  // outbound mode full width, VPN and system proxy
  // side by side at the foot (40/60 split).
  pieces.add(
    bare(
      BlockPiece.hero,
      Rect.fromLTWH(hubX, 6, colW, 110 + extra),
      tier: _BlockTier.main,
    ),
  );
  final cabinRect = Rect.fromLTWH(hubX + 18, 120 + extra, colW - 36, 132);
  shells.add(
    _ShellLayout(
      cabinRect,
      radius: rInner,
      tier: _BlockTier.sub,
      surface: _ModuleSurface.inset,
      cabin: true,
    ),
  );
  // combined52: three switch rows in the same cabin
  // (see the duo).
  pieces.add(
    bare(
      BlockPiece.mode,
      Rect.fromLTWH(cabinRect.left, cabinRect.top + 90, cabinRect.width, 40),
      tier: _BlockTier.sub,
    ),
  );
  dividers.add(
    _DividerLayout(
      cabinRect.left + 18,
      cabinRect.right - 18,
      cabinRect.top + 89,
    ),
  );
  final tunW = cabinRect.width * 0.40;
  pieces.add(
    bare(
      BlockPiece.tun,
      Rect.fromLTWH(cabinRect.left, cabinRect.top + 2, tunW, 46),
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    bare(
      BlockPiece.sysProxy,
      Rect.fromLTWH(
        cabinRect.left + tunW,
        cabinRect.top + 2,
        cabinRect.width - tunW,
        46,
      ),
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    bare(
      BlockPiece.tailscale,
      Rect.fromLTWH(
        cabinRect.left + 8,
        cabinRect.top + 50,
        cabinRect.width - 16,
        38,
      ),
      tier: _BlockTier.sub,
    ),
  );
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(hubX, 0, colW, 262 + extra),
      radius: r,
      tier: _BlockTier.main,
    ),
  );

  // Column B — subscription chain. Same equal-height
  // ruling as the duo (2026-12-12): the chain trims
  // to the hub's 262 (seat 166, group 48, node 46)
  // so the two cards stand level with no blank
  // Spacer pool over the rates row.
  pieces.add(
    bare(
      BlockPiece.subscription,
      Rect.fromLTWH(subX, 0, colW, 166 + extra),
      tier: _BlockTier.main,
    ),
  );
  dividers.add(_DividerLayout(subX + 18, subX + colW - 18, 166 + extra));
  pieces.add(
    bare(
      BlockPiece.group,
      Rect.fromLTWH(subX, 167 + extra, colW, 48),
      tier: _BlockTier.sub,
    ),
  );
  dividers.add(_DividerLayout(subX + 18, subX + colW - 18, 215 + extra));
  pieces.add(
    bare(
      BlockPiece.nodeLine,
      Rect.fromLTWH(subX, 216 + extra, colW, 46),
      tier: _BlockTier.main,
    ),
  );
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(subX, 0, colW, 262 + extra),
      radius: r,
      tier: _BlockTier.main,
    ),
  );

  // Column C — the six small cards tiled 2x3 into
  // one block (each its own card and tap), the
  // theme card under it.
  // combined52: one card cut by hairlines (see the
  // phone stack); the block keeps its outer size.
  final tileW = colW / 2;
  final tileH = (3 * 52.0 + 2 * 6.0 + extra * 0.54) / 3;
  _PieceLayout tile(BlockPiece piece, int col, int row) => _PieceLayout(
    piece,
    Rect.fromLTWH(cx + col * tileW, row * tileH, tileW, tileH),
    radius: HomeRadius.blockLarge,
    knobH: knobH,
    kwCap: kwCap,
    tier: _BlockTier.sub,
    bare: true,
  );
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(cx, 0, colW, 3 * tileH),
      radius: HomeRadius.panelLarge,
      tier: _BlockTier.main,
    ),
  );
  dividers.add(_DividerLayout.vertical(cx + tileW, 10, 3 * tileH - 10));
  for (var rIdx = 1; rIdx < 3; rIdx++) {
    dividers.add(_DividerLayout(cx + 12, cx + colW - 12, rIdx * tileH));
  }
  pieces.add(tile(BlockPiece.todayTraffic, 0, 0));
  pieces.add(tile(BlockPiece.connections, 1, 0));
  pieces.add(tile(BlockPiece.memory, 0, 1));
  pieces.add(tile(BlockPiece.intranet, 1, 1));
  pieces.add(tile(BlockPiece.unlock, 0, 2));
  pieces.add(tile(BlockPiece.toolbox, 1, 2));
  final zodTop = 3 * tileH + rowGap;
  final zodiacRect = Rect.fromLTWH(cx, zodTop, colW, 110 + extra * 0.46);
  pieces.add(bare(BlockPiece.zodiac, zodiacRect, tier: _BlockTier.zodiac));
  shells.add(_ShellLayout(zodiacRect, radius: r, tier: _BlockTier.zodiac));

  return _PanelLayout(
    Size(width, zodTop + 110 + extra * 0.46),
    pieces,
    shells: shells,
    dividers: dividers,
  );
}

/// The desktop layout (2026-12-12 user ruling,
/// superseding the T649 7:5 three-row grid): four
/// equal blocks in a 2x2 grid — the subscription
/// card, the status (start) card, the six small
/// cards tiled 3x2 into one start-card-sized block
/// (each still its own independent card and tap),
/// and the theme card, every block exactly the
/// start card's size. The design space keeps the
/// wide kind's unit (2336 wide, Combined24) and
/// the start
/// card's 589 height; the panel now stands
/// 2 x 589 + gap tall. The subscription chain
/// seats inside its card as before (subscription
/// over the group row over the node row, the node
/// row at the card's foot, the seat trimmed so
/// its Spacer pool no longer reads as blank); the
/// status hub seats hero over its control cabin.
/// Reflow, never stretch: narrower or shorter
/// surfaces fall to the duo/trio kinds by the same
/// solver rule as before — this grid is never
/// squeezed into a surface it does not fit.
_PanelLayout _desktopLayout(
  double gapScale, {
  required bool subHasUsage,
  double extraHeight = 0,
}) {
  // Fullness stretch (combined46): surplus height on
  // a width-bound window grows the three bands —
  // start/subscription 46% (hero centred, subscription
  // spacer-absorbing, group/node rows anchored at the
  // foot), six-card row 18% (centred tile groups, seat
  // stays under the 320 desktop-tile line), trend /
  // theme 36% (chart and ring fill their seats).
  // Text scale is untouched; at the height-bound
  // 1920x1080 fit extra is 0 and nothing moves.
  final extra = extraHeight.clamp(0.0, 343.0);
  final blockExtra = extra * 0.46;
  gapScale = gapScale.clamp(0.2, 1.75);
  // Desktop polish (2026-12-20): the wide grid
  // tightens toward the phone's rhythm — the row
  // gap 41 -> 28 and the tile gap 24 -> 18 (at the
  // fitted scale the old gaps read as dead bands
  // between cards), radii step down one notch to
  // match, and the bands rebalance: the start /
  // subscription block 589 -> 560 (its rows carried
  // the blank), the six-card row 260 -> 232 (narrow
  // AND tall read as slots), the trend/theme row
  // 340 -> 356 with the trend's share 0.56 -> 0.50
  // so the theme keys get the wider half. The panel
  // stands 1204 tall (was 1271), so the fit scale
  // grows and every card renders larger.
  // Combined12 tail (2026-12-21): the maximised
  // 1920x1080 window's real content viewport is
  // 894 tall (window header 40 + toolbar 56 + dock
  // reserve 90 in the shell flow), so the panel
  // budget is ~850 and a 1204-tall design could
  // only fit by pressing the whole scale (fonts
  // included) below the width-bound 0.77. The bands
  // re-tighten instead — start/subscription block
  // 560 -> 512, six-card row 232 -> 208, trend/theme
  // row 356 -> 320, internal seats re-seated in
  // proportion — and the panel stands 1096 tall:
  // width-bound at 0.77 it renders 845 tall and
  // shows whole on one screen with breathing room,
  // no font shrink, no clipping, no scroll-hiding.
  const rPanel = 42.0;
  const rInner = 32.0;
  const rTile = 34.0;
  const knobH = 44.0;
  const kwCap = 124.0;
  // Combined24: design width 2242 -> 2336 at the
  // same height (see homeWideDesignWidth).
  const width = homeWideDesignWidth;
  // Desktop overflow-feel pass (2026-12-25, user:
  // 桌面溢出感优化): the module gap breathes
  // 28 -> 32, funded by the six-card row
  // (208 -> 200, its content group keeps clearance
  // at the tighter seat), so the panel still stands
  // 1096 and the one-screen scale is untouched.
  final gap = 32 * gapScale;
  final blockW = (width - gap) / 2;
  final rightX = blockW + gap;
  final blockH = 512.0 + blockExtra;
  final row2Y = blockH + gap;
  final pieces = <_PieceLayout>[];
  final shells = <_ShellLayout>[];
  final dividers = <_DividerLayout>[];

  _PieceLayout bare(BlockPiece piece, Rect rect, {required _BlockTier tier}) =>
      _PieceLayout(
        piece,
        rect,
        radius: rInner,
        knobH: knobH,
        kwCap: kwCap,
        tier: tier,
        bare: true,
      );

  // Row 1, right — the subscription card (start card
  // first, user ruling 2026-12-17): the
  // subscription piece, the group row and the node
  // row at the foot, one shell.
  // Overflow-feel pass: the subscription zone gives
  // 8 units to the group / node rows (94 -> 98,
  // 104 -> 108) so their two-line names clear the
  // hairlines instead of crowding them; the zone's
  // own column re-seats inside 304 (see
  // _subVisualsDesktop). Divider insets step to 64,
  // inside the rows' 56 content padding.
  pieces.add(
    bare(
      BlockPiece.subscription,
      Rect.fromLTWH(rightX, 0, blockW, 304 + blockExtra),
      tier: _BlockTier.main,
    ),
  );
  dividers.add(
    _DividerLayout(rightX + 64, rightX + blockW - 64, 304 + blockExtra),
  );
  pieces.add(
    bare(
      BlockPiece.group,
      Rect.fromLTWH(rightX, 305 + blockExtra, blockW, 98),
      tier: _BlockTier.sub,
    ),
  );
  dividers.add(
    _DividerLayout(rightX + 64, rightX + blockW - 64, 403 + blockExtra),
  );
  pieces.add(
    bare(
      BlockPiece.nodeLine,
      Rect.fromLTWH(
        rightX,
        404 + blockExtra,
        blockW,
        blockH - 404 - blockExtra,
      ),
      tier: _BlockTier.main,
    ),
  );
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(rightX, 0, blockW, blockH),
      radius: rPanel,
      tier: _BlockTier.main,
    ),
  );

  // Row 1, left — the status (start) card, three
  // rows (2026-12-19): hero (status + duration on
  // one line) over the control cabin — outbound
  // mode full width, then VPN and system proxy
  // side by side at the foot — one shell, the same
  // size as the subscription.
  // Overflow-feel pass: the hero seat grows
  // 196 -> 262 so the enlarged power well (222,
  // scheme A) stands WHOLE inside the card with
  // 20 units of air above and below — at 196 it
  // poked past the card's top edge. The cabin
  // pays: 296 -> 228 tall, inset 36 -> 44, its
  // switch / mode rows re-seated below (their
  // controls keep full size; only the rows' spare
  // height goes). Block height stays 512.
  pieces.add(
    bare(
      BlockPiece.hero,
      Rect.fromLTWH(0, 0, blockW, 262 + blockExtra),
      tier: _BlockTier.main,
    ),
  );
  final cabinRect = Rect.fromLTWH(44, 274 + blockExtra, blockW - 88, 228);
  shells.add(
    _ShellLayout(
      cabinRect,
      radius: rInner,
      tier: _BlockTier.sub,
      surface: _ModuleSurface.inset,
      cabin: true,
    ),
  );
  // combined52: three switch rows in the same cabin
  // (see the duo) — pair, Tailscale, mode.
  pieces.add(
    bare(
      BlockPiece.mode,
      Rect.fromLTWH(cabinRect.left, cabinRect.top + 144, cabinRect.width, 82),
      tier: _BlockTier.sub,
    ),
  );
  dividers.add(
    _DividerLayout(
      cabinRect.left + 24,
      cabinRect.right - 24,
      cabinRect.top + 140,
    ),
  );
  final tunW = cabinRect.width / 2;
  pieces.add(
    bare(
      BlockPiece.tun,
      Rect.fromLTWH(cabinRect.left, cabinRect.top + 2, tunW, 72),
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    bare(
      BlockPiece.tailscale,
      Rect.fromLTWH(
        cabinRect.left + 12,
        cabinRect.top + 76,
        cabinRect.width - 24,
        62,
      ),
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    bare(
      BlockPiece.sysProxy,
      Rect.fromLTWH(
        cabinRect.left + tunW,
        cabinRect.top + 2,
        cabinRect.width - tunW,
        72,
      ),
      tier: _BlockTier.sub,
    ),
  );
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(0, 0, blockW, blockH),
      radius: rPanel,
      tier: _BlockTier.main,
    ),
  );

  // Row 2 — the six small cards as six vertical
  // cards in one row across the full width, theme
  // card full width at the bottom (user ruling
  // 2026-12-17, phone reference form adapted to
  // desktop, never stretched: each card keeps its
  // own surface, tap and gap).
  // Overflow-feel pass: tile gap 18 -> 20, row
  // 208 -> 200 (funds the wider module gap above;
  // the six cards stay strictly equal).
  // combined52: one card cut by hairlines (see the
  // phone stack); the six seats share the full width.
  final tileW = width / 6;
  final sixH = 200.0 + extra * 0.18;
  _PieceLayout tile(BlockPiece piece, int i) => _PieceLayout(
    piece,
    Rect.fromLTWH(i * tileW, row2Y, tileW, sixH),
    radius: rTile,
    knobH: knobH,
    kwCap: kwCap,
    tier: _BlockTier.sub,
    bare: true,
  );
  shells.add(
    _ShellLayout(
      Rect.fromLTWH(0, row2Y, width, sixH),
      radius: rPanel,
      tier: _BlockTier.main,
    ),
  );
  for (var c = 1; c < 6; c++) {
    dividers.add(
      _DividerLayout.vertical(c * tileW, row2Y + 24, row2Y + sixH - 24),
    );
  }
  pieces.add(tile(BlockPiece.todayTraffic, 0));
  pieces.add(tile(BlockPiece.connections, 1));
  pieces.add(tile(BlockPiece.memory, 2));
  pieces.add(tile(BlockPiece.intranet, 3));
  pieces.add(tile(BlockPiece.unlock, 4));
  pieces.add(tile(BlockPiece.toolbox, 5));

  // Row 3 — today's traffic trend and the theme card side by
  // side, filling the width (desktop sample 2026-12-19:
  // trend wider, theme keys enlarged in their half).
  final themeH = 320.0 + extra * 0.36;
  final row3Y = row2Y + sixH + gap;
  final trendW = (width - gap) * 0.50;
  final trendRect = Rect.fromLTWH(0, row3Y, trendW, themeH);
  pieces.add(bare(BlockPiece.trend, trendRect, tier: _BlockTier.main));
  shells.add(_ShellLayout(trendRect, radius: rPanel, tier: _BlockTier.main));
  final zodiacRect = Rect.fromLTWH(
    trendW + gap,
    row3Y,
    width - trendW - gap,
    themeH,
  );
  pieces.add(bare(BlockPiece.zodiac, zodiacRect, tier: _BlockTier.zodiac));
  shells.add(_ShellLayout(zodiacRect, radius: rPanel, tier: _BlockTier.zodiac));

  return _PanelLayout(
    Size(width, row2Y + sixH + gap + themeH),
    pieces,
    shells: shells,
    dividers: dividers,
  );
}

/// T549 A4 (user ruling 2026-12-06), solver口径
/// replaced by T551 (user's real-device finding,
/// 2026-12-06): the home's one-screen fit is
/// constructive, not best-effort — the fixed layout,
/// with the guardian watermark's anchored band reserved
/// by the caller, must show whole on every platform
/// and at every module-gap setting in the setting's
/// range. But the gap scale is the USER'S SETTING,
/// not an elastic layer: the T549 solver walked it
/// down toward a 0.2 floor to buy the fit, and on
/// the user's own phone it landed in the pinned-at-
/// floor branch, silently nullifying the module-gap
/// slider across its whole range. The setting now
/// passes through untouched (clamped to its own
/// 0.5–1.75 range, exactly as the layouts clamp it)
/// and the fit is bought by the ONE remaining
/// elasticity — the overall scale, taken as the
/// smaller of the width and height ratios against
/// the layout at the user's own gap scale. The block
/// set, the block sizes and the information content
/// never change — fit is bought with scale only,
/// never with the user's air, scrolling or removal.
/// T559 (user ruling 2026-12-06): the home's layout
/// kind, chosen by surface — the phone stack on
/// phone-class surfaces, the desktop wide layout
/// while its text stays readable, and the duo/trio
/// reflows (phone-proportioned pieces, phone content)
/// filling the surfaces in between: portrait tablets
/// and narrow tall windows take the duo, short wide
/// surfaces the trio. The kind is a REFLOW choice,
/// never a shrink choice: every kind carries the
/// full piece set at full design sizes, and the fit
/// below is still bought by the overall scale alone.
enum HomeLayoutKind { stack, duo, trio, wide }

_PanelLayout _layoutForKind(
  HomeLayoutKind kind,
  double gapScale, {
  required bool subHasUsage,
  int density = 0,
  double textScaler = 1.0,
  double extraHeight = 0,
}) => switch (kind) {
  HomeLayoutKind.stack => _phoneLayout(
    gapScale,
    density: density,
    textScaler: textScaler,
    extraHeight: extraHeight,
  ),
  HomeLayoutKind.duo => _duoLayout(gapScale, extraHeight: extraHeight),
  HomeLayoutKind.trio => _trioLayout(gapScale, extraHeight: extraHeight),
  HomeLayoutKind.wide => _desktopLayout(
    gapScale,
    subHasUsage: subHasUsage,
    extraHeight: extraHeight,
  ),
};

/// The fullness-stretch cap per kind, as a fraction
/// of the kind's design height (combined46): how far
/// the bands may grow to absorb surplus height on a
/// width-bound surface before the growth itself would
/// read as distortion. The phone stack keeps its
/// established 240-unit cap; the wide grid grows least
/// (its bands are already tall), the reflows most
/// (their seats centre or spacer-absorb the growth).
double _extraHeightCap(HomeLayoutKind kind, double designHeight) =>
    switch (kind) {
      HomeLayoutKind.stack => 240.0,
      HomeLayoutKind.duo => designHeight * 0.50,
      // The trio design is the shortest (290 units), so
      // the same absolute growth the other kinds allow
      // is a larger fraction of it — at the user's
      // 910x620 window (gap 1.75) it needs ~225 units
      // to reach the budget, and its seats centre or
      // spacer-absorb the growth.
      HomeLayoutKind.trio => designHeight * 0.75,
      HomeLayoutKind.wide => designHeight * 0.30,
    };

/// Picks the layout kind for a surface.
///
/// Combined46 (desktop home blank-band fix): the old
/// rule kept the wide grid whenever its smallest text
/// (30 design units) rendered at 11.5 logical pixels
/// or more, regardless of how much of the height
/// budget the width-bound panel actually filled — on
/// a squarer window it filled barely three fifths and
/// the rest pooled as blank under the modules, and
/// the duo/trio reflows had no fullness stretch at
/// all. The kind is now chosen by the area it can
/// actually fill after its capped fullness stretch
/// (see [_extraHeightCap]): a height-bound kind fills
/// the budget's height and leaves side margins, a
/// width-bound kind fills the width and grows its
/// bands toward the budget's height. The wide grid
/// keeps its readability gate and a small preference
/// margin — it alone carries the trend card and the
/// desktop content form, so a reflow must fill
/// clearly more of the surface to take its place —
/// but on a surface it cannot fill, the reflow whose
/// aspect matches the surface wins and the panel
/// stands full instead of stranded at the top. A
/// phone-class surface always takes the stack.
HomeLayoutKind chooseHomeLayoutKind({
  required bool desktopClass,
  required double availWidth,
  required double heightBudget,
  required double gapScale,
  required bool subHasUsage,
}) {
  if (!desktopClass) return HomeLayoutKind.stack;

  // The share of the availWidth x heightBudget surface
  // the kind's panel covers once its fullness stretch
  // has absorbed what surplus height it may, with the
  // width/height fills that compose it.
  ({double area, double fillWidth, double fillHeight, double scale}) metrics(
    HomeLayoutKind kind,
  ) {
    final layout = _layoutForKind(kind, gapScale, subHasUsage: subHasUsage);
    final scale = math.min(
      availWidth / layout.size.width,
      heightBudget / layout.size.height,
    );
    final fillWidth = layout.size.width * scale / availWidth;
    var fillHeight = layout.size.height * scale / heightBudget;
    if (availWidth / layout.size.width <= heightBudget / layout.size.height) {
      // Width-bound: the stretch grows the design
      // height toward the budget, capped per kind.
      final extra = (heightBudget / scale - layout.size.height).clamp(
        0.0,
        _extraHeightCap(kind, layout.size.height),
      );
      fillHeight = (layout.size.height + extra) * scale / heightBudget;
    }
    return (
      area: fillWidth * fillHeight,
      fillWidth: fillWidth,
      fillHeight: fillHeight,
      scale: scale,
    );
  }

  // Combined24: the wide design widened 2242 ->
  // 2336, so the readability line steps 12 -> 11.5
  // with it — a 1024 tablet's wide scale reads
  // 11.76 for its smallest text, and pushing that
  // surface into the duo reflow would shrink its
  // module share, the opposite of the widening.
  final wide = metrics(HomeLayoutKind.wide);
  final duoArea = metrics(HomeLayoutKind.duo).area;
  final trioArea = metrics(HomeLayoutKind.trio).area;
  final reflow = trioArea > duoArea ? HomeLayoutKind.trio : HomeLayoutKind.duo;
  if (30 * wide.scale < 11.5) return reflow;
  // The wide grid stands while it fills the surface
  // in the dimension that binds it: height-bound with
  // calm side margins (the ultrawide / laptop form —
  // centred, never stretched), or width-bound with
  // its stretched bands reaching the budget. Only a
  // surface it genuinely cannot fill — a blank band
  // under the modules, or a small island in a short
  // ultrawide window — falls to the reflow, and then
  // only when the reflow fills clearly more (the
  // preference margin: the trend card and desktop
  // form are worth a few points of fill, never a
  // blank band).
  final heightBound = wide.fillHeight >= 0.999;
  if (heightBound && wide.fillWidth >= 0.70) return HomeLayoutKind.wide;
  if (!heightBound && wide.fillHeight >= 0.90) return HomeLayoutKind.wide;
  const widePreference = 0.06;
  return wide.area + widePreference >= math.max(duoArea, trioArea)
      ? HomeLayoutKind.wide
      : reflow;
}

/// The density steps' target (T608): steps advance
/// while the height-bound fit sits below the scale
/// the user's own phone reaches width-bound
/// (379/411 ≈ 0.92, the T565 account) — density
/// buys back what pure scaling used to pay.
const double _kDensityTargetScale = 0.92;

({
  double gapScale,
  double scale,
  Size size,
  HomeLayoutKind kind,
  int density,
  double extraHeight,
})
solveBlockHomeFit({
  required bool desktop,
  required double availWidth,
  required double heightBudget,
  required double userGapScale,
  required bool subHasUsage,
  double textScaler = 1.0,
}) {
  final gs = userGapScale.clamp(0.5, 1.75);
  final kind = chooseHomeLayoutKind(
    desktopClass: desktop,
    availWidth: availWidth,
    heightBudget: heightBudget,
    gapScale: gs,
    subHasUsage: subHasUsage,
  );
  var density = 0;
  var layout = _layoutForKind(
    kind,
    gs,
    subHasUsage: subHasUsage,
    textScaler: textScaler,
  );
  var scale = math.min(
    availWidth / layout.size.width,
    heightBudget / layout.size.height,
  );
  // T608 density steps (phone stack only): while
  // the fit is height-bound below the target, step
  // the density up and re-measure; stop at the
  // first step that reaches the target, or at the
  // last step. A width-bound fit never steps —
  // shorter rows would buy nothing there.
  if (kind == HomeLayoutKind.stack) {
    while (density < 2 &&
        scale < _kDensityTargetScale &&
        heightBudget / layout.size.height < availWidth / layout.size.width) {
      density++;
      layout = _layoutForKind(
        kind,
        gs,
        subHasUsage: subHasUsage,
        density: density,
        textScaler: textScaler,
      );
      scale = math.min(
        availWidth / layout.size.width,
        heightBudget / layout.size.height,
      );
    }
  }
  // Fullness stretch (2026-12-22 phone stack;
  // combined46 every kind): a width-bound panel
  // leaves the surplus height as blank under the
  // modules. Hand it to the layout as proportional
  // band growth so the modules fill the budget; the
  // painted height then meets the budget exactly
  // (capped per kind, so an extreme aspect keeps
  // some air instead of distorting the bands). The
  // scale — and with it every font size — is the
  // width-bound scale, untouched by the stretch.
  var extraHeight = 0.0;
  if (availWidth / layout.size.width <= heightBudget / layout.size.height) {
    extraHeight = (heightBudget / scale - layout.size.height).clamp(
      0.0,
      _extraHeightCap(kind, layout.size.height),
    );
    if (extraHeight > 0) {
      layout = _layoutForKind(
        kind,
        gs,
        subHasUsage: subHasUsage,
        density: density,
        textScaler: textScaler,
        extraHeight: extraHeight,
      );
    }
  }
  return (
    gapScale: gs,
    scale: scale,
    size: layout.size,
    kind: kind,
    density: density,
    extraHeight: extraHeight,
  );
}

/// Paints every piece's surface: the translucent backing, the tier-alpha
/// gradient, the main blocks' top glow, the outline
/// stroke and the top/bottom rim light — the
/// generator's layer order, in design units (the
/// canvas arrives pre-scaled).
class _BlockPainter extends CustomPainter {
  final List<_PieceLayout> pieces;
  final List<_ShellLayout> shells;
  final List<_DividerLayout> dividers;
  final BlockPalette palette;
  final double opacityRatio;

  /// The raw 版面透明度 setting behind [opacityRatio],
  /// for tiers that derive from the same curve (the
  /// cabin's emphasis composite).
  final double opacitySetting;
  final bool desktop;
  final double designWidth;

  const _BlockPainter({
    required this.pieces,
    this.shells = const [],
    this.dividers = const [],
    required this.palette,
    required this.opacityRatio,
    this.opacitySetting = PorcelainSurface.defaultSetting,
    required this.desktop,
    required this.designWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // The pieces are laid out in design units; the
    // canvas arrives at the panel's logical size.
    final s = size.width / designWidth;
    canvas.scale(s, s);
    // No-shadow ruling (2026-12-19, user: 不要阴影):
    // modules float by lightness — crown/foot gradient
    // plus glaze — no drop shadow is painted at all.
    // T605 batch 5: cluster shells paint first (the
    // merged cards under their bare pieces), cabins
    // as flat insets; then the pieces themselves —
    // bare pieces skip their body entirely — and the
    // cluster hairlines last, under the content.
    for (final shell in [
      ...shells.where((sh) => !sh.cabin),
      ...shells.where((sh) => sh.cabin),
    ]) {
      if (shell.cabin) {
        final rrect = RRect.fromRectAndRadius(
          shell.rect,
          Radius.circular(shell.radius),
        );
        final (insetTop, insetBottom) = palette.moduleInsetGradient;
        // Combined53 (launch-card alpha): the cabin is a
        // nested inset, so its LAYER alpha is solved from
        // the composite it must land on — the emphasis
        // tier, one step over the module face on the same
        // slider curve (PorcelainSurface.emphasisAlphaFor
        // is moduleAlphaFor + 0.06, and opacityRatio IS
        // moduleAlphaFor). Painting the emphasis alpha as
        // a layer over the already-translucent shell
        // stacked to ~0.94 at the default stop: a near-
        // opaque patch inside the launch card while every
        // other card sat at 0.72. Solved, the cabin region
        // composites to exactly the emphasis tier at
        // every slider stop, like the emphasis card on
        // the profiles page.
        final cabinAlpha = PorcelainSurface.emphasisLayerAlphaFor(
          opacitySetting,
        );
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                insetTop.withValues(alpha: cabinAlpha),
                insetBottom.withValues(alpha: cabinAlpha),
              ],
            ).createShader(shell.rect),
        );
        // T620/T623: the cabin wears the porcelain
        // glaze too, subordinate to the hub shell.
        _paintGlaze(
          canvas,
          Path()..addRRect(rrect),
          shell.rect,
          strength: 0.65,
        );
        // Cabin specular rim, subordinate (combined31).
        canvas.drawRRect(
          rrect.deflate(0.75),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.4, 1],
              colors: [
                Colors.white.withValues(alpha: 0.20),
                Colors.white.withValues(alpha: 0.05),
                Colors.white.withValues(alpha: 0.02),
              ],
            ).createShader(shell.rect),
        );
      } else {
        _paintSurface(canvas, shell.asPiece());
      }
    }
    for (final piece in pieces) {
      if (piece.bare) continue;
      _paintSurface(canvas, piece);
    }
    for (final d in dividers) {
      canvas.drawLine(
        Offset(d.x0, d.y),
        d.vertical ? Offset(d.x0, d.x1) : Offset(d.x1, d.y),
        Paint()
          ..strokeWidth = desktop ? 2.0 : 1.0
          ..color = palette.divider.withValues(alpha: 0.65),
      );
    }
  }

  /// T620: the porcelain-glaze sheen — one static
  /// light layer over the unified module surface,
  /// worn by every homepage module (outer shells,
  /// tiles, theme card, and the control cabin at a
  /// quieter [strength]). Two soft gradients, no
  /// blur, no animation: a gentle crown falloff from
  /// the top edge, horizontally uniform. (The broad
  /// diagonal specular band that used to roll from the
  /// top-left shoulder was removed 2026-12-27: stacked
  /// module over module its peak read as a vertical
  /// light band at the same x on every page.) It paints
  /// under the content, clipped by the module's own
  /// continuous-corner outline, so text contrast
  /// and containment are untouched.
  void _paintGlaze(Canvas canvas, Path path, Rect rect, {double strength = 1}) {
    final peak = palette.glazeOp * strength;
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.65],
          colors: [
            const Color(0xFFFFFFFF).withValues(alpha: peak * 0.42),
            const Color(0xFFFFFFFF).withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
    // No diagonal specular band (2026-12-27, user: every
    // page uneven at the same x): the diagonal roll peaked
    // around x=30% of every module and, stacked down the
    // page, read as the same vertical light band as the
    // card refraction spot. Only the crown falloff above
    // remains — horizontally uniform at every y, so the
    // module tone is even while the top edge still lifts.
  }

  void _paintSurface(Canvas canvas, _PieceLayout piece) {
    final path = _piecePath(piece);
    final rect = piece.rect;
    // Backing, then the tier gradient. The controlled
    // quantity is the COMPOSITE alpha of the two layers,
    // and since 2026-12-28 it is exactly the 版面透明度
    // slider's module curve (opacityRatio carries the
    // target composite, 0.72..0.98): solving the
    // gradient alpha back out of the composite makes
    // every slider stop land where the curve says, on
    // home exactly as on every other page.
    canvas.drawPath(
      path,
      Paint()..color = palette.backFill.withValues(alpha: palette.backAlpha),
    );
    final back = palette.backAlpha;
    final composite = opacityRatio.clamp(0.30, 0.98);
    final alpha = (1 - (1 - composite) / (1 - back)).clamp(0.0, 1.0);
    final (c1, c2) = piece.surface == _ModuleSurface.inset
        ? palette.moduleInsetGradient
        : palette.moduleGradient;
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            c1.withValues(alpha: alpha),
            c2.withValues(alpha: alpha),
          ],
        ).createShader(rect),
    );
    // T620 porcelain glaze, T623 hierarchy: the
    // two big modules and the theme card (main /
    // zodiac tiers) carry the full static sheen;
    // the six tiles (sub tier) go quiet with only
    // a whisper, so the eye reads a hierarchy
    // instead of six equal glows. See [_paintGlaze].
    _paintGlaze(
      canvas,
      path,
      rect,
      strength: piece.tier == _BlockTier.sub ? 0.4 : 1,
    );
    if (piece.tier == _BlockTier.sub) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.62, 1],
            colors: [
              const Color(0xFF000000).withValues(alpha: 0),
              const Color(0xFF000000).withValues(alpha: palette.plumpShadeOp),
            ],
          ).createShader(rect),
      );
    }
    // Liquid-glass specular rim (combined31, sample
    // ruling superseding the matte borderless pass):
    // a mirror highlight along the top edge fading
    // down the sides to a dim foot. One static
    // stroke in the painter — the six tiles wear it
    // quieter and never blur; no home module carries
    // a backdrop filter (combined53: the start card's
    // private blur sample was the one surface whose
    // tone and show-through differed from its peers).
    final rimStrength = piece.tier == _BlockTier.sub ? 0.55 : 1.0;
    final topAlpha =
        (palette.brightness == Brightness.dark ? 0.40 : 0.52) * rimStrength;
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.35, 1],
          colors: [
            Colors.white.withValues(alpha: topAlpha),
            Colors.white.withValues(alpha: topAlpha * 0.22),
            Colors.white.withValues(alpha: topAlpha * 0.10),
          ],
        ).createShader(rect),
    );
    // No top-left refraction spot (2026-12-27): stacked
    // over every module it read as a vertical light band
    // at the same x on every page. Even module tone —
    // the horizontally uniform rim above stays, localised
    // light patches on module faces are banned (same
    // ruling as SpecularEdgePainter in liquid_glass.dart).
  }

  @override
  bool shouldRepaint(_BlockPainter oldDelegate) =>
      oldDelegate.pieces != pieces ||
      oldDelegate.shells != shells ||
      oldDelegate.dividers != dividers ||
      oldDelegate.palette != palette ||
      oldDelegate.opacityRatio != opacityRatio ||
      oldDelegate.opacitySetting != opacitySetting ||
      oldDelegate.desktop != desktop ||
      oldDelegate.designWidth != designWidth;
}

/// The per-build text/icon context for the piece
/// contents: the design-to-logical scale, the font
/// scale setting, the palette and the resolved
/// label ink (the 版面设置 font-colour preset rides
/// on labels only — values keep their own colours,
/// exactly as the ribbon ruled).
class _BlockInk {
  final double scale;
  final BlockPalette palette;
  final Color? labelColor;
  final double fontScale;
  final bool halo;

  const _BlockInk({
    required this.scale,
    required this.palette,
    required this.labelColor,
    required this.fontScale,
    required this.halo,
  });

  /// A design size in logical pixels, font scale
  /// applied, with the 12.5-unit floor (at the
  /// reference width that is 12.5dp — the app-wide
  /// micro-label floor, StarRailType.microLabelSize;
  /// raised from 11 in the 2026-12-23 small-print
  /// sweep so home labels stop bypassing it).
  double fs(double design) => math.max(design * fontScale, 12.5) * scale;

  Color get title => labelColor ?? palette.title;
  Color get aux => labelColor ?? palette.aux;
  Color get off => palette.off;
  Color get icon => palette.icon;

  TextStyle style(
    double design,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double? letterSpacing,
    bool figure = false,
  }) {
    final size = fs(design);
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.2,
      // T610 item 4: the big-figure assembly — a big
      // readout takes FlClash's -0.02em tracking,
      // converted from the size it lands at (never an
      // absolute letterSpacing: the readout style is
      // size-less until this merge). An explicit
      // [letterSpacing] still wins; labels and units
      // never take the figure path.
      letterSpacing:
          letterSpacing ??
          (figure ? StarRailType.figureLetterSpacing(size) : null),
      fontFeatures: const [FontFeature.tabularFigures()],
      shadows: halo
          ? const [Shadow(color: Color(0x8A000000), blurRadius: 3)]
          : null,
    );
  }

  Widget text(
    String value,
    double design,
    Color color, {
    FontWeight weight = FontWeight.w400,
    TextAlign? align,
    double? letterSpacing,
    bool figure = false,
  }) {
    // Privacy mode (T669): homepage text never bypasses the
    // mask — this helper and _FitText are the panel's two
    // text paths, and both route through PrivacyMask.
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (_, _, _) => Text(
        PrivacyMask.mask(value),
        textAlign: align,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        style: style(
          design,
          color,
          weight: weight,
          letterSpacing: letterSpacing,
          figure: figure,
        ),
      ),
    );
  }

  Widget iconWidget(IconData iconData, double design, Color color) {
    return Icon(iconData, size: design * scale, color: color);
  }
}

/// The Apple-style switch the two toggle blocks
/// carry (v7 ruling: the switch presents the same
/// state semantics as the original rows). The lit
/// face follows the app-wide switch theme through
/// the palette (T532 track, T588 thumb): the track
/// takes the selected face's start and the thumb
/// its end, so an on switch wears the active theme;
/// off stays the neutral grey track + white thumb.
/// Pure presentation: the block's own tap layer
/// flips the state, so the switch never takes the
/// gesture itself.
class _BlockSwitch extends StatelessWidget {
  final bool on;
  final double width;
  final double height;
  final BlockPalette palette;

  const _BlockSwitch({
    required this.on,
    required this.width,
    required this.height,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    // T605 v6: plumper switch — knob = height - 6 (desktop
    // 58x34 -> knob 28; phone 54x32 -> knob 26, sample spec).
    // Liquid thumb (combined31): the knob elongates into
    // a capsule longer than it is tall, wearing the
    // specular rim; the track's outer size and the tap
    // seat are unchanged, only the thumb's form.
    final knob = height - 6;
    final thumbWidth = liquidThumbWidth(width, height);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        color: on ? palette.switchTrack : palette.off.withValues(alpha: 0.38),
      ),
      child: AnimatedAlign(
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        duration: context.motionDuration(const Duration(milliseconds: 220)),
        curve: AppCurves.springBack,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: SizedBox(
            key: const Key('block-switch-thumb'),
            width: thumbWidth,
            height: knob,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(knob / 2),
                    // No knob shadow: lightness separates
                    // knob from track (design ruling).
                    color: on ? palette.switchThumb : const Color(0xFFFFFFFF),
                  ),
                ),
                LiquidSpecularEdge(radius: knob / 2, strength: 0.7),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The home mode capsule as a liquid lens
/// (combined31): one accent lens slides between the
/// three segments on the house spring, stretching
/// along its travel (liquidTravelStretch) and
/// wearing the specular rim. The segments' seats,
/// labels, semantics and tap/long-press contract are
/// exactly the static capsule's; reduced motion
/// snaps the lens with no travel.
class _ModeLensCapsule extends StatefulWidget {
  final List<String> labels;
  final int selectedIndex;
  final double height;
  final double inset;
  final double radius;
  final Color accent;
  final TextStyle Function(bool selected) labelStyle;
  final double labelPadding;
  final String? hint;
  final ValueChanged<int> onSelect;
  final VoidCallback onLongPress;

  const _ModeLensCapsule({
    required this.labels,
    required this.selectedIndex,
    required this.height,
    required this.inset,
    required this.radius,
    required this.accent,
    required this.labelStyle,
    required this.labelPadding,
    required this.hint,
    required this.onSelect,
    required this.onLongPress,
  });

  @override
  State<_ModeLensCapsule> createState() => _ModeLensCapsuleState();
}

class _ModeLensCapsuleState extends State<_ModeLensCapsule>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );

  @override
  void didUpdateWidget(_ModeLensCapsule oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      if (context.reducedMotion) {
        _slide.value = widget.selectedIndex.toDouble();
      } else {
        _slide.animateWith(
          SpringSimulation(
            AppSprings.resolve(context, AppSprings.springSheet),
            _slide.value,
            widget.selectedIndex.toDouble(),
            _slide.velocity,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      // 2026-12-16 (user ruling): no capsule track of
      // its own — the lens sits directly on the card
      // face; the inset keeps the geometry unchanged.
      child: Padding(
        padding: EdgeInsets.all(widget.inset),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final segW = constraints.maxWidth / widget.labels.length;
            return AnimatedBuilder(
              animation: _slide,
              builder: (context, _) {
                final position = _slide.value;
                final stretch = liquidTravelStretch(_slide.velocity);
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: segW * position,
                      top: 0,
                      bottom: 0,
                      width: segW,
                      child: Transform.scale(
                        key: const Key('mode-lens'),
                        scaleX: stretch.scaleX,
                        scaleY: stretch.scaleY,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                // 2026-12-12 (user ruling): the
                                // selected segment wears the
                                // constellation's accent, solid,
                                // in both brightnesses.
                                color: widget.accent,
                                borderRadius: BorderRadius.circular(
                                  widget.radius,
                                ),
                              ),
                            ),
                            LiquidSpecularEdge(
                              radius: widget.radius,
                              strength: 0.85,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < widget.labels.length; i++)
                          Expanded(
                            child: _segmentTap(
                              i,
                              near: (position - i).abs() < 0.5,
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _segmentTap(int i, {required bool near}) {
    // Combined31 a11y contract on the liquid lens:
    // mutually-exclusive button semantics with an
    // activation action, a 48dp hit area that does
    // not move the painted seat, and a shrink floor
    // (ShrinkWrapText) instead of unbounded FittedBox
    // scaling — the lens form is glass, the contract
    // is the static capsule's.
    final result = Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: widget.labels[i],
      selected: i == widget.selectedIndex,
      onTap: () => widget.onSelect(i),
      onLongPress: widget.onLongPress,
      child: ExpandedHitArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onSelect(i),
          onLongPress: widget.onLongPress,
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: widget.labelPadding),
              child: ShrinkWrapText(
                widget.labels[i],
                textAlign: TextAlign.center,
                style: widget.labelStyle(near),
              ),
            ),
          ),
        ),
      ),
    );
    final hint = widget.hint;
    if (hint == null) return result;
    return GestureHintTooltip(message: hint, child: result);
  }
}

/// Text that only ever shrinks to fit (never
/// truncates): the subscription name's rule from
/// the design spec — fit by reduction, floor at
/// the 12.5-unit micro-label minimum. With [wrap]
/// (the subscription card's lines, full-display
/// ruling) the ladder continues past the floor:
/// shrink elastically toward [hardMinFontSize]
/// first (the card's seat height is fixed, so a
/// smaller single line beats a wrapped second
/// line), then wrap inside the slot at that size
/// — never clip, never ellipsise. A design size
/// at or below the floor (the card's 11.5-unit
/// updated-ago line) cannot shrink at all under
/// the floor alone, which is how the update time
/// painted incomplete. Combined24: name seats may
/// instead allow extra lines via [maxLines] — a
/// long group/node name wraps whole inside its
/// row at a capped reduced size, still never
/// ellipsised. Both ladders coexist: [wrap]
/// prefers the smaller single line and never
/// clips (unlimited lines as the last resort),
/// [maxLines] caps the sizing target for a
/// wrapped seat.
class _FitText extends StatelessWidget {
  final String value;
  final TextStyle style;
  final double minFontSize;
  final TextAlign textAlign;
  final bool wrap;
  final double? hardMinFontSize;

  /// T549 B3: route the value through the app's one
  /// emoji mechanism ([EmojiText.buildSpans], the
  /// bundled Twemoji font) instead of the platform's
  /// emoji/symbol fonts. Node names carry flag emoji
  /// from the subscription data; as plain text the
  /// flag rendered on the phone and vanished into
  /// fallback letters on Windows. Only the node line
  /// opts in — every other fitted line is plain data
  /// with no emoji to segment.
  final bool emojiAware;

  /// Privacy mode (T669): the value is sensitive as a whole
  /// (node / group / subscription name, exit location,
  /// intranet address) and collapses to the mask glyph,
  /// flag emoji included. Non-sensitive lines still run
  /// through [PrivacyMask.mask], so a domain, IP or
  /// registered name riding in any homepage readout is
  /// covered too. Display only; the data is untouched and
  /// turning privacy mode off restores the exact text.
  final bool sensitive;

  /// Lines the seat allows (Combined24): 1 keeps the
  /// classic shrink-to-one-line; 2 lets a long name
  /// wrap whole at a reduced size.
  final int maxLines;

  /// Cap on the size once wrapping engages, so two
  /// lines stay inside the row's height.
  final double? wrappedMaxFontSize;

  const _FitText({
    required this.value,
    required this.style,
    required this.minFontSize,
    this.textAlign = TextAlign.start,
    this.emojiAware = false,
    this.sensitive = false,
    this.wrap = false,
    this.hardMinFontSize,
    this.maxLines = 1,
    this.wrappedMaxFontSize,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (context, _, _) => _buildMasked(context),
    );
  }

  Widget _buildMasked(BuildContext context) {
    final value = sensitive
        ? PrivacyMask.maskWhole(this.value)
        : PrivacyMask.mask(this.value);
    return LayoutBuilder(
      builder: (context, constraints) {
        var size = style.fontSize!;
        var wrapped = false;
        if (constraints.maxWidth.isFinite) {
          // T530: the measurement must run with the text's
          // EFFECTIVE style (the ambient DefaultTextStyle
          // merged in — it carries the app's font family)
          // under the same text scaler the real Text paints
          // with. The old painter measured the bare local
          // style at scaler 1.0: on a phone whose system
          // font scale the app clamps to 1.4 the measured
          // width understated the painted width by that
          // factor and "fitted" text still clipped, while
          // in the test harness the family-less style fell
          // back to the 1em-per-glyph default font and
          // everything over-shrank to the floor.
          final effective = DefaultTextStyle.of(context).style.merge(style);
          final useEmoji = emojiAware && EmojiText.hasEmoji(value);
          final measureStyle = effective.copyWith(fontSize: size);
          final painter = TextPainter(
            text: useEmoji
                ? TextSpan(children: EmojiText.buildSpans(value, measureStyle))
                : TextSpan(text: value, style: measureStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          final measuredWidth = painter.width;
          painter.dispose();
          if (measuredWidth > constraints.maxWidth && measuredWidth > 0) {
            // The 0.97 factor covers the metric noise
            // between the measuring painter and the real
            // paragraph (hinting at the reduced size, CJK
            // advances): a line fitted to the exact pixel
            // can still paint a hair wider than its slot.
            // Wrap lines may shrink past the micro-label
            // floor toward the hard floor before wrapping:
            // the subscription seat's height is fixed, so
            // a smaller single line is absorbed where a
            // wrapped second line overflows the card.
            // The hard floor is a painted size: divide
            // out the ambient text scaler so an enlarged
            // system font does not raise the floor and
            // push wrapped lines out of the fixed seat.
            final scaler = MediaQuery.textScalerOf(context).scale(1);
            final floor = wrap && hardMinFontSize != null
                ? math.min(minFontSize, hardMinFontSize! / scaler)
                : minFontSize;
            if (maxLines > 1) {
              // Wrapped seat: measure the actual wrap
              // at the slot width and step the size
              // down until the whole value fits the
              // allowed lines (word-boundary losses
              // make capacity arithmetic lie — a name
              // priced to fit still clipped its last
              // word). The wrapped cap keeps the
              // lines inside the row's height.
              if (wrappedMaxFontSize != null) {
                size = math.min(size, wrappedMaxFontSize!);
              }
              // A name that can shrink to ONE line at a
              // still-readable size does so — wrapping
              // is for names whose one-line size would
              // fall below ~62% of the seat size (the
              // long-name bench), not for a short name
              // at an enlarged text scale. A [wrap]
              // seat instead shrinks its single line
              // all the way to the hard floor first
              // (fixed seat height), so the 62%
              // threshold only guards non-wrap seats.
              final oneLine =
                  size * constraints.maxWidth / measuredWidth * 0.97;
              final oneLineFloor = wrap ? floor : math.max(floor, size * 0.62);
              if (oneLine >= oneLineFloor) {
                size = math.max(floor, oneLine);
              } else {
                wrapped = true;
                for (var i = 0; i < 16 && size > floor; i++) {
                  final wrappedPainter = TextPainter(
                    text: useEmoji
                        ? TextSpan(
                            children: EmojiText.buildSpans(
                              value,
                              effective.copyWith(fontSize: size),
                            ),
                          )
                        : TextSpan(
                            text: value,
                            style: effective.copyWith(fontSize: size),
                          ),
                    textDirection: Directionality.of(context),
                    textScaler: MediaQuery.textScalerOf(context),
                    maxLines: maxLines,
                  )..layout(maxWidth: constraints.maxWidth);
                  final wrappedFits =
                      !wrappedPainter.didExceedMaxLines &&
                      (!constraints.hasBoundedHeight ||
                          wrappedPainter.height <= constraints.maxHeight + 0.5);
                  wrappedPainter.dispose();
                  if (wrappedFits) {
                    break;
                  }
                  size = math.max(floor, size * 0.92);
                }
              }
            } else {
              size = math.max(
                floor,
                size * constraints.maxWidth / measuredWidth * 0.97,
              );
              // At the hard floor the line may still be
              // wider than its slot: wrap there instead
              // of clipping.
              if (wrap &&
                  measuredWidth * size / style.fontSize! >
                      constraints.maxWidth) {
                wrapped = true;
              }
            }
          }
        }
        // T610 item 4: a fitted shrink scales the
        // tracking with the size, so a figure readout's
        // -0.02em stays -0.02em at the painted size
        // (before T610 no fitted style carried a
        // letterSpacing at all, so this touches only
        // the figure path).
        final fitted = style.copyWith(
          fontSize: size,
          letterSpacing: style.letterSpacing == null
              ? null
              : style.letterSpacing! * size / style.fontSize!,
        );
        if (emojiAware && EmojiText.hasEmoji(value)) {
          return Text.rich(
            TextSpan(children: EmojiText.buildSpans(value, fitted)),
            maxLines: wrapped && wrap ? null : maxLines,
            softWrap: wrapped || maxLines > 1,
            overflow: TextOverflow.clip,
            textAlign: textAlign,
          );
        }
        return Text(
          value,
          maxLines: wrapped && wrap ? null : maxLines,
          softWrap: wrapped || maxLines > 1,
          overflow: TextOverflow.clip,
          textAlign: textAlign,
          style: fitted,
        );
      },
    );
  }
}

/// Paints one zodiac glyph (T549 B1) as white vector
/// line work centred in the cell's disc: the glyph
/// box is 58% of the disc, the stroke follows
/// [ZodiacGlyphs]' authored weight. No text is
/// involved, so no platform font can substitute its
/// own figure.
class _ZodiacGlyphPainter extends CustomPainter {
  final String signId;

  /// The glyph's ink (T582): the sign's own theme
  /// colour pressed for legibility — see
  /// [zodiacGlyphColor]. Never a fixed white.
  final Color color;

  const _ZodiacGlyphPainter({required this.signId, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.58,
      height: size.height * 0.58,
    );
    canvas.drawPath(
      ZodiacGlyphs.pathFor(signId, box),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = ZodiacGlyphs.strokeWidthFor(box)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ZodiacGlyphPainter oldDelegate) =>
      signId != oldDelegate.signId || color != oldDelegate.color;
}

/// The node line's concentric speed-test button
/// (accent core, two rings): the samples' mark,
/// drawn — not a floating glass piece, it sits in
/// the node block's own surface.
///
/// T532 (user ruling 2026-12-05): while a delay probe
/// is in flight the button carries the news — the
/// outer ring becomes a rotating sweep arc and the
/// play triangle gives way to a plain core dot. Under
/// reduced motion the sweep freezes at its first
/// frame: a static arc still reads as "working", the
/// block never spins against the user's setting.
///
/// T561: the WHOLE button now rotates, not just the
/// arc's start angle — on the real device the arc-only
/// motion on a 30-unit button was too small to see.
/// The painter rides a RotationTransition, and the
/// arc grows a bright head dot so the spin reads at a
/// glance. When the probe ends the controller snaps
/// back to zero in the same frame the painter swaps
/// back to ring + triangle, so the idle button never
/// sits rotated.
///
/// T565 (user ruling 2026-12-07): the face is redrawn
/// as concentric circles (see _SpeedButtonPainter);
/// the rotation retires with the sweep — the radar
/// pulse is the testing motion now, on this same
/// controller and the same held signal.
class _SpeedButton extends StatefulWidget {
  final double diameter;
  final BlockPalette palette;
  final bool testing;

  const _SpeedButton({
    required this.diameter,
    required this.palette,
    this.testing = false,
  });

  @override
  State<_SpeedButton> createState() => _SpeedButtonState();
}

class _SpeedButtonState extends State<_SpeedButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    // No _sync() here: it reads the ambient MediaQuery
    // (reduced motion), which is an inherited dependency —
    // didChangeDependencies runs right after initState and
    // performs the first sync legally.
  }

  @override
  void didUpdateWidget(_SpeedButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (widget.testing && !context.reducedMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      // The idle face must sit at phase zero: reset
      // in the same frame the painter swaps back, so
      // the resting rings never jump.
      if (!widget.testing && _controller.value != 0) {
        _controller.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        size: Size.square(widget.diameter),
        painter: _SpeedButtonPainter(
          widget.palette,
          testing: widget.testing,
          phase: _controller.value,
        ),
      ),
    );
  }
}

/// T565 (user ruling 2026-12-07): the node line's
/// speed-test button is a small set of concentric
/// circles — a target/radar motif: a centre dot with
/// three clean rings around it (it replaced the
/// green play disc and its testing sweep arc). Idle
/// it sits quiet in the live-value colour at low
/// alpha; while a probe runs, two pulse rings ripple
/// outward from the dot and fade at the rim — the
/// radar read — on the same controller and the same
/// T561 held signal the sweep used, so the testing
/// feedback (unmistakable motion, minimum visible
/// duration, the readout's two-phase landing) is
/// unchanged. Under reduced motion the controller
/// stands still and the pulses freeze at phase zero
/// in full testing colours.
class _SpeedButtonPainter extends CustomPainter {
  final BlockPalette palette;
  final bool testing;
  final double phase;
  const _SpeedButtonPainter(
    this.palette, {
    this.testing = false,
    this.phase = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // T605 v6: the node speed-test button is a compass dial,
    // replacing the concentric target. The button's own circle
    // is the dial rim; inside it, eight-direction ticks (cardinal
    // long, intercardinal short, weak colour) and a two-tone
    // needle tilted 35 degrees — north half in the full theme
    // colour, south half at 32% — around a centre axle. While a
    // probe runs the needle sweeps (one revolution per controller
    // cycle, ease held by the controller's linear phase through a
    // smoothstep on the needle angle) instead of the old radar
    // pulses; the held testing signal and its timing are unchanged.
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final value = palette.valueColor;
    final weak = palette.valueColor.withValues(alpha: 0.38);
    final rimStroke = (size.width * 0.05).clamp(1.4, 3.0);
    canvas.drawCircle(
      center,
      r - rimStroke / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimStroke
        ..color = value.withValues(alpha: testing ? 0.85 : 0.55),
    );
    // Eight-direction ticks.
    final tickPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = weak;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final cardinal = i.isEven;
      final len = r * (cardinal ? 0.20 : 0.12);
      tickPaint.strokeWidth = (size.width * (cardinal ? 0.045 : 0.035)).clamp(
        1.2,
        2.6,
      );
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + dir * (r * 0.86 - len),
        center + dir * (r * 0.86),
        tickPaint,
      );
    }
    // Needle: base tilt 35 degrees; while testing, add a smooth
    // sweep driven by [phase].
    var tilt = -35 * math.pi / 180;
    if (testing) {
      final p = phase % 1.0;
      final eased = p * p * (3 - 2 * p);
      tilt += eased * math.pi * 2;
    }
    final nDir = Offset(
      math.cos(tilt - math.pi / 2),
      math.sin(tilt - math.pi / 2),
    );
    final perp = Offset(-nDir.dy, nDir.dx);
    final halfW = r * 0.10;
    Path needle(Offset tip, Offset tail) {
      final a = center + perp * halfW;
      final b = center - perp * halfW;
      return Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(tail.dx, tail.dy)
        ..close();
    }

    final northTip = center + nDir * (r * 0.68);
    final southTip = center - nDir * (r * 0.52);
    canvas.drawPath(needle(northTip, center), Paint()..color = value);
    canvas.drawPath(
      needle(center, southTip),
      Paint()..color = value.withValues(alpha: 0.32),
    );
    // Centre axle.
    canvas.drawCircle(center, r * 0.11, Paint()..color = value);
    canvas.drawCircle(
      center,
      r * 0.11,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimStroke * 0.6
        ..color = weak,
    );
  }

  @override
  bool shouldRepaint(_SpeedButtonPainter oldDelegate) =>
      oldDelegate.palette != palette ||
      oldDelegate.testing != testing ||
      oldDelegate.phase != phase;
}

/// T561: the minimum time the node line's testing
/// state stays VISIBLE once it appears. A fast probe
/// resolves in a few hundred milliseconds; without a
/// floor the state flashed past subliminally (the
/// T555 fix's remaining defect on the user's real
/// device: the sweep and the pulsing word existed but
/// nobody could see them). The readout and the round
/// button share the one held signal this floor
/// produces, so the whole row agrees on when the
/// test starts and ends. Adjustable in one place.
const kNodeTestMinVisible = Duration(milliseconds: 600);

/// Holds the raw testing flag to [kNodeTestMinVisible]:
/// the held signal rises the moment a probe starts
/// and only falls once the probe has ended AND the
/// minimum visible time has elapsed. Manual tests,
/// node switches and linked (post-update) tests all
/// reach the node line through the same delay store,
/// so the one hold covers all three routes (T561).
class _NodeTestHold extends StatefulWidget {
  final bool testing;
  final Widget Function(bool held) builder;

  const _NodeTestHold({required this.testing, required this.builder});

  @override
  State<_NodeTestHold> createState() => _NodeTestHoldState();
}

class _NodeTestHoldState extends State<_NodeTestHold> {
  bool _held = false;
  DateTime? _since;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _held = widget.testing;
    if (_held) _since = DateTime.now();
  }

  @override
  void didUpdateWidget(_NodeTestHold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.testing == oldWidget.testing) return;
    if (widget.testing) {
      _timer?.cancel();
      _timer = null;
      _since = DateTime.now();
      if (!_held) setState(() => _held = true);
    } else {
      final since = _since;
      final elapsed = since == null
          ? kNodeTestMinVisible
          : DateTime.now().difference(since);
      final remaining = kNodeTestMinVisible - elapsed;
      if (remaining <= Duration.zero) {
        setState(() => _held = false);
      } else {
        _timer?.cancel();
        _timer = Timer(remaining, () {
          if (mounted) setState(() => _held = false);
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_held);
}

/// The node line's delay readout (T555): the slot the
/// latency value lives in, across its three states —
/// a reading, a probe in flight, and no reading yet.
///
/// T555 (user's real-device finding, 2026-12-06): the
/// signal chain behind the slot was always sound (the
/// store's value-0 placeholder resolves through the
/// same group→leaf key a manual test writes, and the
/// speed button's sweep arc animated on it), but the
/// slot itself went BLANK for the whole probe — the
/// reading is null while the placeholder stands, so
/// the number vanished and a new one popped in, which
/// reads as a silent swap; the only motion was the
/// 30-unit button's arc, sweeping for the few hundred
/// milliseconds a fast probe takes. Now the slot
/// carries the states itself: while a probe runs, the
/// shared testing word pulses in the slot (never an
/// empty gap, and the row never reflows — the slot
/// keeps its flex/width in every state), and every
/// change of state or value lands through a short
/// fade-and-settle crossfade on the house curves, so
/// a linked test after a subscription update is
/// visibly a test, start to finish. Reduced motion
/// collapses the crossfade to a cut and stills the
/// pulse, per the app-wide motion policy.
///
/// T561: the crossfade became a SEQUENCE — the old
/// state fades fully out before the new one fades in.
/// The simultaneous crossfade stacked the outgoing
/// and incoming glyphs on top of each other mid-
/// transition (two numbers printed over each other),
/// which is the overlap the user caught on the real
/// device. The hand-rolled two-phase machine below
/// guarantees the two are never visible in the same
/// frame: phase one (0–45%) only fades the old child
/// out, phase two (55–100%) only fades/rises the new
/// one in.
class _DelayReadout extends StatefulWidget {
  final bool testing;
  final String? value;
  final Widget? valueChild;
  final Widget testingChild;

  const _DelayReadout({
    required this.testing,
    required this.value,
    required this.valueChild,
    required this.testingChild,
  });

  @override
  State<_DelayReadout> createState() => _DelayReadoutState();
}

class _DelayReadoutState extends State<_DelayReadout>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Widget _shown;
  late String _shownKey;
  Widget? _pending;
  String? _pendingKey;
  bool _swapped = true;
  bool _transitioning = false;

  String get _targetKey => widget.testing
      ? 'node-delay-testing'
      : widget.value != null
      ? 'node-delay-${widget.value}'
      : 'node-delay-none';

  Widget _targetChild() {
    if (widget.testing) {
      return KeyedSubtree(
        key: const ValueKey('node-delay-testing'),
        child: _PulsingLabel(child: widget.testingChild),
      );
    }
    if (widget.value != null) {
      return KeyedSubtree(
        key: ValueKey('node-delay-${widget.value}'),
        child: widget.valueChild ?? const SizedBox.shrink(),
      );
    }
    return const KeyedSubtree(
      key: ValueKey('node-delay-none'),
      child: SizedBox.shrink(),
    );
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _shown = _targetChild();
    _shownKey = _targetKey;
    _controller.addListener(_onTick);
    _controller.addStatusListener(_onStatus);
  }

  void _onTick() {
    if (!_swapped && _controller.value >= 0.5) {
      _swapped = true;
      if (mounted && _pending != null) {
        setState(() {
          _shown = _pending!;
          _shownKey = _pendingKey!;
          _pending = null;
          _pendingKey = null;
        });
      }
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted && _transitioning) {
      setState(() => _transitioning = false);
    }
  }

  @override
  void didUpdateWidget(_DelayReadout oldWidget) {
    super.didUpdateWidget(oldWidget);
    final key = _targetKey;
    if (key == _shownKey && _pendingKey == null) {
      // Same state, possibly fresher content (the
      // testing word's seat): track it in place.
      _shown = _targetChild();
      return;
    }
    if (key == _pendingKey) {
      _pending = _targetChild();
      return;
    }
    if (key == _shownKey) {
      // Retargeted back to what is on screen: cancel.
      _pending = null;
      _pendingKey = null;
      _controller.stop();
      _controller.value = 0;
      _swapped = true;
      _transitioning = false;
      return;
    }
    _pending = _targetChild();
    _pendingKey = key;
    _swapped = false;
    _controller.duration = context.motionDuration(
      const Duration(milliseconds: 300),
    );
    if (_controller.duration == Duration.zero) {
      // Reduced motion: a cut, applied at once.
      _swapped = true;
      _transitioning = false;
      _shown = _pending!;
      _shownKey = _pendingKey!;
      _pending = null;
      _pendingKey = null;
      _controller.value = 0;
    } else {
      _transitioning = true;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final v = _controller.value;
          final double opacity;
          final double rise;
          if (!_transitioning) {
            opacity = 1;
            rise = 0;
          } else if (!_swapped) {
            // Phase one: the old child only fades out.
            opacity = (1 - v / 0.45).clamp(0.0, 1.0);
            rise = 0;
          } else {
            // Phase two: the new child only fades/rises in.
            final t = ((v - 0.55) / 0.45).clamp(0.0, 1.0);
            opacity = AppCurves.standard.transform(t);
            rise = 0.35 * (1 - AppCurves.standard.transform(t));
          }
          return Opacity(
            opacity: opacity,
            child: FractionalTranslation(
              translation: Offset(0, rise),
              child: _shown,
            ),
          );
        },
      ),
    );
  }
}

/// A gentle opacity pulse for the delay slot's
/// testing word: 900ms back and forth on the house
/// easeInOut, frozen at full opacity under reduced
/// motion (a still word still reads as a state, never
/// as a reading).
class _PulsingLabel extends StatefulWidget {
  final Widget child;

  const _PulsingLabel({required this.child});

  @override
  State<_PulsingLabel> createState() => _PulsingLabelState();
}

class _PulsingLabelState extends State<_PulsingLabel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    // No _sync() here for the same reason as the speed
    // button's: it reads the ambient MediaQuery, an
    // inherited dependency — didChangeDependencies
    // performs the first sync legally.
  }

  @override
  void didUpdateWidget(_PulsingLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (context.reducedMotion) {
      _controller.stop();
      _controller.value = 1.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: 0.45 + 0.55 * AppCurves.easeInOut.transform(_controller.value),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// T565 (user ruling 2026-12-07): the subscription
/// refresh button's face is a ship's helm wheel —
/// outer rim, eight spokes, centre hub, and the
/// short handle pegs standing proud of the rim —
/// drawn in the block system's own vector language
/// (it replaced the circular-arrow refresh icon).
/// While an update runs the wheel TURNS: a helm
/// that turns while it works. The turn runs on the
/// held signal _updateButton feeds it (the T561
/// minimum-visible hold), so even a fast refresh
/// reads as a turn, never a flicker; at rest the
/// wheel stands still, and under reduced motion it
/// never turns — the block's status text carries
/// the news there.
class _HelmWheel extends StatefulWidget {
  final bool spinning;
  final double size;
  final Color color;

  const _HelmWheel({
    required this.spinning,
    required this.size,
    required this.color,
  });

  @override
  State<_HelmWheel> createState() => _HelmWheelState();
}

class _HelmWheelState extends State<_HelmWheel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    // A helm turns with weight: one slow revolution,
    // not the refresh icon's quick spin.
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didUpdateWidget(_HelmWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (widget.spinning && !context.reducedMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wheel = CustomPaint(
      size: Size.square(widget.size),
      painter: _HelmWheelPainter(widget.color),
    );
    if (!widget.spinning || context.reducedMotion) return wheel;
    return RotationTransition(turns: _controller, child: wheel);
  }
}

/// The helm's line work, all proportions of the
/// painted size: a double rim (outer ring and a
/// finer inner ring), eight spokes running from the
/// hub out through the rim into the handle pegs,
/// each peg ending in a round knob. The motif is
/// reduced to its essential geometry — ring,
/// spokes, hub, pegs — drawn as a clean glyph in a
/// single token colour at SF-Symbols discipline
/// (the fusion spec's rule for the app's own
/// identity marks: no skeuomorphic detail, no
/// nautical illustration). Line weights scale with
/// the size so the wheel reads as a helm at a
/// glance at its real seat (33 units on the phone
/// button, 74 on the desktop one).
class _HelmWheelPainter extends CustomPainter {
  final Color color;
  const _HelmWheelPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    Offset polar(double radius, double angle) =>
        center + Offset(radius * math.cos(angle), radius * math.sin(angle));
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = color;
    // Outer rim.
    canvas.drawCircle(center, s * 0.335, rimPaint..strokeWidth = s * 0.060);
    // Inner rim — the finer second ring.
    canvas.drawCircle(center, s * 0.262, rimPaint..strokeWidth = s * 0.028);
    final spokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.042
      ..strokeCap = StrokeCap.round
      ..color = color;
    final pegPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.058
      ..strokeCap = StrokeCap.round
      ..color = color;
    final fillPaint = Paint()..color = color;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      // Spoke: hub to rim.
      canvas.drawLine(
        polar(s * 0.075, angle),
        polar(s * 0.335, angle),
        spokePaint,
      );
      // Handle peg: proud of the rim, knob-ended.
      canvas.drawLine(
        polar(s * 0.30, angle),
        polar(s * 0.455, angle),
        pegPaint,
      );
      canvas.drawCircle(polar(s * 0.455, angle), s * 0.040, fillPaint);
    }
    // Hub: T605 v6 — a FULL solid hub disc (the sample spec's
    // full hub), not a ring around a dot.
    canvas.drawCircle(center, s * 0.125, fillPaint);
  }

  @override
  bool shouldRepaint(_HelmWheelPainter oldDelegate) =>
      oldDelegate.color != color;
}

Rect _scaleRect(Rect rect, double scale) => Rect.fromLTWH(
  rect.left * scale,
  rect.top * scale,
  rect.width * scale,
  rect.height * scale,
);

/// The block panel itself: pure presentation,
/// driven by [BlockHomeData]. Picks the phone or
/// desktop layout by its own width (the desktop
/// form is the same pieces reflowed into three
/// columns — one component set, one logic path).
class BlockHomePanel extends StatelessWidget {
  final BlockHomeData data;

  /// The gap scale the one-screen fit solver hands
  /// down (T549 A4,口径 T551): the user's own setting
  /// value, clamped to its range — the solver never
  /// presses it down to buy the fit (that was the
  /// T549 behaviour the user's dead slider exposed);
  /// the fit is bought by the overall scale alone.
  /// Direct constructions (previews, benches) omit it
  /// and get the setting's own value.
  final double? gapScaleOverride;

  /// The layout kind the fit solver chose (T559).
  /// The hero hands its solved kind down so the panel
  /// paints exactly the layout the solver fitted;
  /// direct constructions omit it and the panel
  /// derives the kind from its own constraints by the
  /// same rule.
  final HomeLayoutKind? layoutKindOverride;

  /// The density step the fit solver chose (T608).
  /// The hero hands its solved step down so the
  /// panel paints exactly the layout the solver
  /// fitted; direct constructions omit it and keep
  /// the natural step 0.
  final int? densityOverride;

  /// The fullness stretch the fit solver chose
  /// (2026-12-22): surplus design height distributed
  /// over the phone stack's bands. Direct
  /// constructions omit it and keep the natural size.
  final double extraHeightOverride;

  const BlockHomePanel({
    super.key,
    required this.data,
    this.gapScaleOverride,
    this.layoutKindOverride,
    this.densityOverride,
    this.extraHeightOverride = 0,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    // T532 （设计逻辑统一）: the dynamic-value colour and
    // the switch track resolve from the single theme
    // authority — the zodiac extension's accent slot and
    // the app-wide switch theme — never from a literal in
    // this file. A theme switch repaints the whole panel
    // through this one read.
    final zodiac = context.zodiac;
    var palette = BlockPalette.of(brightness);
    if (zodiac != null) {
      final switchTheme = SwitchTheme.of(context);
      final track = switchTheme.trackColor?.resolve(<WidgetState>{
        WidgetState.selected,
      });
      final thumb = switchTheme.thumbColor?.resolve(<WidgetState>{
        WidgetState.selected,
      });
      // Representative-colour edition: module shades are
      // the active sign's surface tokens with a matte
      // crown/foot step, and the inks are the sign's
      // own text tokens. De-hazed 2026-12-16 (user:
      // 背景去雾、更清透）: the face's saturation is
      // lifted and the crown/foot steps toward
      // white/black — both desaturating, the fog
      // source — are halved-ish (10% -> 5%/7%). The
      // module alphas and inks are untouched, so the
      // hierarchy and text contrast stand as before.
      (Color, Color) matteStep(Color face) {
        final clear = dehazedColor(face, saturationBoost: 1.25);
        return (
          Color.lerp(clear, const Color(0xFFFFFFFF), 0.05)!,
          Color.lerp(clear, const Color(0xFF000000), 0.07)!,
        );
      }

      palette = palette.withThemeColors(
        valueColor: zodiac.accent,
        switchTrack: track ?? zodiac.accent,
        switchThumb: thumb ?? const Color(0xFFFFFFFF),
        moduleGradient: matteStep(zodiac.variant.surface),
        moduleInsetGradient: matteStep(zodiac.variant.surfaceVariant),
        title: zodiac.variant.textPrimary,
        aux: zodiac.variant.textSecondary,
        icon: zodiac.variant.textSecondary,
      );
    }
    // 2026-12-28: the slider's module curve IS the home
    // modules' composite alpha (0.72 at the default stop,
    // 0.98 at the thickest) — the old ratio against the
    // band curve saturated the painter's composite clamp,
    // so the slider visibly did nothing.
    final ratio = PorcelainSurface.moduleAlphaFor(data.opacitySetting);
    // T532 item 8: the switch state words are localized
    // strings like every other label on the panel. Resolve
    // them here — the one build that always has a context —
    // from the ambient localization, falling back to an
    // already-loaded global instance and finally to the
    // source words, so a scope-less surface (an embedded
    // preview, a bare test harness) can never trip the
    // unloaded-global assertion the raw getter carries.
    final l10n = AppLocalizations.maybeOf(context);
    final switchOnWord = l10n?.homeSwitchOn ?? _loadedSwitchWord(true) ?? 'On';
    final switchOffWord =
        l10n?.homeSwitchOff ?? _loadedSwitchWord(false) ?? 'Off';
    return LayoutBuilder(
      builder: (context, constraints) {
        final gapScale = gapScaleOverride ?? data.gapScale;
        final kind =
            layoutKindOverride ??
            chooseHomeLayoutKind(
              desktopClass: constraints.maxWidth > maxMobileWidth,
              availWidth: constraints.maxWidth,
              heightBudget: constraints.maxHeight,
              gapScale: gapScale,
              subHasUsage: data.remainingValue != null,
            );
        // Only the wide kind carries the desktop-sized
        // content; the reflows ride the phone content
        // at phone proportions (T559).
        final desktop = kind == HomeLayoutKind.wide;
        // Desktop polish (2026-12-20): desktop-class
        // kinds paint the deepened face (see
        // [BlockPalette.forDesktop]); the phone stack
        // keeps the base palette exactly.
        final panelPalette = kind == HomeLayoutKind.stack
            ? palette
            : palette.forDesktop();
        final density = densityOverride ?? 0;
        final layout = _layoutForKind(
          kind,
          gapScale,
          subHasUsage: data.remainingValue != null,
          density: density,
          textScaler: MediaQuery.textScalerOf(context).scale(1),
          extraHeight: extraHeightOverride,
        );
        // T607 (FlClash column-cap absorption, study
        // §6.3): the wide kind's scale is capped near
        // the design size. The wide grid is a fixed
        // design space, so proportions never distort —
        // but past the design width the whole panel
        // would magnify without bound (a 4K window at
        // 1.5x, an ultrawide beyond that). Capped, the
        // surplus becomes centred margins instead of
        // ever-larger cards; at or below the design
        // width nothing changes for any kind.
        // Combined12 tail (2026-12-21): the cap moves
        // 1.0 -> 1.15 with the content-width cap, so a
        // 2560-class window actually grows the panel
        // with the screen instead of centring the
        // 1920-sized island; beyond 1.15 margins take
        // the surplus as before.
        final rawScale = constraints.maxWidth / layout.size.width;
        final scale = desktop ? math.min(rawScale, 1.15) : rawScale;
        final panelWidth = layout.size.width * scale;
        final surplusLeft = (constraints.maxWidth - panelWidth) / 2;
        Rect seat(Rect rect) =>
            _scaleRect(rect, scale).translate(surplusLeft, 0);
        final ink = _BlockInk(
          scale: scale,
          palette: panelPalette,
          labelColor: data.labelColor,
          // T608: the density step's type factor rides
          // on the user's own font scale (which keeps
          // its own clamp); step 0 leaves it untouched.
          fontScale:
              data.fontScale.clamp(0.90, 1.25) * homeDensityTypeFactor(density),
          halo: data.customBackgroundActive,
        );
        // Combined53 (launch-card alpha): no home module
        // carries a private backdrop sample. The start
        // card used to sit over the panel's one
        // BackdropFilter (xiheGlassFilter: blur +
        // saturation 1.5 + lift), so its backdrop was
        // blurred, saturated and lifted while every
        // other card showed the field sharp — same
        // painter alpha, visibly different transparency
        // and tone, and a localised patch on the page.
        // Every shell now composites through the one
        // _BlockPainter at PorcelainSurface.moduleAlphaFor
        // with the shared module gradient, glaze and rim:
        // one alpha curve, one tone, no local spot. The
        // bottom bar keeps the app's backdrop blur; it
        // floats over scrolling content, unlike a module.
        return SizedBox(
          width: constraints.maxWidth,
          height: layout.size.height * scale,
          child: Stack(
            children: [
              Positioned(
                left: surplusLeft,
                width: panelWidth,
                top: 0,
                bottom: 0,
                // Batch D: the shells are static between
                // theme / layout changes — their own layer
                // keeps a live text tick from repainting
                // every block face and shadow.
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _BlockPainter(
                      pieces: layout.pieces,
                      shells: layout.shells,
                      dividers: layout.dividers,
                      palette: panelPalette,
                      opacityRatio: ratio,
                      opacitySetting: data.opacitySetting,
                      desktop: desktop,
                      designWidth: layout.size.width,
                    ),
                  ),
                ),
              ),
              for (final piece in layout.pieces)
                Positioned.fromRect(
                  rect: seat(piece.rect),
                  // Batch D: the pieces carrying live
                  // readings (hero duration, subscription
                  // rates, connection / memory tiles) get
                  // their own layer, so a tick's repaint
                  // stays inside the piece that changed.
                  child: switch (piece.piece) {
                    BlockPiece.hero ||
                    BlockPiece.subscription ||
                    BlockPiece.connections ||
                    BlockPiece.memory => RepaintBoundary(
                      child: _PieceContent(
                        piece: piece.piece,
                        desktop: desktop,
                        kind: kind,
                        ink: ink,
                        data: data,
                        switchOnWord: switchOnWord,
                        switchOffWord: switchOffWord,
                        size: piece.rect.size,
                      ),
                    ),
                    _ => _PieceContent(
                      piece: piece.piece,
                      desktop: desktop,
                      kind: kind,
                      ink: ink,
                      data: data,
                      switchOnWord: switchOnWord,
                      switchOffWord: switchOffWord,
                      size: piece.rect.size,
                    ),
                  },
                ),
              for (final piece in layout.pieces)
                if (_wholePieceTap(piece.piece) != null)
                  for (final (rectIndex, overlayRect) in _overlayRects(
                    piece,
                  ).indexed)
                    Positioned.fromRect(
                      rect: seat(overlayRect),
                      child: _pieceHint(
                        piece.piece,
                        // One semantics node per piece (first
                        // overlay rect); split rects are the
                        // same control, not duplicates.
                        rectIndex == 0
                            ? Semantics(
                                button: true,
                                label: _pieceSemanticsLabel(piece.piece),
                                onTap: _wholePieceTap(piece.piece),
                                onLongPress: _wholePieceLongPress(piece.piece),
                                child: ExcludeSemantics(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.translucent,
                                    onTap: _wholePieceTap(piece.piece),
                                    onLongPress: _wholePieceLongPress(
                                      piece.piece,
                                    ),
                                  ),
                                ),
                              )
                            : GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: _wholePieceTap(piece.piece),
                                onLongPress: _wholePieceLongPress(piece.piece),
                              ),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  /// The whole-piece overlay rects for [piece]: its
  /// seat split around any nested piece's exclusion
  /// (the phone hero's short switch row), so the
  /// nested switches keep their own taps and the
  /// power tap covers everything else in the seat.
  List<Rect> _overlayRects(_PieceLayout piece) {
    final rect = piece.rect;
    final ex = piece.tapExclusion;
    if (ex == null) return [rect];
    return [
      if (ex.top > rect.top)
        Rect.fromLTRB(rect.left, rect.top, rect.right, ex.top),
      if (ex.right < rect.right)
        Rect.fromLTRB(ex.right, ex.top, rect.right, ex.bottom),
      if (ex.left > rect.left)
        Rect.fromLTRB(rect.left, ex.top, ex.left, ex.bottom),
      if (ex.bottom < rect.bottom)
        Rect.fromLTRB(rect.left, ex.bottom, rect.right, rect.bottom),
    ];
  }

  // Pieces carrying a painted sub-control (the mode
  // capsule's segments, the two switches, the node
  // line's speed-test button) carry no whole-piece
  // overlay: their body and control detectors live
  // inside _PieceContent, on the painted widgets
  // themselves, so a hit area can never drift from
  // the control it belongs to when the content's
  // scale-down net shrinks a row (chain.34 PC verify:
  // homepage taps landed a row away from the painted
  // controls while the overlay zones stayed put).
  VoidCallback? _wholePieceTap(BlockPiece piece) => switch (piece) {
    BlockPiece.hero => data.onPower,
    BlockPiece.toolbox => data.onToolbox,
    BlockPiece.unlock => data.onUnlock,
    BlockPiece.group => data.onSelectNode,
    BlockPiece.intranet => data.onIntranetIp,
    BlockPiece.connections => data.onConnections,
    BlockPiece.todayTraffic => data.onTodayTraffic,
    BlockPiece.trend => data.onTrendTap,
    BlockPiece.memory => data.onMemory,
    BlockPiece.mode ||
    BlockPiece.tun ||
    BlockPiece.tailscale ||
    BlockPiece.sysProxy ||
    BlockPiece.nodeLine ||
    BlockPiece.zodiac ||
    BlockPiece.subscription => null,
  };

  String _pieceSemanticsLabel(BlockPiece piece) => switch (piece) {
    BlockPiece.hero => '${data.statusLabel} ${data.statusValue}',
    BlockPiece.toolbox => data.toolboxLabel,
    BlockPiece.unlock => data.unlockLabel,
    BlockPiece.group => '${data.groupLabel} ${data.groupName}',
    BlockPiece.intranet => data.intranetLabel,
    BlockPiece.connections => data.connectionsLabel,
    BlockPiece.todayTraffic => data.todayTrafficLabel,
    BlockPiece.trend => data.trendLabel,
    BlockPiece.memory => data.memoryLabel,
    _ => '',
  };

  /// Desktop hover hint for the pieces whose long-press
  /// is hidden (hero restart, group exit detail) — same
  /// recipe as the title privacy tooltip (2026-12-22).
  Widget _pieceHint(BlockPiece piece, Widget child) {
    final message = switch (piece) {
      BlockPiece.hero => data.powerLongPressHint,
      BlockPiece.group => data.groupLongPressHint,
      _ => '',
    };
    if (message.isEmpty || _wholePieceLongPress(piece) == null) {
      return child;
    }
    return GestureHintTooltip(message: message, child: child);
  }

  VoidCallback? _wholePieceLongPress(BlockPiece piece) => switch (piece) {
    BlockPiece.hero => data.onPowerLongPress,
    BlockPiece.group => data.onGroupLongPress,
    // T570: the two switch blocks no longer carry a
    // long-press — their sheets moved to the body
    // tap (the mapping above).
    _ => null,
  };
}

/// One piece's inner content, in the piece's local
/// design coordinates (sizes go through [ink]).
/// The global switch-word probe for scope-less surfaces:
/// the loaded instance's word, or null when no instance
/// was ever loaded (the getter asserts in that case).
String _loadedUpdateLabel() {
  try {
    return appLocalizations.update;
  } catch (_) {
    return '';
  }
}

String? _loadedSwitchWord(bool on) {
  try {
    return on ? appLocalizations.homeSwitchOn : appLocalizations.homeSwitchOff;
  } catch (_) {
    return null;
  }
}

/// Smooth hourly-total curve for the desktop trend card:
/// Catmull-Rom through the points, soft fill under, a dot on
/// each hour. Pure paint, no interaction.
class _TrendCurvePainter extends CustomPainter {
  final List<double> values;
  final Color color;

  const _TrendCurvePainter({required this.values, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.isEmpty) return;
    final maxV = values.reduce(math.max);
    if (maxV <= 0) return;
    final dx = size.width / (values.length - 1);
    Offset point(int i) => Offset(
      i * dx,
      size.height -
          (values[i] / maxV) * (size.height * 0.86) -
          size.height * 0.04,
    );
    final path = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 0; i < values.length - 1; i++) {
      final p0 = point(math.max(0, i - 1));
      final p1 = point(i);
      final p2 = point(i + 1);
      final p3 = point(math.min(values.length - 1, i + 2));
      path.cubicTo(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
        p2.dx,
        p2.dy,
      );
    }
    // Desktop polish (2026-12-20): three hairline
    // gridlines give the flat early hours a scale to
    // read against, and the area fill deepens a
    // step, so a quiet day still reads as a chart
    // instead of a blank card with a line at its foot.
    final grid = Paint()
      ..color = color.withValues(alpha: 0.13)
      ..strokeWidth = 1;
    for (final f in const [0.25, 0.5, 0.75]) {
      canvas.drawLine(
        Offset(0, size.height * f),
        Offset(size.width, size.height * f),
        grid,
      );
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.26),
            color.withValues(alpha: 0.05),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    final dot = Paint()..color = color;
    for (var i = 0; i < values.length; i++) {
      canvas.drawCircle(point(i), 4, dot);
    }
  }

  @override
  bool shouldRepaint(_TrendCurvePainter old) =>
      old.values != values || old.color != color;
}

class _PieceContent extends StatelessWidget {
  final BlockPiece piece;
  final bool desktop;

  /// T649: the layout kind, so a piece whose form
  /// reflows by tier (the theme card's three
  /// segments collapsing to the current capsule at
  /// narrow widths) branches on the tier itself,
  /// not on seat-size guesses.
  final HomeLayoutKind kind;
  final _BlockInk ink;
  final BlockHomeData data;

  /// The localized switch state words, resolved by the
  /// panel's build (T532 item 8).
  final String switchOnWord;
  final String switchOffWord;

  /// The piece's design size (before the panel scale).
  final Size size;

  const _PieceContent({
    required this.piece,
    required this.desktop,
    this.kind = HomeLayoutKind.stack,
    required this.ink,
    required this.data,
    required this.switchOnWord,
    required this.switchOffWord,
    required this.size,
  });

  double u(double design) => design * ink.scale;
  BlockPalette get palette => ink.palette;

  /// T530: one line of piece text that shrinks to fit its
  /// slot under the ambient text scaler — never clipped,
  /// never ellipsised, never painted over a neighbour.
  Widget _fit(
    String value,
    double design,
    Color color, {
    FontWeight weight = FontWeight.w400,
    TextAlign align = TextAlign.start,
    bool emoji = false,
    bool figure = false,
    bool sensitive = false,
    double? height,
    bool wrap = false,
    int maxLines = 1,
    double? minDesign,
    double? wrapCapDesign,
  }) {
    final style = ink.style(design, color, weight: weight, figure: figure);
    final minFontSize = math.min(
      ink.fs(design),
      minDesign == null
          ? math.max(12.5 * ink.scale, ink.fs(design) * 0.72)
          : minDesign * ink.scale,
    );
    return _FitText(
      value: value,
      style: height == null ? style : style.copyWith(height: height),
      // Shrink-to-fit stops at the micro-label floor:
      // a long name may reduce toward 12.5 design units
      // but never paints below them (2026-12-23 sweep).
      // Wrap lines (subscription card) may reduce
      // further toward the hard floor, then wrap —
      // full display outranks the micro-label floor,
      // clipping never happens. Combined24 name
      // seats pass a lower minDesign with extra
      // lines, so the name wraps whole instead of
      // clipping at the floor; both may combine
      // (the expiry date does).
      minFontSize: minFontSize,
      hardMinFontSize: wrap
          ? math.min(
              minFontSize,
              math.max(8.5 * ink.scale, ink.fs(design) * 0.55),
            )
          : null,
      wrap: wrap,
      textAlign: align,
      emojiAware: emoji,
      sensitive: sensitive,
      maxLines: maxLines,
      wrappedMaxFontSize: wrapCapDesign == null ? null : ink.fs(wrapCapDesign),
    );
  }

  /// A11y exception (combined31): whole-piece scale-down
  /// against text-scaler inflation only; every inner text
  /// seat already shrinks to its own floor via [_fit] /
  /// ShrinkWrapText, and this net is a no-op at design
  /// scale. Allowlisted in the source-audit test.
  ///
  /// T530 safety net: the piece's content composed at its
  /// natural size in a box of the piece's own design width
  /// (height left to the content), then scaled DOWN as one
  /// unit when the ambient text scaler inflates it past
  /// the block. The block's geometry never moves and the
  /// content can never overlap or spill; at the design
  /// scale the net is a no-op.
  Widget _net(Widget child, {Alignment alignment = Alignment.center}) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: SizedBox(width: size.width * ink.scale, child: child),
    );
  }

  /// A row body's tap, wrapping the row's painted
  /// content. Translucent, so the painted control
  /// inside the row (segment / switch / speed
  /// button) still receives its own tap first: the
  /// control's detector is hit before this ancestor,
  /// and the gesture arena awards the tap to the
  /// first recognizer in hit order.
  Widget _bodyTap(Widget child, VoidCallback? onTap, {String? label}) {
    final detector = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: onTap,
      child: child,
    );
    if (label == null || label.isEmpty) return detector;
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      explicitChildNodes: true,
      child: detector,
    );
  }

  /// A painted control's own tap: the detector wraps
  /// the control widget itself, so its hit area is
  /// the control's painted rect by construction —
  /// inside the scale-down net, at every tier and
  /// font scale, with no separately computed zone
  /// that could drift a row away from the paint.
  Widget _controlTap(
    Widget child, {
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    String? hint,
    String? semanticsLabel,
    bool? semanticsSelected,
    bool? semanticsToggled,
  }) {
    final result = Semantics(
      button: true,
      excludeSemantics: true,
      label: semanticsLabel,
      selected: semanticsSelected,
      toggled: semanticsToggled,
      onTap: onTap,
      onLongPress: onLongPress,
      child: ExpandedHitArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onLongPress: onLongPress,
          child: child,
        ),
      ),
    );
    if (hint == null) return result;
    return GestureHintTooltip(message: hint, child: result);
  }

  /// Batch D: one live text slot. With the production
  /// live channel attached the slot alone rebuilds
  /// when its reading changes; without it (fixtures)
  /// the plain field renders exactly as before.
  Widget _liveFit(
    String Function(BlockHomeLiveValues live) select,
    String fallback,
    double design,
    Color color, {
    FontWeight weight = FontWeight.w400,
    TextAlign align = TextAlign.start,
    bool figure = false,
    bool wrap = false,
  }) {
    final live = data.liveValues;
    if (live == null) {
      return _fit(
        fallback,
        design,
        color,
        weight: weight,
        align: align,
        figure: figure,
        wrap: wrap,
      );
    }
    return ValueListenableBuilder<BlockHomeLiveValues>(
      valueListenable: live,
      builder: (_, values, _) => _fit(
        select(values),
        design,
        color,
        weight: weight,
        align: align,
        figure: figure,
        wrap: wrap,
      ),
    );
  }

  /// The hero's duration figure, live: the colour
  /// follows the reading's presence exactly as the
  /// plain field's did.
  Widget _durationFit(double design, {TextAlign align = TextAlign.start}) {
    Widget figure(String? text) => _fit(
      text ?? '—',
      design,
      text != null ? palette.valueColor : ink.aux,
      weight: FontWeight.w600,
      align: align,
      figure: true,
    );
    final live = data.liveValues;
    if (live == null) return figure(data.durationText);
    return ValueListenableBuilder<BlockHomeLiveValues>(
      valueListenable: live,
      builder: (_, values, _) => figure(values.durationText),
    );
  }

  @override
  Widget build(BuildContext context) {
    return switch (piece) {
      BlockPiece.hero => _hero(),
      BlockPiece.mode => _modeRow(),
      BlockPiece.tun => _tun(),
      BlockPiece.tailscale => _tailscaleRow(),
      BlockPiece.toolbox => _toolRow(Icons.work_outline, data.toolboxLabel),
      BlockPiece.sysProxy => _sysProxy(),
      BlockPiece.unlock => _unlock(),
      BlockPiece.group => _group(),
      BlockPiece.intranet => _intranet(),
      BlockPiece.connections => _stat(
        Icons.people_outline,
        data.connectionsLabel,
        data.connectionsValue,
        desktop ? 62 : 24,
        footnote: data.connectionsFootnote,
        liveValue: (live) => live.connectionsValue,
        liveFootnote: (live) => live.connectionsFootnote,
      ),
      BlockPiece.todayTraffic => _stat(
        Icons.swap_vert,
        data.todayTrafficLabel,
        data.todayTrafficValue,
        desktop ? 50 : 20,
        footnote: data.trafficFootnote,
      ),
      BlockPiece.memory => _stat(
        Icons.memory,
        data.memoryLabel,
        data.memoryValue,
        desktop ? 44 : 16.5,
        footnote: data.memoryFootnote,
        liveValue: (live) => live.memoryValue,
      ),
      BlockPiece.nodeLine => _NodeTestHold(
        testing: data.nodeTesting,
        builder: (held) => _nodeLine(held),
      ),
      BlockPiece.zodiac => _zodiac(context),
      BlockPiece.trend => _trend(),
      BlockPiece.subscription => _subscription(context),
    };
  }

  /// The enlarged animated power well (2026-12-12):
  /// one component for phone and desktop, accent
  /// from the palette's value colour so it follows
  /// the constellation theme.
  Widget _powerWell(double diameterDesign, double glyphDesign) {
    // Only a severe weak assessment feeds the mark's
    // flash (flashWorthy, not the adaptation tier),
    // the same signal (and cadence) as the tray icon.
    return ValueListenableBuilder<WeakNetworkAssessment>(
      valueListenable: WeakNetworkMonitor.instance.assessment,
      builder: (_, assessment, _) => PowerButtonWell(
        diameter: u(diameterDesign),
        glyphSize: u(glyphDesign),
        state:
            data.powerState ??
            (data.statusLit
                ? PowerButtonState.connected
                : PowerButtonState.idle),
        weakNetwork: assessment.flashWorthy,
        accent: palette.valueColor,
        fill: palette.backFill.withValues(alpha: 0.35),
        stroke: const Color(0x00000000),
        glyphColor: ink.icon,
      ),
    );
  }

  /// combined52: the Tailscale row in the launch card,
  /// grouped with VPN / system proxy (same connection-
  /// switch family), mark kept （带标）. Production
  /// renders the live switch; fixtures/previews (no
  /// callback) render its static off form so goldens
  /// show the seat honestly.
  Widget _tailscaleRow() {
    final labelDesign = desktop
        ? 40.0
        : (kind == HomeLayoutKind.stack ? 17.0 : 19.0);
    final onOpen = data.onOpenTailscale;
    if (onOpen != null) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: u(desktop ? 12 : (kind == HomeLayoutKind.stack ? 0 : 8)),
        ),
        child: TailscaleHomeSwitch(
          onOpen: onOpen,
          unit: ink.scale,
          labelDesign: labelDesign,
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: u(desktop ? 12 : (kind == HomeLayoutKind.stack ? 0 : 8)),
      ),
      child: Row(
        children: [
          TailscaleMarkIcon(
            size: u(labelDesign * 1.15),
            color: ink.title.withValues(alpha: 0.55),
          ),
          SizedBox(width: u(labelDesign * 0.5)),
          Flexible(
            child: _fit(
              'Tailscale',
              labelDesign,
              ink.title,
              weight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          _BlockSwitch(
            on: false,
            width: u(desktop ? 110 : HomeBodyMetrics.switchWidthPhone),
            height: u(desktop ? 62 : HomeBodyMetrics.switchHeightPhone),
            palette: palette,
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    final statusColor = data.statusLit ? palette.valueColor : ink.title;
    // Three-row start card, row 1 (user ruling
    // 2026-12-19): status at the left with the duration
    // under it and the hint below that, the
    // enlarged power mark after the words at
    // the right (user ruling 2026-12-24). The old stacked status-over-
    // duration column (and, on the phone, the right-
    // hand control cabin it made room for) is gone;
    // the outbound mode and the switch pair take
    // rows 2 and 3 full width below. Every text
    // slot shrink-fits, so the longest locale
    // (Подключено, Системный прокси, По правилам)
    // shows whole, never clipped or overlapped.
    if (desktop) {
      return _net(
        Padding(
          // Overflow-feel pass: one 56-unit content
          // padding across the wide cards (hero,
          // subscription, group, node, trend), so
          // every left/right edge lines up with air
          // to the card rim — the well's right edge
          // included.
          padding: EdgeInsets.symmetric(horizontal: u(56)),
          child: Row(
            children: [
              // Desktop polish (2026-12-20): the well and
              // the status step up so row 1 fills its
              // seat instead of floating in it; the
              // duration figure steps up with them
              // (no labels — the established form).
              // Start-button scheme A (user-approved
              // sample 2026-12-24): diameter and glyph
              // grow 50% (148 -> 222, 72 -> 108), the
              // row layout otherwise unchanged.
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _statusBadge(44),
                        SizedBox(width: u(18)),
                        Flexible(
                          child: _fit(
                            data.statusValue,
                            62,
                            statusColor,
                            weight: FontWeight.w600,
                          ),
                        ),
                        // User ruling 2026-12-25: the
                        // long-press hint sits after the
                        // status words, not on its own
                        // line — the freed line goes to
                        // row rhythm.
                        SizedBox(width: u(20)),
                        Flexible(child: _fit(data.powerHint, 30, ink.off)),
                      ],
                    ),
                    SizedBox(height: u(24)),
                    Row(
                      children: [
                        SizedBox(
                          width: u(44),
                          child: Center(
                            child: ink.iconWidget(Icons.schedule, 40, ink.aux),
                          ),
                        ),
                        SizedBox(width: u(18)),
                        SizedBox(width: u(282), child: _durationFit(66)),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: u(36)),
              // User ruling 2026-12-24: the start
              // button sits after the status words,
              // the duration under the status.
              _powerWell(222, 108),
            ],
          ),
        ),
        alignment: Alignment.center,
      );
    }
    // Phone / duo / trio row 1 at their proportions:
    // the power well steps with the seat height
    // (phone ~64, reflows ~106), the status with the duration
    // under it at matching weight.
    // Start-button scheme A (user-approved sample
    // 2026-12-24): diameter grows 50% (52 -> 78,
    // 56 -> 84), glyph keeps its 0.52 ratio, the
    // row layout otherwise unchanged.
    final tall = size.height >= 90;
    // 2026-12-25 sample: on the phone stack the
    // well grows to 108 and spans the status and
    // the short switch row below it (the switch
    // pieces ride this seat's lower left, excluded
    // from the power tap); duo/trio keep 84/78.
    // Space-use pass (user ruling 2026-12-25,
    // 排版随机应变、利用空间): the stack status
    // column scales WITH its seat — status 26,
    // duration 28, hint 13 at the natural seat,
    // growing on tall screens and easing down at
    // the dense steps — and any surplus height is
    // spent on row rhythm, never pooled as blank
    // under the hint. The well follows the seat
    // too (112 natural, capped 118).
    final stack = kind == HomeLayoutKind.stack;
    final well = stack
        ? (size.height - 10).clamp(100.0, 124.0)
        : (tall ? 84.0 : 78.0);
    final avail =
        size.height - 42; // above the switch row, under the 8 top margin
    final f = stack ? (avail / 92).clamp(0.88, 1.08) : 1.0;
    final rhythm = stack ? 8 * f + math.max(0.0, avail - 92 * f) : 6.0;
    return _net(
      Padding(
        padding: EdgeInsets.symmetric(horizontal: u(18)),
        child: Row(
          crossAxisAlignment: stack
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: u(stack ? 8 : 0)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _statusBadge(stack ? 28 * f : (tall ? 20 : 19)),
                        SizedBox(width: u(stack ? 8 : 6)),
                        // Flex shares follow the natural
                        // widths (status ~92f, hint ~78f):
                        // 3:2 starved the hint past its
                        // shrink floor and clipped it
                        // (combined28 regression).
                        Flexible(
                          flex: stack ? 11 : 3,
                          child: _fit(
                            data.statusValue,
                            stack ? 30 * f : (tall ? 22 : 23),
                            statusColor,
                            weight: FontWeight.w600,
                          ),
                        ),
                        // User ruling 2026-12-25: hint
                        // after the status words; its
                        // old line's height goes to the
                        // status/duration type and rhythm.
                        SizedBox(width: u(stack ? 8 : 6)),
                        Flexible(
                          flex: stack ? 9 : 2,
                          child: _fit(
                            data.powerHint,
                            stack ? 13 * f : 12.5,
                            ink.off,
                            // Beside the status the hint's
                            // slot is bounded; at an
                            // enlarged text scaler the
                            // 12.5 floor (painted x scaler)
                            // clipped it (t530). Full
                            // display outranks the floor,
                            // same as the pair switch
                            // labels' minDesign.
                            minDesign: 8.5,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: u(rhythm)),
                    Row(
                      children: [
                        SizedBox(
                          width: u(stack ? 28 * f : (tall ? 20 : 19)),
                          child: Center(
                            child: ink.iconWidget(
                              Icons.schedule,
                              stack ? 21 * f : 15,
                              ink.aux,
                            ),
                          ),
                        ),
                        SizedBox(width: u(stack ? 8 : 6)),
                        // The figure takes the column's
                        // remaining width and shrink-fits
                        // inside it: a fixed 196*f slot
                        // overflowed the column once the
                        // well grew with the seat
                        // (combined28: 13-19px right at
                        // every phone width).
                        Expanded(
                          child: _durationFit(
                            stack ? 32 * f : (tall ? 24 : 26),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: u(stack ? 10 : 12)),
            // User ruling 2026-12-24: the start
            // button sits after the status words,
            // the duration under the status.
            Padding(
              padding: EdgeInsets.only(
                top: u(stack ? (size.height - well) / 2 : 0),
              ),
              child: _powerWell(well, well * 0.52),
            ),
          ],
        ),
      ),
      // Phone stack: top-align so the hint line
      // clears the short switch row riding this
      // seat's foot (true-device overlap 2026-12-25;
      // bench metrics hid it).
      alignment: stack ? Alignment.topCenter : Alignment.center,
    );
  }

  /// The sample's status badge is an outline ring
  /// with a check stroke, not a filled disc.
  Widget _statusBadge(double diameter) {
    final color = data.statusLit ? palette.valueColor : ink.off;
    return Container(
      width: u(diameter),
      height: u(diameter),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: u(diameter * 0.09)),
      ),
      child: Icon(Icons.check, size: u(diameter * 0.62), color: color),
    );
  }

  /// The samples print the switch state as a word beside
  /// the switch, in the current locale (T532 item 8: the
  /// word was a hard-coded Chinese pair in every locale):
  /// accent when on, the off colour when off.
  Widget _stateWord(
    bool on,
    double size, {
    TextAlign align = TextAlign.start,
  }) => _fit(
    on ? switchOnWord : switchOffWord,
    size,
    on ? palette.valueColor : ink.off,
    weight: FontWeight.w600,
    align: align,
  );

  /// T605 batch 5: the VPN row inside the status
  /// hub's control cabin — one row: title, state
  /// word, the plump switch at the right end. The
  /// switch's detector wraps the painted switch
  /// (toggle); the row body around it opens the
  /// settings sheet and never toggles.
  Widget _tun() {
    final label = desktop ? data.tunLabel : data.tunCompactLabel;
    final labelColor = data.tunOn ? ink.title : ink.off;
    final toggle = _controlTap(
      _BlockSwitch(
        on: data.tunOn,
        width: u(desktop ? 110 : HomeBodyMetrics.switchWidthPhone),
        height: u(desktop ? 62 : HomeBodyMetrics.switchHeightPhone),
        palette: palette,
      ),
      onTap: data.onToggleTun,
      semanticsLabel: label,
      semanticsToggled: data.tunOn,
    );
    if (desktop) {
      return _bodyTap(
        Padding(
          // Cabin inset 44 + 12 = the wide cards' 56
          // content line (overflow-feel pass).
          padding: EdgeInsets.symmetric(horizontal: u(12)),
          child: Row(
            children: [
              Expanded(
                child: _fit(label, 46, labelColor, weight: FontWeight.w600),
              ),
              _stateWord(data.tunOn, 32),
              SizedBox(width: u(16)),
              toggle,
            ],
          ),
        ),
        data.onTunSettings,
        label: label,
      );
    }
    // Pair seat: label + switch
    // only — the switch itself shows the state, and
    // dropping the state word gives the label its
    // whole seat in every language. A wide seat
    // (none in the current layouts) keeps the word.
    final pair = size.width < 250;
    final tall = size.height >= 50;
    return _bodyTap(
      _net(
        Padding(
          padding: EdgeInsets.symmetric(horizontal: u(pair ? 4 : 18)),
          child: Row(
            children: [
              Expanded(
                child: _fit(
                  label,
                  pair ? (tall ? 19 : 17.5) : 20,
                  labelColor,
                  weight: FontWeight.w600,
                  // Short switch row (2026-12-25):
                  // the long locale label shows
                  // whole below the micro floor
                  // rather than clipping.
                  minDesign: pair ? 7 : null,
                ),
              ),
              if (!pair) ...[SizedBox(width: u(8)), _stateWord(data.tunOn, 13)],
              SizedBox(width: u(pair ? 4 : 7)),
              toggle,
            ],
          ),
        ),
      ),
      data.onTunSettings,
      label: label,
    );
  }

  /// T605 batch 5: the system-proxy row inside the
  /// control cabin — same one-row form as the VPN
  /// row (title, state word, switch), with the same
  /// body/control tap split.
  Widget _sysProxy() {
    final labelColor = data.sysProxyOn
        ? ink.title
        : ink.title.withValues(alpha: 0.55);
    final toggle = _controlTap(
      _BlockSwitch(
        on: data.sysProxyOn,
        width: u(desktop ? 120 : HomeBodyMetrics.switchWidthPhone),
        height: u(desktop ? 68 : HomeBodyMetrics.switchHeightPhone),
        palette: palette,
      ),
      onTap: data.onToggleSysProxy,
      semanticsLabel: data.sysProxyLabel,
      semanticsToggled: data.sysProxyOn,
    );
    if (desktop) {
      return _bodyTap(
        Padding(
          padding: EdgeInsets.symmetric(horizontal: u(12)),
          child: Row(
            children: [
              Expanded(
                child: _fit(
                  data.sysProxyLabel,
                  46,
                  labelColor,
                  weight: FontWeight.w600,
                ),
              ),
              _stateWord(data.sysProxyOn, 32),
              SizedBox(width: u(16)),
              toggle,
            ],
          ),
        ),
        data.onSysProxySettings,
        label: data.sysProxyLabel,
      );
    }
    // Pair seat: label + switch
    // only, as the VPN seat — Системный прокси /
    // System Proxy / システムプロキシ show whole.
    final pair = size.width < 250;
    final tall = size.height >= 50;
    return _bodyTap(
      _net(
        Padding(
          padding: EdgeInsets.symmetric(horizontal: u(pair ? 4 : 18)),
          child: Row(
            children: [
              Expanded(
                child: _fit(
                  data.sysProxyLabel,
                  pair ? (tall ? 19 : 17.5) : 20,
                  labelColor,
                  weight: FontWeight.w600,
                  minDesign: pair ? 7 : null,
                ),
              ),
              if (!pair) ...[
                SizedBox(width: u(8)),
                _stateWord(data.sysProxyOn, 13),
              ],
              SizedBox(width: u(pair ? 4 : 7)),
              toggle,
            ],
          ),
        ),
      ),
      data.onSysProxySettings,
      label: data.sysProxyLabel,
    );
  }

  /// T605 batch 5: a tool-dock list row — the round
  /// icon button, the label, the chevron. One form
  /// for the unlock and toolbox rows in every tier
  /// (the v6 samples' tool dock).
  Widget _toolRow(IconData iconData, String label) {
    // 2026-12-12: on the wide grid unlock/toolbox are
    // independent small cards tiled with the data
    // tiles — the desktop tile form (disc, label,
    // chevron at the foot), not the dock row.
    if (desktop && size.width < 500) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: u(40), vertical: u(20)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: u(84),
              height: u(84),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.valueColor.withValues(alpha: 0.15),
              ),
              child: Center(
                child: ink.iconWidget(iconData, 44, palette.valueColor),
              ),
            ),
            SizedBox(height: u(14)),
            Row(
              children: [
                Expanded(
                  child: _fit(label, 36, ink.title, weight: FontWeight.w600),
                ),
                ink.iconWidget(Icons.chevron_right, 34, ink.off),
              ],
            ),
          ],
        ),
      );
    }
    // Phone 3x2 horizontal cards (2026-12-18): icon
    // and title on one line, larger type; the seat is
    // wide and short (height < 115), unlike the tall
    // vertical six-card seats elsewhere (height 130).
    // Six cards equal size (user ruling 2026-12-24):
    // the tool cards take the data tiles' exact seat
    // geometry (_horizontalTile) — same padding, title
    // seat, value seat and footnote seat — so all six
    // cards share one outer size AND one internal
    // rhythm; the chevron rides the value seat, the
    // footnote seat stays reserved.
    if (!desktop &&
        size.width < 140 &&
        (size.height < 115 || kind == HomeLayoutKind.stack)) {
      // Sample v2: the tool cells take the data
      // cells' tall geometry on the phone stack.
      final tall = kind == HomeLayoutKind.stack && size.height >= 100;
      return _net(
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: u(12),
            vertical: u(tall ? 8 : 5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: u(tall ? 30 : 26),
                    height: u(tall ? 30 : 26),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.valueColor.withValues(alpha: 0.15),
                    ),
                    child: Center(
                      child: ink.iconWidget(
                        iconData,
                        tall ? 17 : 15,
                        palette.accent,
                      ),
                    ),
                  ),
                  SizedBox(width: u(8)),
                  Expanded(
                    child: SizedBox(
                      height: u(tall ? 23 : 19.2),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: _fit(
                          label,
                          tall ? 17.5 : 16,
                          ink.title,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: u(tall ? (size.height - 94).clamp(4.0, 60.0) : 4),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: u(tall ? 30 : 24)),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ink.iconWidget(
                    Icons.chevron_right,
                    tall ? 24 : 20,
                    ink.off,
                  ),
                ),
              ),
              SizedBox(height: u(tall ? 5 : 2)),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: u(tall ? 16 : 14)),
                child: const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        alignment: Alignment.centerLeft,
      );
    }
    // Six vertical narrow cards (2026-12-17): same
    // seat grid as _verticalTile — disc, title seat,
    // chevron centred in the value+footnote seat.
    if (!desktop && size.width < 140) {
      return _net(
        Padding(
          padding: EdgeInsets.symmetric(horizontal: u(4), vertical: u(8)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: u(34),
                height: u(34),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.valueColor.withValues(alpha: 0.15),
                ),
                child: Center(
                  child: ink.iconWidget(iconData, 18, palette.accent),
                ),
              ),
              SizedBox(height: u(8)),
              SizedBox(
                height: u(46),
                child: Center(child: _verticalTitle(label)),
              ),
              SizedBox(height: u(6)),
              SizedBox(
                height: u(49),
                child: Center(
                  child: ink.iconWidget(Icons.chevron_right, 16, ink.off),
                ),
              ),
            ],
          ),
        ),
        alignment: Alignment.center,
      );
    }
    final disc = desktop ? 99.0 : HomeBodyMetrics.toolButtonPhone;
    // T608: on the phone the two tool entries are
    // tiles of the uniform grid (a narrow seat, under
    // 250 design units — the duo/trio dock rows ride
    // at column width, 350+), and a tile takes the
    // data tiles' own padding language (16 horizontal,
    // a 10-unit disc gap). The wide list-row form
    // (the reflows' dock rows, the desktop rows)
    // keeps its roomier inset untouched.
    final tileForm = !desktop && size.width < 250;
    return _net(
      Padding(
        padding: EdgeInsets.symmetric(
          // T623: phone tiles join the 18-unit rhythm.
          horizontal: u(desktop ? 44 : 18),
        ),
        child: Row(
          children: [
            Container(
              width: u(disc),
              height: u(disc),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.valueColor.withValues(alpha: 0.15),
              ),
              child: Center(
                child: ink.iconWidget(
                  iconData,
                  desktop ? 44 : 19,
                  palette.valueColor,
                ),
              ),
            ),
            SizedBox(width: u(desktop ? 26 : (tileForm ? 10 : 12))),
            Expanded(
              child: _fit(
                label,
                desktop ? 34 : 16,
                ink.title,
                weight: FontWeight.w600,
              ),
            ),
            ink.iconWidget(Icons.chevron_right, desktop ? 34 : 20, ink.off),
          ],
        ),
      ),
      alignment: Alignment.centerLeft,
    );
  }

  Widget _unlock() => _toolRow(Icons.smart_display_outlined, data.unlockLabel);

  /// T605 batch 5: the cabin's mode row — the
  /// current mode as the row title and the outbound
  /// mode as a full-capsule segmented display
  /// (HomeRadius.segmented track, inner padding 4,
  /// the selected segment a full capsule). Since
  /// 2026-12-12 the segments are the interactive
  /// control themselves (direct select); each
  /// segment's detector wraps its painted face, and
  /// the row body around the capsule keeps opening
  /// the sheet with the mode descriptions. A
  /// long-press on a segment opens the sheet too.
  /// Without segment data the row falls back to the
  /// plain entry row (title + chevron).
  Widget _modeRow() {
    final seg = data.modeSegments;
    if (seg.length != 3) {
      return _bodyTap(
        _net(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: u(desktop ? 12 : 18)),
            child: Row(
              children: [
                Expanded(
                  child: _fit(
                    data.modeLabel,
                    desktop ? 46 : 20,
                    ink.title,
                    weight: FontWeight.w600,
                  ),
                ),
                ink.iconWidget(Icons.chevron_right, desktop ? 34 : 20, ink.off),
              ],
            ),
          ),
        ),
        data.onMode,
        label: data.modeLabel,
      );
    }
    // Foot row of the start card (2026-12-25 sample):
    // the outbound segmented control spans the whole
    // cabin width at every tier — the selected
    // segment is the current mode, no separate title
    // competing for the seat. Each label shrink-fits
    // its segment, so По правилам / Глобально /
    // Напрямую and every other locale show whole.
    final tall = size.height >= 50;
    final segH = desktop ? 84.0 : (tall ? 44.0 : 32.0);
    // Same size as the VPN/system-proxy pair labels
    // beside it (T532 item 6 same-level ruling):
    // 17.5 in the compact seat, 19 in the tall one.
    final segFont = desktop ? 34.0 : (tall ? 19.0 : 17.5);
    // Liquid lens (combined31): the selected segment
    // is a glass lens that slides between segments,
    // stretching along its travel and springing back
    // as it lands. Geometry, colours and the tap /
    // long-press contract are the static capsule's,
    // unchanged — only the form moves.
    final capsule = _ModeLensCapsule(
      labels: seg,
      selectedIndex: data.modeIndex,
      height: u(segH),
      inset: u(4),
      radius: u(HomeRadius.segmented),
      accent: palette.valueColor,
      labelStyle: (selected) => ink.style(
        segFont,
        // On-accent ink by luminance, so the label
        // stays readable on every constellation's
        // accent, light or dark.
        selected
            ? (palette.valueColor.computeLuminance() > 0.55
                  ? const Color(0xFF14202E)
                  : const Color(0xFFFFFFFF))
            : ink.aux,
        weight: selected ? FontWeight.w600 : FontWeight.w600,
      ),
      labelPadding: u(6),
      hint: data.modeLongPressHint.isEmpty ? null : data.modeLongPressHint,
      onSelect: (i) =>
          data.onModeSelect != null ? data.onModeSelect!(i) : data.onMode(),
      onLongPress: data.onMode,
    );
    return _bodyTap(
      _net(
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: u(
              desktop ? 12 : (kind == HomeLayoutKind.stack ? 0 : 8),
            ),
          ),
          child: capsule,
        ),
        alignment: Alignment.center,
      ),
      data.onMode,
      label: data.modeLabel,
    );
  }

  /// T605 batch 5: the default-proxy row inside the
  /// subscription chain — the group label and name
  /// stacked at the left (the label keeps its dot),
  /// the group's current-node location at the right.
  /// The row's tap still opens the group sheet and
  /// its long-press the IP detail, via the panel
  /// overlays, exactly as before.
  Widget _group() {
    // Reference layout (layout only): one line —
    // globe, group label · group name, location right.
    if (desktop) {
      return _net(
        Padding(
          padding: EdgeInsets.symmetric(horizontal: u(56)),
          child: Row(
            children: [
              Icon(Icons.public, size: u(44), color: palette.accent),
              SizedBox(width: u(22)),
              _fit(data.groupLabel, 34, ink.aux, weight: FontWeight.w500),
              SizedBox(width: u(14)),
              _fit('·', 34, ink.off, weight: FontWeight.w600),
              SizedBox(width: u(14)),
              Expanded(
                child: _fit(
                  data.groupName,
                  42,
                  ink.title,
                  weight: FontWeight.w600,
                  sensitive: true,
                  maxLines: 2,
                  // Two wrapped lines clear the 98 seat
                  // with air (overflow-feel pass).
                  wrapCapDesign: 36,
                ),
              ),
              if (data.groupLocation.isNotEmpty) ...[
                SizedBox(width: u(28)),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: u(460)),
                  child: _fit(
                    data.groupLocation,
                    38,
                    ink.aux,
                    weight: FontWeight.w600,
                    align: TextAlign.end,
                    sensitive: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }
    if (kind == HomeLayoutKind.stack) {
      // pre2 (mobile only): two lines — title line
      // (globe, label · group name, chevron), then
      // the exit location large on its own line.
      final hasLocation = data.groupLocation.isNotEmpty;
      return _net(
        Padding(
          padding: EdgeInsets.symmetric(horizontal: u(18)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.public, size: u(17), color: palette.accent),
                  SizedBox(width: u(8)),
                  _fit(data.groupLabel, 15, ink.aux, weight: FontWeight.w500),
                  if (hasLocation) ...[
                    SizedBox(width: u(5)),
                    _fit('·', 15, ink.off, weight: FontWeight.w600),
                    SizedBox(width: u(5)),
                    Expanded(
                      child: _fit(
                        data.groupName,
                        15,
                        ink.title,
                        weight: FontWeight.w600,
                        sensitive: true,
                        maxLines: 1,
                        minDesign: 9,
                      ),
                    ),
                  ] else
                    const Spacer(),
                  Icon(Icons.chevron_right, size: u(20), color: ink.off),
                ],
              ),
              SizedBox(height: u(4)),
              Padding(
                padding: EdgeInsets.only(left: u(25)),
                child: _fit(
                  hasLocation ? data.groupLocation : data.groupName,
                  19,
                  palette.valueColor,
                  weight: FontWeight.w600,
                  sensitive: true,
                  maxLines: 2,
                  minDesign: 10,
                  wrapCapDesign: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return _net(
      Padding(
        padding: EdgeInsets.symmetric(horizontal: u(18)),
        child: Row(
          children: [
            Icon(Icons.public, size: u(17), color: palette.accent),
            SizedBox(width: u(8)),
            _fit(data.groupLabel, 12.5, ink.aux, weight: FontWeight.w500),
            SizedBox(width: u(5)),
            _fit('·', 12.5, ink.off, weight: FontWeight.w600),
            SizedBox(width: u(5)),
            Expanded(
              child: _fit(
                data.groupName,
                15,
                ink.title,
                weight: FontWeight.w600,
                sensitive: true,
                maxLines: 3,
                minDesign: 8,
                wrapCapDesign: 13.5,
              ),
            ),
            if (data.groupLocation.isNotEmpty) ...[
              SizedBox(width: u(10)),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: u(170)),
                child: _fit(
                  data.groupLocation,
                  13.5,
                  ink.aux,
                  weight: FontWeight.w600,
                  align: TextAlign.end,
                  sensitive: true,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// T605 batch 5 (item 3): a data tile's footnote,
  /// seated at the label row's right end. Small-print
  /// sweep (2026-12-23): the footnote rides the 12.5
  /// micro-label size like every other label — but as
  /// a floor it left a long footnote no shrink room
  /// at all, and the width-constrained _net never
  /// scaled the clipped line down (2026-12-24 device
  /// report: the traffic split cropped in its card).
  /// Full display outranks the floor: the footnote
  /// may shrink toward 9 design units on one line,
  /// then wrap to a second line whole — never clip,
  /// never ellipsise. The stat value seats take the
  /// same ladder (lower minDesign + two lines).
  Widget _footnote(String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return _FitText(
      value: text,
      style: ink.style(12.5, ink.off),
      minFontSize: math.min(ink.fs(12.5), 9 * ink.scale),
      textAlign: TextAlign.end,
      maxLines: 2,
    );
  }

  /// T605 batch 5: the phone data tile — label row
  /// (label left, footnote right), value row under
  /// it. The tile's tap rides the panel overlay.
  /// Six vertical narrow cards (user ruling
  /// 2026-12-17): icon, label, reading and footnote
  /// stacked centred in the narrow seat. Every line
  /// shrink-fits — full display, never truncated
  /// (the intranet value arrives half-masked, the one
  /// sanctioned exception).
  // Six vertical narrow cards, one shared seat grid
  // (user ruling 2026-12-17 "不协调"): every card —
  // data or tool — stands on the same seats: 34 disc
  // with 18 glyph, two-line 11.5 title seat, 15 value
  // seat, two-line 9.5 footnote seat always reserved
  // (empty or not) so baselines line up across the
  // row and no footnote is clipped. Tool cards put
  // their chevron in the value+footnote seat.
  /// Reference form (2026-12-17): short CJK titles
  /// stack two glyphs a line at display size; other
  /// locales shrink-fit on one line, never truncated.
  Widget _verticalTitle(String label) {
    final runes = label.runes.toList();
    final cjk = runes.every((r) => r >= 0x4E00 && r <= 0x9FFF);
    if (cjk && runes.length >= 3 && runes.length <= 4) {
      final half = (runes.length / 2).ceil();
      final text =
          '${String.fromCharCodes(runes.take(half))}\n'
          '${String.fromCharCodes(runes.skip(half))}';
      return ValueListenableBuilder<bool>(
        valueListenable: PrivacyMask.enabled,
        builder: (_, _, _) => Text(
          PrivacyMask.mask(text),
          textAlign: TextAlign.center,
          style: ink
              .style(16, ink.title, weight: FontWeight.w600)
              .copyWith(height: 1.2),
        ),
      );
    }
    return _fit(
      label,
      12.5,
      ink.title,
      weight: FontWeight.w600,
      align: TextAlign.center,
    );
  }

  Widget _verticalTile({
    required IconData iconData,
    required String label,
    required String value,
    required String footnote,
    double valueSize = 15,
    bool valueSensitive = false,
  }) {
    return _net(
      Padding(
        padding: EdgeInsets.symmetric(horizontal: u(4), vertical: u(8)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: u(34),
              height: u(34),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.valueColor.withValues(alpha: 0.15),
              ),
              child: Center(
                child: ink.iconWidget(iconData, 18, palette.accent),
              ),
            ),
            SizedBox(height: u(8)),
            SizedBox(
              height: u(46),
              child: Center(child: _verticalTitle(label)),
            ),
            SizedBox(height: u(6)),
            // Min-height seats, not fixed: a value or
            // footnote that wraps to its second line
            // grows the column and the _net scales the
            // tile down whole instead of clipping it.
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: u(26)),
              child: Center(
                child: _fit(
                  value,
                  18,
                  palette.valueColor,
                  weight: FontWeight.w600,
                  figure: true,
                  align: TextAlign.center,
                  sensitive: valueSensitive,
                  maxLines: 2,
                  minDesign: 9.5,
                  wrapCapDesign: 14,
                ),
              ),
            ),
            SizedBox(height: u(3)),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: u(22)),
              child: Center(
                child: footnote.isEmpty
                    ? const SizedBox.shrink()
                    : _fit(
                        footnote,
                        12.5,
                        ink.off,
                        align: TextAlign.center,
                        maxLines: 2,
                        minDesign: 9,
                      ),
              ),
            ),
          ],
        ),
      ),
      alignment: Alignment.center,
    );
  }

  /// Phone 3x2 horizontal card (2026-12-18 user:
  /// type too small, card is wide now, lay it out
  /// horizontally and larger): icon + title on one
  /// line at 16, value under it at 20, footnote 11.
  /// Every line shrink-fits, never truncated.
  Widget _horizontalTile({
    required IconData iconData,
    required String label,
    required String value,
    required String footnote,
    bool valueSensitive = false,
  }) {
    // Combined24: vertical padding 10 -> 7 and the
    // footnote seat 18 -> 15, so the column (91)
    // fits the 95.5 seat outright — the _net
    // scale-down no longer shrinks every tile by
    // 0.955 and misaligns its label against the
    // tool tiles beside it.
    // Sample v2 (2026-12-31): on the phone stack the
    // cell stands 109 tall (composite = launch
    // card), so the three layers grow and spread to
    // fill it — title row at the top, large value
    // and footnote seated at the foot, the air
    // between them. Duo/trio cells keep the compact
    // form untouched.
    final tall = kind == HomeLayoutKind.stack && size.height >= 100;
    return _net(
      Padding(
        padding: EdgeInsets.symmetric(
          horizontal: u(12),
          vertical: u(tall ? 8 : 5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: u(tall ? 30 : 26),
                  height: u(tall ? 30 : 26),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.valueColor.withValues(alpha: 0.15),
                  ),
                  child: Center(
                    child: ink.iconWidget(
                      iconData,
                      tall ? 17 : 15,
                      palette.accent,
                    ),
                  ),
                ),
                SizedBox(width: u(8)),
                Expanded(
                  // Fixed label seat, top-aligned: a
                  // label that shrink-fits smaller keeps
                  // its top on the row's line, aligned
                  // with the neighbouring tiles.
                  child: SizedBox(
                    height: u(tall ? 23 : 19.2),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: _fit(
                        label,
                        tall ? 17.5 : 16,
                        ink.title,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: u(tall ? (size.height - 94).clamp(4.0, 60.0) : 4)),
            // Min-height value seat (Combined24 fixed
            // seat, relaxed 2026-12-24): a value that
            // shrink-fits smaller must not pull the
            // label row out of alignment, but a long
            // value may shrink past the old 72% floor
            // and wrap to a second line whole — the
            // seat grows and the _net scales the tile
            // down instead of cropping the reading.
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: u(tall ? 30 : 24)),
              child: Align(
                alignment: Alignment.topLeft,
                child: _fit(
                  value,
                  tall ? 26 : 20,
                  palette.valueColor,
                  weight: FontWeight.w600,
                  figure: true,
                  sensitive: valueSensitive,
                  maxLines: 2,
                  minDesign: tall ? 13 : 10.5,
                  wrapCapDesign: tall ? 19 : 15,
                ),
              ),
            ),
            SizedBox(height: u(tall ? 5 : 2)),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: u(tall ? 16 : 14)),
              child: footnote.isEmpty
                  ? const SizedBox.shrink()
                  : _fit(
                      footnote,
                      tall ? 14 : 12.5,
                      ink.off,
                      maxLines: 2,
                      minDesign: 9,
                    ),
            ),
          ],
        ),
      ),
      alignment: Alignment.centerLeft,
    );
  }

  Widget _tileContent({
    required String label,
    required String footnote,
    required Widget value,
  }) {
    return _net(
      Padding(
        // T623: one 18-unit inner-padding rhythm.
        padding: EdgeInsets.fromLTRB(u(18), u(5), u(18), u(4)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                // The label is flex-none at any sane
                // length; the loose flex only bounds it
                // so an over-long label shrink-fits
                // (the _FitText way) instead of
                // overflowing the tile.
                Flexible(child: _fit(label, 12.5, ink.aux)),
                SizedBox(width: u(6)),
                // The footnote's slot is BOUNDED (the
                // row's remainder) so its shrink ladder
                // actually engages; the Align keeps it
                // on the row's right end at any width.
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: u(5)),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _footnote(footnote),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: u(2)),
            value,
          ],
        ),
      ),
      alignment: Alignment.centerLeft,
    );
  }

  /// T649: the desktop data tile in the 7:5 grid's
  /// tile row — label, value and footnote stacked
  /// left-aligned in one flow (the sample's tile),
  /// the footnote's line reserved whether or not a
  /// note rides it, so the four tiles share one
  /// rhythm. The value shrink-fits its slot; the
  /// intranet value arrives half-masked, the one
  /// sanctioned truncation.
  Widget _desktopTile({
    required String label,
    required String value,
    required String footnote,
    bool valueSensitive = false,
  }) {
    // Desktop polish (2026-12-20): label / value /
    // footnote seat as one centred group (the phone
    // tile's rhythm) instead of the footnote pinned
    // to the foot under a blank middle.
    // Combined12 tail: the six-card row tightened
    // 232 -> 208 for the one-screen fit; the tile's
    // vertical padding/gaps tighten with it so the
    // group keeps clearance inside the shorter seat
    // (font sizes unchanged).
    return Padding(
      // Overflow-feel pass: side padding 36 -> 40;
      // the 200 seat keeps its vertical clearance
      // from the row gaps (10/8 -> 8/6), so the
      // group still clears at fontScale 1.25.
      padding: EdgeInsets.symmetric(horizontal: u(40), vertical: u(12)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fit(label, 32, ink.aux, weight: FontWeight.w500),
          SizedBox(height: u(8)),
          _fit(
            value,
            48,
            palette.valueColor,
            weight: FontWeight.w600,
            figure: true,
            sensitive: valueSensitive,
            maxLines: 2,
            minDesign: 24,
            wrapCapDesign: 36,
          ),
          SizedBox(height: u(6)),
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: u(36)),
            child: footnote.isEmpty
                ? null
                : Align(
                    alignment: Alignment.centerLeft,
                    child: _fit(
                      footnote,
                      28,
                      ink.off,
                      maxLines: 2,
                      minDesign: 16,
                      wrapCapDesign: 22,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _intranet() {
    if (desktop && size.height <= 320) {
      return _desktopTile(
        label: data.intranetLabel,
        value: data.intranetValue,
        footnote: data.intranetFootnote,
        valueSensitive: true,
      );
    }
    if (desktop) {
      if (size.height > 200) {
        // T605 batch 5: the intranet tile in the
        // desktop 2x2 block — the stat form (label,
        // value, footnote line), value half-masked
        // as production shows it.
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: u(96.2),
              child: Center(
                child: SizedBox(
                  width: size.width * ink.scale - u(16),
                  child: _fit(
                    data.intranetLabel,
                    36,
                    ink.aux,
                    align: TextAlign.center,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: u(140),
              child: Center(
                child: SizedBox(
                  width: size.width * ink.scale - u(16),
                  child: _fit(
                    data.intranetValue,
                    54,
                    palette.valueColor,
                    weight: FontWeight.w600,
                    align: TextAlign.center,
                    figure: true,
                    sensitive: true,
                    maxLines: 2,
                    minDesign: 27,
                    wrapCapDesign: 39,
                  ),
                ),
              ),
            ),
            if (data.intranetFootnote.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                top: u(216),
                child: Center(
                  child: SizedBox(
                    width: size.width * ink.scale - u(16),
                    child: _fit(
                      data.intranetFootnote,
                      30,
                      ink.off,
                      align: TextAlign.center,
                      maxLines: 2,
                      minDesign: 16,
                      wrapCapDesign: 22,
                    ),
                  ),
                ),
              ),
          ],
        );
      }
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: u(36)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: u(126),
              child: Icon(
                Icons.share_outlined,
                size: u(54),
                color: palette.accent,
              ),
            ),
            ink.text(data.intranetLabel, 38, ink.aux, weight: FontWeight.w500),
            Expanded(
              child: _fit(
                data.intranetValue,
                54,
                palette.valueColor,
                weight: FontWeight.w600,
                align: TextAlign.end,
                figure: true,
                sensitive: true,
                maxLines: 2,
                minDesign: 27,
                wrapCapDesign: 39,
              ),
            ),
          ],
        ),
      );
    }
    if (size.width < 140 &&
        (size.height < 115 || kind == HomeLayoutKind.stack)) {
      return _horizontalTile(
        iconData: Icons.share_outlined,
        label: data.intranetLabel,
        value: data.intranetValue,
        footnote: data.intranetFootnote,
        valueSensitive: true,
      );
    }
    if (size.width < 140) {
      return _verticalTile(
        iconData: Icons.share_outlined,
        label: data.intranetLabel,
        value: data.intranetValue,
        footnote: data.intranetFootnote,
        valueSize: 13,
        valueSensitive: true,
      );
    }
    if (size.height <= 50) {
      return _compactRow(
        label: data.intranetLabel,
        footnote: data.intranetFootnote,
        value: data.intranetValue,
        valueSize: 17,
        valueSensitive: true,
      );
    }
    return _tileContent(
      label: data.intranetLabel,
      footnote: data.intranetFootnote,
      value: _fit(
        data.intranetValue,
        19,
        palette.valueColor,
        weight: FontWeight.w600,
        figure: true,
        sensitive: true,
        maxLines: 2,
        minDesign: 10,
        wrapCapDesign: 15,
      ),
    );
  }

  /// 2026-12-12 phone vertical stack: one compact
  /// row card — label (footnote under it when
  /// present) on the left, the reading right-aligned
  /// in the theme value colour. Full display: both
  /// sides shrink-fit, never truncate (the intranet
  /// value arrives half-masked, the one sanctioned
  /// exception).
  Widget _compactRow({
    required String label,
    required String footnote,
    required String value,
    required double valueSize,
    bool valueSensitive = false,
  }) {
    return _net(
      Padding(
        padding: EdgeInsets.symmetric(horizontal: u(16)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fit(label, 13, ink.title, weight: FontWeight.w600),
                  if (footnote.isNotEmpty) _footnote(footnote),
                ],
              ),
            ),
            SizedBox(width: u(8)),
            Flexible(
              child: _fit(
                value,
                valueSize,
                palette.valueColor,
                weight: FontWeight.w600,
                figure: true,
                align: TextAlign.end,
                sensitive: valueSensitive,
                maxLines: 2,
                minDesign: valueSize * 0.52,
                wrapCapDesign: valueSize * 0.75,
              ),
            ),
          ],
        ),
      ),
      alignment: Alignment.centerLeft,
    );
  }

  Widget _stat(
    IconData iconData,
    String label,
    String value,
    double valueSize, {
    String footnote = '',
    String Function(BlockHomeLiveValues live)? liveValue,
    String Function(BlockHomeLiveValues live)? liveFootnote,
  }) {
    // Batch D: a live tile (connections / memory)
    // rebuilds alone when the 2 s poll lands a changed
    // reading; every other tile takes the plain path.
    final live = data.liveValues;
    if (live != null && liveValue != null) {
      return ValueListenableBuilder<BlockHomeLiveValues>(
        valueListenable: live,
        builder: (_, values, _) => _statBody(
          iconData,
          label,
          liveValue(values),
          valueSize,
          footnote: liveFootnote?.call(values) ?? footnote,
        ),
      );
    }
    return _statBody(iconData, label, value, valueSize, footnote: footnote);
  }

  Widget _statBody(
    IconData iconData,
    String label,
    String value,
    double valueSize, {
    String footnote = '',
  }) {
    if (desktop && size.height <= 320) {
      return _desktopTile(label: label, value: value, footnote: footnote);
    }
    if (desktop) {
      // Sample geometry: glyph centred at the top
      // (centre y=60, size 62), label baseline 134
      // centred, value baseline 188 centred — all
      // values in the value green. T605 batch 5: the
      // footnote takes its own reserved line under
      // the value (the desktop form of item 3).
      return Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: u(29),
            child: Center(child: ink.iconWidget(iconData, 62, ink.icon)),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: u(96.2),
            child: Center(
              child: SizedBox(
                width: size.width * ink.scale - u(16),
                child: _fit(label, 36, ink.aux, align: TextAlign.center),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: u(188 - (valueSize * 0.95 + valueSize * 0.1)),
            child: Center(
              child: SizedBox(
                width: size.width * ink.scale - u(16),
                child: _fit(
                  value,
                  valueSize,
                  palette.valueColor,
                  weight: FontWeight.w600,
                  align: TextAlign.center,
                  figure: true,
                  maxLines: 2,
                  minDesign: valueSize * 0.5,
                  wrapCapDesign: valueSize * 0.72,
                ),
              ),
            ),
          ),
          if (footnote.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              top: u(214),
              child: Center(
                child: SizedBox(
                  width: size.width * ink.scale - u(16),
                  child: _fit(
                    footnote,
                    30,
                    ink.off,
                    align: TextAlign.center,
                    maxLines: 2,
                    minDesign: 16,
                    wrapCapDesign: 22,
                  ),
                ),
              ),
            ),
        ],
      );
    }
    // Phone 3x2 horizontal cards (2026-12-18).
    if (size.width < 140 &&
        (size.height < 115 || kind == HomeLayoutKind.stack)) {
      return _horizontalTile(
        iconData: iconData,
        label: label,
        value: value,
        footnote: footnote,
      );
    }
    // Six vertical narrow cards (2026-12-17).
    if (size.width < 140) {
      return _verticalTile(
        iconData: iconData,
        label: label,
        value: value,
        footnote: footnote,
        valueSize: valueSize > 17 ? 15 : valueSize,
      );
    }
    // 2026-12-12 phone vertical stack: compact row.
    if (size.height <= 50) {
      return _compactRow(
        label: label,
        footnote: footnote,
        value: value,
        valueSize: valueSize,
      );
    }
    // T605 batch 5: the 2x2 tile form (item 3) —
    // label row with the footnote at its right end,
    // the value under it; the glyph retired from the
    // tile face (the samples' tiles carry no glyph).
    return _tileContent(
      label: label,
      footnote: footnote,
      value: _fit(
        value,
        valueSize,
        palette.valueColor,
        weight: FontWeight.w600,
        figure: true,
        maxLines: 2,
        minDesign: valueSize * 0.52,
        wrapCapDesign: valueSize * 0.75,
      ),
    );
  }

  Widget _delayPill(bool testing, double design) {
    return Container(
      height: u(design * 1.9),
      padding: EdgeInsets.symmetric(horizontal: u(design * 0.55)),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.valueColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(u(999)),
        border: Border.all(color: palette.valueColor.withValues(alpha: 0.35)),
      ),
      child: _DelayReadout(
        testing: testing,
        value: data.nodeDelay,
        testingChild: _fit(
          data.testingLabel,
          design,
          palette.valueColor,
          weight: FontWeight.w600,
        ),
        valueChild: data.nodeDelay == null
            ? null
            : _fit(
                data.nodeDelay!,
                design,
                palette.valueColor,
                weight: FontWeight.w600,
                figure: true,
              ),
      ),
    );
  }

  Widget _nodeLine(bool testing) {
    // Reference layout (layout only): exit row — bolt,
    // current-node label · node name, latency pill,
    // speed-test button kept at the right end. The
    // button's detector wraps the painted button
    // (delay test); the row body around it opens the
    // exit-IP detail and never tests.
    if (desktop) {
      final compact = size.height < 140;
      return _bodyTap(
        _net(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: u(56)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.bolt_outlined, size: u(52), color: palette.accent),
                SizedBox(width: u(24)),
                _fit(data.speedTestLabel, 34, ink.aux, weight: FontWeight.w500),
                SizedBox(width: u(14)),
                _fit('·', 34, ink.off, weight: FontWeight.w600),
                SizedBox(width: u(14)),
                Expanded(
                  child: _fit(
                    data.nodeName,
                    44,
                    ink.title,
                    weight: FontWeight.w600,
                    emoji: true,
                    sensitive: true,
                    maxLines: 2,
                    // Two wrapped lines clear the 108
                    // seat with air (overflow-feel pass).
                    wrapCapDesign: 40,
                  ),
                ),
                SizedBox(width: u(28)),
                if (data.nodeDelay != null || testing) ...[
                  _delayPill(testing, 38),
                  // combined55: clear air between the
                  // delay pill and the speed button.
                  SizedBox(width: u(36)),
                ],
                _controlTap(
                  SizedBox(
                    key: const Key('t607-speed-button'),
                    width: u(compact ? 72 : 92),
                    height: u(compact ? 72 : 92),
                    child: _SpeedButton(
                      diameter: u(compact ? 72 : 92),
                      palette: palette,
                      testing: testing,
                    ),
                  ),
                  onTap: data.onTestNode,
                  semanticsLabel: data.speedTestLabel,
                ),
              ],
            ),
          ),
          alignment: Alignment.centerRight,
        ),
        data.onNodeInfo,
        label: PrivacyMask.mask('${data.speedTestLabel} ${data.nodeName}'),
      );
    }
    if (kind == HomeLayoutKind.stack) {
      // pre2 (mobile only): two lines — title line
      // (bolt, label, delay pill, speed button),
      // then the node name large on its own line.
      return _bodyTap(
        _net(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: u(18)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.bolt_outlined,
                      size: u(20),
                      color: palette.accent,
                    ),
                    SizedBox(width: u(8)),
                    _fit(
                      data.speedTestLabel,
                      15,
                      ink.aux,
                      weight: FontWeight.w500,
                    ),
                    const Spacer(),
                    if (data.nodeDelay != null || testing) ...[
                      _delayPill(testing, 15),
                      // combined55 (user screenshot):
                      // the pill sat against the speed
                      // button; give them clear air.
                      SizedBox(width: u(20)),
                    ],
                    _controlTap(
                      SizedBox(
                        key: const Key('t607-speed-button'),
                        width: u(38),
                        height: u(38),
                        child: _SpeedButton(
                          diameter: u(38),
                          palette: palette,
                          testing: testing,
                        ),
                      ),
                      onTap: data.onTestNode,
                      semanticsLabel: data.speedTestLabel,
                    ),
                  ],
                ),
                SizedBox(height: u(2)),
                Padding(
                  padding: EdgeInsets.only(left: u(28)),
                  child: _fit(
                    data.nodeName,
                    19,
                    palette.valueColor,
                    weight: FontWeight.w600,
                    emoji: true,
                    sensitive: true,
                    maxLines: 2,
                    minDesign: 10,
                    wrapCapDesign: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        data.onNodeInfo,
        label: PrivacyMask.mask('${data.speedTestLabel} ${data.nodeName}'),
      );
    }
    return _bodyTap(
      Padding(
        padding: EdgeInsets.symmetric(horizontal: u(18)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.bolt_outlined, size: u(20), color: palette.accent),
            SizedBox(width: u(8)),
            _fit(data.speedTestLabel, 12.5, ink.aux, weight: FontWeight.w500),
            SizedBox(width: u(5)),
            _fit('·', 12.5, ink.off, weight: FontWeight.w600),
            SizedBox(width: u(5)),
            Expanded(
              child: _fit(
                data.nodeName,
                16,
                ink.title,
                weight: FontWeight.w600,
                emoji: true,
                sensitive: true,
                maxLines: 3,
                minDesign: 8,
                wrapCapDesign: 13,
              ),
            ),
            SizedBox(width: u(8)),
            if (data.nodeDelay != null || testing) ...[
              _delayPill(testing, 13),
              SizedBox(width: u(16)),
            ],
            _controlTap(
              _SpeedButton(diameter: u(34), palette: palette, testing: testing),
              onTap: data.onTestNode,
              semanticsLabel: data.speedTestLabel,
            ),
          ],
        ),
      ),
      data.onNodeInfo,
      label: PrivacyMask.mask('${data.speedTestLabel} ${data.nodeName}'),
    );
  }
}

extension _PieceContentBlocks on _PieceContent {
  /// T605 batch 5 (item 2): one zodiac orb. The
  /// unselected form is the bare vector glyph in a
  /// [cellD] seat; the selected form is the filled
  /// disc ([selD]) in the sign's own colour. The
  /// disc carries the t605 key so the containment
  /// test can measure it in every selected position.
  Widget _orb(
    BuildContext context,
    int i, {
    required double cellD,
    required double selD,
    required double glyphD,
  }) {
    final (id, _) = kZodiacSigns[i];
    final color = zodiacSignColor(id, palette.brightness);
    final selected = id == data.activeZodiac;
    final disc = selected
        ? Container(
            key: ValueKey('t605-zodiac-disc-$id'),
            width: u(selD),
            height: u(selD),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // Go-stone: radial highlight upper-left,
              // deep edge — lightness only, no contact
              // shadow or halo (design ruling).
              gradient: RadialGradient(
                center: const Alignment(-0.35, -0.45),
                radius: 0.95,
                colors: [
                  Color.lerp(color, Colors.white, 0.45)!,
                  color,
                  Color.lerp(color, Colors.black, 0.35)!,
                ],
                stops: const [0, 0.55, 1],
              ),
            ),
            child: CustomPaint(
              size: Size.square(u(selD)),
              painter: _ZodiacGlyphPainter(
                signId: id,
                color: const Color(0xFFFFFFFF),
              ),
            ),
          )
        : Container(
            key: ValueKey('t605-zodiac-disc-$id'),
            width: u(glyphD),
            height: u(glyphD),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.35, -0.45),
                radius: 0.95,
                colors: [
                  ink.title.withValues(alpha: 0.16),
                  ink.title.withValues(alpha: 0.06),
                  ink.title.withValues(alpha: 0.02),
                ],
                stops: const [0, 0.55, 1],
              ),
            ),
            child: CustomPaint(
              size: Size.square(u(glyphD)),
              painter: _ZodiacGlyphPainter(
                signId: id,
                color: zodiacGlyphColor(id, palette.brightness),
              ),
            ),
          );
    return Semantics(
      button: true,
      selected: selected,
      label: zodiacGuardianSignName(id, Localizations.localeOf(context)),
      onTap: () => data.onZodiacTap(id),
      child: ExpandedHitArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => data.onZodiacTap(id),
          child: SizedBox(
            width: u(cellD),
            height: u(cellD),
            child: Center(child: disc),
          ),
        ),
      ),
    );
  }

  /// Desktop wide bottom row (2026-12-19 sample): today's
  /// traffic trend — the day's hourly totals as one smooth
  /// line with dots, 00:00 to now. Empty data says so plainly.
  Widget _trend() {
    final values = data.trendValues;
    final hasCurve = values.length > 1 && values.any((v) => v > 0);
    return Padding(
      padding: EdgeInsets.fromLTRB(u(56), u(40), u(56), u(34)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _fit(
                  data.trendLabel,
                  34,
                  ink.title,
                  weight: FontWeight.w600,
                ),
              ),
              // Desktop polish (2026-12-20): today's
              // total rides the trend header (the same
              // reading the tile shows) so the card
              // carries a number, not only a curve.
              _fit(
                data.todayTrafficValue,
                34,
                palette.valueColor,
                weight: FontWeight.w600,
                figure: true,
              ),
              SizedBox(width: u(10)),
              ink.iconWidget(Icons.chevron_right, 34, ink.off),
            ],
          ),
          SizedBox(height: u(24)),
          Expanded(
            child: hasCurve
                ? CustomPaint(
                    size: Size.infinite,
                    painter: _TrendCurvePainter(
                      values: values,
                      color: palette.valueColor,
                    ),
                  )
                : Center(
                    child: _fit(
                      data.trendEmptyLabel,
                      28,
                      ink.aux,
                      align: TextAlign.center,
                    ),
                  ),
          ),
          SizedBox(height: u(16)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _fit('00:00', 24, ink.aux, figure: true),
              _fit('12:00', 24, ink.aux, figure: true),
              _fit(data.trendNowLabel, 24, ink.aux),
            ],
          ),
        ],
      ),
    );
  }

  Widget _zodiacCentreLabel(
    BuildContext context,
    double glyphSize,
    double nameSize,
  ) {
    final locale = Localizations.localeOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size.square(u(glyphSize)),
          painter: _ZodiacGlyphPainter(
            signId: data.activeZodiac,
            color: palette.valueColor,
          ),
        ),
        SizedBox(width: u(7)),
        Text(
          zodiacGuardianSignName(data.activeZodiac, locale),
          style: ink.style(nameSize, ink.title, weight: FontWeight.w600),
        ),
      ],
    );
  }

  /// The arc band (phone stack + trio column): the
  /// twelve signs on an arc whose radius is DERIVED
  /// from the card's inner box minus the selected
  /// state's extent, so the sealed margins hold by
  /// construction at any card size:
  ///   side:  R * sin(40deg) + selExtent <= W/2 - 17.5
  ///   top:   pivotY - R - selExtent = 17.5
  ///   foot:  pivotY - R * cos(40deg) + orbR <= H - 27
  ///          (the footer watermark's reserved line)
  /// with selExtent = 13 (disc 20/2 + 3 margin) and
  /// orbR = 18 (unselected symbol 36/2) at the sealed
  /// sample height. Angles are the sample's:
  /// -40deg..+40deg in 80/11 steps, scorpio at
  /// +10.9deg.
  /// T608: above the sample height (113) the orb
  /// metrics scale with the card height (s = H/113,
  /// never below 1 — a shorter card keeps the sample
  /// metrics), so the enlarged phone card's arc and
  /// glyphs grow with it; every extent in the
  /// derivation scales by the same s, so containment
  /// by construction is untouched. The footer
  /// watermark row no longer rides the card's bottom
  /// rim: it seats 12 units inside the card (clear of
  /// the rounded corner and, in the seated panel,
  /// fully above the floating bar's clearance), and
  /// the foot reserve line rises with it (H - 27 in
  /// place of H - 14.5).
  // Retained for the tall-seat form; the phone stack
  // now takes the compact band (2026-12-17).
  // ignore: unused_element
  Widget _zodiacArc(BuildContext context) {
    final w = size.width;
    final h = size.height;
    // T623: the card's extra 6 units are all air —
    // glyph scale prices the pre-refinement height,
    // and every sealed margin widens by 4.
    // Round 2: the glyphs grow ~10% into that
    // clearance (ink 19 -> 20.9, disc 20 -> 22,
    // cell 36 -> 39.6); selExtent/orbR grow with
    // them, so the radius derivation keeps every
    // selected position contained by construction
    // and the 21.5 margins hold.
    // Capped: past ~1.35 the orb cells outgrow the
    // arc's chord spacing and a neighbour disc covers
    // this disc's centre tap (2026-12-12, taller
    // theme card); extra card height is air.
    final s = math.min(1.35, math.max(1.0, (h - 6) / 113));
    final selExtent = 14.0 * s;
    final orbR = 19.8 * s;
    final sin40 = math.sin(40 * math.pi / 180);
    final cos40 = math.cos(40 * math.pi / 180);
    final rSide = (w / 2 - 21.5 - selExtent) / sin40;
    final rFoot = (h - 31 - 21.5 - selExtent - orbR) / (1 - cos40);
    final r = math.min(rSide, rFoot);
    final pivotY = r + 21.5 + selExtent;
    final cx = w / 2;
    final locale = Localizations.localeOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(u(HomeRadius.panelPhone)),
      child: Stack(
        key: const Key('t605-zodiac-card'),
        children: [
          // The pivot ring (only its in-card arc
          // shows — the stack clips it).
          Positioned(
            left: u(cx - r),
            top: u(pivotY - r),
            child: Container(
              width: u(2 * r),
              height: u(2 * r),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: ink.aux.withValues(alpha: 0.10),
                  width: u(1),
                ),
              ),
            ),
          ),
          Positioned(
            left: u(18),
            top: u(14),
            child: _fit(
              data.zodiacLabel,
              12.5,
              ink.aux,
              weight: FontWeight.w600,
            ),
          ),
          for (var i = 0; i < 12; i++)
            Positioned(
              left: u(
                cx + r * math.sin((-40 + i * 80 / 11) * math.pi / 180) - orbR,
              ),
              top: u(
                pivotY -
                    r * math.cos((-40 + i * 80 / 11) * math.pi / 180) -
                    orbR,
              ),
              child: _orb(
                context,
                i,
                cellD: 39.6 * s,
                selD: 22 * s,
                glyphD: 20.9 * s,
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: u(pivotY - r + 43 * s),
            child: Center(child: _zodiacCentreLabel(context, 19 * s, 13 * s)),
          ),
          Positioned(
            left: u(18),
            bottom: u(14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // The watermark's glyph is the app's
                // own vector line work, never a text
                // glyph (the T530 invariant).
                CustomPaint(
                  size: Size.square(u(9)),
                  painter: _ZodiacGlyphPainter(
                    signId: data.activeZodiac,
                    color: ink.off,
                  ),
                ),
                SizedBox(width: u(4)),
                Text(
                  '${zodiacGuardianSignName(data.activeZodiac, locale)} · ${zodiacDateRangeLabel(data.activeZodiac, locale)}',
                  style: ink.style(12.5, ink.off, letterSpacing: 0.9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// T649: the theme card as a horizontal band in
  /// three segments (the approved desktop sample):
  /// left the sign's name, its date capsule and the
  /// glaze name; centre the enlarged ring (each
  /// symbol in its own sign colour, the selected
  /// disc prominent, glyph + short date at the
  /// centre); right the twelve-sign date table in
  /// two columns, the current sign highlighted.
  /// At narrow widths (the trio tier) the table
  /// collapses away and the current sign's capsule
  /// on the left carries the date alone — the ring
  /// and every tap survive at every tier. Dates
  /// read from the one source, [zodiacDateRanges].
  Widget _zodiacBand(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final wide = kind == HomeLayoutKind.wide;
    final duo = kind == HomeLayoutKind.duo;
    // Segment metrics per tier (design units).
    final pad = wide ? 64.0 : (duo ? 24.0 : 18.0);
    final leftW = wide ? 560.0 : (duo ? 182.0 : 176.0);
    // Full-width bottom band (2026-12-17): the duo
    // seat is short (110), so the ring scales to the
    // seat height instead of overflowing it.
    final ringD = wide
        ? 440.0
        : (duo ? (size.height - 12).clamp(72.0, 168.0) : 96.0);
    // No twelve-sign date table (2026-12-12 ruling):
    // capsule + ring centre carry the current date.
    final labelSize = wide ? 26.0 : 11.0;
    final nameSize = wide ? 64.0 : (duo ? 27.0 : 22.0);
    final capsuleSize = wide ? 30.0 : (duo ? 13.0 : 12.0);
    final glazeSize = wide ? 28.0 : 11.5;
    final orbD = wide ? 78.0 : (duo ? ringD * 0.20 : 27.0);
    final selD = wide ? 70.0 : (duo ? ringD * 0.185 : 25.0);
    final halo = wide ? 7.0 : 3.0;

    final def = resolveZodiacTheme(data.activeZodiac);
    final glaze = (locale.languageCode == 'zh' ? def.nameZh : def.nameEn)
        .split('·')
        .last
        .trim();
    final capsuleText = zodiacDateRangeLabel(
      data.activeZodiac,
      locale,
    ).replaceAll(' - ', ' – ');
    String shortDate(String id) {
      final r = zodiacDateRanges[id]!;
      return '${r.$1}.${r.$2}–${r.$3}.${r.$4}';
    }

    final left = SizedBox(
      width: u(leftW),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.zodiacLabel,
            maxLines: 1,
            softWrap: false,
            style: ink.style(
              labelSize,
              ink.aux,
              weight: FontWeight.w600,
              letterSpacing: u(wide ? 6 : 2),
            ),
          ),
          SizedBox(height: u(wide ? 14 : 6)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: _fit(
                  zodiacGuardianSignName(data.activeZodiac, locale),
                  nameSize,
                  ink.title,
                  weight: FontWeight.w600,
                ),
              ),
              SizedBox(width: u(wide ? 18 : 8)),
              CustomPaint(
                size: Size.square(u(nameSize * 1.35)),
                painter: _ZodiacGlyphPainter(
                  signId: data.activeZodiac,
                  color: palette.valueColor,
                ),
              ),
            ],
          ),
          SizedBox(height: u(wide ? 18 : 8)),
          Container(
            key: const Key('t649-zodiac-capsule'),
            padding: EdgeInsets.symmetric(
              horizontal: u(wide ? 26 : 12),
              vertical: u(wide ? 10 : 5),
            ),
            decoration: BoxDecoration(
              color: ink.aux.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(u(999)),
            ),
            child: _fit(
              capsuleText,
              capsuleSize,
              ink.title,
              weight: FontWeight.w600,
              figure: true,
              // Same full-display floor as the
              // compact seat (2026-12-24 audit):
              // long-locale dates shrink whole,
              // never clip.
              minDesign: 7.5,
            ),
          ),
          SizedBox(height: u(wide ? 18 : 8)),
          _fit(glaze, glazeSize, ink.aux, weight: FontWeight.w500),
        ],
      ),
    );

    final extent = math.max(orbD / 2, selD / 2 + halo);
    final orbit = ringD / 2 - extent;
    final ring = SizedBox(
      width: u(ringD),
      height: u(ringD),
      child: Stack(
        children: [
          Positioned(
            left: u(ringD / 2 - orbit),
            top: u(ringD / 2 - orbit),
            child: Container(
              key: const Key('t607-zodiac-track'),
              width: u(2 * orbit),
              height: u(2 * orbit),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: ink.aux.withValues(alpha: 0.14),
                  width: u(wide ? 2 : 1),
                ),
              ),
            ),
          ),
          for (var i = 0; i < 12; i++)
            Positioned(
              left: u(
                ringD / 2 +
                    orbit * math.cos((-90 + 30 * i) * math.pi / 180) -
                    orbD / 2,
              ),
              top: u(
                ringD / 2 +
                    orbit * math.sin((-90 + 30 * i) * math.pi / 180) -
                    orbD / 2,
              ),
              child: _orb(
                context,
                i,
                cellD: orbD,
                selD: selD,
                glyphD: orbD * 0.98,
              ),
            ),
          Positioned.fill(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(
                    size: Size.square(u(wide ? 98 : (duo ? 46 : 34))),
                    painter: _ZodiacGlyphPainter(
                      signId: data.activeZodiac,
                      color: palette.valueColor,
                    ),
                  ),
                  if (kind != HomeLayoutKind.trio) ...[
                    SizedBox(height: u(wide ? 8 : 3)),
                    Text(
                      shortDate(data.activeZodiac),
                      maxLines: 1,
                      softWrap: false,
                      style: ink.style(
                        wide ? 27 : 11,
                        ink.aux,
                        weight: FontWeight.w600,
                        figure: true,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: u(pad)),
      child: Row(
        key: const Key('t605-zodiac-card'),
        children: [left, const Spacer(), ring],
      ),
    );
  }

  /// Compact theme card (2026-12-17 sample): left
  /// 主题 · colour / sign name + glyph / date
  /// capsule (the one date seat); right twelve
  /// symbol orbs in two rows of six, selected
  /// filled; a right-edge band stays empty for the
  /// guardian watermark figure.
  Widget _zodiacCompact(BuildContext context) {
    // Phone form at every seat (2026-12-19 user ruling:
    // desktop theme card takes the phone layout too):
    // the compact metrics scale by the seat's ratio to
    // the phone seat (395x118), capped by whichever
    // dimension binds, so wide/duo seats fill instead
    // of centring phone-sized content in a big card.
    // Desktop polish (2026-12-20, user: 主题键桌面
    // 显小): on desktop seats the keys size from the
    // seat itself — the info column takes a fixed
    // share and the six key cells divide what is
    // left, so the discs grow with the card instead
    // of stopping at the phone ratio's cap. The
    // phone stack keeps the ratio form exactly.
    final desktopSeat =
        kind == HomeLayoutKind.wide || kind == HomeLayoutKind.duo;
    // Overflow-feel pass: the wide theme card's side
    // padding floors at 48 (was ~39 at the wide
    // seat) so the key grid clears the card rim;
    // duo/phone seats keep the proportional pad.
    final seatPad = kind == HomeLayoutKind.wide
        ? math.max(size.width * 0.034, 48.0)
        : size.width * 0.034;
    final leftW = size.width * 0.27;
    final cell = desktopSeat
        ? math.min(
            (size.width - 2 * seatPad - leftW - 14) / 6,
            (size.height - 36) / 2,
          )
        : 40.0;
    final f = desktopSeat
        ? cell / 40
        : math.min(size.width / 395, size.height / 118).clamp(1.0, 3.0);
    double m(double v) => v * f;
    final locale = Localizations.localeOf(context);
    final def = resolveZodiacTheme(data.activeZodiac);
    final glaze = (locale.languageCode == 'zh' ? def.nameZh : def.nameEn)
        .split('·')
        .last
        .trim();
    final capsuleText = zodiacDateRangeLabel(
      data.activeZodiac,
      locale,
    ).replaceAll(' - ', ' – ');
    final left = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Long locale label shrinks to its floor in
        // the info column on one line — full display,
        // never an overflow, never unbounded
        // scale-down, and never a second line pushing
        // the date capsule toward the card rim at a
        // large text scale (T608).
        SizedBox(
          width: double.infinity,
          child: Row(
            children: [
              Flexible(
                child: ShrinkWrapText(
                  data.zodiacLabel,
                  style: ink.style(
                    m(11),
                    ink.aux,
                    weight: FontWeight.w600,
                    letterSpacing: u(m(2)),
                  ),
                  minFontSize: math.min(ink.fs(m(11)), 12.5 * ink.scale),
                ),
              ),
              SizedBox(width: u(m(8))),
              Flexible(
                child: _fit(
                  '· $glaze',
                  m(11.5),
                  ink.aux,
                  weight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: u(m(4))),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: _fit(
                zodiacGuardianSignName(data.activeZodiac, locale),
                m(26),
                ink.title,
                weight: FontWeight.w600,
                // Long sign names (Sagittarius)
                // show whole in the info column
                // below the shrink floor rather
                // than clipping (audit 2026-12-25).
                minDesign: m(12),
              ),
            ),
            SizedBox(width: u(m(7))),
            CustomPaint(
              size: Size.square(u(m(26) * 1.35)),
              painter: _ZodiacGlyphPainter(
                signId: data.activeZodiac,
                color: palette.valueColor,
              ),
            ),
          ],
        ),
        SizedBox(height: u(m(6))),
        Container(
          key: const Key('t649-zodiac-capsule'),
          padding: EdgeInsets.symmetric(
            horizontal: u(m(11)),
            vertical: u(m(4)),
          ),
          decoration: BoxDecoration(
            color: ink.aux.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(u(999)),
          ),
          child: _fit(
            capsuleText,
            m(12),
            ink.title,
            weight: FontWeight.w600,
            figure: true,
            // Combined24: the date shows whole in
            // the narrow info column — it may reduce
            // below the micro-label floor rather
            // than clip against the orb grid.
            // 2026-12-24 pre-release audit: Russian
            // and Korean date ranges still clipped
            // at the 9 floor on phone widths
            // (71.2 natural vs 67.9 slot at 360);
            // 7.5 keeps every locale whole.
            minDesign: 7.5,
          ),
        ),
      ],
    );
    Widget orbRow(int start) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = start; i < start + 6; i++)
          _orb(
            context,
            i,
            // Wider tap cells around the same discs:
            // key spacing grows, no mis-taps, card
            // height unchanged (2026-12-17). Desktop
            // seats: the disc fills more of its cell
            // (0.80 vs the phone's 0.75).
            cellD: desktopSeat ? cell : m(40),
            selD: desktopSeat ? cell * 0.80 : m(30),
            glyphD: desktopSeat ? cell * 0.77 : m(29),
          ),
      ],
    );
    final row = Row(
      key: const Key('t605-zodiac-card'),
      children: [
        if (desktopSeat)
          SizedBox(
            width: u(leftW),
            child: Align(alignment: Alignment.centerLeft, child: left),
          )
        else
          Expanded(
            child: Align(alignment: Alignment.centerLeft, child: left),
          ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            orbRow(0),
            SizedBox(
              height: u(
                desktopSeat ? (size.height - 2 * cell).clamp(8.0, 28.0) : m(8),
              ),
            ),
            orbRow(6),
          ],
        ),
        // Watermark band: the guardian figure rides
        // the card's right edge, clear of the orbs.
        SizedBox(width: u(desktopSeat ? 14 : m(14))),
      ],
    );
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: u(desktopSeat ? seatPad : m(18)),
      ),
      child: desktopSeat ? Center(child: row) : row,
    );
  }

  /// 2026-12-12 phone vertical theme card: an
  /// elevator-button panel — header (label, active
  /// sign, date capsule), then twelve symbol-only sign buttons
  /// in two columns of six. Each button is its own
  /// tap target; the selected button fills with the
  /// sign's own colour, the rest stay quiet discs
  /// with the glyph in its sign colour. Dates ride
  /// the header capsule (full display), so no
  /// button needs a date line.
  Widget _zodiacElevator(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final capsuleText = zodiacDateRangeLabel(
      data.activeZodiac,
      locale,
    ).replaceAll(' - ', ' – ');
    Widget button(int i) {
      final (id, _) = kZodiacSigns[i];
      final selected = id == data.activeZodiac;
      final color = zodiacSignColor(id, palette.brightness);
      // 2026-12-12 user ruling: symbol only, no sign
      // name text — the name lives in the header and
      // in the semantics label. Circular Apple-style
      // elevator button matching the desktop disc:
      // quiet disc unselected, filled theme colour
      // selected — lightness only, no border or halo.
      return Semantics(
        button: true,
        selected: selected,
        label: zodiacGuardianSignName(id, locale),
        onTap: () => data.onZodiacTap(id),
        child: GestureDetector(
          key: ValueKey('t605-zodiac-disc-$id'),
          behavior: HitTestBehavior.opaque,
          onTap: () => data.onZodiacTap(id),
          child: Center(
            child: Container(
              width: u(34),
              height: u(34),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? color : ink.title.withValues(alpha: 0.05),
              ),
              child: CustomPaint(
                size: Size.square(u(34)),
                painter: _ZodiacGlyphPainter(
                  signId: id,
                  color: selected
                      ? const Color(0xFFFFFFFF)
                      : zodiacGlyphColor(id, palette.brightness),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      key: const Key('t605-zodiac-card'),
      padding: EdgeInsets.fromLTRB(u(12), u(12), u(12), u(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _fit(data.zodiacLabel, 12.5, ink.aux, weight: FontWeight.w600),
          SizedBox(height: u(4)),
          Row(
            children: [
              CustomPaint(
                size: Size.square(u(20)),
                painter: _ZodiacGlyphPainter(
                  signId: data.activeZodiac,
                  color: palette.valueColor,
                ),
              ),
              SizedBox(width: u(5)),
              Expanded(
                child: _fit(
                  zodiacGuardianSignName(data.activeZodiac, locale),
                  16,
                  ink.title,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: u(5)),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              key: const Key('t649-zodiac-capsule'),
              padding: EdgeInsets.symmetric(horizontal: u(9), vertical: u(3)),
              decoration: BoxDecoration(
                color: ink.aux.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(u(999)),
              ),
              child: _fit(
                capsuleText,
                10.5,
                ink.title,
                weight: FontWeight.w600,
                figure: true,
                minDesign: 7.5,
              ),
            ),
          ),
          SizedBox(height: u(10)),
          Expanded(
            child: Column(
              children: [
                for (var r = 0; r < 6; r++) ...[
                  if (r > 0) SizedBox(height: u(6)),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: button(r)),
                        SizedBox(width: u(6)),
                        Expanded(child: button(r + 6)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _zodiac(BuildContext context) {
    // Desktop (wide/duo) takes the phone compact form
    // too (2026-12-19 user ruling), scaled to its seat.
    if (kind == HomeLayoutKind.wide || kind == HomeLayoutKind.duo) {
      return _zodiacCompact(context);
    }
    if (kind != HomeLayoutKind.stack) return _zodiacBand(context);
    if (size.width < 250) return _zodiacElevator(context);
    // Reference form (user ruling 2026-12-17
    // "接这个做", sample approved, bottom nav
    // unchanged): compact full-width theme card —
    // info left, twelve symbols in two rows, the
    // guardian watermark's right-edge band reserved
    // so nothing overlaps it; date only in capsule.
    return _zodiacCompact(context);
  }

  /// Measures [value] in the effective ambient
  /// style at [design] size, in LOGICAL pixels —
  /// the same measuring _FitText paints by.
  /// The subscription name's style: the ladder's
  /// deep sizes sit below the 12.5 micro-label floor
  /// ink.style enforces, so paint (and measure) the
  /// ladder size itself there — otherwise the floor
  /// silently re-inflates a three-line name and the
  /// fixed seat overflows.
  TextStyle _nameStyle(double design) {
    final style = ink.style(design, ink.title, weight: FontWeight.w600);
    if (design * ink.fontScale >= 12.5) return style;
    return style.copyWith(fontSize: design * ink.fontScale * ink.scale);
  }

  ({double width, bool didExceedMaxLines, int lines}) _measure(
    BuildContext context,
    String value,
    double design,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double? maxWidth,
    int? maxLines,
    bool nameStyle = false,
  }) {
    final effective = DefaultTextStyle.of(context).style.merge(
      nameStyle ? _nameStyle(design) : ink.style(design, color, weight: weight),
    );
    final painter = TextPainter(
      text: TextSpan(text: value, style: effective),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: maxLines,
    )..layout(maxWidth: maxWidth ?? double.infinity);
    final result = (
      width: painter.width,
      didExceedMaxLines: painter.didExceedMaxLines,
      lines: painter.computeLineMetrics().length,
    );
    painter.dispose();
    return result;
  }

  /// T605 batch 5 (item 4, the stress spec): the
  /// subscription name's absorption ladder. Returns
  /// (fontSize, lineCount) — the name zone flexes
  /// first, then the size steps down, then the name
  /// wraps INSIDE the card. No ellipsis, no clip,
  /// at any tier: the returned size always fits the
  /// returned line count in [availDesign] width.
  (double, int) _nameLadder(
    BuildContext context,
    double availDesign,
    List<double> sizes,
    int maxLines,
  ) {
    final avail = availDesign * ink.scale;
    for (final size in sizes) {
      final painter = _measure(
        context,
        data.subscriptionName,
        size,
        ink.title,
        weight: FontWeight.w600,
        maxWidth: avail,
        maxLines: maxLines,
        nameStyle: true,
      );
      final lines = painter.lines;
      if (!painter.didExceedMaxLines && lines <= maxLines) {
        return (size, lines);
      }
    }
    final floor = sizes.last;
    final painter = _measure(
      context,
      data.subscriptionName,
      floor,
      ink.title,
      weight: FontWeight.w600,
      maxWidth: avail,
      maxLines: maxLines,
      nameStyle: true,
    );
    // Report overflow honestly as maxLines + 1: the
    // capped line metrics alone never exceed the cap,
    // so the caller's deeper retry (desktop three
    // lines) could never fire and the name clipped.
    return (floor, painter.didExceedMaxLines ? maxLines + 1 : painter.lines);
  }

  String get _ratesText {
    final d = data.downRate;
    final uRate = data.upRate;
    if (d == null || uRate == null) return '';
    return '↓ $d  ↑ $uRate';
  }

  Widget _subscription(BuildContext context) {
    final hasUsage = data.remainingValue != null;
    // The name zone's tier (phone form): tier 1
    // keeps the name and the rates on one row when
    // the name fits beside them at full size;
    // tier 2 gives the name its own full row (the
    // stress ladder) and drops the rates to a meta
    // row under it. The rates keep their speed-test
    // tap in both tiers (their own layer below).
    final availW = size.width - 36;
    // The phone rates seat (tier 1): two label+value
    // rows at the name row's right end — the labels
    // stay rendered content (the speed-test tap
    // target's face), so the seat is measured from
    // them, not from a combined string.
    var ratesW = 0.0;
    if (!desktop && data.downRate != null && data.upRate != null) {
      double rowW(String label, String value) =>
          _measure(context, label, 10, ink.aux).width / ink.scale +
          4 +
          _measure(
                context,
                value,
                12.5,
                ink.title,
                weight: FontWeight.w600,
              ).width /
              ink.scale;
      ratesW =
          math.max(
            rowW(data.downLabel, data.downRate!),
            rowW(data.upLabel, data.upRate!),
          ) +
          6;
    }
    var nameSize = desktop ? 58.0 : 20.0;
    var nameLines = 1;
    var tier2 = false;
    if (desktop) {
      final (sz, ln) = _nameLadder(context, size.width - 212, const [
        58,
        54,
        50,
        46,
        42,
        38,
      ], 2);
      nameSize = sz;
      nameLines = ln;
      if (ln > 2) {
        // Full-display tail: smaller sizes and a
        // fourth line before the name may clip.
        final (sz3, ln3) = _nameLadder(context, size.width - 212, const [
          46,
          42,
          38,
          34,
          30,
        ], 3);
        nameSize = sz3;
        nameLines = ln3;
        if (ln3 > 3) {
          final (sz4, ln4) = _nameLadder(context, size.width - 212, const [
            30,
            27,
            24,
          ], 4);
          nameSize = sz4;
          nameLines = ln4;
        }
      }
      // Combined24: a multi-line desktop name must
      // also fit the seat VERTICALLY. The ladder only
      // prices width, so a two-line name at 58 stood
      // ~340 design units tall in the seat and the
      // column overflowed (long-name bench). Cap
      // the size by line count — smaller type never
      // needs more lines than the ladder priced, so
      // the name still shows whole, never clipped:
      // two lines at 42 and three at 32 keep the
      // column inside the 304 seat (overflow-feel
      // pass) with the usage and rates rows whole.
      if (nameLines == 2 && nameSize > 42) nameSize = 42;
      if (nameLines >= 3 && nameSize > 32) nameSize = 32;
    } else if (_ratesText.isNotEmpty) {
      final nameW =
          _measure(
            context,
            data.subscriptionName,
            20,
            ink.title,
            weight: FontWeight.w600,
          ).width /
          ink.scale;
      if (nameW + 10 + ratesW > availW - 58) {
        tier2 = true;
        final (sz, ln) = _nameLadder(context, availW - 58, const [
          20,
          19,
          18,
          17,
          16,
          15,
        ], 2);
        nameSize = sz;
        nameLines = ln;
        if (ln == 2 && nameSize > 18) nameSize = 18;
      }
    } else {
      final (sz, ln) = _nameLadder(context, availW - 58, const [
        20,
        19,
        18,
        17,
        16,
        15,
      ], 2);
      nameSize = sz;
      nameLines = ln;
      tier2 = ln > 1;
    }
    if (!desktop && nameLines > 2) {
      // Full-display tail (phone): the two-line ladder
      // floor still overflowed — step down and take a
      // third (then fourth) line instead of clipping.
      tier2 = true;
      final (sz3, ln3) = _nameLadder(context, availW - 58, const [
        15,
        14,
        13,
        12.5,
      ], 3);
      nameSize = sz3;
      nameLines = ln3;
      if (ln3 > 3) {
        final (sz4, ln4) = _nameLadder(context, availW - 58, const [
          12.5,
          11.5,
        ], 4);
        nameSize = sz4;
        nameLines = ln4;
      }
    }
    // Name caps are painted sizes too: divide out the
    // ambient text scaler (see _FitText's hard floor).
    final nameScaler = MediaQuery.textScalerOf(context).scale(1);
    if (!desktop && nameLines >= 3) {
      // Three-plus name lines step down so the fixed
      // seat keeps its budget (four lines further).
      final cap = (nameLines >= 4 ? 9.0 : 11.5) / nameScaler;
      if (nameSize > cap) nameSize = cap;
    }
    if (!desktop &&
        size.height <= 152 &&
        nameLines == 2 &&
        nameSize > 13.5 / nameScaler) {
      // 2026-12-12 compact subscription seat (150):
      // a two-line name steps to 15 so header + name
      // + usage + rates fit without overflow at
      // enlarged system text scale.
      nameSize = 13.5 / nameScaler;
    }
    if (!desktop && nameLines == 2 && nameSize > 18 / nameScaler) {
      // Tier-2 vertical budget (item 4): a two-line
      // name at 19-20px plus the meta row plus the
      // usage block overruns the 178-high zone; the
      // ladder steps to 18, where the name still
      // wraps to (at most) the same two lines.
      nameSize = 18 / nameScaler;
    }
    final nameH = nameLines * nameSize * 1.34;
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            button: true,
            label: PrivacyMask.mask(data.subscriptionName),
            onTap: data.onLowerCentre,
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: data.onLowerCentre,
              ),
            ),
          ),
        ),
        if (hasUsage)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: u(desktop ? 190 : 104),
            child: Semantics(
              button: true,
              label: PrivacyMask.mask(data.subscriptionLabel),
              onTap: data.onLowerSelect,
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: data.onLowerSelect,
                ),
              ),
            ),
          ),
        if (desktop)
          Positioned(
            left: 0,
            right: 0,
            top: u(84 + nameH),
            height: u(58),
            child: Semantics(
              button: true,
              label: data.speedTestLabel,
              onTap: data.onSpeedTest,
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: data.onSpeedTest,
                ),
              ),
            ),
          ),
        Positioned.fill(
          child: IgnorePointer(
            child: desktop
                ? _subVisualsDesktop(
                    nameSize: nameSize,
                    nameLines: nameLines,
                    nameH: nameH,
                  )
                : _subVisualsPhone(
                    nameSize: nameSize,
                    nameLines: nameLines,
                    tier2: tier2,
                    nameH: nameH,
                    ratesW: ratesW,
                  ),
          ),
        ),
        // The rates' own tap layer (phone): an empty
        // seat exactly over the rendered label+value
        // rows — the name row's right end in tier 1,
        // the meta row in tier 2 — the speed-test
        // page, as before.
        if (!desktop && _ratesText.isNotEmpty)
          Positioned(
            left: u(18),
            right: u(18),
            bottom: u(2),
            child: A11yTapTarget(
              label: data.speedTestLabel,
              expandHitArea: true,
              minWidth: 0,
              onTap: data.onSpeedTest,
              child: SizedBox(width: u(size.width - 36), height: u(26)),
            ),
          ),
        // 2026-12-15 user: the helm was too small and
        // too close to the edge. Phone seat: 44 button
        // at right 24 / top 6 (header reservation
        // 18 + 58 = 76 = 24 + 44 + 8 gap); desktop:
        // 72 button at right 52 / top 24.
        Positioned(
          right: u(desktop ? 56 : 24),
          top: u(desktop ? 28 : 6),
          child: _updateButton(),
        ),
      ],
    );
  }

  Widget _updateButton() {
    final (c1, _) = palette.moduleInsetGradient;
    // T605 batch 5: the helm button seats at the
    // header row's right end now (it opened the
    // block at its left end before the merge); phone
    // diameter from the body-metrics token.
    final d = desktop ? 72.0 : HomeBodyMetrics.roundButtonPhoneRefresh;
    return A11yTapTarget(
      // Scope-less fixtures never load the delegate;
      // production always has it (same guard as
      // _loadedSwitchWord).
      label: _loadedUpdateLabel(),
      enabled: data.wheelEnabled,
      expandHitArea: true,
      onTap: data.onWheelTap,
      child: Container(
        width: u(d),
        height: u(d),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c1.withValues(alpha: 0.92),
        ),
        child: Center(
          // T565: the helm turns on the T561 held
          // signal — the same minimum-visible hold
          // the node test uses — so a fast refresh
          // still reads as a turn. The wheel fills
          // more of the round button than the old
          // arrow glyph did; the button itself, its
          // seat and its tap behaviour are unchanged.
          child: _NodeTestHold(
            testing: data.wheelUpdating,
            builder: (held) => _HelmWheel(
              spinning: held,
              size: u(desktop ? 54 : 30), // helm glyph fills most of its round button (2026-12-15 enlarged)
              color: data.wheelEnabled
                  ? ink.icon
                  : ink.off.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }

  /// The subscription chain's badge (item 6): the
  /// 'in use' pill on the header row, beside the
  /// header label. Exactly one instance per card.
  Widget _subBadge(String text, double size) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: u(size * 0.55),
        vertical: u(size * 0.28),
      ),
      decoration: BoxDecoration(
        color: palette.valueColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(u(999)),
      ),
      child: _fit(
        text,
        size,
        palette.valueColor,
        weight: FontWeight.w600,
        wrap: true,
      ),
    );
  }

  Widget _subVisualsPhone({
    required double nameSize,
    required int nameLines,
    required bool tier2,
    required double nameH,
    required double ratesW,
  }) {
    // Reference layout (user 2026-12-12, layout only):
    // header / name / remaining-total / usage bar /
    // rates+expiry, then the group and node rows below
    // the divider. Own theme tokens throughout; every
    // readout and tap keeps its existing path.
    final hasUsage = data.remainingValue != null;
    final expiry = data.expiryValue;
    // Compact density seats (piece height under the
    // 150 design seat) trim the fixed spacers so the
    // column never overflows its seat.
    final compact = size.height < 140;
    // Combined24: a two-line subscription name
    // tightens the column like a compact seat —
    // at the 1.4 text-scale clamp the column
    // otherwise overflows its seat by a few pixels.
    // combined52: expiry now seats in the remaining
    // row, which can wrap taller — tighten like a
    // compact seat whenever that row carries expiry.
    final tight = compact || nameLines > 1 || (hasUsage && expiry != null);
    // No usage data (user 2026-12-18): the rates row
    // grows to fill the seat the remaining/bar rows
    // vacated — label over a large value, centred in
    // the free band — instead of a small line stranded
    // at the card's foot under blank space.
    Widget rate(String arrow, String? value, {required bool isDown}) {
      // combined52 (real-device screenshot): the rates
      // read larger still (15 -> 18, arrow 13.5 -> 16)
      // now that expiry seats in the remaining row and
      // this row is theirs alone; the no-usage enlarged
      // form is unchanged.
      // Sample v2 (2026-12-31, phone stack only): the
      // rates grow by the sample's 38 -> 52 ratio —
      // 24 -> 33 with usage, 28 -> 38 without, arrows
      // in proportion; long values still shrink-fit
      // whole, never ellipsised.
      final row = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _fit(
            arrow,
            kind == HomeLayoutKind.stack
                ? (hasUsage ? 27 : 30)
                : (hasUsage ? 16 : 19),
            ink.aux,
            weight: FontWeight.w600,
          ),
          SizedBox(width: u(hasUsage ? 3 : 6)),
          if (value != null)
            Flexible(
              child: _liveFit(
                (live) => isDown ? live.downRate : live.upRate,
                value,
                kind == HomeLayoutKind.stack
                    ? (hasUsage ? 33 : 38)
                    : (hasUsage ? 18 : 24),
                ink.title,
                weight: FontWeight.w600,
                figure: true,
                wrap: true,
              ),
            ),
        ],
      );
      if (hasUsage) return row;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fit(
            isDown ? data.downLabel : data.upLabel,
            11,
            ink.off,
            weight: FontWeight.w500,
            wrap: true,
          ),
          SizedBox(height: u(4)),
          row,
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        u(18),
        u(tight ? 5 : 8),
        u(18),
        u(tight ? 4 : 8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (data.subscriptionLabel.isNotEmpty) ...[
                Flexible(
                  child: _fit(
                    data.subscriptionLabel,
                    11,
                    ink.off,
                    weight: FontWeight.w500,
                    wrap: true,
                  ),
                ),
                SizedBox(width: u(6)),
              ],
              if (data.subscriptionBadge != null) ...[
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: u(8)),
                  child: _fit(
                    '·',
                    12.5,
                    ink.off,
                    weight: FontWeight.w600,
                    wrap: true,
                  ),
                ),
                SizedBox(width: u(6)),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: u(48)),
                  child: _subBadge(data.subscriptionBadge!, 9.5),
                ),
              ],
              const Spacer(),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: u(48)),
                child: _fit(
                  data.updatedLabel,
                  12.5,
                  ink.off,
                  weight: FontWeight.w500,
                  wrap: true,
                ),
              ),
              SizedBox(width: u(5)),
              Flexible(
                child: _liveFit(
                  (live) => live.updatedAgo,
                  data.updatedAgo,
                  11.5,
                  ink.aux,
                  weight: FontWeight.w500,
                  align: TextAlign.end,
                  wrap: true,
                ),
              ),
              // Reserve the refresh wheel's seat
              // (24 inset + 44 button + 8 gap, less the
              // row's own 18 right padding).
              SizedBox(width: u(58)),
            ],
          ),
          SizedBox(height: u(4)),
          Padding(
            // Keep the name clear of the enlarged helm
            // seat; the ladder measures the same width.
            padding: EdgeInsets.only(right: u(58)),
            child: ValueListenableBuilder<bool>(
              valueListenable: PrivacyMask.enabled,
              builder: (_, _, _) => Text(
                PrivacyMask.maskWhole(data.subscriptionName),
                maxLines: nameLines,
                softWrap: true,
                overflow: TextOverflow.clip,
                style: _nameStyle(nameSize),
              ),
            ),
          ),
          SizedBox(height: u((tier2 || nameLines >= 3) ? 3 : (tight ? 6 : 8))),
          // pre2 (mobile stack): the taller seat's air
          // splits above and below the usage rows.
          if (kind == HomeLayoutKind.stack && hasUsage) const Spacer(),
          if (hasUsage) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                if (data.remainingLabel != null) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: u(76)),
                    child: _fit(
                      data.remainingLabel!,
                      12,
                      ink.aux,
                      weight: FontWeight.w500,
                      minDesign: 7.5,
                    ),
                  ),
                  SizedBox(width: u(6)),
                ],
                Flexible(
                  flex: 3,
                  child: _fit(
                    data.remainingValue!,
                    tier2 ? 18 : 20,
                    palette.valueColor,
                    weight: FontWeight.w600,
                    figure: true,
                    wrap: true,
                  ),
                ),
                // combined52: remaining / total / expiry sit
                // compactly in this one row, in that order —
                // no spacer flinging the total to the far
                // edge, expiry no longer stranded in the
                // rates row. Every segment shrink-fits, so
                // long values and large text scales compress
                // instead of overflowing or truncating.
                if (data.totalValue != null) ...[
                  SizedBox(width: u(6)),
                  _fit('/', 12.5, ink.aux, weight: FontWeight.w600),
                  SizedBox(width: u(5)),
                  Flexible(
                    flex: 2,
                    child: _fit(
                      data.totalValue!,
                      12.5,
                      ink.aux,
                      weight: FontWeight.w600,
                      figure: true,
                      wrap: true,
                    ),
                  ),
                  if (data.totalLabel != null) ...[
                    SizedBox(width: u(5)),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: u(56)),
                      child: _fit(
                        data.totalLabel!,
                        12.5,
                        ink.aux,
                        weight: FontWeight.w600,
                        minDesign: 7.5,
                      ),
                    ),
                  ],
                ],
                if (expiry != null) ...[
                  SizedBox(width: u(10)),
                  if (data.expiryLabel != null) ...[
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: u(56)),
                      child: _fit(
                        data.expiryLabel!,
                        12.5,
                        ink.aux,
                        weight: FontWeight.w600,
                        minDesign: 7.5,
                      ),
                    ),
                    SizedBox(width: u(4)),
                  ],
                  Flexible(
                    flex: 2,
                    child: _fit(
                      expiry,
                      12.5,
                      ink.aux,
                      weight: FontWeight.w600,
                      figure: true,
                      wrap: true,
                      minDesign: 7.5,
                    ),
                  ),
                ],
              ],
            ),
            if (data.usageRemainingFraction != null) ...[
              SizedBox(height: u(tight ? 4 : 7)),
              Row(
                children: [
                  Expanded(child: _usageBar(height: 8)),
                  if (data.remainingPctText != null) ...[
                    SizedBox(width: u(10)),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: u(96)),
                      child: _fit(
                        data.remainingPctText!,
                        11,
                        ink.aux,
                        weight: FontWeight.w600,
                        figure: true,
                        wrap: true,
                      ),
                    ),
                  ],
                ],
              ),
            ],
            SizedBox(height: u(tight ? 4 : 8)),
          ],
          const Spacer(),
          // Rates own this row (combined52); expiry seats
          // here only when there is no usage row above to
          // carry it. Long values shrink-to-fit instead
          // of overflowing the card on narrow tiers.
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(flex: 3, child: rate('↓', data.downRate, isDown: true)),
              SizedBox(width: u(hasUsage ? 16 : 28)),
              Flexible(flex: 3, child: rate('↑', data.upRate, isDown: false)),
              const Spacer(),
              if (!hasUsage && expiry != null) ...[
                if (data.expiryLabel != null) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: u(48)),
                    child: _fit(
                      data.expiryLabel!,
                      11.5,
                      ink.aux,
                      weight: FontWeight.w600,
                      wrap: true,
                    ),
                  ),
                  SizedBox(width: u(4)),
                ],
                Flexible(
                  flex: 2,
                  child: _fit(
                    expiry,
                    11.5,
                    ink.aux,
                    weight: FontWeight.w600,
                    figure: true,
                    align: TextAlign.end,
                    wrap: true,
                    // Combined24: at the 1.4 text-scale
                    // clamp the date's flex seat is
                    // narrower than the micro-label
                    // floor allows it to shrink to, and
                    // the date clipped; it may reduce
                    // further rather than lose digits.
                    minDesign: 7.5,
                  ),
                ),
              ],
            ],
          ),
          // No usage: a matching spacer below centres
          // the enlarged rates in the free band.
          if (!hasUsage) const Spacer(),
        ],
      ),
    );
  }

  /// T649: the subscription usage bar — a rounded
  /// track with the remaining fraction filled in
  /// the theme accent. Static (no animation): the
  /// fill is the reading, not a progress effect.
  Widget _usageBar({required double height}) {
    final fraction = (data.usageRemainingFraction ?? 0).clamp(0.0, 1.0);
    return Container(
      key: const Key('t649-usage-bar'),
      width: double.infinity,
      height: u(height),
      decoration: BoxDecoration(
        color: ink.title.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(u(999)),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: fraction,
        child: Container(
          decoration: BoxDecoration(
            color: palette.valueColor,
            borderRadius: BorderRadius.circular(u(999)),
          ),
        ),
      ),
    );
  }

  Widget _subVisualsDesktop({
    required double nameSize,
    required int nameLines,
    required double nameH,
  }) {
    // Reference layout at desktop scale (layout only):
    // header / name / remaining-total / usage bar /
    // rates+expiry; group and node rows close the card.
    final hasUsage = data.remainingValue != null;
    final expiry = data.expiryValue;
    // No usage data: enlarged labelled rates fill the
    // vacated seat (same ruling as the phone form).
    Widget rate(String arrow, String? value, {required bool isDown}) {
      // combined52: same enlargement as the phone form
      // (40 -> 44, arrow 37 -> 42) now that expiry seats
      // in the remaining row; no-usage form unchanged.
      final row = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          _fit(arrow, hasUsage ? 42 : 44, ink.aux, weight: FontWeight.w600),
          SizedBox(width: u(hasUsage ? 10 : 14)),
          if (value != null)
            Flexible(
              child: _liveFit(
                (live) => isDown ? live.downRate : live.upRate,
                value,
                hasUsage ? 44 : 58,
                ink.title,
                weight: FontWeight.w600,
                figure: true,
                wrap: true,
              ),
            ),
        ],
      );
      if (hasUsage) return row;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fit(
            isDown ? data.downLabel : data.upLabel,
            28,
            ink.off,
            weight: FontWeight.w500,
            wrap: true,
          ),
          SizedBox(height: u(8)),
          row,
        ],
      );
    }

    // Overflow-feel pass (2026-12-25): the wide
    // cards' one 56 content padding, with real air
    // above the header and under the rates row; the
    // 304 seat pays for it from the Spacer pool and
    // a two-unit trim on the remaining / rates
    // figures (52 -> 50, 42 -> 40), never from
    // clipping a line.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        u(56),
        u(nameLines > 1 ? 3 : 10),
        u(56),
        u(nameLines > 1 ? 2 : 6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (data.subscriptionLabel.isNotEmpty) ...[
                Flexible(
                  child: _fit(
                    data.subscriptionLabel,
                    28,
                    ink.off,
                    weight: FontWeight.w500,
                    wrap: true,
                  ),
                ),
                SizedBox(width: u(14)),
              ],
              if (data.subscriptionBadge != null) ...[
                _fit('·', 28, ink.off, weight: FontWeight.w600),
                SizedBox(width: u(14)),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: u(160)),
                  child: _subBadge(data.subscriptionBadge!, 24),
                ),
              ],
              const Spacer(),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: u(160)),
                child: _fit(
                  data.updatedLabel,
                  27,
                  ink.off,
                  weight: FontWeight.w500,
                  wrap: true,
                ),
              ),
              SizedBox(width: u(12)),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _liveFit(
                    (live) => live.updatedAgo,
                    data.updatedAgo,
                    30,
                    ink.aux,
                    weight: FontWeight.w500,
                    align: TextAlign.end,
                    wrap: true,
                  ),
                ),
              ),
              SizedBox(width: u(96)),
            ],
          ),
          SizedBox(height: u(2)),
          Padding(
            padding: EdgeInsets.only(right: u(100)),
            child: ValueListenableBuilder<bool>(
              valueListenable: PrivacyMask.enabled,
              builder: (_, _, _) => Text(
                PrivacyMask.maskWhole(data.subscriptionName),
                maxLines: nameLines,
                softWrap: true,
                overflow: TextOverflow.clip,
                style: _nameStyle(nameSize),
              ),
            ),
          ),
          SizedBox(height: u((nameLines > 1 || data.fontScale > 1.05) ? 3 : 4)),
          if (hasUsage) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                if (data.remainingLabel != null) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: u(160)),
                    child: _fit(
                      data.remainingLabel!,
                      32,
                      ink.aux,
                      weight: FontWeight.w500,
                      wrap: true,
                    ),
                  ),
                  SizedBox(width: u(16)),
                ],
                Flexible(
                  child: _fit(
                    data.remainingValue!,
                    50,
                    palette.valueColor,
                    weight: FontWeight.w600,
                    figure: true,
                    wrap: true,
                  ),
                ),
                // combined52: remaining / total / expiry
                // compact in one row, same as the phone
                // card; every segment shrink-fits.
                if (data.totalValue != null) ...[
                  SizedBox(width: u(16)),
                  _fit('/', 34, ink.aux, weight: FontWeight.w600),
                  SizedBox(width: u(12)),
                  Flexible(
                    child: _fit(
                      data.totalValue!,
                      34,
                      ink.aux,
                      weight: FontWeight.w600,
                      figure: true,
                      wrap: true,
                    ),
                  ),
                  if (data.totalLabel != null) ...[
                    SizedBox(width: u(12)),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: u(120)),
                      child: _fit(
                        data.totalLabel!,
                        34,
                        ink.aux,
                        weight: FontWeight.w600,
                        wrap: true,
                      ),
                    ),
                  ],
                ],
                if (expiry != null) ...[
                  SizedBox(width: u(28)),
                  if (data.expiryLabel != null) ...[
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: u(120)),
                      child: _fit(
                        data.expiryLabel!,
                        34,
                        ink.aux,
                        weight: FontWeight.w600,
                        wrap: true,
                      ),
                    ),
                    SizedBox(width: u(10)),
                  ],
                  Flexible(
                    child: _fit(
                      expiry,
                      34,
                      ink.aux,
                      weight: FontWeight.w600,
                      figure: true,
                      wrap: true,
                    ),
                  ),
                ],
              ],
            ),
            if (data.usageRemainingFraction != null) ...[
              SizedBox(
                height: u((nameLines > 1 || data.fontScale > 1.05) ? 1 : 3),
              ),
              // Desktop polish (2026-12-20): the
              // remaining percentage seats beside the
              // bar, the phone card's arrangement,
              // instead of the bar running bare.
              Row(
                children: [
                  Expanded(child: _usageBar(height: 13)),
                  if (data.remainingPctText != null) ...[
                    SizedBox(width: u(24)),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: u(240)),
                      child: _fit(
                        data.remainingPctText!,
                        28,
                        ink.aux,
                        weight: FontWeight.w600,
                        figure: true,
                        align: TextAlign.end,
                        wrap: true,
                      ),
                    ),
                  ],
                ],
              ),
            ],
            SizedBox(
              height: u((nameLines > 1 || data.fontScale > 1.05) ? 1 : 3),
            ),
          ],
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(flex: 3, child: rate('↓', data.downRate, isDown: true)),
              SizedBox(width: u(hasUsage ? 48 : 72)),
              Flexible(flex: 3, child: rate('↑', data.upRate, isDown: false)),
              const Spacer(),
              if (!hasUsage && expiry != null) ...[
                if (data.expiryLabel != null) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: u(120)),
                    child: _fit(
                      data.expiryLabel!,
                      32,
                      ink.aux,
                      weight: FontWeight.w600,
                      wrap: true,
                    ),
                  ),
                  SizedBox(width: u(10)),
                ],
                Flexible(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _fit(
                      expiry,
                      32,
                      ink.aux,
                      weight: FontWeight.w600,
                      figure: true,
                      align: TextAlign.end,
                      wrap: true,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (!hasUsage) const Spacer(),
        ],
      ),
    );
  }
}

/// The dashboard's in-page watermark seat. Combined46:
/// the shared [ZodiacGuardianWatermark] watercolor,
/// top-right aligned; production pages seat it through
/// the shell overlay under the modules, this strip keeps
/// the same composition for in-page benches.
class HomeWatermarkStrip extends StatelessWidget {
  final String themeId;

  const HomeWatermarkStrip({super.key, required this.themeId});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final seatHeight = watermarkStripHeightFor(
      media.size.width,
      textScaler: media.textScaler.scale(1),
      themeId: themeId,
    );
    if (zodiacGuardianForTheme(themeId) == null) {
      return SizedBox(height: seatHeight);
    }
    return SizedBox(
      key: const Key('home-watermark-strip'),
      height: seatHeight,
      child: OverflowBox(
        alignment: Alignment.topRight,
        minWidth: 0,
        minHeight: 0,
        maxWidth: watermarkArtWidth(media.size.width),
        maxHeight: watermarkArtHeight(media.size.width),
        child: ZodiacGuardianWatermark(themeId: themeId),
      ),
    );
  }
}

/// The start button's runtime format, kept byte-identical
/// so the hero and the button always read the same uptime
/// (carried over from the orbit hero unchanged).
String _formatRunTime(int? timeStamp) {
  if (timeStamp == null) return '00:00:00';
  final diff = timeStamp / 1000;
  int inHours = (diff / 3600).floor();
  int inMinutes = (diff / 60 % 60).floor();
  int inSeconds = (diff % 60).floor();
  if (inHours > 999) {
    inHours = 999;
    inMinutes = 59;
    inSeconds = 59;
  }
  final hourStr = inHours < 100
      ? inHours.toString().padLeft(2, '0')
      : inHours.toString().padLeft(3, '0');
  return '$hourStr:${inMinutes.toString().padLeft(2, '0')}:${inSeconds.toString().padLeft(2, '0')}';
}

/// The intranet address's face (the user's twice-stated
/// privacy rule, reconfirmed 2026-12-10): the first six
/// characters and an ellipsis — '192.16…' — never the
/// full address. This half-display is the design law's
/// sole intentional truncation exception.
@visibleForTesting
String maskIntranetIp(String ip) =>
    ip.length > 6 ? '${ip.substring(0, 6)}…' : ip;

/// The subscription expiry line, exactly as the
/// satellite composed it.
String _blockExpiryText(ProfileUsage usage) {
  final at = usage.expireAt;
  if (at == null) return appLocalizations.infiniteTime;
  final date = at.show;
  if (usage.isExpired) return '$date (${appLocalizations.expired})';
  return date;
}

/// T538: the node line body's tap — the current exit
/// IP's full detail, in the same dialog the toolbox
/// IP lookup opens (the subscription block's long
/// press has opened it from this page all along).
/// The data object is the detection state's current
/// exit IP, which follows the outbound node whenever
/// the subscription or the group selection changes.
///
/// With no exit IP on hand — core stopped, or the
/// first detection still in flight — there is
/// nothing truthful to show, so the tap never opens
/// an empty page: it says so, and when the core is
/// running it also kicks a fresh detection.
void showCurrentExitIpInfo(BuildContext context, {required bool coreRunning}) {
  final rawIpInfo = detectionState.rawIpInfo;
  if (rawIpInfo != null) {
    showIpDetailDialog(
      context,
      rawIpInfo.ip,
      preloaded: rawIpInfo,
      showRisk: detectionState.riskyIp.value == rawIpInfo.ip,
      detectionActions: true,
    );
    return;
  }
  if (coreRunning) {
    detectionState.manualRefresh();
  }
  context.showSnackBar(
    coreRunning ? appLocalizations.checking : appLocalizations.checkFailed,
  );
}

/// T528 (production): the block home wired to the
/// live providers, heading the dashboard in place
/// of the ribbon hero. Nothing here owns business
/// logic: every readout and tap runs the exact
/// provider path the ribbon hero (and the orbit
/// hero / start button / satellite before it) used
/// — the panel is a relocation of the dashboard's
/// existing capabilities into the new blocks, never
/// a second implementation of them.
///
/// Tap division (the v8 sample contract): hero
/// block — start/stop, long-press restarts the
/// core; the two switch blocks toggle their
/// providers directly (long-press opens their
/// settings sheets); mode / toolbox / unlock blocks
/// — their pages; node-selection block — the group
/// sheet (long-press: the IP detail dialog or
/// re-detect); intranet block — its detail sheet;
/// the three small statistics — connections sheet /
/// traffic stats page / memory dialog; node line —
/// the round button at the right end tests the
/// current node's delay (the node following the
/// current subscription's main group), the rest of
/// the row opens the current exit IP's detail
/// (T538); subscription block — centre, name and the
/// usage row open the profile picker sheet
/// (2026-12-21 ruling; its title-row exit reaches
/// the profiles page), the rates to the speed-test
/// page, the
/// round refresh button at the block's left end
/// refreshes the current subscription; the twelve
/// zodiac chips write the zodiac theme id to the
/// same theme setting the theme page writes,
/// re-theming the whole app and its watermark.
class BlockHomeHero extends ConsumerStatefulWidget {
  /// The exact height the caller can give the panel
  /// (combined12 tail, 2026-12-21): the dashboard's
  /// own bounded viewport minus its scroll padding,
  /// the grid below and a bottom breathing room.
  /// When set, the fit solver prices THIS budget —
  /// never a media-size reconstruction. The old
  /// reconstruction (window height − toolbar − dock
  /// reserve − 16) missed the desktop window header
  /// (40) and the scroll view's top padding, so a
  /// maximised wide window priced the panel ~40dp
  /// taller than the viewport and the trend/theme
  /// row's lower half sat below the fold. Null keeps
  /// the legacy reconstruction (phone capsule shell,
  /// where the overlay reserve is not in the layout
  /// flow and the verified account stands).
  final double? heightBudget;

  const BlockHomeHero({super.key, this.heightBudget});

  @override
  ConsumerState<BlockHomeHero> createState() => _BlockHomeHeroState();
}

class _BlockHomeHeroState extends ConsumerState<BlockHomeHero> {
  // The start button's exact interaction state pattern:
  // presses are locked while a toggle is in flight and
  // the core shows the optimistic state until the real
  // provider lands (from _OrbitCoreState, unchanged).
  bool _isDisabled = false;
  bool? _optimisticStart;

  // The power well's failure flash: raised only when
  // a start/stop/restart really did not land, held
  // briefly so the shake reads, then released.
  bool _powerFailed = false;
  Timer? _powerFailTimer;

  void _flashPowerFailed() {
    if (!mounted) return;
    _powerFailTimer?.cancel();
    setState(() => _powerFailed = true);
    _powerFailTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _powerFailed = false);
    });
  }

  // The stats poll's last readings live in statics, so
  // a remount never resets the face to 0 / '—' until
  // the next tick lands (from _ArcStatsItemState).
  static int _lastConnections = 0;
  static int _lastTcp = 0;
  static int _lastUdp = 0;
  static TrafficValue? _lastMemory;
  int _connections = _lastConnections;
  TrafficValue? _memory = _lastMemory;
  bool _pollingStats = false;
  Timer? _initTimer;

  // Batch D: the live readings channel. The 1 s tick
  // and the 2 s poll write here — and only when a
  // painted value actually changed — so the panel's
  // duration / rates / updated-ago / connection /
  // memory slots rebuild alone. Before this, both
  // clocks called setState on the whole hero (and
  // the build watched the millisecond run-time
  // provider), rebuilding every block every second.
  final _live = ValueNotifier<BlockHomeLiveValues>((
    durationText: null,
    downRate: '',
    upRate: '',
    updatedAgo: '',
    connectionsValue: '$_lastConnections',
    connectionsFootnote: 'TCP $_lastTcp · UDP $_lastUdp',
    memoryValue: _lastMemory?.show ?? '—',
  ));

  void _publishLive(BlockHomeLiveValues next) {
    if (_live.value != next) _live.value = next;
  }

  // The memory dialog's average and trend, sampled
  // on the same rule the orbit hero's stats item
  // used: one sample per 2 s tick, a 10-minute
  // average window, 30 points of trend. Static, like
  // the values above.
  static final List<(DateTime, int)> _memorySamples = [];
  static final List<double> _memoryHistory = [];
  static const _averageWindow = Duration(minutes: 10);

  static void _recordMemorySample(int value) {
    final now = DateTime.now();
    _memorySamples
      ..add((now, value))
      ..removeWhere((sample) => now.difference(sample.$1) > _averageWindow);
    pushDashboardSample(_memoryHistory, value.toDouble(), max: 30);
  }

  int get _memoryAverage {
    final now = DateTime.now();
    final recent = [
      for (final (time, value) in _memorySamples)
        if (now.difference(time) <= _averageWindow) value,
    ];
    if (recent.isEmpty) return _memory?.value ?? 0;
    return recent.reduce((a, b) => a + b) ~/ recent.length;
  }

  /// The memory readout's dialog: current value, the
  /// 10-minute average, the trend line, and the
  /// core-status entry — the orbit hero's dialog
  /// verbatim in content.
  void _showMemoryInfoDialog(BuildContext context) {
    globalState.showCommonDialog<void>(
      child: CommonDialog(
        title: appLocalizations.memoryInfo,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
              showCoreStatusDialog(context);
            },
            child: Text(appLocalizations.coreStatus),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Text(appLocalizations.confirm),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _memory?.show ?? '—',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              appLocalizations.dashboardAverage(
                TrafficValue(value: _memoryAverage).show,
              ),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (_memoryHistory.length > 1) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: DashboardTrendLine(values: _memoryHistory),
              ),
            ],
            const SizedBox(height: 8),
            Text(appLocalizations.memoryInfoDesc),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Seed the live channel from the providers so the
    // first frame paints the real duration / rates,
    // not the channel's empty defaults (batch D).
    final runTime = ref.read(runTimeProvider);
    final selector = ref.read(startButtonSelectorStateProvider);
    final isSmartStopped = ref.read(isSmartStoppedProvider);
    final busy = !selector.isInit || ref.read(isRestartingCoreProvider);
    final displayStart = !isSmartStopped && runTime != null;
    final traffics = ref.read(trafficsProvider).list;
    final traffic = traffics.isEmpty ? Traffic() : traffics.last;
    final profile = ref.read(currentProfileProvider);
    final current = _live.value;
    _publishLive((
      durationText: displayStart && !busy ? _formatRunTime(runTime) : null,
      downRate: '${traffic.down.show}/s',
      upRate: '${traffic.up.show}/s',
      updatedAgo: profile?.displayUpdateDate?.lastUpdateTimeDesc ?? '',
      connectionsValue: current.connectionsValue,
      connectionsFootnote: current.connectionsFootnote,
      memoryValue: current.memoryValue,
    ));
    dashboardRefreshManager.tick2s.addListener(_pollStats);
    dashboardRefreshManager.tick1s.addListener(_onSecondTick);
    detectionState.state.addListener(_onDetectionChanged);
    _initTimer = Timer(const Duration(milliseconds: 1000), _pollStats);
  }

  @override
  void dispose() {
    _initTimer?.cancel();
    _powerFailTimer?.cancel();
    dashboardRefreshManager.tick2s.removeListener(_pollStats);
    dashboardRefreshManager.tick1s.removeListener(_onSecondTick);
    detectionState.state.removeListener(_onDetectionChanged);
    _live.dispose();
    super.dispose();
  }

  void _onSecondTick() {
    // The painted run time and the live rates advance
    // on the same 1 s tick the start button's readout
    // and the satellite's speed arc used — published
    // to the live channel, never a whole-hero
    // setState (batch D). The gate is the old one:
    // nothing advances while the core is stopped.
    if (!mounted) return;
    final runTime = ref.read(runTimeProvider);
    if (runTime == null) return;
    final selector = ref.read(startButtonSelectorStateProvider);
    final isSmartStopped = ref.read(isSmartStoppedProvider);
    final busy =
        !selector.isInit || ref.read(isRestartingCoreProvider) || _isDisabled;
    final displayStart = isSmartStopped ? false : (_optimisticStart ?? true);
    final traffics = ref.read(trafficsProvider).list;
    final traffic = traffics.isEmpty ? Traffic() : traffics.last;
    final profile = ref.read(currentProfileProvider);
    final current = _live.value;
    _publishLive((
      durationText: displayStart && !busy ? _formatRunTime(runTime) : null,
      downRate: '${traffic.down.show}/s',
      upRate: '${traffic.up.show}/s',
      updatedAgo: profile?.displayUpdateDate?.lastUpdateTimeDesc ?? '',
      connectionsValue: current.connectionsValue,
      connectionsFootnote: current.connectionsFootnote,
      memoryValue: current.memoryValue,
    ));
  }

  void _onDetectionChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pollStats() async {
    if (!mounted || _pollingStats) return;
    _pollingStats = true;
    try {
      final summary = await clashCore.getConnectionsSummary();
      final memoryValue = await clashCore.getMemory();
      if (mounted) {
        // Batch D: record every sample (the memory
        // dialog's average / trend ride this clock),
        // but publish to the live channel only when a
        // painted value changed — an unchanged poll
        // rebuilds nothing.
        _connections = _lastConnections = summary.total;
        _lastTcp = summary.tcp;
        _lastUdp = summary.udp;
        if (memoryValue > 0) {
          _memory = _lastMemory = TrafficValue(value: memoryValue);
          _recordMemorySample(memoryValue);
        }
        final current = _live.value;
        _publishLive((
          durationText: current.durationText,
          downRate: current.downRate,
          upRate: current.upRate,
          updatedAgo: current.updatedAgo,
          connectionsValue: '$_connections',
          connectionsFootnote: 'TCP $_lastTcp · UDP $_lastUdp',
          memoryValue: _memory?.show ?? '—',
        ));
      }
    } catch (_) {
      // Keep the last values, exactly as the band did.
    } finally {
      _pollingStats = false;
    }
  }

  void _handleStart() async {
    if (_isDisabled) return;
    final newState =
        ref.read(isSmartStoppedProvider) || ref.read(runTimeProvider) == null;
    setState(() {
      _isDisabled = true;
      _optimisticStart = newState;
    });
    try {
      final reached = await globalState.appController.updateStatus(newState);
      // Semantic haptics (research item 19) — a connect
      // that landed earns the success tap, a stop the plain
      // toggle tap. T647 M7: a start that silently aborted
      // (no profile, setup failure) earns the error tap; the
      // reason itself is notified by the controller.
      if (!reached) {
        AppHaptics.error();
        _flashPowerFailed();
      } else if (newState) {
        AppHaptics.success();
      } else {
        AppHaptics.toggle();
      }
    } catch (e) {
      AppHaptics.error();
      _flashPowerFailed();
      commonPrint.error('updateStatus failed: $e');
      globalState.showNotifier(serviceToggleFailureNotice(e));
    } finally {
      if (mounted) {
        setState(() {
          _isDisabled = false;
          _optimisticStart = null;
        });
      }
    }
  }

  Future<void> _handleLongPress() async {
    final isStart = ref.read(runTimeProvider) != null;
    if (!isStart) return;
    final result = await globalState.showMessage(
      title: appLocalizations.restartCoreTitle,
      message: TextSpan(text: appLocalizations.restartCoreDesc),
    );
    if (result == true) {
      try {
        await globalState.appController.restartCore();
        globalState.showNotifier(appLocalizations.success);
      } on Object catch (_) {
        // restartCore already notified the failure; the success
        // toast above must not follow it (T647 M7).
        AppHaptics.error();
        _flashPowerFailed();
      }
    }
  }

  void _handleShowAddProfile() {
    showExtend(
      context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          body: AddProfileView(context: context),
          title: appLocalizations.add,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    final selector = ref.watch(startButtonSelectorStateProvider);
    final isSmartStopped = ref.watch(isSmartStoppedProvider);
    final isRestarting = ref.watch(isRestartingCoreProvider);
    // Batch D: watch only whether the core is running.
    // The provider's value is the elapsed milliseconds
    // and changes every second; watching it rebuilt
    // the whole hero on every tick. The duration
    // figure itself rides the live channel.
    final isStart = ref.watch(runTimeProvider.select((value) => value != null));
    final runTime = ref.read(runTimeProvider);
    final displayStart = isSmartStopped ? false : (_optimisticStart ?? isStart);
    final canPress = selector.isInit && selector.hasProfile && !_isDisabled;
    final hasNoProfile =
        selector.isInit &&
        !selector.hasProfile &&
        !_isDisabled &&
        !isSmartStopped;
    final busy = !selector.isInit || isRestarting || _isDisabled;

    final statusValue = isSmartStopped
        ? l10n.coreSuspended
        : busy
        ? ''
        : hasNoProfile
        ? l10n.checkOrAddProfile
        : !displayStart
        ? l10n.serviceReady
        : l10n.coreConnected;

    // --- Connection group ---
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final groupName = ref.watch(currentMainGroupNameProvider);
    final detection = detectionState.state.value;
    var groupLocation = '';
    if (groupName != null) {
      final ipInfo = detection.ipInfo;
      groupLocation = mode == Mode.direct || ipInfo == null
          ? ''
          : [
              ipInfo.country,
              if (ipInfo.city != ipInfo.country) ipInfo.city,
            ].where((item) => item?.isNotEmpty ?? false).join(' · ');
    }
    String nodeName;
    String? nodeDelay;
    var nodeTesting = false;
    if (mode == Mode.direct) {
      nodeName = l10n.direct;
      nodeDelay = null;
    } else if (groupName == null) {
      nodeName = '';
      nodeDelay = null;
    } else {
      final rawName = ref.watch(
        getProxyCardStateProvider(groupName).select((s) => s.proxyName),
      );
      final delay = ref.watch(getDelayProvider(proxyName: groupName));
      nodeName = collapseRepeatedLeadingFlag(rawName);
      nodeDelay = delay != null && delay > 0 ? '$delay ms' : null;
      // The delay store's in-flight placeholder (value
      // 0 is written when a probe starts, the reading
      // when it lands — the proxy cards read the same
      // signal): the node line's button animates on it.
      nodeTesting = delay == 0;
      if (!nodeTesting) {
        // T571: a completed refresh arms its linked test
        // (T552) before the debounced apply lands, and the
        // probe fires the moment the apply completes — its
        // own placeholder takes over from there. Counting
        // the armed window as testing keeps the line's
        // state truthful throughout: the button never sits
        // idle between the refresh finishing and its linked
        // test running, which read as the test button not
        // keeping up with the refresh.
        final armedProfileId = ref.watch(linkedDelayTestArmProvider);
        nodeTesting =
            armedProfileId != null &&
            armedProfileId == ref.watch(currentProfileIdProvider) &&
            isStart;
      }
    }

    // 版面设置 (the block-era settings set): opacity,
    // module gap, font scale, label colour and the
    // custom background, read live so the settings
    // sheet's changes land on the blocks the moment
    // they move. The retired track width is not
    // read — the blocks have no track.
    final homeOpacity = ref.watch(
      appSettingProvider.select((s) => s.homeLayoutOpacity),
    );
    final homeGapScale = ref.watch(
      appSettingProvider.select((s) => s.homeModuleGap),
    );
    final homeFontScale = ref.watch(
      appSettingProvider.select((s) => s.homeFontScale),
    );
    final homeLabelColorId = ref.watch(
      appSettingProvider.select((s) => s.homeLabelColorId),
    );
    final homeBackgroundName = ref.watch(
      appSettingProvider.select((s) => s.homeBackgroundName),
    );
    final watermarkOn = ref.watch(
      appSettingProvider.select((s) => s.dashboardWatermark),
    );

    final isAndroid = system.isAndroid;
    final tunOn = isAndroid
        ? ref.watch(vpnSettingProvider.select((s) => s.enable))
        : ref.watch(patchClashConfigProvider.select((s) => s.tun.enable));
    final sysProxyOn = isAndroid
        ? ref.watch(vpnSettingProvider.select((s) => s.systemProxy))
        : ref.watch(networkSettingProvider.select((s) => s.systemProxy));

    final todayTraffic = ref.watch(todayTrafficProvider).value;
    final network = ref.watch(localNetworkProvider);
    final intranet = network == null
        ? '…'
        : network.ip.isEmpty
        ? l10n.noNetwork
        : maskIntranetIp(network.ip);

    // --- Subscription group ---
    final profile = ref.watch(currentProfileProvider);
    final usage = profile == null ? null : ProfileUsage.of(profile);
    final traffics = ref.read(trafficsProvider).list;
    final traffic = traffics.isEmpty ? Traffic() : traffics.last;
    final canRefresh =
        profile != null &&
        !profile.isUpdating &&
        !(profile.type == ProfileType.file &&
            profile.providerSubscriptions.isEmpty);
    final double? usageRatio = (usage == null || usage.unlimited)
        ? null
        : usage.ratio;
    final usagePct = usageRatio != null
        ? (usageRatio * 100).toStringAsFixed(1)
        : null;
    final remainingPct = usageRatio != null
        ? ((1 - usageRatio) * 100).toStringAsFixed(1)
        : null;
    final remainingBytes = usage?.remaining;

    final data = BlockHomeData(
      liveValues: _live,
      statusLabel: l10n.homeStatusLabel,
      statusValue: statusValue,
      statusLit: displayStart && !busy,
      powerState: _powerFailed
          ? PowerButtonState.failed
          : busy
          ? (_optimisticStart == false
                ? PowerButtonState.stopping
                : PowerButtonState.starting)
          : displayStart
          ? PowerButtonState.connected
          : PowerButtonState.idle,
      durationLabel: l10n.homeDurationLabel,
      durationText: displayStart && !busy ? _formatRunTime(runTime) : null,
      powerHint: l10n.homePowerHint,
      // 2026-12-12 (user ruling): the row's left
      // label names the control （运行模式）, not the
      // current mode — the selected segment already
      // says which mode is running.
      modeLabel: l10n.homeModeLabel,
      tunLabel: l10n.tun,
      tunCompactLabel: 'VPN',
      tunOn: tunOn,
      sysProxyLabel: l10n.systemProxy,
      sysProxyOn: sysProxyOn,
      unlockLabel: l10n.mediaUnlock,
      toolboxLabel: l10n.toolbox,
      groupLabel: l10n.homeGroupLabel,
      groupName: groupName ?? '',
      groupLocation: groupLocation,
      intranetLabel: l10n.intranetIP,
      intranetValue: intranet,
      connectionsLabel: l10n.connection,
      connectionsValue: '$_connections',
      todayTrafficLabel: l10n.todayTraffic,
      todayTrafficValue: todayTraffic == null
          ? '—'
          : TrafficValue(value: todayTraffic.total).show,
      // T649: the tiles' footnotes, wired in
      // production (only the connections footnote
      // rode before): the traffic split, the core
      // memory note and the half-masked note, as
      // the approved sample seats them.
      trafficFootnote: todayTraffic == null
          ? ''
          : '↓${TrafficValue(value: todayTraffic.down).show} '
                '↑${TrafficValue(value: todayTraffic.up).show}',
      memoryFootnote: l10n.homeMemoryFootnote,
      intranetFootnote: l10n.homeIntranetFootnote,
      memoryLabel: l10n.memoryInfo,
      memoryValue: _memory?.show ?? '—',
      nodeName: nodeName,
      nodeDelay: nodeDelay,
      speedTestLabel: l10n.currentNode,
      nodeTesting: nodeTesting,
      testingLabel: l10n.globalDelayTesting,
      zodiacLabel: l10n.homeZodiacLabel,
      activeZodiac: ref.watch(
        themeSettingProvider.select((s) => s.zodiacTheme),
      ),
      onZodiacTap: (id) {
        ref
            .read(themeSettingProvider.notifier)
            .updateState((state) => state.copyWith(zodiacTheme: id));
      },
      subscriptionLabel: l10n.homeSubscriptionLabel,
      subscriptionBadge: profile == null ? null : l10n.inUse,
      modeSegments: [for (final m in Mode.values) Intl.message(m.name)],
      modeIndex: Mode.values.indexOf(mode),
      connectionsFootnote: 'TCP $_lastTcp · UDP $_lastUdp',
      subscriptionName: profile == null
          ? l10n.profile
          : profile.displayLabelOr(l10n.profile),
      updatedLabel: l10n.updateTime,
      updatedAgo: profile?.displayUpdateDate?.lastUpdateTimeDesc ?? '',
      remainingLabel: remainingBytes != null ? l10n.usageRemainingLabel : null,
      remainingValue: remainingBytes != null
          ? TrafficValue(value: remainingBytes).show
          : null,
      totalLabel: usage != null ? l10n.usageTotalLabel : null,
      totalValue: usage?.totalText,
      expiryLabel: usage != null ? l10n.usageExpiryLabel : null,
      expiryValue: usage != null ? _blockExpiryText(usage) : null,
      usedLabel: usagePct != null ? l10n.usageUsedLabel : null,
      usedValue: usagePct != null
          ? '${TrafficValue(value: usage!.used).show} ($usagePct%)'
          : null,
      remainingText: remainingBytes != null && remainingPct != null
          ? '${l10n.usageRemainingLabel} ${TrafficValue(value: remainingBytes).show} ($remainingPct%)'
          : null,
      remainingPctText: remainingBytes != null && remainingPct != null
          ? '${l10n.usageRemainingLabel} $remainingPct%'
          : null,
      usageRemainingFraction: usageRatio == null
          ? null
          : (1 - usageRatio).clamp(0.0, 1.0),
      downLabel: l10n.homeDownloadLabel,
      upLabel: l10n.homeUploadLabel,
      downRate: '${traffic.down.show}/s',
      upRate: '${traffic.up.show}/s',
      wheelUpdating: profile?.isUpdating ?? false,
      wheelEnabled: canRefresh,
      onWheelTap: canRefresh
          ? () => refreshProfileSubscription(context, ref, profile)
          : null,
      opacitySetting: homeOpacity,
      gapScale: homeGapScale,
      fontScale: homeFontScale,
      labelColor: resolveHomeLabelColor(
        homeLabelColorId,
        Theme.of(context).brightness,
      ),
      customBackgroundActive: homeBackgroundName != null,
      // P0-4 (chain.36 spare device): a power tap during init /
      // apply / restart used to be silently dropped, which reads
      // exactly like a failed connection. Say it is starting.
      onPower: hasNoProfile
          ? _handleShowAddProfile
          : canPress
          ? _handleStart
          : () => globalState.showNotifier(appLocalizations.startVpn),
      onPowerLongPress: _handleLongPress,
      powerLongPressHint: l10n.gestureHintRestartCore,
      groupLongPressHint: l10n.gestureHintExitDetail,
      modeLongPressHint: l10n.gestureHintModeSheet,
      onSelectNode: groupName == null
          ? () {}
          : () => showGroupProxySheet(context, groupName),
      // T647 m8: a tap that cannot test says why instead of
      // doing nothing with the same button face.
      onTestNode: mode == Mode.direct || groupName == null
          ? () => globalState.showNotifier(appLocalizations.modeDirectDesc)
          : () => proxies_common.testSwitchedGroupDelay(groupName),
      onNodeInfo: () =>
          showCurrentExitIpInfo(context, coreRunning: displayStart && !busy),
      onMode: () => showOutboundModeSheet(context),
      // 2026-12-12 (user ruling): tapping a segment
      // selects that mode at once, through the same
      // changeMode path the sheet uses (its
      // system-explicit confirmation and honest
      // failure reporting included; 直连 stays the
      // user's explicit choice). Tapping the
      // already-selected segment opens the sheet,
      // where the mode descriptions live.
      onModeSelect: (index) {
        final target = Mode.values[index];
        if (target == mode) {
          showOutboundModeSheet(context);
          return;
        }
        if (system.isAndroid &&
            ref.read(
              appSettingProvider.select((s) => s.enableNavBarHapticFeedback),
            )) {
          AppHaptics.selection();
        }
        globalState.appController.changeMode(target);
      },
      onToggleTun: () {
        AppHaptics.toggle();
        if (isAndroid) {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(enable: !state.enable));
        } else {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.tun(enable: !tunOn));
        }
      },
      onToggleSysProxy: () {
        AppHaptics.toggle();
        if (isAndroid) {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(systemProxy: !state.systemProxy),
              );
        } else {
          ref
              .read(networkSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(systemProxy: !state.systemProxy),
              );
        }
      },
      onOpenTailscale: () => BaseNavigator.push(
        context,
        const CommonScaffold(title: 'Tailscale', body: TailscaleListView()),
      ),
      onUnlock: () => BaseNavigator.push(context, const MediaUnlockPage()),
      onToolbox: () => BaseNavigator.push(context, const ToolboxPage()),
      onLowerCentre: () => showProfilePickerSheet(context),
      onLowerSelect: () => showProfilePickerSheet(context),
      onMemory: () => _showMemoryInfoDialog(context),
      onIntranetIp: () => showIntranetIpInfoSheet(context),
      onTodayTraffic: () =>
          BaseNavigator.push(context, const TrafficStatsPage()),
      trendLabel: '${l10n.todayTraffic}${l10n.trafficTrend}',
      trendValues: todayTraffic?.hourly ?? const [],
      trendEmptyLabel: l10n.noData,
      trendNowLabel:
          '${DateTime.now().hour.toString().padLeft(2, '0')}:'
          '${DateTime.now().minute.toString().padLeft(2, '0')}',
      onTrendTap: () => BaseNavigator.push(context, const TrafficStatsPage()),
      onConnections: () => showExtend(
        context,
        builder: (_, _) => const ConnectionsView(respectCurrentPage: false),
      ),
      onSpeedTest: () => BaseNavigator.push(context, const SpeedTestPage()),
      onGroupLongPress: () {
        final rawIpInfo = detectionState.rawIpInfo;
        if (rawIpInfo != null) {
          showIpDetailDialog(
            context,
            rawIpInfo.ip,
            preloaded: rawIpInfo,
            showRisk: detectionState.riskyIp.value == rawIpInfo.ip,
            detectionActions: true,
          );
        } else {
          detectionState.manualRefresh();
        }
      },
      onTunSettings: () {
        if (isAndroid) {
          showVpnSheet(context);
        } else {
          showTunSheet(context);
        }
      },
      onSysProxySettings: () => showSystemProxySheet(context),
    );

    // Batch D: keep the live channel aligned with
    // what this build painted (a state transition —
    // busy to connected, a profile switch — changes
    // the duration / rates outside the tick clocks).
    // Post-frame, because publishing during build
    // would notify the slot builders mid-build; the
    // slots repaint one frame later, and only when
    // a value actually differs.
    final liveSnapshot = (
      durationText: data.durationText,
      downRate: data.downRate ?? '',
      upRate: data.upRate ?? '',
      updatedAgo: data.updatedAgo,
      connectionsValue: data.connectionsValue,
      connectionsFootnote: data.connectionsFootnote,
      memoryValue: data.memoryValue,
    );
    if (_live.value != liveSnapshot) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _publishLive(liveSnapshot);
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final media = MediaQuery.of(context);
        // The band's seat reserve counts on every
        // platform (T549 A4/A5): the watermark anchors at
        // this reserve height on desktop too, so the
        // panel's budget ends above the band there as
        // well, not only on the phone.
        final bottomReserve = getFloatingBottomBarReserveHeight(context);
        final desktop = constraints.maxWidth > maxMobileWidth;
        // T549 A4/A5: the guardian watermark no longer rides
        // in this page's flow. It seats on the shell's
        // ZodiacWatermarkOverlay at the floating bar's
        // reserve line — the same viewport anchor as
        // every other page — so its band counts into
        // the one-screen total here (bandReserve below:
        // the band's text zone on every platform since
        // T554 — see the bandReserve comment). The fit
        // solver then
        // guarantees the panel fits that budget
        // constructively — the user's gap setting
        // passes through untouched and the overall
        // scale alone absorbs the overflow (T551);
        // the page no longer scrolls the fixed layout
        // off-screen on short viewports.
        final room =
            media.size.height -
            media.padding.top -
            kToolbarHeight -
            bottomReserve -
            16;
        final stripReserve = watermarkOn
            ? watermarkStripHeightFor(
                media.size.width,
                textScaler: media.textScaler.scale(1),
                themeId: data.activeZodiac,
              )
            : 0.0;
        // How much of the band the panel must clear.
        // T624: the watermark is line art only — no
        // name/date text zone — so strip reserve minus
        // figure height is zero and the faint figure may
        // pass behind the panel exactly as on desktop
        // and every other station page. A theme without
        // a guardian keeps the phone's placeholder
        // reserve and the desktop's zero.
        final guardian = zodiacGuardianForTheme(data.activeZodiac);
        final bandReserve = watermarkOn && guardian != null
            ? stripReserve - watermarkFigureHeight(guardian, media.size.width)
            : (desktop ? 0.0 : stripReserve);
        final fit = solveBlockHomeFit(
          desktop: desktop,
          availWidth: constraints.maxWidth,
          // Caller-priced budget (desktop dock shell):
          // the dashboard already charged its padding,
          // grid and breathing room, and the watermark
          // figure may pass behind the panel (T624),
          // so no band reserve is charged again here.
          heightBudget: widget.heightBudget ?? (room - bandReserve),
          userGapScale: homeGapScale,
          subHasUsage: data.remainingValue != null,
          textScaler: media.textScaler.scale(1),
        );
        final layout = _layoutForKind(
          fit.kind,
          fit.gapScale,
          subHasUsage: data.remainingValue != null,
          density: fit.density,
          textScaler: media.textScaler.scale(1),
          extraHeight: fit.extraHeight,
        );
        final scale = fit.scale;
        final panelWidth = layout.size.width * scale;
        final panelHeight = layout.size.height * scale;
        final heroRect = layout.of(BlockPiece.hero).rect;
        final heroCx = heroRect.center.dx * scale;
        final heroCy = heroRect.center.dy * scale;
        return Center(
          child: SizedBox(
            width: panelWidth,
            height: panelHeight,
            child: Stack(
              children: [
                // T621: no repaint layer under the panel.
                // The T357 HeroCleanField masked the old
                // constellation layer by repainting the
                // backdrop clipped to the panel rect; with
                // that layer deleted (T521) it only left a
                // hard clip edge on desktop. Modules sit
                // directly on the continuous page
                // background; a custom background photo
                // shows through the translucent modules
                // exactly as before.
                BlockHomePanel(
                  data: data,
                  gapScaleOverride: fit.gapScale,
                  layoutKindOverride: fit.kind,
                  densityOverride: fit.density,
                  extraHeightOverride: fit.extraHeight,
                ),
                if (busy)
                  Positioned(
                    left: heroCx - 17,
                    top: heroCy - 17,
                    child: SpinKitThreeBounce(
                      color: Theme.of(context).colorScheme.primary,
                      size: 34,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
