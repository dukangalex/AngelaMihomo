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
import 'package:angelamihomo/views/profiles/add_profile.dart';
import 'package:angelamihomo/views/proxies/common.dart' as proxies_common;
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
// TextDirection is hidden from intl: the layout uses
// dart:ui's (via the framework exports), intl's
// same-named bidi class would shadow it.
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import 'profile_info.dart';
import 'quick_options.dart';
import 'core_status_dialog.dart';
import 'intranet_ip.dart';
import 'tile.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/views/connection/connections.dart';

/// All home entries plus interaction state for the
/// block panel. [BlockHomeHero] fills this from the
/// live providers; tests drive the same widget with
/// fixture data. Labels and values travel separately
/// (the ribbon's merged "label value" strings are
/// split) because the blocks set them in different
/// type slots.
class BlockHomeData {
  // Hero block — core state.
  final String statusLabel; // 连接状态
  final String statusValue; // 已连接 / service-ready line
  final bool statusLit; // status check badge lit (connected)
  final String durationLabel; // 连接时长
  final String? durationText; // elapsed run time, if running
  final String powerHint; // footer hint line

  // Switch / entry row.
  final String modeLabel;
  final String tunLabel; // desktop form （虚拟网卡）
  final String tunCompactLabel; // phone form (VPN)
  final bool tunOn;
  final String sysProxyLabel;
  final bool sysProxyOn;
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
  final String? expiryValue; // '2027-11-22 (353 天）'
  final String? usedLabel;
  final String? usedValue; // '927.72 GB (90.6%)'
  final String? remainingText; // '剩余 96.28 GB (9.4%)'
  final String? remainingPctText; // '剩余 9.4%' (desktop form)
  final double? usedRatio; // 0..1 for the progress bar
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
  final VoidCallback onSelectNode;
  final VoidCallback? onGroupLongPress;
  final VoidCallback onTestNode;

  /// T538: the node line body's tap — the current exit
  /// IP's full detail. Only the round speed-test
  /// button at the row's right end keeps [onTestNode].
  final VoidCallback onNodeInfo;
  final VoidCallback onMode;
  final VoidCallback onToggleTun;

  /// T570: the VPN block's body tap — it opens the
  /// VPN settings sheet (the sheet the block's
  /// long-press used to open). The switch keeps
  /// [onToggleTun] alone, through its own hit zone
  /// (see _switchZone): body taps never toggle and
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
  final VoidCallback onLowerCentre;
  final VoidCallback onLowerSelect;
  final VoidCallback onMemory;
  final VoidCallback onIntranetIp;
  final VoidCallback onTodayTraffic;
  final VoidCallback onConnections;
  final VoidCallback onSpeedTest;

  const BlockHomeData({
    required this.statusLabel,
    required this.statusValue,
    required this.statusLit,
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
    required this.usedRatio,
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
    required this.onSelectNode,
    this.onGroupLongPress,
    required this.onTestNode,
    required this.onNodeInfo,
    required this.onMode,
    required this.onToggleTun,
    this.onTunSettings,
    required this.onToggleSysProxy,
    this.onSysProxySettings,
    required this.onUnlock,
    required this.onToolbox,
    required this.onLowerCentre,
    required this.onLowerSelect,
    required this.onMemory,
    required this.onIntranetIp,
    required this.onTodayTraffic,
    required this.onConnections,
    required this.onSpeedTest,
  });
}

/// The twelve signs in zodiac order (ids as in
/// zodiac_themes_data, glyphs as the app's wheel
/// already uses them).
const List<(String, String)> kZodiacSigns = [
  ('aries', '♈'),
  ('taurus', '♉'),
  ('gemini', '♊'),
  ('cancer', '♋'),
  ('leo', '♌'),
  ('virgo', '♍'),
  ('libra', '♎'),
  ('scorpio', '♏'),
  ('sagittarius', '♐'),
  ('capricorn', '♑'),
  ('aquarius', '♒'),
  ('pisces', '♓'),
];

/// T521 （版面设置·字体颜色）: the preset label
/// colours for the home figure's text labels.
/// Each preset carries a dark-field and a
/// light-field value, both tuned to sit with the
/// blue-and-white porcelain lines; the numeric
/// values are never affected (they stay bright
/// green). A null id means 跟随默认 — the figure's
/// own ink colours.
const List<(String, Color, Color)> kHomeLabelPresets = [
  ('cobalt', Color(0xFF8FB4EE), Color(0xFF1E4E9E)),
  ('teal', Color(0xFF7FD1C0), Color(0xFF14705E)),
  ('violet', Color(0xFFC4A7E8), Color(0xFF6D43A8)),
  ('ochre', Color(0xFFEBC07F), Color(0xFF9A6414)),
  ('silver', Color(0xFFC9D4DC), Color(0xFF54626E)),
];

/// Resolves a stored label-colour preset id to
/// the colour for [brightness]; null when the id
/// is null or unknown （跟随默认）.
Color? resolveHomeLabelColor(String? id, Brightness brightness) {
  if (id == null) return null;
  for (final (pid, darkColor, lightColor) in kHomeLabelPresets) {
    if (pid == id) {
      return brightness == Brightness.dark ? darkColor : lightColor;
    }
  }
  return null;
}

/// One sign's theme colour pressed into the home's
/// tonal range (carried over from the ribbon):
/// hue kept, saturation capped, lightness held in
/// a deep band, so no sign shouts over the panel.
Color zodiacSignColor(String id, Brightness brightness) {
  final raw = resolveZodiacTheme(id).variantFor(brightness).primary;
  final hsl = HSLColor.fromColor(raw);
  return hsl
      .withSaturation(hsl.saturation.clamp(0.15, 0.55))
      .withLightness(
        hsl.lightness.clamp(0.34, brightness == Brightness.dark ? 0.60 : 0.46),
      )
      .toColor();
}

/// T582 (user ruling 2026-12-08): the glyph's ink —
/// the sign's own theme colour, so the twelve signs
/// read apart at a glance （只填充每个圆点中间的符号，
/// 圆点不用填充）. The disc keeps its pressed tone
/// above, untouched; the glyph takes the SAME
/// primary token pressed out of the disc's range:
/// hue never changes and saturation stays vivid,
/// only lightness moves. The direction follows the
/// ground the strokes actually sit on, as the bench
/// renders it (and the user's phone shows it): under
/// the dome and the strip's glass the discs read
/// PALE in light mode and NEAR-BLACK in dark mode,
/// whatever the flat tone above says — so light
/// mode presses the glyph deep and dark mode
/// presses it bright. No colour is invented: every
/// glyph's hue is exactly its theme primary's hue.
Color zodiacGlyphColor(String id, Brightness brightness) {
  final raw = resolveZodiacTheme(id).variantFor(brightness).primary;
  final hsl = HSLColor.fromColor(raw);
  final dark = brightness == Brightness.dark;
  return hsl
      .withSaturation(hsl.saturation.clamp(0.60, 1.0))
      .withLightness(
        dark ? hsl.lightness.clamp(0.80, 0.92) : hsl.lightness.clamp(0.10, 0.22),
      )
      .toColor();
}

/// The samples7 token table: per-block two-stop
/// gradients, the single translucency ladder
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
  final Map<String, (Color, Color)> gradients;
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
  final double strokeOp;
  final double rimTopOp;
  final Color rimBotColor;
  final double rimBotOp;
  final Color shadowColor;
  final double shadowNearAlpha;
  final double shadowFarAlpha;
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
    required this.gradients,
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
    required this.strokeOp,
    required this.rimTopOp,
    required this.rimBotColor,
    required this.rimBotOp,
    required this.shadowColor,
    required this.shadowNearAlpha,
    required this.shadowFarAlpha,
    required this.divider,
    required this.chipFill,
    required this.track,
  });

  double _tierAlpha(_BlockTier tier) => switch (tier) {
    _BlockTier.main => mainAlpha,
    _BlockTier.sub => subAlpha,
    _BlockTier.zodiac => zodiacAlpha,
  };

  /// T557: the top sheen's strength per tier. The main
  /// tier takes the full [glowOp]; the sub and zodiac
  /// tiers take a little over half — enough to model
  /// their surfaces as lit from above without competing
  /// with the main tier. (Before T557 only the main
  /// tier carried a sheen at all, one of the reasons
  /// the band read as flat贴纸.) T565's fullness pass
  /// raises the sub/zodiac share to 0.65.
  double _sheenAlpha(_BlockTier tier) => switch (tier) {
    _BlockTier.main => glowOp,
    _BlockTier.sub => glowOp * 0.65,
    _BlockTier.zodiac => glowOp * 0.65,
  };

  // T565 (user amendment 2026-12-07, 模块再加点饱满）:
  // both palettes carry a touch more body than the
  // approved sample — tier fills a step denser, the
  // top rim and the soft shadows a step stronger.
  // Presence, not decoration: the fills stay
  // translucent (the T532 show-through ranges hold)
  // and no colour is added.
  static const BlockPalette dark = BlockPalette._(
    brightness: Brightness.dark,
    backFill: Color(0xFF03050A),
    backAlpha: 0.20,
    mainAlpha: 0.62,
    subAlpha: 0.52,
    zodiacAlpha: 0.48,
    gradients: {
      'hero': (Color(0xFF185346), Color(0xFF0C2C24)),
      'node': (Color(0xFF22426D), Color(0xFF132741)),
      'sub': (Color(0xFF1A4E5A), Color(0xFF0E2930)),
      'blue': (Color(0xFF27476B), Color(0xFF172B43)),
      'purple': (Color(0xFF3A3562), Color(0xFF24223D)),
      'orange': (Color(0xFF6B5427), Color(0xFF413318)),
      'teal': (Color(0xFF215759), Color(0xFF133133)),
      'magenta': (Color(0xFF593249), Color(0xFF361E2E)),
      'blue3': (Color(0xFF294E6C), Color(0xFF193043)),
      'zodiac': (Color(0xFF293353), Color(0xFF171D2F)),
    },
    title: Color(0xFFF5F7FA),
    aux: Color(0xFF96A3BC),
    off: Color(0xFF8494B0),
    icon: Color(0xFFD9E1EF),
    accent: Color(0xFF84B4DC),
    plumpSheenOp: 0.24,
    plumpShadeOp: 0.20,
    valueColor: Color(0xFF84B4DC),
    switchTrack: Color(0xFF84B4DC),
    switchThumb: Color(0xFFFFFFFF),
    glowOp: 0.16,
    strokeOp: 0.20,
    rimTopOp: 0.40,
    rimBotColor: Color(0xFF000000),
    rimBotOp: 0.30,
    shadowColor: Color(0xFF02060C),
    shadowNearAlpha: 0.54,
    shadowFarAlpha: 0.47,
    divider: Color(0x21C8D7EB),
    chipFill: Color(0x0DFFFFFF),
    track: Color(0x24FFFFFF),
  );

  static const BlockPalette light = BlockPalette._(
    brightness: Brightness.light,
    backFill: Color(0xFFFFFFFF),
    backAlpha: 0.18,
    mainAlpha: 0.65,
    subAlpha: 0.57,
    zodiacAlpha: 0.53,
    gradients: {
      'hero': (Color(0xFFCBEAD7), Color(0xFFA6D9BA)),
      'node': (Color(0xFFD8E4F7), Color(0xFFAEC9ED)),
      'sub': (Color(0xFFCEEBE5), Color(0xFFA8D7CE)),
      'blue': (Color(0xFFDAE7F4), Color(0xFFB2CBE9)),
      'purple': (Color(0xFFE4E0F3), Color(0xFFC1B8E4)),
      'orange': (Color(0xFFF4E7CC), Color(0xFFE7CF9D)),
      'teal': (Color(0xFFD1EAE7), Color(0xFFADD9D4)),
      'magenta': (Color(0xFFF0DCE8), Color(0xFFDDB5CE)),
      'blue3': (Color(0xFFD0E4F4), Color(0xFFA9C9EA)),
      'zodiac': (Color(0xFFE7EBF3), Color(0xFFC7D0E3)),
    },
    title: Color(0xFF1D2937),
    aux: Color(0xFF5C6C80),
    off: Color(0xFF8494A7),
    icon: Color(0xFF33536F),
    accent: Color(0xFF2F6DB3),
    plumpSheenOp: 0.80,
    plumpShadeOp: 0.10,
    valueColor: Color(0xFF2F6DB3),
    switchTrack: Color(0xFF2F6DB3),
    switchThumb: Color(0xFFFFFFFF),
    glowOp: 0.38,
    strokeOp: 0.55,
    rimTopOp: 0.72,
    rimBotColor: Color(0xFF17375C),
    rimBotOp: 0.14,
    shadowColor: Color(0xFF172B42),
    shadowNearAlpha: 0.22,
    shadowFarAlpha: 0.21,
    divider: Color(0x21172B42),
    chipFill: Color(0x0D172B42),
    track: Color(0x1F172B42),
  );

  static BlockPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// The theme-resolved copy (T532): every structural
  /// value stays the const palette's; only the two
  /// theme-derived colours — the dynamic-value colour
  /// and the switch track — are swapped in.
  BlockPalette withThemeColors({
    required Color valueColor,
    required Color switchTrack,
    required Color switchThumb,
  }) {
    return BlockPalette._(
      brightness: brightness,
      backFill: backFill,
      backAlpha: backAlpha,
      mainAlpha: mainAlpha,
      subAlpha: subAlpha,
      zodiacAlpha: zodiacAlpha,
      gradients: gradients,
      title: title,
      aux: aux,
      off: off,
      icon: icon,
      accent: accent,
      plumpSheenOp: plumpSheenOp,
      plumpShadeOp: plumpShadeOp,
      valueColor: valueColor,
      switchTrack: switchTrack,
      switchThumb: switchThumb,
      glowOp: glowOp,
      strokeOp: strokeOp,
      rimTopOp: rimTopOp,
      rimBotColor: rimBotColor,
      rimBotOp: rimBotOp,
      shadowColor: shadowColor,
      shadowNearAlpha: shadowNearAlpha,
      shadowFarAlpha: shadowFarAlpha,
      divider: divider,
      chipFill: chipFill,
      track: track,
    );
  }
}

enum _BlockTier { main, sub, zodiac }

enum BlockPiece {
  hero,
  mode,
  tun,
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
}

/// One tongue/groove on one edge of a piece.
/// [edge]: 0 top, 1 right, 2 bottom, 3 left (the
/// traversal order of the outline); [dir]: +1 a
/// tongue out, −1 a groove in; [s]: the knob
/// centre's fraction along the edge's corner-free
/// segment, in traversal direction.
class _KnobSpec {
  final int edge;
  final int dir;
  final double s;
  const _KnobSpec(this.edge, this.dir, this.s);
}

class _PieceLayout {
  final BlockPiece piece;
  final Rect rect;
  final double radius;
  final double knobH;
  final double kwCap;
  final List<_KnobSpec> knobs;
  final String gradient;
  final _BlockTier tier;
  const _PieceLayout(
    this.piece,
    this.rect, {
    required this.radius,
    required this.knobH,
    required this.kwCap,
    this.knobs = const [],
    required this.gradient,
    required this.tier,
  });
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
  final c = r * 0.36;
  _KnobSpec? knobOn(int edge) {
    for (final k in p.knobs) {
      if (k.edge == edge) return k;
    }
    return null;
  }

  void edge(Path path, Offset p0, Offset p1, Offset n, _KnobSpec? knob) {
    if (knob == null) {
      path.lineTo(p1.dx, p1.dy);
      return;
    }
    final d = p1 - p0;
    final len = d.distance;
    final u = d / len;
    // T549 A1: with the desktop radii at the phone's
    // proportions the corner-free segment shrank, and
    // a chain knob seated near a segment end (the
    // system-proxy tongue rides the mode block's
    // centre, close to its own left corner) would
    // otherwise swell past the corner arc and fold
    // the outline. The half-width is therefore also
    // capped by the room the segment leaves around
    // the knob's centre — a construction guard only:
    // on the phone layout, whose proportions the
    // values derive from, it never binds.
    final sFrac = knob.s.clamp(0.0, 1.0);
    final kw = math.min(
      math.min(len * 0.17, p.kwCap),
      math.min(sFrac, 1 - sFrac) * len * 0.96,
    );
    final m = p0 + d * sFrac;
    final v = n * (knob.dir * p.knobH);
    final a = m - u * kw;
    final b = m + u * kw;
    final t0 = m - u * kw * 0.40 + v;
    final t1 = m + u * kw * 0.40 + v;
    path.lineTo(a.dx, a.dy);
    path.cubicTo(
      a.dx + u.dx * kw * 0.58 + v.dx * 0.04,
      a.dy + u.dy * kw * 0.58 + v.dy * 0.04,
      t0.dx - u.dx * kw * 0.34 - v.dx * 0.10,
      t0.dy - u.dy * kw * 0.34 - v.dy * 0.10,
      t0.dx,
      t0.dy,
    );
    path.lineTo(t1.dx, t1.dy);
    path.cubicTo(
      t1.dx + u.dx * kw * 0.34 - v.dx * 0.10,
      t1.dy + u.dy * kw * 0.34 - v.dy * 0.10,
      b.dx - u.dx * kw * 0.58 + v.dx * 0.04,
      b.dy - u.dy * kw * 0.58 + v.dy * 0.04,
      b.dx,
      b.dy,
    );
    path.lineTo(p1.dx, p1.dy);
  }

  final path = Path()..moveTo(x + r, y);
  edge(
    path,
    Offset(x + r, y),
    Offset(x + w - r, y),
    const Offset(0, -1),
    knobOn(0),
  );
  path.cubicTo(x + w - c, y, x + w, y + c, x + w, y + r);
  edge(
    path,
    Offset(x + w, y + r),
    Offset(x + w, y + h - r),
    const Offset(1, 0),
    knobOn(1),
  );
  path.cubicTo(x + w, y + h - c, x + w - c, y + h, x + w - r, y + h);
  edge(
    path,
    Offset(x + w - r, y + h),
    Offset(x + r, y + h),
    const Offset(0, 1),
    knobOn(2),
  );
  path.cubicTo(x + c, y + h, x, y + h - c, x, y + h - r);
  edge(
    path,
    Offset(x, y + h - r),
    Offset(x, y + r),
    const Offset(-1, 0),
    knobOn(3),
  );
  path.cubicTo(x, y + c, x + c, y, x + r, y);
  path.close();
  return path;
}

/// Splits [total] across [base] widths in proportion
/// (the layout's rows keep the samples' width ratios
/// while the module-gap setting moves the gaps).
List<double> _distribute(double total, List<double> base) {
  final sum = base.fold<double>(0, (a, b) => a + b);
  return [for (final b in base) b / sum * total];
}

class _PanelLayout {
  final Size size;
  final List<_PieceLayout> pieces;
  const _PanelLayout(this.size, this.pieces);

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
_PanelLayout _phoneLayout(double gapScale) {
  // The clamp's 0.2 lower bound is a defensive floor
  // only: the setting itself never goes below 0.5,
  // and since T551 the fit solver passes the user's
  // setting through untouched — nothing presses the
  // gaps below it any more.
  gapScale = gapScale.clamp(0.2, 1.75);
  const marginX = 18.0;
  const innerW = 411 - 2 * marginX;
  const r = HomeRadius.panelPhone; // T605 v6 phone panel radius
  // T568 (finalized sample): the control cluster's
  // cards take the sample's plump radius (30) and
  // the data tiles theirs (27); the hero, the
  // subscription, the node strip and the zodiac
  // band keep the standing 20. With the cluster's
  // seams retired (below) nothing constrains the
  // larger corner arcs.
  const rCluster = HomeRadius.blockPhone; // T605 v6 phone block radius
  const rTile = HomeRadius.innerPhone; // T605 v6: tiles are the data
  // block's inner cells — the inner radius (25) applies; the block
  // radius (33) exceeds half the tile height and would capsule them.
  const knobH = 10.5;
  const kwCap = 23.0;
  // T568: the switch row grows to the pair row's
  // height so the cluster's two rows stand equal
  // (68) — the 12 units come out of the vertical
  // gaps (row gap 12 → 10, band gap 8 → 6), the
  // sample's own trade, so the stack still stands
  // 730 tall and the T554 account holds.
  final rowGap = 10 * gapScale;
  final colGap = 7 * gapScale;
  final bandGap = 6 * gapScale;
  // T565: the subscription and the current-node
  // strip are one story — a tighter gap binds them.
  final storyGap = 6 * gapScale;
  final pieces = <_PieceLayout>[];
  var y = 0.0;

  // 1 — Hero: the one strong card, full row width
  // like every other module (T565: the pre-T565
  // centred 300-wide seat broke the shared grid
  // edge). Clean outline — the seams live on the
  // control cluster only now.
  final heroRect = Rect.fromLTWH(marginX, y, innerW, 96);
  pieces.add(
    _PieceLayout(
      BlockPiece.hero,
      heroRect,
      radius: r,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'hero',
      tier: _BlockTier.main,
    ),
  );
  y += 96 + rowGap;

  // 2/3 — Mode / VPN: T568 — the control cluster
  // is a strict 2×2 of independent cards: this row
  // and the pair row below share ONE column split
  // (equal halves, so the split line runs straight
  // through both rows with zero offset) and ONE
  // height (68), and the interlocking tongues are
  // retired — the T565 "seams live on the control
  // cluster" language ends with the finalized
  // sample. The pieces' main labels centre in
  // equal-height cards, so the label centrelines
  // align within the row by construction.
  final aWidths = _distribute(innerW - colGap, const [1, 1]);
  final modeRect = Rect.fromLTWH(marginX, y, aWidths[0], 68);
  final tunRect = Rect.fromLTWH(
    marginX + aWidths[0] + colGap,
    y,
    aWidths[1],
    68,
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.mode,
      modeRect,
      radius: rCluster,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'blue',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.tun,
      tunRect,
      radius: rCluster,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'purple',
      tier: _BlockTier.sub,
    ),
  );
  y += 68 + rowGap;

  // 4+6 — THE PAIR (T565): system proxy and node
  // selection, shortened, side by side in one row at
  // the system proxy's seat. T568: the pair takes
  // the same equal halves as the switch row (the
  // one shared split line) and stands clean — no
  // tongues, no grooves. The selection's wider
  // half-seat only helps its stacked content
  // (caption / name / location), which still
  // shrink-fits whole, never truncates.
  final pWidths = _distribute(innerW - colGap, const [1, 1]);
  final sysRect = Rect.fromLTWH(marginX, y, pWidths[0], 68);
  final groupRect = Rect.fromLTWH(
    marginX + pWidths[0] + colGap,
    y,
    pWidths[1],
    68,
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.sysProxy,
      sysRect,
      radius: rCluster,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'teal',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.group,
      groupRect,
      radius: rCluster,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'blue',
      tier: _BlockTier.sub,
    ),
  );
  y += 68 + rowGap;

  // 5 — Subscription, directly under the control
  // cluster: the source seats before the nodes it
  // feeds. Clean-rounded (T565): no tongue — the
  // seams stay on the control cluster.
  final subRect = Rect.fromLTWH(marginX, y, innerW, 190);
  pieces.add(
    _PieceLayout(
      BlockPiece.subscription,
      subRect,
      radius: r,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'sub',
      tier: _BlockTier.main,
    ),
  );
  y += 190 + storyGap;

  // 7 — Current node, attached directly beneath the
  // subscription (T565): the strip is the tail of
  // the subscription's story — source, selection,
  // the node it landed on. Clean outline.
  final nodeRect = Rect.fromLTWH(marginX, y, innerW, 48);
  pieces.add(
    _PieceLayout(
      BlockPiece.nodeLine,
      nodeRect,
      radius: r,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'node',
      tier: _BlockTier.main,
    ),
  );
  y += 48 + rowGap;

  // 8/9/10 — The running data in the user's order:
  // traffic, connections, memory. Clean tiles since
  // T565; T568 makes the two data rows a strict
  // equal 3×2 grid — every cell the same width and
  // height, the sample's grid — so the widths are
  // equal thirds here and in the network row below.
  final dWidths = _distribute(innerW - 2 * colGap, const [1, 1, 1]);
  var dx = marginX;
  Rect dRect(int i) {
    final rect = Rect.fromLTWH(dx, y, dWidths[i], 56);
    dx += dWidths[i] + colGap;
    return rect;
  }

  final trafficRect = dRect(0);
  final connRect = dRect(1);
  final memoryRect = dRect(2);
  pieces.add(
    _PieceLayout(
      BlockPiece.todayTraffic,
      trafficRect,
      radius: rTile,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'purple',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.connections,
      connRect,
      radius: rTile,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'blue',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.memory,
      memoryRect,
      radius: rTile,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'blue3',
      tier: _BlockTier.sub,
    ),
  );
  y += 56 + bandGap;

  // 11/12/13 — Network info and the toolbox:
  // intranet, unlock, toolbox — the grid's second
  // row of equal thirds (T568), bound to the row
  // above by the tighter band gap into one quiet
  // data band. The intranet cell gives up its old
  // extra width; its masked value shrink-fits the
  // equal cell whole, as the sample's does.
  final nWidths = _distribute(innerW - 2 * colGap, const [1, 1, 1]);
  var nx = marginX;
  Rect nRect(int i) {
    final rect = Rect.fromLTWH(nx, y, nWidths[i], 56);
    nx += nWidths[i] + colGap;
    return rect;
  }

  final intranetRect = nRect(0);
  final unlockRect = nRect(1);
  final toolboxRect = nRect(2);
  pieces.add(
    _PieceLayout(
      BlockPiece.intranet,
      intranetRect,
      radius: rTile,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'blue3',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.unlock,
      unlockRect,
      radius: rTile,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'magenta',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.toolbox,
      toolboxRect,
      radius: rTile,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'orange',
      tier: _BlockTier.sub,
    ),
  );
  y += 56 + rowGap;

  // 14 — Zodiac strip, last: the theme takes the
  // quietest seat on the page, a clean footer strip
  // (T565: its tongue is gone with the rest of the
  // non-cluster seams). The cells' air grew a
  // little with the T565 fullness pass; the discs
  // keep their own size class.
  final zodiacRect = Rect.fromLTWH(marginX, y, innerW, 86);
  pieces.add(
    _PieceLayout(
      BlockPiece.zodiac,
      zodiacRect,
      radius: r,
      knobH: knobH,
      kwCap: kwCap,
      gradient: 'zodiac',
      tier: _BlockTier.zodiac,
    ),
  );
  y += 86;

  return _PanelLayout(Size(411, y), pieces);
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
_PanelLayout _duoLayout(double gapScale) {
  gapScale = gapScale.clamp(0.2, 1.75);
  const marginX = 18.0;
  const width = 764.0;
  const r = 20.0;
  // T568: the stack's plump radii ride the reflow
  // (cluster 30, data tiles 27); the rest keep 20.
  const rCluster = 30.0;
  const rTile = 27.0;
  const knobH = 10.5;
  const kwCap = 23.0;
  final rowGap = 12 * gapScale;
  final colGap = 14 * gapScale;
  final innerGap = 7 * gapScale;
  final colW = (width - 2 * marginX - colGap) / 2;
  final lx = marginX;
  final rx = marginX + colW + colGap;
  final pieces = <_PieceLayout>[];

  void add(
    BlockPiece piece,
    Rect rect, {
    List<_KnobSpec> knobs = const [],
    double radius = r,
    required String gradient,
    required _BlockTier tier,
  }) {
    pieces.add(
      _PieceLayout(
        piece,
        rect,
        radius: radius,
        knobH: knobH,
        kwCap: kwCap,
        knobs: knobs,
        gradient: gradient,
        tier: tier,
      ),
    );
  }

  // Left column: hero, mode/VPN, the T565 pair
  // (system proxy + node selection), subscription.
  final heroRect = Rect.fromLTWH(lx, 0, colW, 92);
  add(BlockPiece.hero, heroRect, gradient: 'hero', tier: _BlockTier.main);
  var y = 92 + rowGap;
  // T568: the duo's cluster carries the stack's
  // construction — equal halves (one shared split
  // line through both rows), equal 68-unit rows,
  // no tongues.
  final aWidths = _distribute(colW - innerGap, const [1, 1]);
  final modeRect = Rect.fromLTWH(lx, y, aWidths[0], 68);
  final tunRect = Rect.fromLTWH(lx + aWidths[0] + innerGap, y, aWidths[1], 68);
  add(
    BlockPiece.mode,
    modeRect,
    radius: rCluster,
    gradient: 'blue',
    tier: _BlockTier.sub,
  );
  add(
    BlockPiece.tun,
    tunRect,
    radius: rCluster,
    gradient: 'purple',
    tier: _BlockTier.sub,
  );
  y += 68 + rowGap;
  // The pair, at the same equal halves.
  final pWidths = _distribute(colW - innerGap, const [1, 1]);
  final sysRect = Rect.fromLTWH(lx, y, pWidths[0], 68);
  final groupRect = Rect.fromLTWH(lx + pWidths[0] + innerGap, y, pWidths[1], 68);
  add(
    BlockPiece.sysProxy,
    sysRect,
    radius: rCluster,
    gradient: 'teal',
    tier: _BlockTier.sub,
  );
  add(
    BlockPiece.group,
    groupRect,
    radius: rCluster,
    gradient: 'blue',
    tier: _BlockTier.sub,
  );
  y += 68 + rowGap;
  final subRect = Rect.fromLTWH(lx, y, colW, 190);
  add(
    BlockPiece.subscription,
    subRect,
    gradient: 'sub',
    tier: _BlockTier.main,
  );
  final leftBottom = y + 190;

  // Right column: current node, the three
  // statistics in the user's order, intranet IP,
  // unlock/toolbox — clean tiles since T565.
  final nodeRect = Rect.fromLTWH(rx, 0, colW, 54);
  add(BlockPiece.nodeLine, nodeRect, gradient: 'node', tier: _BlockTier.main);
  var ry = 54 + rowGap;
  final dWidths = _distribute(colW - 2 * innerGap, const [122, 114, 125]);
  var dx = rx;
  Rect dRect(int i) {
    final rect = Rect.fromLTWH(dx, ry, dWidths[i], 72);
    dx += dWidths[i] + innerGap;
    return rect;
  }

  final trafficRect = dRect(0);
  final connRect = dRect(1);
  final memoryRect = dRect(2);
  add(
    BlockPiece.todayTraffic,
    trafficRect,
    radius: rTile,
    gradient: 'purple',
    tier: _BlockTier.sub,
  );
  add(
    BlockPiece.connections,
    connRect,
    radius: rTile,
    gradient: 'blue',
    tier: _BlockTier.sub,
  );
  add(
    BlockPiece.memory,
    memoryRect,
    radius: rTile,
    gradient: 'blue3',
    tier: _BlockTier.sub,
  );
  ry += 72 + rowGap;
  final intranetRect = Rect.fromLTWH(rx, ry, colW, 72);
  add(
    BlockPiece.intranet,
    intranetRect,
    radius: rTile,
    gradient: 'blue3',
    tier: _BlockTier.sub,
  );
  ry += 72 + rowGap;
  final bWidths = _distribute(colW - innerGap, const [133, 121.5]);
  final unlockRect = Rect.fromLTWH(rx, ry, bWidths[0], 58);
  final toolboxRect = Rect.fromLTWH(
    rx + bWidths[0] + innerGap,
    ry,
    bWidths[1],
    58,
  );
  add(
    BlockPiece.unlock,
    unlockRect,
    radius: rTile,
    gradient: 'magenta',
    tier: _BlockTier.sub,
  );
  add(
    BlockPiece.toolbox,
    toolboxRect,
    radius: rTile,
    gradient: 'orange',
    tier: _BlockTier.sub,
  );
  final rightBottom = ry + 58;

  // The zodiac band spans the full width under both
  // columns — a clean footer strip since T565.
  // T568: the band gives back 10 units (100 → 90,
  // still above the stack's 86) to pay for the
  // switch row's growth to the shared 68, so the
  // duo still stands 556 tall.
  final bandY = math.max(leftBottom, rightBottom) + rowGap;
  final zodiacRect = Rect.fromLTWH(marginX, bandY, width - 2 * marginX, 90);
  add(
    BlockPiece.zodiac,
    zodiacRect,
    gradient: 'zodiac',
    tier: _BlockTier.zodiac,
  );

  return _PanelLayout(Size(width, bandY + 90), pieces);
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
_PanelLayout _trioLayout(double gapScale) {
  gapScale = gapScale.clamp(0.2, 1.75);
  const marginX = 18.0;
  const width = 1156.0;
  const r = 20.0;
  // T568: the stack's plump radii (cluster 30,
  // data tiles 27); the rest keep 20.
  const rCluster = 30.0;
  const rTile = 27.0;
  const knobH = 10.5;
  const kwCap = 23.0;
  final rowGap = 12 * gapScale;
  final colGap = 14 * gapScale;
  final innerGap = 7 * gapScale;
  final colW = (width - 2 * marginX - 2 * colGap) / 3;
  final ax = marginX;
  final bx = marginX + colW + colGap;
  final cx = bx + colW + colGap;
  final pieces = <_PieceLayout>[];

  void add(
    BlockPiece piece,
    Rect rect, {
    List<_KnobSpec> knobs = const [],
    double radius = r,
    required String gradient,
    required _BlockTier tier,
  }) {
    pieces.add(
      _PieceLayout(
        piece,
        rect,
        radius: radius,
        knobH: knobH,
        kwCap: kwCap,
        knobs: knobs,
        gradient: gradient,
        tier: tier,
      ),
    );
  }

  // Column A: hero, mode/VPN, the T565 pair
  // (system proxy + node selection). T568: the
  // cluster carries the stack's construction —
  // equal halves (one shared split line), both
  // rows 68, seams retired, plump radii. Column A
  // stays the short column, so the trio's total
  // (driven by column C) is unchanged.
  final heroRect = Rect.fromLTWH(ax, 0, colW, 124);
  add(BlockPiece.hero, heroRect, gradient: 'hero', tier: _BlockTier.main);
  var y = 124 + rowGap;
  final aWidths = _distribute(colW - innerGap, const [1, 1]);
  final modeRect = Rect.fromLTWH(ax, y, aWidths[0], 68);
  final tunRect = Rect.fromLTWH(ax + aWidths[0] + innerGap, y, aWidths[1], 68);
  add(
    BlockPiece.mode,
    modeRect,
    radius: rCluster,
    gradient: 'blue',
    tier: _BlockTier.sub,
  );
  add(
    BlockPiece.tun,
    tunRect,
    radius: rCluster,
    gradient: 'purple',
    tier: _BlockTier.sub,
  );
  y += 68 + rowGap;
  final pWidths = _distribute(colW - innerGap, const [1, 1]);
  final sysRect = Rect.fromLTWH(ax, y, pWidths[0], 68);
  final groupRect = Rect.fromLTWH(ax + pWidths[0] + innerGap, y, pWidths[1], 68);
  add(
    BlockPiece.sysProxy,
    sysRect,
    radius: rCluster,
    gradient: 'teal',
    tier: _BlockTier.sub,
  );
  add(
    BlockPiece.group,
    groupRect,
    radius: rCluster,
    gradient: 'blue',
    tier: _BlockTier.sub,
  );

  // Column B: subscription, current node.
  final subRect = Rect.fromLTWH(bx, 0, colW, 190);
  add(
    BlockPiece.subscription,
    subRect,
    gradient: 'sub',
    tier: _BlockTier.main,
  );
  final nodeRect = Rect.fromLTWH(bx, 190 + rowGap, colW, 46);
  add(
    BlockPiece.nodeLine,
    nodeRect,
    gradient: 'node',
    tier: _BlockTier.main,
  );

  // Column C: the three statistics in the user's
  // order, intranet, unlock, toolbox, zodiac —
  // clean tiles since T565.
  final dWidths = _distribute(colW - 2 * innerGap, const [122, 114, 125]);
  var dx = cx;
  Rect dRect(int i) {
    final rect = Rect.fromLTWH(dx, 0, dWidths[i], 56);
    dx += dWidths[i] + innerGap;
    return rect;
  }

  final trafficRect = dRect(0);
  final connRect = dRect(1);
  final memoryRect = dRect(2);
  add(
    BlockPiece.todayTraffic,
    trafficRect,
    radius: rTile,
    gradient: 'purple',
    tier: _BlockTier.sub,
  );
  add(
    BlockPiece.connections,
    connRect,
    radius: rTile,
    gradient: 'blue',
    tier: _BlockTier.sub,
  );
  add(
    BlockPiece.memory,
    memoryRect,
    radius: rTile,
    gradient: 'blue3',
    tier: _BlockTier.sub,
  );
  final intranetRect = Rect.fromLTWH(cx, 56 + rowGap, colW, 56);
  add(
    BlockPiece.intranet,
    intranetRect,
    radius: rTile,
    gradient: 'blue3',
    tier: _BlockTier.sub,
  );
  final unlockRect = Rect.fromLTWH(cx, 56 + rowGap + 56 + rowGap, colW, 50);
  add(
    BlockPiece.unlock,
    unlockRect,
    radius: rTile,
    gradient: 'magenta',
    tier: _BlockTier.sub,
  );
  final toolboxRect = Rect.fromLTWH(
    cx,
    56 + rowGap + 56 + rowGap + 50 + rowGap,
    colW,
    50,
  );
  add(
    BlockPiece.toolbox,
    toolboxRect,
    radius: rTile,
    gradient: 'orange',
    tier: _BlockTier.sub,
  );
  final zodiacRect = Rect.fromLTWH(
    cx,
    56 + rowGap + 56 + rowGap + 50 + rowGap + 50 + rowGap,
    colW,
    86,
  );
  add(
    BlockPiece.zodiac,
    zodiacRect,
    gradient: 'zodiac',
    tier: _BlockTier.zodiac,
  );

  return _PanelLayout(Size(width, zodiacRect.bottom), pieces);
}

/// The desktop layout (the samples8 three-column
/// design space, 2242 wide at the standard gap).
/// T563 (user ruling 2026-12-06): the columns carry
/// the user's numbered order column by column — the
/// left column reads 1–4 (hero, mode, VPN, system
/// proxy), the middle column is the subscription
/// (5), the right column reads 6–13 (node selection,
/// current node, the statistics in the user's order,
/// intranet, unlock, toolbox) — and the zodiac strip
/// (14) spans left + middle underneath those two
/// columns. The subscription no longer stretches to
/// the panel's full height: with usage it stands
/// 1000 units tall (its content seats are compressed
/// to match — the stat rows' spread was the old
/// full-height form's air), without usage it keeps
/// the T540 compact 470. The strip's seat follows
/// the left and middle columns only, so the panel
/// stands 1277 tall with usage (1137 without) —
/// inside the wide kind's own line (its smallest
/// text still renders at 12 px or more on a 720p
/// window), and a 1080p window stays width-bound,
/// so the fit there is unchanged. The geometry
/// constants keep the T549 proportions (the phone's
/// ratios applied to the desktop pieces); the piece
/// heights are trimmed to their content seats (the
/// entry rows' seats end at 178, the system proxy's
/// at 186, the node line's at 166) — except the node
/// selection, which grows to 200: at the 1.25 font
/// clamp its flow column (label + name row between
/// the padding) needs every one of them.
_PanelLayout _desktopLayout(double gapScale, {required bool subHasUsage}) {
  gapScale = gapScale.clamp(0.2, 1.75);
  // T549 A1–A3: the desktop geometry carries the
  // phone layout's proportions (see the audit table
  // in the T549 report): each value below is the
  // phone's ratio for that piece applied to the
  // desktop piece. The phone layout's 20/10.5/23 and
  // its gap bases stay the reference they derive
  // from.
  const rHero = 84.0;
  const rNode = 78.0;
  const rZodiac = 64.0;
  const rSub = 123.0;
  // T568: the sub-tier radii follow the T549
  // discipline at the phone's NEW ratios — the
  // cluster's 30/68 for the control pieces (stats
  // entry rows, the system proxy, the selection)
  // and the tiles' 27/56 for the data pieces
  // (statistics, intranet, unlock/toolbox).
  const rStats = 96.0;
  const rEntry = 80.0;
  const rPair = 88.0;
  const rCluster = 83.0;
  const rGroup = 88.0;
  const rIp = 41.0;
  const knobMain = 44.0;
  const knobZodiac = 34.0;
  const knobSub = 38.0;
  const knobIp = 20.0;
  const kwCap = 124.0;
  final colGap = 41 * gapScale;
  final rowGap = 65 * gapScale;
  final innerGap = 41 * gapScale;
  const colW = 700.0;
  const rightW = 760.0;
  final mx = colW + colGap; // middle column left
  final rx = mx + colW + colGap; // right column left
  final pieces = <_PieceLayout>[];

  // Left column: hero, mode/VPN, system proxy.
  // T565: the hero's outline is clean like the other
  // kinds'. T568: the last cluster seams (the mode
  // groove, the system proxy's tongue) are retired
  // here too — every piece on the page is a clean,
  // independent card now.
  final heroRect = Rect.fromLTWH(0, 0, colW, 360);
  pieces.add(
    _PieceLayout(
      BlockPiece.hero,
      heroRect,
      radius: rHero,
      knobH: knobMain,
      kwCap: kwCap,
      gradient: 'hero',
      tier: _BlockTier.main,
    ),
  );
  final aY = 360 + rowGap;
  final aWidths = _distribute(colW - innerGap, const [216, 216]);
  var ax = 0.0;
  Rect aRect(int i) {
    final rect = Rect.fromLTWH(ax, aY, aWidths[i], 182);
    ax += aWidths[i] + innerGap;
    return rect;
  }

  final modeRect = aRect(0);
  final tunRect = aRect(1);
  pieces.add(
    _PieceLayout(
      BlockPiece.mode,
      modeRect,
      radius: rEntry,
      knobH: knobSub,
      kwCap: kwCap,
      gradient: 'blue',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.tun,
      tunRect,
      radius: rEntry,
      knobH: knobSub,
      kwCap: kwCap,
      gradient: 'purple',
      tier: _BlockTier.sub,
    ),
  );
  final bY = aY + 182 + rowGap;
  final sysRect = Rect.fromLTWH(0, bY, colW, 188);
  pieces.add(
    _PieceLayout(
      BlockPiece.sysProxy,
      sysRect,
      radius: rCluster,
      knobH: knobSub,
      kwCap: kwCap,
      gradient: 'teal',
      tier: _BlockTier.sub,
    ),
  );
  final leftBottom = bY + 188;

  // Right column: node selection, current node, the
  // three statistics in the user's order, intranet
  // IP, unlock/toolbox.
  final groupRect = Rect.fromLTWH(rx, 0, rightW, 200);
  pieces.add(
    _PieceLayout(
      BlockPiece.group,
      groupRect,
      radius: rGroup,
      knobH: knobSub,
      kwCap: kwCap,
      gradient: 'blue',
      tier: _BlockTier.sub,
    ),
  );
  final nodeY = 200 + rowGap;
  final nodeRect = Rect.fromLTWH(rx, nodeY, rightW, 168);
  pieces.add(
    _PieceLayout(
      BlockPiece.nodeLine,
      nodeRect,
      radius: rNode,
      knobH: knobMain,
      kwCap: kwCap,
      gradient: 'node',
      tier: _BlockTier.main,
    ),
  );
  final statsY = nodeY + 168 + rowGap;
  final sWidths = _distribute(rightW - 2 * innerGap, const [216, 216, 240]);
  var sx = rx;
  Rect sRect(int i) {
    final rect = Rect.fromLTWH(sx, statsY, sWidths[i], 200);
    sx += sWidths[i] + innerGap;
    return rect;
  }

  final trafficRect = sRect(0);
  final connRect = sRect(1);
  final memoryRect = sRect(2);
  // T565: the statistics' sideways chain is gone —
  // clean tiles, as on the phone.
  pieces.add(
    _PieceLayout(
      BlockPiece.todayTraffic,
      trafficRect,
      radius: rStats,
      knobH: knobSub,
      kwCap: kwCap,
      gradient: 'purple',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.connections,
      connRect,
      radius: rStats,
      knobH: knobSub,
      kwCap: kwCap,
      gradient: 'blue',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.memory,
      memoryRect,
      radius: rStats,
      knobH: knobSub,
      kwCap: kwCap,
      gradient: 'blue3',
      tier: _BlockTier.sub,
    ),
  );
  final ipY = statsY + 200 + rowGap;
  final ipRect = Rect.fromLTWH(rx, ipY, rightW, 86);
  pieces.add(
    _PieceLayout(
      BlockPiece.intranet,
      ipRect,
      radius: rIp,
      knobH: knobIp,
      kwCap: kwCap,
      gradient: 'blue3',
      tier: _BlockTier.sub,
    ),
  );
  final pairY = ipY + 86 + rowGap;
  final pWidths = _distribute(rightW - innerGap, const [222, 464]);
  final unlockRect = Rect.fromLTWH(rx, pairY, pWidths[0], 182);
  final toolboxRect = Rect.fromLTWH(
    rx + pWidths[0] + innerGap,
    pairY,
    pWidths[1],
    182,
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.unlock,
      unlockRect,
      radius: rPair,
      knobH: knobSub,
      kwCap: kwCap,
      gradient: 'magenta',
      tier: _BlockTier.sub,
    ),
  );
  pieces.add(
    _PieceLayout(
      BlockPiece.toolbox,
      toolboxRect,
      radius: rPair,
      knobH: knobSub,
      kwCap: kwCap,
      gradient: 'orange',
      tier: _BlockTier.sub,
    ),
  );
  final rightBottom = pairY + 182;

  // Middle column: the subscription. With usage data
  // it stands 1000 units tall — its content seats are
  // compressed to that height (see _subVisualsDesktop);
  // without, the block compacts to its content (T540:
  // the name/update head plus the speed rows, ≈470
  // units) — the content layer seats the speed rows
  // by the same predicate, so layout and content
  // never disagree.
  const subFullHeight = 1000.0;
  final subH = subHasUsage ? subFullHeight : 470.0;
  final subRect = Rect.fromLTWH(mx, 0, colW, subH);
  pieces.add(
    _PieceLayout(
      BlockPiece.subscription,
      subRect,
      radius: rSub,
      knobH: knobMain,
      kwCap: kwCap,
      gradient: 'sub',
      tier: _BlockTier.main,
    ),
  );

  // Zodiac strip spanning left + middle, seated
  // under THOSE two columns: its top follows the
  // taller of the left column and the subscription,
  // never the right column (the strip's width ends
  // before the right column starts, so the two can
  // never collide). Clean outline since T565. The
  // strip's two cell rows keep the desktop discs at
  // their own size.
  final zodiacY = math.max(leftBottom, subH) + rowGap;
  final zodiacRect = Rect.fromLTWH(0, zodiacY, colW + colGap + colW, 212);
  pieces.add(
    _PieceLayout(
      BlockPiece.zodiac,
      zodiacRect,
      radius: rZodiac,
      knobH: knobZodiac,
      kwCap: kwCap,
      gradient: 'zodiac',
      tier: _BlockTier.zodiac,
    ),
  );
  final totalH = math.max(zodiacY + 212, rightBottom);

  return _PanelLayout(Size(rx + rightW, totalH), pieces);
}

/// T549 A4 (user ruling 2026-12-06), solver口径
/// replaced by T551 (user's real-device finding,
/// 2026-12-06): the home's one-screen fit is
/// constructive, not best-effort — the fixed layout,
/// with the watermark trio's anchored band reserved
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
}) => switch (kind) {
  HomeLayoutKind.stack => _phoneLayout(gapScale),
  HomeLayoutKind.duo => _duoLayout(gapScale),
  HomeLayoutKind.trio => _trioLayout(gapScale),
  HomeLayoutKind.wide => _desktopLayout(gapScale, subHasUsage: subHasUsage),
};

/// Picks the layout kind for a surface. The wide
/// layout stays while its smallest text (30 design
/// units) renders at a readable 12 logical pixels or
/// more; below that, whichever reflow paints larger
/// (the roomier scale wins) — duo on tall surfaces,
/// trio on wide-short ones. A phone-class surface
/// always takes the stack.
HomeLayoutKind chooseHomeLayoutKind({
  required bool desktopClass,
  required double availWidth,
  required double heightBudget,
  required double gapScale,
  required bool subHasUsage,
}) {
  if (!desktopClass) return HomeLayoutKind.stack;
  double scaleOf(HomeLayoutKind kind) {
    final layout = _layoutForKind(kind, gapScale, subHasUsage: subHasUsage);
    return math.min(
      availWidth / layout.size.width,
      heightBudget / layout.size.height,
    );
  }

  if (30 * scaleOf(HomeLayoutKind.wide) >= 12) return HomeLayoutKind.wide;
  return scaleOf(HomeLayoutKind.trio) > scaleOf(HomeLayoutKind.duo)
      ? HomeLayoutKind.trio
      : HomeLayoutKind.duo;
}

({double gapScale, double scale, Size size, HomeLayoutKind kind})
solveBlockHomeFit({
  required bool desktop,
  required double availWidth,
  required double heightBudget,
  required double userGapScale,
  required bool subHasUsage,
}) {
  final gs = userGapScale.clamp(0.5, 1.75);
  final kind = chooseHomeLayoutKind(
    desktopClass: desktop,
    availWidth: availWidth,
    heightBudget: heightBudget,
    gapScale: gs,
    subHasUsage: subHasUsage,
  );
  final layout = _layoutForKind(kind, gs, subHasUsage: subHasUsage);
  final scale = math.min(
    availWidth / layout.size.width,
    heightBudget / layout.size.height,
  );
  return (gapScale: gs, scale: scale, size: layout.size, kind: kind);
}

/// Paints every piece's surface: two-layer drop
/// shadow, the translucent backing, the tier-alpha
/// gradient, the main blocks' top glow, the outline
/// stroke and the top/bottom rim light — the
/// generator's layer order, in design units (the
/// canvas arrives pre-scaled).
class _BlockPainter extends CustomPainter {
  final List<_PieceLayout> pieces;
  final BlockPalette palette;
  final double opacityRatio;
  final bool desktop;
  final double designWidth;

  const _BlockPainter({
    required this.pieces,
    required this.palette,
    required this.opacityRatio,
    required this.desktop,
    required this.designWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // The pieces are laid out in design units; the
    // canvas arrives at the panel's logical size.
    final s = size.width / designWidth;
    canvas.scale(s, s);
    final strokeW = desktop ? 2.0 : 0.625;
    final rimW = desktop ? 2.5 : 1.0;
    for (final piece in pieces) {
      final path = _piecePath(piece);
      final rect = piece.rect;
      // Far then near shadow (the generator's two
      // drop-shadows, far first) — clipped to OUTSIDE
      // the piece. T532 root cause of the "solid block"
      // defect: unclipped, a silhouette shifted only
      // 11/1 units with a soft blur still lies almost
      // fully UNDER the piece's own fill, so the two
      // shadow alphas (≈0.64 composite) stacked beneath
      // the backing + gradient and pushed every block's
      // real composite to ≈0.85–0.89 — the fill tokens
      // said translucent, the pixels were solid. A drop
      // shadow belongs outside the silhouette; the clip
      // keeps the exterior depth cue pixel-identical and
      // lets the interior composite be the fill's own.
      final shadowClip = Path.combine(
        PathOperation.difference,
        Path()..addRect(rect.inflate(desktop ? 48 : 24)),
        path,
      );
      canvas.save();
      canvas.clipPath(shadowClip);
      canvas.save();
      // T568: the plump families (sub tier) sit on a
      // larger, softer far shadow — the sample's
      // 14-unit drop with its wide blur — so the
      // rounded solid lifts off the page; the other
      // tiers keep the standing shadow.
      final plump = piece.tier == _BlockTier.sub;
      canvas.translate(0, plump ? (desktop ? 28 : 14) : (desktop ? 22 : 11));
      canvas.drawPath(
        path,
        Paint()
          ..color = palette.shadowColor.withValues(
            alpha: palette.shadowFarAlpha,
          )
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            plump ? (desktop ? 32 : 16) : (desktop ? 19 : 9.5),
          ),
      );
      canvas.restore();
      canvas.save();
      canvas.translate(0, desktop ? 2 : 1);
      canvas.drawPath(
        path,
        Paint()
          ..color = palette.shadowColor.withValues(
            alpha: palette.shadowNearAlpha,
          )
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            desktop ? 1.5 : 0.75,
          ),
      );
      canvas.restore();
      canvas.restore();
      // Backing, then the tier gradient. T532: the
      // controlled quantity is the COMPOSITE alpha of
      // the two layers, clamped to [0.30, 0.88] — the
      // old path clamped the gradient alone at 0.97,
      // which let a high user opacity setting (ratio
      // up to 1.68) saturate the composite to ≈0.98:
      // a literally solid block. Solving the gradient
      // alpha back out of the clamped composite keeps
      // every setting translucent-but-there.
      canvas.drawPath(
        path,
        Paint()..color = palette.backFill.withValues(alpha: palette.backAlpha),
      );
      final back = palette.backAlpha;
      final rawGradient = (palette._tierAlpha(piece.tier) * opacityRatio).clamp(
        0.0,
        1.0,
      );
      final composite = (1 - (1 - back) * (1 - rawGradient)).clamp(0.30, 0.88);
      final alpha = 1 - (1 - composite) / (1 - back);
      final (c1, c2) = palette.gradients[piece.gradient]!;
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
      // Top sheen (T557: every tier, strength per
      // [_sheenAlpha]) — a soft light falloff from the
      // top edge that models the surface as a body, not
      // a decal. One extra gradient fill per piece, no
      // blur, no new pass structure.
      // T568: the sub tier's sheen becomes the
      // sample's dome — the crown stays bright a
      // little longer, the face clears through the
      // middle, and a soft shade settles at the
      // bottom edge, so the plump cards read as
      // rounded solids rather than lit decals. The
      // main and zodiac tiers keep the T557 sheen.
      if (piece.tier == _BlockTier.sub) {
        canvas.drawPath(
          path,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.44, 0.62, 1],
              colors: [
                const Color(
                  0xFFFFFFFF,
                ).withValues(alpha: palette.plumpSheenOp),
                const Color(
                  0xFFFFFFFF,
                ).withValues(alpha: palette.plumpSheenOp * 0.3),
                const Color(0xFFFFFFFF).withValues(alpha: 0),
                const Color(
                  0xFF000000,
                ).withValues(alpha: palette.plumpShadeOp),
              ],
            ).createShader(rect),
        );
      } else {
        canvas.drawPath(
          path,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.55],
              colors: [
                const Color(
                  0xFFFFFFFF,
                ).withValues(alpha: palette._sheenAlpha(piece.tier)),
                const Color(0xFFFFFFFF).withValues(alpha: 0),
              ],
            ).createShader(rect),
        );
      }
      // Outline stroke.
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW
          ..color = const Color(0xFFFFFFFF).withValues(alpha: palette.strokeOp),
      );
      // Rim light: the same outline stroked through
      // a top window and a bottom window.
      canvas.save();
      canvas.clipPath(path);
      final rimTop = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimW
        ..color = const Color(0xFFFFFFFF).withValues(alpha: palette.rimTopOp);
      canvas.save();
      canvas.clipRect(
        Rect.fromLTWH(
          rect.left - rimW,
          rect.top - rimW,
          rect.width + 2 * rimW,
          rect.height * 0.30 + rimW,
        ),
      );
      canvas.drawPath(path, rimTop);
      canvas.restore();
      final rimBot = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimW
        ..color = palette.rimBotColor.withValues(alpha: palette.rimBotOp);
      canvas.save();
      canvas.clipRect(
        Rect.fromLTWH(
          rect.left - rimW,
          rect.top + rect.height * 0.76,
          rect.width + 2 * rimW,
          rect.height * 0.24 + rimW,
        ),
      );
      canvas.drawPath(path, rimBot);
      canvas.restore();
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BlockPainter oldDelegate) =>
      oldDelegate.pieces != pieces ||
      oldDelegate.palette != palette ||
      oldDelegate.opacityRatio != opacityRatio ||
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
  /// applied, with the 11-unit floor (at the
  /// reference width that is 11dp — the fusion
  /// spec's body-text floor).
  double fs(double design) => math.max(design * fontScale, 11.0) * scale;

  Color get title => labelColor ?? palette.title;
  Color get aux => labelColor ?? palette.aux;
  Color get off => palette.off;
  Color get icon => palette.icon;

  TextStyle style(
    double design,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontSize: fs(design),
      fontWeight: weight,
      color: color,
      height: 1.2,
      letterSpacing: letterSpacing,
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
  }) {
    return Text(
      value,
      textAlign: align,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.clip,
      style: style(design, color, weight: weight, letterSpacing: letterSpacing),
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
    final knob = height - 6;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        color: on ? palette.switchTrack : palette.off.withValues(alpha: 0.38),
      ),
      child: AnimatedAlign(
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        duration: context.motionDuration(const Duration(milliseconds: 180)),
        curve: AppCurves.standard,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Container(
            width: knob,
            height: knob,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? palette.switchThumb : const Color(0xFFFFFFFF),
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One-line text that only ever shrinks to fit
/// (never truncates): the subscription name's rule
/// from the design spec — fit by reduction, floor
/// at the 11-unit body minimum.
class _FitText extends StatelessWidget {
  final String value;
  final TextStyle style;
  final double minFontSize;
  final TextAlign textAlign;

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

  const _FitText({
    required this.value,
    required this.style,
    required this.minFontSize,
    this.textAlign = TextAlign.start,
    this.emojiAware = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var size = style.fontSize!;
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
          if (painter.width > constraints.maxWidth && painter.width > 0) {
            // The 0.97 factor covers the metric noise
            // between the measuring painter and the real
            // paragraph (hinting at the reduced size, CJK
            // advances): a line fitted to the exact pixel
            // can still paint a hair wider than its slot.
            size = math.max(
              minFontSize,
              size * constraints.maxWidth / painter.width * 0.97,
            );
          }
        }
        final fitted = style.copyWith(fontSize: size);
        if (emojiAware && EmojiText.hasEmoji(value)) {
          return Text.rich(
            TextSpan(children: EmojiText.buildSpans(value, fitted)),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            textAlign: textAlign,
          );
        }
        return Text(
          value,
          maxLines: 1,
          softWrap: false,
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
    final nDir = Offset(math.cos(tilt - math.pi / 2), math.sin(tilt - math.pi / 2));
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
    canvas.drawPath(
      needle(northTip, center),
      Paint()..color = value,
    );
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
    canvas.drawCircle(
      center,
      s * 0.335,
      rimPaint..strokeWidth = s * 0.060,
    );
    // Inner rim — the finer second ring.
    canvas.drawCircle(
      center,
      s * 0.262,
      rimPaint..strokeWidth = s * 0.028,
    );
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
      canvas.drawLine(polar(s * 0.075, angle), polar(s * 0.335, angle), spokePaint);
      // Handle peg: proud of the rim, knob-ended.
      canvas.drawLine(polar(s * 0.30, angle), polar(s * 0.455, angle), pegPaint);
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

/// T538: the node line's speed-test button zone, in
/// panel design coordinates (the caller scales it
/// with the piece). It hugs the button seats
/// _PieceContent._nodeLine paints — phone: 30 across
/// at the right end inside 14 of padding; desktop:
/// 92 across centred on (620, 90) — with a few units
/// of margin on every side, and stays clear of the
/// latency value and the 'current node' label, which
/// belong to the row body.
Rect _nodeTestZone(Rect piece, bool desktop) {
  if (desktop) {
    // The button is right-anchored in the piece
    // (right 34, diameter 92, centre 90 from the
    // top), so the zone anchors to the right edge
    // too — the old left-anchored 566 offset was
    // calibrated to the pre-T563 700-wide seat and
    // missed the button in its 760-wide column.
    return Rect.fromLTWH(piece.right - 134, piece.top + 36, 108, 108);
  }
  return Rect.fromLTWH(piece.right - 52, piece.top + 2, 52, piece.height - 4);
}

/// T570: the switch hit zone for the two switch
/// blocks (VPN / system proxy), in panel design
/// coordinates like [_nodeTestZone]. The blocks'
/// body tap opens their settings sheets now, so the
/// switch — painted inside the piece content, with
/// no gesture handling of its own — gets its own
/// zone riding on top of the body overlay. Each
/// zone hugs the seat _PieceContent paints, with a
/// few units of margin that stay clear of the state
/// word beside the switch.
Rect _switchZone(Rect piece, BlockPiece kind, bool desktop) {
  if (desktop) {
    if (kind == BlockPiece.tun) {
      // The 96x50 switch seats at (60, 143) — in
      // this width the state word's seat overlaps
      // the switch's right end, so the zone sides
      // with the painted switch and covers that
      // overlap. Below, the zone follows the
      // switch past the piece's bottom edge into
      // the row gap, where the painted track
      // already reaches.
      return Rect.fromLTWH(piece.left + 48, piece.top + 133, 114, 68);
    }
    // The 120x68 switch seats at (right 20, 118);
    // the state word ends 12 units left of it.
    return Rect.fromLTWH(piece.right - 150, piece.top + 108, 142, 80);
  }
  if (kind == BlockPiece.sysProxy) {
    // One row, vertically centred: the switch (46
    // across in the pair seat, 51 at full width)
    // ends 10/14 units short of the right edge, the
    // state word 6/8 units left of it. The zone is
    // the right strip over a band centred on the
    // row — clear of the word, clear of the label.
    final pair = piece.width < 300;
    final strip = pair ? 61.0 : 71.0;
    final band = pair ? 37.0 : 40.0;
    return Rect.fromLTWH(
      piece.right - strip,
      piece.center.dy - band / 2,
      strip,
      band,
    );
  }
  // VPN, phone kinds: the block composes in two
  // lines — glyph/state word/switch, then the
  // label — centred vertically as one unit, which
  // seats the 46x25 switch's centre ~13 units
  // above the piece's centre at every font scale
  // and text scaler in the supported envelope. The
  // switch is right-anchored, 9 units short of the
  // right edge; the state word ends 7 units left
  // of it, so the zone's left margin stays at 6.
  return Rect.fromLTWH(piece.right - 61, piece.center.dy - 32, 61, 36);
}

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

  const BlockHomePanel({
    super.key,
    required this.data,
    this.gapScaleOverride,
    this.layoutKindOverride,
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
      palette = palette.withThemeColors(
        valueColor: zodiac.accent,
        switchTrack: track ?? zodiac.accent,
        switchThumb: thumb ?? const Color(0xFFFFFFFF),
      );
    }
    final ratio =
        PorcelainSurface.alphaFor(brightness, data.opacitySetting) /
        PorcelainSurface.alphaFor(brightness, PorcelainSurface.defaultSetting);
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
        final layout = _layoutForKind(
          kind,
          gapScale,
          subHasUsage: data.remainingValue != null,
        );
        final scale = constraints.maxWidth / layout.size.width;
        final ink = _BlockInk(
          scale: scale,
          palette: palette,
          labelColor: data.labelColor,
          fontScale: data.fontScale.clamp(0.90, 1.25),
          halo: data.customBackgroundActive,
        );
        return SizedBox(
          width: constraints.maxWidth,
          height: layout.size.height * scale,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _BlockPainter(
                    pieces: layout.pieces,
                    palette: palette,
                    opacityRatio: ratio,
                    desktop: desktop,
                    designWidth: layout.size.width,
                  ),
                ),
              ),
              for (final piece in layout.pieces)
                Positioned.fromRect(
                  rect: _scaleRect(piece.rect, scale),
                  child: _PieceContent(
                    piece: piece.piece,
                    desktop: desktop,
                    ink: ink,
                    data: data,
                    switchOnWord: switchOnWord,
                    switchOffWord: switchOffWord,
                    size: piece.rect.size,
                  ),
                ),
              for (final piece in layout.pieces)
                if (_wholePieceTap(piece.piece) != null)
                  Positioned.fromRect(
                    rect: _scaleRect(piece.rect, scale),
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: _wholePieceTap(piece.piece),
                      onLongPress: _wholePieceLongPress(piece.piece),
                    ),
                  ),
              // T538: the node line is the one piece with
              // two tap actions — its body opens the
              // current exit IP's detail (the mapping
              // above), while the round speed-test
              // button at its right end keeps the delay
              // test. The button's zone rides on top of
              // the body overlay, so a tap there lands
              // on the test; everywhere else on the row
              // the body action wins.
              for (final piece in layout.pieces)
                if (piece.piece == BlockPiece.nodeLine)
                  Positioned.fromRect(
                    rect: _scaleRect(_nodeTestZone(piece.rect, desktop), scale),
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: data.onTestNode,
                    ),
                  ),
              // T570: the two switch blocks split their
              // taps the same way the node line does —
              // the body tap opens the block's settings
              // sheet (the mapping above), while the
              // switch's own zone rides on top of the
              // body overlay and keeps the toggle. A
              // tap on the switch never opens the
              // sheet; a tap anywhere else on the block
              // never toggles.
              for (final piece in layout.pieces)
                if (piece.piece == BlockPiece.tun ||
                    piece.piece == BlockPiece.sysProxy)
                  Positioned.fromRect(
                    rect: _scaleRect(
                      _switchZone(piece.rect, piece.piece, desktop),
                      scale,
                    ),
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: piece.piece == BlockPiece.tun
                          ? data.onToggleTun
                          : data.onToggleSysProxy,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  VoidCallback? _wholePieceTap(BlockPiece piece) => switch (piece) {
    BlockPiece.hero => data.onPower,
    BlockPiece.mode => data.onMode,
    BlockPiece.tun => data.onTunSettings,
    BlockPiece.toolbox => data.onToolbox,
    BlockPiece.sysProxy => data.onSysProxySettings,
    BlockPiece.unlock => data.onUnlock,
    BlockPiece.group => data.onSelectNode,
    BlockPiece.intranet => data.onIntranetIp,
    BlockPiece.connections => data.onConnections,
    BlockPiece.todayTraffic => data.onTodayTraffic,
    BlockPiece.memory => data.onMemory,
    BlockPiece.nodeLine => data.onNodeInfo,
    BlockPiece.zodiac || BlockPiece.subscription => null,
  };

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
String? _loadedSwitchWord(bool on) {
  try {
    return on ? appLocalizations.homeSwitchOn : appLocalizations.homeSwitchOff;
  } catch (_) {
    return null;
  }
}

class _PieceContent extends StatelessWidget {
  final BlockPiece piece;
  final bool desktop;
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
  }) {
    return _FitText(
      value: value,
      style: ink.style(design, color, weight: weight),
      minFontSize: ink.fs(design) * 0.35,
      textAlign: align,
      emojiAware: emoji,
    );
  }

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

  @override
  Widget build(BuildContext context) {
    return switch (piece) {
      BlockPiece.hero => _hero(),
      BlockPiece.mode => _entryRow(
        Icons.layers_outlined,
        data.modeLabel,
        iconSize: desktop ? 70 : 27,
        labelSize: desktop ? 54 : 20,
      ),
      BlockPiece.tun => _tun(),
      BlockPiece.toolbox => _entryRow(
        Icons.work_outline,
        data.toolboxLabel,
        iconSize: desktop ? 70 : 27,
        labelSize: desktop ? 54 : 20,
      ),
      BlockPiece.sysProxy => _sysProxy(),
      BlockPiece.unlock => _unlock(),
      BlockPiece.group => _group(),
      BlockPiece.intranet => _intranet(),
      BlockPiece.connections => _stat(
        Icons.people_outline,
        data.connectionsLabel,
        data.connectionsValue,
        desktop ? 62 : 24,
      ),
      BlockPiece.todayTraffic => _stat(
        Icons.swap_vert,
        data.todayTrafficLabel,
        data.todayTrafficValue,
        desktop ? 50 : 20,
      ),
      BlockPiece.memory => _stat(
        Icons.memory,
        data.memoryLabel,
        data.memoryValue,
        desktop ? 44 : 16.5,
      ),
      BlockPiece.nodeLine => _NodeTestHold(
        testing: data.nodeTesting,
        builder: (held) => _nodeLine(held),
      ),
      BlockPiece.zodiac => _zodiac(context),
      BlockPiece.subscription => _subscription(context),
    };
  }

  Widget _entryRow(
    IconData iconData,
    String label, {
    required double iconSize,
    required double labelSize,
  }) {
    if (desktop) {
      // Sample geometry: glyph centred at y=92,
      // label baseline 170 centred.
      return Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: u(92 - iconSize / 2),
            child: Center(child: ink.iconWidget(iconData, iconSize, ink.icon)),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: u(170 - (labelSize * 0.95 + labelSize * 0.1)),
            child: Center(
              child: SizedBox(
                width: size.width * ink.scale - u(16),
                child: _fit(
                  label,
                  labelSize,
                  ink.title,
                  weight: FontWeight.w700,
                  align: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ink.iconWidget(iconData, iconSize, ink.icon),
          SizedBox(width: u(8)),
          Flexible(
            child: _fit(label, labelSize, ink.title, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    final statusColor = data.statusLit ? palette.valueColor : ink.title;
    if (desktop) {
      // T540: flow layout replaces the samples' absolute
      // text seats (the T530 phone pattern, at desktop
      // sizes). The seats never moved while the text
      // scales with the font-size setting, so the status
      // value's line box (top 144, 74pt × 1.2) reached
      // design 233 while the duration value's seat
      // started at 224 — a 9-unit overlap at fontScale
      // 1.0, ~31 at the 1.25 clamp, the glyphs colliding
      // exactly as the user's photo shows (00:05:22
      // printed over the status value). Now the label,
      // value, duration row and hint stack in one column
      // inside a scale-down net: the rows can never
      // touch, and if the font scale inflates the stack
      // past the block the whole stack shrinks as one
      // unit, the block's geometry unmoved. The power
      // glyph's seat (51, 38, 128) and the badge's seat
      // (right 45, top 62) are the samples' own, kept
      // verbatim; the label keeps its old slot width
      // (225..560, clear of the badge) via the padding.
      return Stack(
        children: [
          Positioned(
            left: u(51),
            top: u(38),
            child: ink.iconWidget(Icons.power_settings_new, 128, ink.icon),
          ),
          Positioned(right: u(45), top: u(62), child: _statusBadge(60)),
          Positioned(
            left: u(45),
            top: u(40),
            right: u(38),
            bottom: u(6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: u(617),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: u(180), right: u(102)),
                      child: _fit(
                        data.statusLabel,
                        56,
                        ink.title,
                        weight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: u(6)),
                    Padding(
                      padding: EdgeInsets.only(left: u(180)),
                      child: _fit(
                        data.statusValue,
                        74,
                        statusColor,
                        weight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: u(12)),
                    Row(
                      children: [
                        SizedBox(width: u(65)),
                        ink.iconWidget(Icons.schedule, 44, ink.aux),
                        SizedBox(width: u(15)),
                        _fit(data.durationLabel, 36, ink.aux),
                        const Spacer(),
                        Flexible(
                          child: _fit(
                            data.durationText ?? '—',
                            72,
                            data.durationText != null
                                ? palette.valueColor
                                : ink.aux,
                            weight: FontWeight.w800,
                            align: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: u(8)),
                    _fit(data.powerHint, 30, ink.off),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }
    // T530: flow layout replaces the sample's absolute
    // text seats. The old seats were fixed design
    // coordinates while the text itself scales with the
    // system font scale (clamped to 1.4 by the app), so
    // on a real phone the status value painted over the
    // label's last glyph and the duration ran off the
    // block's right edge. Now the title row's segments
    // (power glyph / status label / status value /
    // badge) share one row by flex with shrink-to-fit
    // text, the duration takes its own right-aligned
    // line, and the hint its own line; the _net net
    // scales the whole stack down as one unit if the
    // scaler still inflates it past the block. Sample
    // geometry kept: power glyph at the left, status
    // pair on the first line, duration second, hint
    // last.
    return _net(
      Padding(
        padding: EdgeInsets.fromLTRB(u(16), u(6), u(14), u(5)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ink.iconWidget(Icons.power_settings_new, 36, ink.icon),
                SizedBox(width: u(10)),
                Flexible(
                  child: _fit(
                    data.statusLabel,
                    19,
                    ink.title,
                    weight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: u(8)),
                Flexible(
                  child: _fit(
                    data.statusValue,
                    22,
                    statusColor,
                    weight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: u(8)),
                _statusBadge(22),
              ],
            ),
            SizedBox(height: u(5)),
            Row(
              children: [
                SizedBox(width: u(44)),
                ink.iconWidget(Icons.schedule, 15, ink.aux),
                SizedBox(width: u(5)),
                _fit(data.durationLabel, 14, ink.aux),
                const Spacer(),
                Flexible(
                  child: _fit(
                    data.durationText ?? '—',
                    25,
                    data.durationText != null ? palette.valueColor : ink.aux,
                    weight: FontWeight.w800,
                    align: TextAlign.end,
                  ),
                ),
              ],
            ),
            SizedBox(height: u(4)),
            _fit(data.powerHint, 11, ink.off),
          ],
        ),
      ),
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
    weight: FontWeight.w700,
    align: align,
  );

  Widget _tun() {
    final label = desktop ? data.tunLabel : data.tunCompactLabel;
    final labelColor = data.tunOn ? ink.title : ink.off;
    if (desktop) {
      // Sample geometry: NIC glyph centred at
      // (108, 66), label baseline 122 centred, the
      // 96x50 switch centred at (108, 168) with the
      // state word ending at x=50 on baseline 180.
      return Stack(
        children: [
          Positioned(
            left: u(81),
            top: u(39),
            child: ink.iconWidget(Icons.monitor_outlined, 54, ink.icon),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: u(75.8),
            child: Center(
              child: SizedBox(
                width: size.width * ink.scale - u(20),
                child: _fit(
                  label,
                  44,
                  labelColor,
                  weight: FontWeight.w700,
                  align: TextAlign.center,
                ),
              ),
            ),
          ),
          Positioned(
            right: u(166),
            top: u(144.3),
            child: _stateWord(data.tunOn, 34),
          ),
          Positioned(
            left: u(60),
            top: u(143),
            child: _BlockSwitch(
              on: data.tunOn,
              width: u(96),
              height: u(50),
              palette: palette,
            ),
          ),
        ],
      );
    }
    // T530: flow layout (was absolute seats — at the
    // real phone's text scale the state word slid under
    // the label and the switch).
    // T532 (user ruling 2026-12-05: 「VPN字太小」): the
    // stacked glyph-over-label cluster squeezed the
    // label into the row's leftover (~35 units), and the
    // shrink-to-fit floor halved it against its row
    // mates （规则/工具箱 at 20). The block now composes
    // in two lines — glyph + state word + switch on the
    // first, the label on its own full-width line at the
    // row mates' own 20 — so 'VPN' paints at the same
    // visual weight as its neighbours; the _net net
    // guards the whole composition.
    return _net(
      Padding(
        padding: EdgeInsets.symmetric(horizontal: u(9), vertical: u(4)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ink.iconWidget(Icons.monitor_outlined, 19, ink.icon),
                // T532 item 8 follow-up: the state word is
                // localized now and no longer a guaranteed
                // single glyph — in a fixed seat a long word
                // (or the 1.4 text scale) would push the
                // switch out of the block. The word takes the
                // row's leftover as an end-aligned flex child
                // instead: it hugs the switch exactly as
                // before when it fits and shrinks (never
                // clips, never overflows) when it does not.
                Expanded(
                  child: _stateWord(data.tunOn, 13, align: TextAlign.end),
                ),
                SizedBox(width: u(7)),
                _BlockSwitch(
                  on: data.tunOn,
                  width: u(54),
                  height: u(32),
                  palette: palette,
                ),
              ],
            ),
            SizedBox(height: u(2)),
            _fit(label, 20, labelColor, weight: FontWeight.w700),
          ],
        ),
      ),
    );
  }

  Widget _sysProxy() {
    // The sample dims the label while the proxy is
    // off (opacity 0.55) and prints the state word
    // left of the switch.
    final labelColor = data.sysProxyOn
        ? ink.title
        : ink.title.withValues(alpha: 0.55);
    if (desktop) {
      // Sample geometry: nodes glyph centre
      // (72, 100), label baseline 116 at x=132, the
      // state word ending at x=312 on baseline 164,
      // the 120x68 switch centred at (384, 152).
      return Stack(
        children: [
          Positioned(
            left: u(41),
            top: u(69),
            child: ink.iconWidget(Icons.share_outlined, 62, ink.icon),
          ),
          Positioned(
            left: u(132),
            top: u(73.1),
            width: u(185),
            child: _fit(
              data.sysProxyLabel,
              46,
              labelColor,
              weight: FontWeight.w700,
            ),
          ),
          Positioned(
            right: u(152),
            top: u(128.3),
            child: _stateWord(data.sysProxyOn, 34),
          ),
          Positioned(
            right: u(20),
            top: u(118),
            child: _BlockSwitch(
              on: data.sysProxyOn,
              width: u(120),
              height: u(68),
              palette: palette,
            ),
          ),
        ],
      );
    }
    // T530: flow layout (was absolute seats — the state
    // word sat flush against the label with no gap at
    // the real phone's text scale). One row, token gaps:
    // glyph / label / state word / switch, the label
    // shrinking to fit whatever room the row leaves.
    // T565: in the pair seat (half width) the row runs
    // a touch tighter — smaller switch and glyph, same
    // four elements, nothing dropped.
    final pair = size.width < 300;
    return _net(
      Padding(
        padding: EdgeInsets.symmetric(horizontal: u(pair ? 10 : 14)),
        child: Row(
          children: [
            ink.iconWidget(
              Icons.share_outlined,
              pair ? 23 : 25,
              ink.icon,
            ),
            SizedBox(width: u(pair ? 8 : 10)),
            Flexible(
              child: _fit(
                data.sysProxyLabel,
                19,
                labelColor,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(width: u(pair ? 6 : 8)),
            _stateWord(data.sysProxyOn, 14),
            SizedBox(width: u(pair ? 6 : 8)),
            _BlockSwitch(
              on: data.sysProxyOn,
              width: u(54),
              height: u(32),
              palette: palette,
            ),
          ],
        ),
      ),
    );
  }

  Widget _unlock() {
    if (desktop) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ink.iconWidget(Icons.smart_display_outlined, 58, ink.icon),
            SizedBox(height: u(10)),
            SizedBox(
              width: size.width * ink.scale - u(24),
              child: _fit(
                data.unlockLabel,
                40,
                ink.title,
                weight: FontWeight.w700,
                align: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }
    // T530: flow row (glyph + shrinking label), the
    // sample's left-anchored arrangement kept.
    return _net(
      Padding(
        padding: EdgeInsets.only(left: u(13.5), right: u(8)),
        child: Row(
          children: [
            ink.iconWidget(Icons.smart_display_outlined, 22, ink.icon),
            SizedBox(width: u(6)),
            Flexible(
              child: _fit(
                data.unlockLabel,
                16.5,
                ink.title,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      alignment: Alignment.centerLeft,
    );
  }

  Widget _group() {
    if (desktop) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: u(36), vertical: u(22)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: u(126),
              child: Padding(
                padding: EdgeInsets.only(top: u(38)),
                child: Icon(
                  Icons.location_on_outlined,
                  size: u(70),
                  color: palette.accent,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: u(14)),
                  _fit(data.groupLabel, 38, ink.aux, weight: FontWeight.w500),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: _fit(
                          data.groupName,
                          54,
                          ink.title,
                          weight: FontWeight.w800,
                        ),
                      ),
                      if (data.groupLocation.isNotEmpty) ...[
                        SizedBox(width: u(16)),
                        Flexible(
                          child: _fit(
                            data.groupLocation,
                            36,
                            ink.aux,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    // T530: flow layout (was absolute seats — the three
    // lines collided pairwise at the real phone's text
    // scale and the location clipped). Pin glyph at the
    // left in the accent colour; the label / group name /
    // location stack in a real column, each line
    // shrink-to-fit on its own row. T565: the pair seat
    // (half width) runs the same stack a touch tighter;
    // a long node name still shrink-fits whole — the
    // pair never truncates (T565 acceptance).
    final pair = size.width < 300;
    return _net(
      Padding(
        padding: EdgeInsets.fromLTRB(
          u(pair ? 12 : 15),
          u(6),
          u(pair ? 8 : 10),
          u(5),
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: u(pair ? 23 : 26),
              color: palette.accent,
            ),
            SizedBox(width: u(pair ? 8 : 11)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fit(data.groupLabel, 14, ink.aux),
                  SizedBox(height: u(1)),
                  _fit(data.groupName, 22, ink.title, weight: FontWeight.w800),
                  if (data.groupLocation.isNotEmpty) ...[
                    SizedBox(height: u(1)),
                    _fit(data.groupLocation, 13, ink.aux),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _intranet() {
    if (desktop) {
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
                weight: FontWeight.w800,
                align: TextAlign.end,
              ),
            ),
          ],
        ),
      );
    }
    // T530: flow layout — share glyph at the left,
    // label over value in a real column, both lines
    // shrink-to-fit (the value is the masked face,
    // e.g. '192.16…', by the privacy rule).
    return _net(
      Padding(
        padding: EdgeInsets.fromLTRB(u(16), u(6), u(8), u(5)),
        child: Row(
          children: [
            Icon(Icons.share_outlined, size: u(23), color: palette.accent),
            SizedBox(width: u(8)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fit(data.intranetLabel, 14, ink.aux),
                  SizedBox(height: u(1)),
                  _fit(
                    data.intranetValue,
                    21,
                    palette.valueColor,
                    weight: FontWeight.w800,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(
    IconData iconData,
    String label,
    String value,
    double valueSize,
  ) {
    if (desktop) {
      // Sample geometry: glyph centred at the top
      // (centre y=60, size 62), label baseline 134
      // centred, value baseline 188 centred — all
      // values in the value green.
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
                  weight: FontWeight.w800,
                  align: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      );
    }
    // T530: flow layout — glyph at the left, label over
    // value in a real column; the value (with its unit)
    // shrinks to fit whole, never clipped ('2.56 GB',
    // '40.30 MB' lost their units to the old clip).
    return _net(
      Padding(
        padding: EdgeInsets.fromLTRB(u(13), u(6), u(6), u(5)),
        child: Row(
          children: [
            ink.iconWidget(iconData, 23, ink.icon),
            SizedBox(width: u(10)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fit(label, 13.5, ink.aux),
                  SizedBox(height: u(2)),
                  _fit(
                    value,
                    valueSize,
                    palette.valueColor,
                    weight: FontWeight.w800,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nodeLine(bool testing) {
    if (desktop) {
      // Sample geometry: bolt glyph centre
      // (75, 90); name baseline 82 and latency
      // baseline 158 stacked at x=165; the test
      // word on baseline 154 at x=405; the target
      // button centred at (620, 90), diameter 92.
      return Stack(
        children: [
          Positioned(
            left: u(39),
            top: u(54),
            child: Icon(
              Icons.bolt_outlined,
              size: u(72),
              color: palette.accent,
            ),
          ),
          Positioned(
            left: u(165),
            top: u(21.1),
            right: u(120),
            child: _fit(
              data.nodeName,
              58,
              ink.title,
              weight: FontWeight.w700,
              emoji: true,
            ),
          ),
          if (data.nodeDelay != null || testing)
            Positioned(
              left: u(165),
              top: u(101.3),
              width: u(230),
              child: _DelayReadout(
                testing: testing,
                value: data.nodeDelay,
                testingChild: _fit(
                  data.testingLabel,
                  54,
                  palette.valueColor,
                  weight: FontWeight.w800,
                ),
                valueChild: data.nodeDelay == null
                    ? null
                    : _fit(
                        data.nodeDelay!,
                        54,
                        palette.valueColor,
                        weight: FontWeight.w800,
                      ),
              ),
            ),
          Positioned(
            left: u(405),
            top: u(116.2),
            width: u(190),
            child: _fit(data.speedTestLabel, 36, ink.aux),
          ),
          Positioned(
            right: u(34),
            top: u(44),
            child: _SpeedButton(
              diameter: u(92),
              palette: palette,
              testing: testing,
            ),
          ),
        ],
      );
    }
    // T530: one flow row in the sample's order — bolt
    // glyph / node name / divider / latency / test word
    // / target button — with flex shares 5:3:2 and real
    // gaps. The old absolute seats let the test word run
    // under the button (its last glyph was covered) and
    // squeezed the latency out of the row entirely.
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: u(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.bolt_outlined, size: u(24), color: palette.accent),
          SizedBox(width: u(10)),
          Expanded(
            flex: 5,
            child: _fit(
              data.nodeName,
              21,
              ink.title,
              weight: FontWeight.w700,
              emoji: true,
            ),
          ),
          SizedBox(width: u(8)),
          Container(
            width: u(1.5),
            height: u(24),
            color: ink.aux.withValues(alpha: 0.4),
          ),
          SizedBox(width: u(8)),
          if (data.nodeDelay != null || testing) ...[
            Expanded(
              flex: 3,
              child: _DelayReadout(
                testing: testing,
                value: data.nodeDelay,
                testingChild: _fit(
                  data.testingLabel,
                  21,
                  palette.valueColor,
                  weight: FontWeight.w800,
                ),
                valueChild: data.nodeDelay == null
                    ? null
                    : _fit(
                        data.nodeDelay!,
                        21,
                        palette.valueColor,
                        weight: FontWeight.w800,
                      ),
              ),
            ),
            SizedBox(width: u(8)),
          ],
          Expanded(
            flex: 2,
            child: _fit(
              data.speedTestLabel,
              12.5,
              ink.aux,
              align: TextAlign.end,
            ),
          ),
          SizedBox(width: u(8)),
          _SpeedButton(diameter: u(34), palette: palette, testing: testing),
        ],
      ),
    );
  }
}

extension _PieceContentBlocks on _PieceContent {
  Widget _zodiac(BuildContext context) {
    // T565 fullness: the phone discs grow a touch
    // (40 → 43) with their taller strip.
    final cellSize = desktop ? 120.0 : 43.0;
    // One disc ratio on both platforms (the audit's
    // calibration note: the desktop disc sat relatively
    // larger in its cell than the phone's).
    final discD = cellSize * 0.86;
    final ringW = desktop ? 5.0 : 1.75;
    Widget cell(int i) {
      final (id, _) = kZodiacSigns[i];
      final color = zodiacSignColor(id, palette.brightness);
      final selected = id == data.activeZodiac;
      // T549 B1 (user ruling 2026-12-06): the glyph is
      // the app's own vector line work, never a text
      // glyph. The T530 text approach (codepoint +
      // U+FE0E) still fell through to each platform's
      // emoji/symbol font on real devices — uniform
      // purple squares on Windows, OEM colour discs on
      // the phone — two faces, neither the design. The
      // face now follows the phone's ratified look on
      // every platform: the sign's own colour disc
      // (zodiacSignColor's tonal pressing, unchanged),
      // a vector glyph, and for the active sign
      // a white outer ring.
      // T582 (user ruling 2026-12-08): the glyph's ink
      // is the sign's own theme colour now
      // (zodiacGlyphColor — the primary pressed deep
      // or bright for legibility), so the twelve signs
      // read apart at a glance. The disc itself — its
      // pressed tone, the dome below, the selected
      // ring — is exactly as it was; only the symbol
      // inside each disc changed colour.
      // T568 (finalized sample): the disc gains its
      // raised relief — a domed light/shade gradient
      // over the sign's own colour (bright crown,
      // clear face, shaded foot) and a soft drop
      // shadow under the disc, in both themes. The
      // base colour stays the sign colour itself
      // (the gradient only models light over it),
      // the glyph is untouched, and the selected
      // disc's white ring rides on top exactly as
      // before, still unmistakable against the dome.
      final dark = palette.brightness == Brightness.dark;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => data.onZodiacTap(id),
        child: Center(
          child: Container(
            width: u(discD),
            height: u(discD),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.35, 0.62, 1],
                colors: [
                  const Color(
                    0xFFFFFFFF,
                  ).withValues(alpha: dark ? 0.36 : 0.62),
                  const Color(
                    0xFFFFFFFF,
                  ).withValues(alpha: dark ? 0.12 : 0.26),
                  const Color(0xFFFFFFFF).withValues(alpha: 0),
                  (dark
                          ? const Color(0xFF000000)
                          : const Color(0xFF462C78))
                      .withValues(alpha: dark ? 0.30 : 0.20),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: (dark
                          ? const Color(0xFF000000)
                          : const Color(0xFF50378C))
                      .withValues(alpha: dark ? 0.45 : 0.30),
                  blurRadius: u(6),
                  offset: Offset(0, u(3)),
                ),
              ],
              border: selected
                  ? Border.all(color: Colors.white, width: u(ringW))
                  : null,
            ),
            child: CustomPaint(
              size: Size.square(u(discD)),
              painter: _ZodiacGlyphPainter(
                signId: id,
                color: zodiacGlyphColor(id, palette.brightness),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        SizedBox(
          width: u(desktop ? 130 : 57),
          child: Center(
            child: SizedBox(
              // T563: the desktop strip is shorter than
              // the old 288 form, so the label's measure
              // widens to two characters per line (104
              // inside the 130 column) — at the 1.25
              // font clamp the old 72 measure stacked
              // four lines (240) past the strip's 212
              // and clipped the last character.
              // T568: the label is the short form now
              // （主题 and its locale equivalents) and
              // rides one line; the phone measure
              // widens to 40 for the two glyphs, and a
              // scale-down fit guards any locale whose
              // word runs wider at the font clamp —
              // shrunk whole, never clipped, never
              // stacked.
              width: u(desktop ? 104 : 40),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  data.zodiacLabel,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: ink.style(desktop ? 40 : 13, ink.aux),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    for (var i = 0; i < 6; i++) Expanded(child: cell(i)),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    for (var i = 6; i < 12; i++) Expanded(child: cell(i)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _subscription(BuildContext context) {
    final hasUsage = data.remainingValue != null;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: data.onLowerCentre,
          ),
        ),
        if (hasUsage)
          Positioned(
            left: 0,
            right: 0,
            top: u(desktop ? 240 : 68),
            height: u(desktop ? 470 : 50),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: data.onLowerSelect,
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: u(desktop ? 210 : 40),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: data.onSpeedTest,
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: desktop ? _subVisualsDesktop() : _subVisualsPhone(),
          ),
        ),
        Positioned(
          left: u(desktop ? 46 : 8.5),
          top: u(desktop ? 38 : 11),
          child: _updateButton(),
        ),
      ],
    );
  }

  Widget _updateButton() {
    final (c1, _) = palette.gradients['sub']!;
    final d = desktop ? 92.0 : 36.0; // T605 v6 phone round button
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: data.onWheelTap,
      child: Container(
        width: u(d),
        height: u(d),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c1.withValues(alpha: 0.92),
          border: Border.all(
            color: const Color(0xFFFFFFFF).withValues(alpha: palette.strokeOp),
          ),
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
              size: u(desktop ? 74 : 22), // T605 v6: helm glyph 22 desktop-tier / 19 phone inside its round button
              color: data.wheelEnabled
                  ? ink.icon
                  : ink.off.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }

  Widget _progress(double height, double radius) {
    return Container(
      height: u(height),
      decoration: BoxDecoration(
        color: palette.track,
        borderRadius: BorderRadius.circular(u(radius)),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: (data.usedRatio ?? 0).clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: palette.valueColor,
            borderRadius: BorderRadius.circular(u(radius)),
          ),
        ),
      ),
    );
  }

  Widget _subStatPhone({
    required IconData icon,
    required double iconSize,
    required double leftPad,
    required String? label,
    required List<(String, double, FontWeight)> values,
    double rightPad = 0,
  }) {
    if (label == null || values.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(left: u(leftPad), right: u(rightPad)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: u(iconSize), color: palette.accent),
          SizedBox(width: u(8)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _fit(label, 13, ink.aux, weight: FontWeight.w500),
                for (final (text, size, weight) in values)
                  _fit(text, size, palette.valueColor, weight: weight),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _subVisualsPhone() {
    final hasUsage = data.remainingValue != null;
    // T530: the expiry prints on ONE line, whole — the
    // sample's two-line split (date over days suffix)
    // wrapped and crowded the row on the real phone;
    // the single line shrink-fits like every other
    // value in the block.
    final expiry = data.expiryValue;
    return Stack(
      children: [
        // T565: the phone seats breathe with the
        // fuller 190-unit block (was 173) — every zone
        // below the header takes a share of the added
        // air; no font size moves.
        Positioned(
          left: u(58),
          top: u(12),
          right: u(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FitText(
                value: data.subscriptionName,
                style: ink.style(18, ink.title, weight: FontWeight.w800),
                minFontSize: 11 * ink.scale,
              ),
              SizedBox(height: u(6)),
              Row(
                children: [
                  ink.text(
                    data.updatedLabel,
                    11,
                    ink.aux,
                    weight: FontWeight.w500,
                  ),
                  SizedBox(width: u(7)),
                  ink.text(
                    data.updatedAgo,
                    13.5,
                    ink.title,
                    weight: FontWeight.w600,
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          left: u(16),
          right: u(16),
          top: u(66),
          child: Container(height: 1, color: palette.divider),
        ),
        if (hasUsage) ...[
          Positioned(
            left: 0,
            right: 0,
            top: u(73),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 128,
                  child: _subStatPhone(
                    icon: Icons.storage,
                    iconSize: 22,
                    leftPad: 14,
                    label: data.remainingLabel,
                    values: [(data.remainingValue!, 19, FontWeight.w800)],
                  ),
                ),
                Container(width: 1, height: u(38), color: palette.divider),
                Expanded(
                  flex: 123,
                  child: _subStatPhone(
                    icon: Icons.storage,
                    iconSize: 22,
                    leftPad: 14,
                    label: data.totalLabel,
                    values: [(data.totalValue!, 17, FontWeight.w800)],
                  ),
                ),
                Container(width: 1, height: u(38), color: palette.divider),
                Expanded(
                  flex: 124,
                  child: _subStatPhone(
                    icon: Icons.event,
                    iconSize: 14,
                    leftPad: 6,
                    // T583: the usage row spans the block
                    // edge to edge and each cell carries its
                    // own inset (the first cell's leftPad 14
                    // on the left) — the expiry cell never
                    // carried the matching right inset, so
                    // its shrink-fitted value ended flush at
                    // the card's right edge (user screenshot
                    // 2026-12-08, text scale 1.4). rightPad
                    // 14 is the card's own right inset (the
                    // progress bar and used line sit at
                    // u(14)); the value scale-fits the
                    // narrower slot, whole, one line.
                    rightPad: 14,
                    label: data.expiryLabel,
                    values: [(expiry!, 15, FontWeight.w800)],
                  ),
                ),
              ],
            ),
          ),
          // T563 moved these seats up into the usage
          // row's underside air; T565's fuller block
          // (190) spreads them back out — progress
          // 122, used line 134, the rates zone
          // 150..186 (36 units, was 32).
          Positioned(
            left: u(14),
            right: u(14),
            top: u(122),
            child: _progress(8, 4),
          ),
          Positioned(
            left: u(14),
            right: u(14),
            top: u(134),
            child: Row(
              children: [
                Expanded(
                  child: _fit(
                    '${data.usedLabel ?? ''} ${data.usedValue ?? ''}',
                    12,
                    ink.aux,
                    weight: FontWeight.w500,
                  ),
                ),
                if (data.remainingText != null) ...[
                  SizedBox(width: u(8)),
                  Flexible(
                    child: _fit(
                      data.remainingText!,
                      12,
                      ink.aux,
                      weight: FontWeight.w500,
                      align: TextAlign.end,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        // T530: the rates take one flow block (label over
        // value per side, down left / up right) inside a
        // scale-down net — the old four absolute seats
        // collided pairwise at the real text scale.
        Positioned(
          left: u(14),
          right: u(14),
          top: u(150),
          bottom: u(4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: u(347),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _fit(
                          data.downLabel,
                          12,
                          ink.aux,
                          weight: FontWeight.w500,
                        ),
                        SizedBox(height: u(1)),
                        _fit(
                          data.downRate != null ? '↓ ${data.downRate}' : '—',
                          18,
                          data.downRate != null ? palette.valueColor : ink.aux,
                          weight: FontWeight.w800,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _fit(
                          data.upLabel,
                          12,
                          ink.aux,
                          weight: FontWeight.w500,
                          align: TextAlign.end,
                        ),
                        SizedBox(height: u(1)),
                        _fit(
                          data.upRate != null ? '${data.upRate} ↑' : '—',
                          18,
                          data.upRate != null ? palette.valueColor : ink.aux,
                          weight: FontWeight.w800,
                          align: TextAlign.end,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _subVisualsDesktop() {
    final hasUsage = data.remainingValue != null;
    final stats = <(IconData, String?, String?, double)>[
      (Icons.storage, data.remainingLabel, data.remainingValue, 62),
      (Icons.storage, data.totalLabel, data.totalValue, 62),
      (Icons.event, data.expiryLabel, data.expiryValue, 46),
    ];
    return Stack(
      children: [
        Positioned(
          left: u(182),
          top: u(58),
          right: u(40),
          child: _FitText(
            value: data.subscriptionName,
            style: ink.style(48, ink.title, weight: FontWeight.w800),
            minFontSize: 11 * ink.scale,
          ),
        ),
        Positioned(
          left: u(70),
          top: u(146),
          width: u(215),
          child: _fit(data.updatedAgo, 36, ink.title, weight: FontWeight.w600),
        ),
        Positioned(
          left: u(295),
          top: u(152),
          width: u(220),
          child: _fit(data.updatedLabel, 32, ink.aux, weight: FontWeight.w500),
        ),
        Positioned(
          left: u(70),
          right: u(70),
          top: u(224),
          child: Container(height: 1, color: palette.divider),
        ),
        if (hasUsage) ...[
          for (var i = 0; i < stats.length; i++)
            if (stats[i].$2 != null && stats[i].$3 != null)
              Positioned(
                left: u(70),
                right: u(70),
                top: u(258.0 + i * 118),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: u(110),
                      child: Icon(
                        stats[i].$1,
                        size: u(58),
                        color: palette.accent,
                      ),
                    ),
                    ink.text(
                      stats[i].$2!,
                      40,
                      ink.aux,
                      weight: FontWeight.w500,
                    ),
                    Expanded(
                      child: _fit(
                        stats[i].$3!,
                        stats[i].$4,
                        palette.valueColor,
                        weight: FontWeight.w800,
                        align: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
          Positioned(
            left: u(70),
            right: u(70),
            top: u(600),
            child: Container(height: 1, color: palette.divider),
          ),
          Positioned(
            left: u(70),
            right: u(70),
            top: u(632),
            child: _progress(30, 15),
          ),
          Positioned(
            left: u(70),
            right: u(70),
            top: u(688),
            child: Row(
              children: [
                Expanded(
                  child: _fit(
                    '${data.usedLabel ?? ''} ${data.usedValue ?? ''}',
                    30,
                    ink.aux,
                    weight: FontWeight.w500,
                  ),
                ),
                if (data.remainingPctText != null) ...[
                  SizedBox(width: u(12)),
                  Flexible(
                    child: _fit(
                      data.remainingPctText!,
                      30,
                      ink.aux,
                      weight: FontWeight.w500,
                      align: TextAlign.end,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            left: u(70),
            right: u(70),
            top: u(756),
            child: Container(height: 1, color: palette.divider),
          ),
        ],
        // T540: the speed rows seat under the last
        // divider — at 756/796 in the full layout
        // (T563: the seats are compressed with the
        // block's new 1000-unit full-form height), and
        // right under the head divider (224) in the
        // compact no-usage form, matching the layout
        // layer's compacted block height.
        Positioned(
          left: u(70),
          right: u(70),
          top: u(hasUsage ? 796 : 264),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _fit(
                      data.downLabel,
                      36,
                      ink.aux,
                      weight: FontWeight.w500,
                    ),
                  ),
                  Flexible(
                    child: _fit(
                      data.downRate != null ? '↓ ${data.downRate}' : '—',
                      50,
                      data.downRate != null ? palette.valueColor : ink.aux,
                      weight: FontWeight.w800,
                      align: TextAlign.end,
                    ),
                  ),
                ],
              ),
              SizedBox(height: u(44)),
              Row(
                children: [
                  Expanded(
                    child: _fit(
                      data.upLabel,
                      36,
                      ink.aux,
                      weight: FontWeight.w500,
                    ),
                  ),
                  Flexible(
                    child: _fit(
                      data.upRate != null ? '${data.upRate} ↑' : '—',
                      50,
                      data.upRate != null ? palette.valueColor : ink.aux,
                      weight: FontWeight.w800,
                      align: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Carried over verbatim from the ribbon hero: the clean field and the
// in-page watermark strip are shared dashboard furniture, not ribbon
// geometry — the block panel seats them exactly as before (T524 anchor).
// ---------------------------------------------------------------------------

/// T357: the hero's clean field. The shared ZodiacBackdrop
/// paints its asterism field across the top of every page, and
/// the hero sits right in it — on a real phone the Sagittarius
/// lines crossed the three rings and the constellation's stars
/// dotted the whole hero area. The user ordered the
/// constellation graphics out of the hero: stars, asterism
/// lines and any guardian-figure element.
///
/// The hero therefore paints the backdrop's own base layers
/// over itself — the variant's background and glow spots, the
/// first two layers of the backdrop field and nothing else —
/// so the asterism, the guardian figure and the plate never
/// show through the hero, while the page outside it keeps them
/// untouched (the bottom-right watermark and name plate are
/// not in this widget's reach at all). The shared backdrop's
/// art and parameters are not modified.
///
/// Alignment: the field is laid out at full page size,
/// translated by the hero's measured page offset and clipped
/// to the hero's bounds, so the background gradient and the
/// glows land exactly where the page itself paints them — no
/// seam at the hero's edge. The offset is re-measured every
/// frame while the hero is mounted (it moves with the
/// dashboard's scroll); the field is opaque at any offset, so
/// even a one-frame-old alignment can never let the
/// constellation leak through — at worst the near-flat
/// gradient is a frame behind during a fast scroll.
class HeroCleanField extends StatefulWidget {
  const HeroCleanField({super.key});

  @override
  State<HeroCleanField> createState() => _HeroCleanFieldState();
}

class _HeroCleanFieldState extends State<HeroCleanField> {
  final _anchorKey = GlobalKey();
  Offset _pageOffset = Offset.zero;
  bool _tracking = false;

  @override
  void initState() {
    super.initState();
    _track();
  }

  void _track() {
    if (_tracking) return;
    _tracking = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tracking = false;
      if (!mounted) return;
      final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final offset = box.localToGlobal(Offset.zero);
        if (offset != _pageOffset) {
          setState(() => _pageOffset = offset);
        }
      }
      _track();
    });
  }

  @override
  Widget build(BuildContext context) {
    final zodiac = context.zodiac;
    if (zodiac == null) return const SizedBox.expand();
    final variant = zodiac.variant;
    final background = variant.background;
    final pageSize = MediaQuery.sizeOf(context);
    final isLight = Theme.of(context).brightness == Brightness.light;
    return SizedBox.expand(
      key: _anchorKey,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: pageSize.width,
          maxWidth: pageSize.width,
          minHeight: pageSize.height,
          maxHeight: pageSize.height,
          child: Transform.translate(
            offset: -_pageOffset,
            child: SizedBox(
              width: pageSize.width,
              height: pageSize.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: background.isGradient
                          ? null
                          : variant.backgroundBase,
                      gradient: background.isGradient
                          ? background.gradient
                          : null,
                    ),
                  ),
                  // The backdrop's glow spots, same rule as the
                  // backdrop itself (T339): light fields skip
                  // the top-right spot.
                  for (final spot in variant.glows)
                    if (!(isLight && spot.pos == ZodiacGlowPos.topRight))
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: spot.pos == ZodiacGlowPos.topRight
                                  ? const Alignment(0.85, -0.85)
                                  : const Alignment(-0.9, 0.1),
                              radius: 0.9,
                              colors: [
                                spot.color,
                                spot.color.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                  // T511 (user ruling 2026-12-02): the T394
                  // surface-glass layer is gone with the hero's
                  // card form — the field is now the T357 mask
                  // and nothing else: the backdrop's own base
                  // layers repainted at page alignment, no glass
                  // tint, no panel. What the page shows over
                  // the header zone is the page background
                  // itself, so the frameless dial reads as
                  // standing on the page while the constellation
                  // graphics stay masked out of the zone.
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The dashboard's in-page small watermark trio,
/// seated at the lower LEFT under the hero. T524: the
/// composition itself is the shared
/// [ZodiacWatermarkTrio] — this strip is only its
/// dashboard seat; every other page seats the same
/// trio through [ZodiacWatermarkOverlay] at the
/// identical anchor, above its content. T530 (user
/// ruling 2026-12-05): the seat moves from the right
/// edge to the left. T532: the trio (figure over text)
/// takes its natural height — the strip reserves
/// [watermarkStripHeightFor] for the hero's seat math
/// and seats the trio bottom-aligned inside it, so the
/// trio's bottom edge stays the seat's bottom edge at
/// any text scale.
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
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: kWatermarkSideMargin),
          child: ZodiacWatermarkTrio(themeId: themeId),
        ),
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
/// privacy rule): the first six characters and an
/// ellipsis — '192.16…' — never the full address.
String _maskIntranetIp(String ip) =>
    ip.length > 6 ? '${ip.substring(0, 6)}…' : ip;

/// The subscription expiry line, exactly as the
/// satellite composed it.
String _blockExpiryText(ProfileUsage usage) {
  final at = usage.expireAt;
  if (at == null) return appLocalizations.infiniteTime;
  final date = at.show;
  if (usage.isExpired) return '$date (${appLocalizations.expired})';
  final days = usage.daysLeft;
  if (days != null) return '$date ($days ${appLocalizations.days(days)})';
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
/// (T538); subscription block — centre and name to
/// the profiles page, the usage row to the profiles
/// page, the rates to the speed-test page, the
/// round refresh button at the block's left end
/// refreshes the current subscription; the twelve
/// zodiac chips write the zodiac theme id to the
/// same theme setting the theme page writes,
/// re-theming the whole app and its watermark.
class BlockHomeHero extends ConsumerStatefulWidget {
  const BlockHomeHero({super.key});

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

  // The stats poll's last readings live in statics, so
  // a remount never resets the face to 0 / '—' until
  // the next tick lands (from _ArcStatsItemState).
  static int _lastConnections = 0;
  static TrafficValue? _lastMemory;
  int _connections = _lastConnections;
  TrafficValue? _memory = _lastMemory;
  bool _pollingStats = false;
  Timer? _initTimer;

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
    dashboardRefreshManager.tick2s.addListener(_pollStats);
    dashboardRefreshManager.tick1s.addListener(_onSecondTick);
    detectionState.state.addListener(_onDetectionChanged);
    _initTimer = Timer(const Duration(milliseconds: 1000), _pollStats);
  }

  @override
  void dispose() {
    _initTimer?.cancel();
    dashboardRefreshManager.tick2s.removeListener(_pollStats);
    dashboardRefreshManager.tick1s.removeListener(_onSecondTick);
    detectionState.state.removeListener(_onDetectionChanged);
    super.dispose();
  }

  void _onSecondTick() {
    // The painted run time and the live rates advance
    // on the same 1 s tick the start button's readout
    // and the satellite's speed arc used.
    if (mounted && ref.read(runTimeProvider) != null) {
      setState(() {});
    }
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
        setState(() {
          _connections = _lastConnections = summary.total;
          if (memoryValue > 0) {
            _memory = _lastMemory = TrafficValue(value: memoryValue);
            _recordMemorySample(memoryValue);
          }
        });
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
      await globalState.appController.updateStatus(newState);
      // Semantic haptics (research item 19) — a connect
      // that landed earns the success tap, a stop the plain
      // toggle tap; failure is reported in the catch below.
      if (newState) {
        AppHaptics.success();
      } else {
        AppHaptics.toggle();
      }
    } catch (e) {
      AppHaptics.error();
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
      await globalState.appController.restartCore();
      globalState.showNotifier(appLocalizations.success);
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
    final runTime = ref.watch(runTimeProvider);
    final isStart = runTime != null;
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
        : _maskIntranetIp(network.ip);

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
      statusLabel: l10n.homeStatusLabel,
      statusValue: statusValue,
      statusLit: displayStart && !busy,
      durationLabel: l10n.homeDurationLabel,
      durationText: displayStart && !busy ? _formatRunTime(runTime) : null,
      powerHint: l10n.homePowerHint,
      modeLabel: Intl.message(mode.name),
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
          : TrafficValue(value: todayTraffic).show,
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
      subscriptionName: profile == null
          ? l10n.profile
          : (profile.label ?? profile.id),
      updatedLabel: l10n.updateTime,
      updatedAgo: profile?.lastUpdateDate?.lastUpdateTimeDesc ?? '',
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
      usedRatio: usageRatio,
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
      onPower: hasNoProfile
          ? _handleShowAddProfile
          : canPress
          ? _handleStart
          : () {},
      onPowerLongPress: _handleLongPress,
      onSelectNode: groupName == null
          ? () {}
          : () => showGroupProxySheet(context, groupName),
      onTestNode: mode == Mode.direct || groupName == null
          ? () {}
          : () => proxies_common.testSwitchedGroupDelay(groupName),
      onNodeInfo: () =>
          showCurrentExitIpInfo(context, coreRunning: displayStart && !busy),
      onMode: () => showOutboundModeSheet(context),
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
      onUnlock: () => BaseNavigator.push(context, const MediaUnlockPage()),
      onToolbox: () => BaseNavigator.push(context, const ToolboxPage()),
      onLowerCentre: () => globalState.appController.toProfiles(),
      onLowerSelect: () => globalState.appController.toProfiles(),
      onMemory: () => _showMemoryInfoDialog(context),
      onIntranetIp: () => showIntranetIpInfoSheet(context),
      onTodayTraffic: () =>
          BaseNavigator.push(context, const TrafficStatsPage()),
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final media = MediaQuery.of(context);
        // The band's seat reserve counts on every
        // platform (T549 A4/A5): the trio anchors at
        // this reserve height on desktop too, so the
        // panel's budget ends above the band there as
        // well, not only on the phone.
        final bottomReserve = getFloatingBottomBarReserveHeight(context);
        final desktop = constraints.maxWidth > maxMobileWidth;
        // T549 A4/A5: the watermark trio no longer rides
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
        // The trio seats at the content region's
        // lower-left and its figure is the same faint
        // line art every other page lets content pass
        // under (the zodiac page's own treatment) — what
        // must never strike through a block is the band's
        // text zone: the name and date lines under the
        // figure. The text zone is the part that carries
        // information, so it is the part that counts.
        //
        // T554 (user's real-device finding, 2026-12-06):
        // the phone used to count the FULL band, figure
        // included. The T554 audit priced that clause:
        // the strip reserve itself is honest (the
        // figure's ink boxes re-measured from the SVG
        // geometry match the painted heights, and the
        // text estimate carries only ~2–8 units of
        // slack), but pricing the faint figure as opaque
        // content cost the user's phone ~0.23 of overall
        // scale (0.70 → 0.93 at the standard gap) — the
        // modules shrank by a quarter so a hairline
        // drawing would never touch a block, while the
        // overlay paints that drawing ABOVE the panel
        // anyway (it stays fully visible, exactly as on
        // desktop and every other page). The text-zone
        // doctrine now holds on the phone too; the
        // desktop clause that preceded it (counting the
        // figure there would leave a 720p window a
        // ~40-unit budget and crush the panel to a
        // stamp, T549 bench) applies there unchanged.
        // A theme without a guardian keeps the phone's
        // old full-strip placeholder (nothing paints
        // then; the reserve is only the seat's estimate)
        // and the desktop's zero.
        final guardian = zodiacGuardianForTheme(data.activeZodiac);
        final bandReserve = watermarkOn && guardian != null
            ? stripReserve - watermarkFigureHeight(guardian, media.size.width)
            : (desktop ? 0.0 : stripReserve);
        final fit = solveBlockHomeFit(
          desktop: desktop,
          availWidth: constraints.maxWidth,
          heightBudget: room - bandReserve,
          userGapScale: homeGapScale,
          subHasUsage: data.remainingValue != null,
        );
        final layout = _layoutForKind(
          fit.kind,
          fit.gapScale,
          subHasUsage: data.remainingValue != null,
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
                // The hero zone carries no constellation
                // line layer: the clean field repaints the
                // backdrop's base + glow layers at page
                // alignment over the zone (T357 mechanism;
                // the big watermark layer is deleted
                // app-wide, T521). With a custom
                // background the clean field stands down
                // entirely — the user's photo is the
                // field, and the translucent blocks show
                // it through.
                if (homeBackgroundName == null)
                  const Positioned.fill(child: HeroCleanField()),
                BlockHomePanel(
                  data: data,
                  gapScaleOverride: fit.gapScale,
                  layoutKindOverride: fit.kind,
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
