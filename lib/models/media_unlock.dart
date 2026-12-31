// Media unlock detection model — restored by T409 (user
// ruling 2026-11-29) from the suite deleted in T101/T132
// under the 2026-11-11 privacy cut. One standing difference
// from upstream remains: the alibaba platform is NOT
// restored — its check was the alicdn random-subdomain DNS
// probe (the A6 item of the T101 audit), whose observation
// surface is larger than an ordinary HTTPS probe; in its
// place this fork carries missav/ehentai, checked with
// upstream's own Cloudflare-trace method. Everything else
// is upstream-aligned (T437): the more-streaming gate, the
// settings surface, the batch matrix test, the extra
// details and the app-level preheat triggers. The platform
// list is compiled in, official endpoints only; results
// live in memory only.
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

const monochromeColorFilter = ColorFilter.matrix(<double>[
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
]);

const mediaUnlockGreen = Color(0xFF10B981);
const mediaUnlockOrange = Color(0xFFF59E0B);

enum MediaCategory {
  ai,
  streaming,
  social,
  developer,
  gaming,
  crypto,
  finance,
  china,
}

enum MediaPlatform {
  openai,
  claude,
  gemini,
  grok,
  openrouter,
  opencode,
  suno,
  cloudflare,
  perplexity,
  netflix,
  disney,
  youtube,
  youtubemusic,
  spotify,
  tiktok,
  iqiyi,
  crunchyroll,
  missav,
  ehentai,
  tencent,
  netease,
  douyin,
  bilibili,
  reddit,
  x,
  discord,
  v2ex,
  medium,
  stackoverflow,
  quora,
  telegram,
  github,
  wikipedia,
  apple,
  onetrust,
  gitlab,
  npm,
  cdnjs,
  unpkg,
  nodejs,
  steam,
  epic,
  ubisoft,
  humblebundle,
  coinbase,
  okx,
  kraken,
  cryptocom,
  phantom,
  paypal,
  mytvsuper,
  viutv,
  hoytv,
  rthk,
  copilot,
  primeVideo,
  max,
  whatsapp,
  dockerHub,
  pypi,
  huggingFace,
  xbox,
  playstation,
  binance,
  bybit,
  wise,
  stripe,
  revolut,
}

/// The platforms upstream gates behind the
/// mediaUnlockMoreStreamingPlatforms switch (default off):
/// hidden from the page, the pinned settings and every
/// check run until the user turns the switch on (T437).
const moreStreamingPlatforms = {
  MediaPlatform.mytvsuper,
  MediaPlatform.viutv,
  MediaPlatform.hoytv,
  MediaPlatform.rthk,
};

extension MediaPlatformExt on MediaPlatform {
  MediaCategory get category => switch (this) {
    MediaPlatform.openai ||
    MediaPlatform.claude ||
    MediaPlatform.gemini ||
    MediaPlatform.grok ||
    MediaPlatform.openrouter ||
    MediaPlatform.opencode ||
    MediaPlatform.suno ||
    MediaPlatform.cloudflare ||
    MediaPlatform.perplexity ||
    MediaPlatform.copilot => MediaCategory.ai,
    MediaPlatform.netflix ||
    MediaPlatform.disney ||
    MediaPlatform.youtube ||
    MediaPlatform.youtubemusic ||
    MediaPlatform.spotify ||
    MediaPlatform.tiktok ||
    MediaPlatform.iqiyi ||
    MediaPlatform.crunchyroll ||
    MediaPlatform.missav ||
    MediaPlatform.ehentai ||
    MediaPlatform.mytvsuper ||
    MediaPlatform.viutv ||
    MediaPlatform.hoytv ||
    MediaPlatform.rthk ||
    MediaPlatform.primeVideo ||
    MediaPlatform.max => MediaCategory.streaming,
    MediaPlatform.tencent ||
    MediaPlatform.netease ||
    MediaPlatform.douyin ||
    MediaPlatform.bilibili => MediaCategory.china,
    MediaPlatform.reddit ||
    MediaPlatform.x ||
    MediaPlatform.discord ||
    MediaPlatform.v2ex ||
    MediaPlatform.medium ||
    MediaPlatform.stackoverflow ||
    MediaPlatform.quora ||
    MediaPlatform.telegram ||
    MediaPlatform.whatsapp => MediaCategory.social,
    MediaPlatform.github ||
    MediaPlatform.wikipedia ||
    MediaPlatform.apple ||
    MediaPlatform.onetrust ||
    MediaPlatform.gitlab ||
    MediaPlatform.npm ||
    MediaPlatform.cdnjs ||
    MediaPlatform.unpkg ||
    MediaPlatform.nodejs ||
    MediaPlatform.dockerHub ||
    MediaPlatform.pypi ||
    MediaPlatform.huggingFace => MediaCategory.developer,
    MediaPlatform.steam ||
    MediaPlatform.epic ||
    MediaPlatform.ubisoft ||
    MediaPlatform.humblebundle ||
    MediaPlatform.xbox ||
    MediaPlatform.playstation => MediaCategory.gaming,
    MediaPlatform.coinbase ||
    MediaPlatform.okx ||
    MediaPlatform.kraken ||
    MediaPlatform.cryptocom ||
    MediaPlatform.phantom ||
    MediaPlatform.binance ||
    MediaPlatform.bybit => MediaCategory.crypto,
    MediaPlatform.paypal ||
    MediaPlatform.wise ||
    MediaPlatform.stripe ||
    MediaPlatform.revolut => MediaCategory.finance,
  };

  String get defaultName => switch (this) {
    MediaPlatform.openai => 'ChatGPT',
    MediaPlatform.claude => 'Claude',
    MediaPlatform.gemini => 'Gemini',
    MediaPlatform.grok => 'Grok',
    MediaPlatform.openrouter => 'OpenRouter',
    MediaPlatform.opencode => 'OpenCode',
    MediaPlatform.suno => 'Suno',
    MediaPlatform.cloudflare => 'Cloudflare',
    MediaPlatform.perplexity => 'Perplexity',
    MediaPlatform.netflix => 'Netflix',
    MediaPlatform.disney => 'Disney+',
    MediaPlatform.youtube => 'YouTube',
    MediaPlatform.youtubemusic => 'YouTube Music',
    MediaPlatform.spotify => 'Spotify',
    MediaPlatform.tiktok => 'TikTok',
    MediaPlatform.bilibili => 'Bilibili',
    MediaPlatform.iqiyi => 'iQIYI',
    MediaPlatform.crunchyroll => 'Crunchyroll',
    MediaPlatform.missav => 'MissAV',
    MediaPlatform.ehentai => 'E-Hentai',
    MediaPlatform.tencent => 'Tencent',
    MediaPlatform.netease => 'Netease',
    MediaPlatform.douyin => 'Douyin',
    MediaPlatform.reddit => 'Reddit',
    MediaPlatform.x => 'Twitter',
    MediaPlatform.discord => 'Discord',
    MediaPlatform.v2ex => 'V2EX',
    MediaPlatform.medium => 'Medium',
    MediaPlatform.stackoverflow => 'Stack Overflow',
    MediaPlatform.quora => 'Quora',
    MediaPlatform.telegram => 'Telegram',
    MediaPlatform.github => 'GitHub',
    MediaPlatform.wikipedia => 'Wikipedia',
    MediaPlatform.apple => 'Apple',
    MediaPlatform.onetrust => 'OneTrust',
    MediaPlatform.gitlab => 'GitLab',
    MediaPlatform.npm => 'npm',
    MediaPlatform.cdnjs => 'cdnjs',
    MediaPlatform.unpkg => 'unpkg',
    MediaPlatform.nodejs => 'Node.js',
    MediaPlatform.steam => 'Steam',
    MediaPlatform.epic => 'Epic Games',
    MediaPlatform.ubisoft => 'Ubisoft',
    MediaPlatform.humblebundle => 'Humble Bundle',
    MediaPlatform.coinbase => 'Coinbase',
    MediaPlatform.okx => 'OKX',
    MediaPlatform.kraken => 'Kraken',
    MediaPlatform.cryptocom => 'Crypto',
    MediaPlatform.phantom => 'Phantom',
    MediaPlatform.paypal => 'PayPal',
    MediaPlatform.mytvsuper => 'myTV SUPER',
    MediaPlatform.viutv => 'ViuTV',
    MediaPlatform.hoytv => 'HOY TV',
    MediaPlatform.rthk => 'RTHK',
    MediaPlatform.copilot => 'Copilot',
    MediaPlatform.primeVideo => 'Prime Video',
    MediaPlatform.max => 'Max',
    MediaPlatform.whatsapp => 'WhatsApp',
    MediaPlatform.dockerHub => 'Docker Hub',
    MediaPlatform.pypi => 'PyPI',
    MediaPlatform.huggingFace => 'Hugging Face',
    MediaPlatform.xbox => 'Xbox',
    MediaPlatform.playstation => 'PlayStation',
    MediaPlatform.binance => 'Binance',
    MediaPlatform.bybit => 'Bybit',
    MediaPlatform.wise => 'Wise',
    MediaPlatform.stripe => 'Stripe',
    MediaPlatform.revolut => 'Revolut',
  };

  String get icon => switch (this) {
    MediaPlatform.openai => 'OpenAI.svg',
    MediaPlatform.claude => 'Claude.svg',
    MediaPlatform.gemini => 'Gemini.svg',
    MediaPlatform.grok => 'Grok.svg',
    MediaPlatform.openrouter => 'OpenRouter.svg',
    MediaPlatform.opencode => 'Opencode.svg',
    MediaPlatform.suno => 'Suno.svg',
    MediaPlatform.cloudflare => 'Cloudflare.svg',
    MediaPlatform.perplexity => 'Perplexity.svg',
    MediaPlatform.netflix => 'Netflix.svg',
    MediaPlatform.disney => 'Disney.svg',
    MediaPlatform.youtube => 'YouTube.svg',
    MediaPlatform.youtubemusic => 'YouTubeMusic.svg',
    MediaPlatform.spotify => 'Spotify.svg',
    MediaPlatform.tiktok => 'TikTok.svg',
    MediaPlatform.iqiyi => 'iQIYI.svg',
    MediaPlatform.crunchyroll => 'Crunchyroll.svg',
    MediaPlatform.missav => 'MissAV.svg',
    MediaPlatform.ehentai => 'EHentai.svg',
    MediaPlatform.tencent => 'QQ.svg',
    MediaPlatform.netease => 'NetEase.svg',
    MediaPlatform.douyin => 'Douyin.svg',
    MediaPlatform.bilibili => 'Bilibili.svg',
    MediaPlatform.reddit => 'Reddit.svg',
    MediaPlatform.x => 'Twitter.svg',
    MediaPlatform.discord => 'Discord.svg',
    MediaPlatform.v2ex => 'V2EX.svg',
    MediaPlatform.medium => 'Medium.svg',
    MediaPlatform.stackoverflow => 'StackOverflow.svg',
    MediaPlatform.quora => 'Quora.svg',
    MediaPlatform.telegram => 'Telegram.svg',
    MediaPlatform.github => 'GitHub.svg',
    MediaPlatform.wikipedia => 'Wikipedia.svg',
    MediaPlatform.apple => 'Apple.svg',
    MediaPlatform.onetrust => 'OneTrust.svg',
    MediaPlatform.gitlab => 'GitLab.svg',
    MediaPlatform.npm => 'Npm.svg',
    MediaPlatform.cdnjs => 'Cdnjs.svg',
    MediaPlatform.unpkg => 'Unpkg.svg',
    MediaPlatform.nodejs => 'NodeJs.svg',
    MediaPlatform.steam => 'Steam.svg',
    MediaPlatform.epic => 'EpicGames.svg',
    MediaPlatform.ubisoft => 'Ubisoft.svg',
    MediaPlatform.humblebundle => 'HumbleBundle.svg',
    MediaPlatform.coinbase => 'Coinbase.svg',
    MediaPlatform.okx => 'OKX.svg',
    MediaPlatform.kraken => 'Kraken.svg',
    MediaPlatform.cryptocom => 'CryptoCom.svg',
    MediaPlatform.phantom => 'Phantom.svg',
    MediaPlatform.paypal => 'PayPal.svg',
    MediaPlatform.mytvsuper => 'MyTVSuper.svg',
    MediaPlatform.viutv => 'ViuTV.svg',
    MediaPlatform.hoytv => 'HOYTV.svg',
    MediaPlatform.rthk => 'RTHK.svg',
    MediaPlatform.copilot => 'Copilot.svg',
    MediaPlatform.primeVideo => 'PrimeVideo.svg',
    MediaPlatform.max => 'Max.svg',
    MediaPlatform.whatsapp => 'WhatsApp.svg',
    MediaPlatform.dockerHub => 'DockerHub.svg',
    MediaPlatform.pypi => 'PyPI.svg',
    MediaPlatform.huggingFace => 'HuggingFace.svg',
    MediaPlatform.xbox => 'Xbox.svg',
    MediaPlatform.playstation => 'PlayStation.svg',
    MediaPlatform.binance => 'Binance.svg',
    MediaPlatform.bybit => 'Bybit.svg',
    MediaPlatform.wise => 'Wise.svg',
    MediaPlatform.stripe => 'Stripe.svg',
    MediaPlatform.revolut => 'Revolut.svg',
  };

  /// Main domain for per-target routing assignment: the
  /// user can pin any target to any group/exit and the
  /// DOMAIN-SUFFIX override rule makes real traffic (and
  /// the probe) follow that choice.
  String get domain => switch (this) {
    MediaPlatform.openai => 'chatgpt.com',
    MediaPlatform.claude => 'claude.ai',
    MediaPlatform.gemini => 'gemini.google.com',
    MediaPlatform.grok => 'grok.com',
    MediaPlatform.openrouter => 'openrouter.ai',
    MediaPlatform.opencode => 'opencode.ai',
    MediaPlatform.suno => 'suno.com',
    MediaPlatform.cloudflare => 'cloudflare.com',
    MediaPlatform.perplexity => 'perplexity.ai',
    MediaPlatform.copilot => 'copilot.microsoft.com',
    MediaPlatform.netflix => 'netflix.com',
    MediaPlatform.disney => 'disneyplus.com',
    MediaPlatform.youtube => 'youtube.com',
    MediaPlatform.youtubemusic => 'music.youtube.com',
    MediaPlatform.spotify => 'spotify.com',
    MediaPlatform.tiktok => 'tiktok.com',
    MediaPlatform.iqiyi => 'iqiyi.com',
    MediaPlatform.crunchyroll => 'crunchyroll.com',
    MediaPlatform.missav => 'missav.ws',
    MediaPlatform.ehentai => 'e-hentai.org',
    MediaPlatform.mytvsuper => 'mytvsuper.com',
    MediaPlatform.viutv => 'viu.tv',
    MediaPlatform.hoytv => 'hoy.tv',
    MediaPlatform.rthk => 'rthk.hk',
    MediaPlatform.primeVideo => 'primevideo.com',
    MediaPlatform.max => 'max.com',
    MediaPlatform.tencent => 'qq.com',
    MediaPlatform.netease => '163.com',
    MediaPlatform.douyin => 'douyin.com',
    MediaPlatform.bilibili => 'bilibili.com',
    MediaPlatform.reddit => 'reddit.com',
    MediaPlatform.x => 'x.com',
    MediaPlatform.discord => 'discord.com',
    MediaPlatform.v2ex => 'v2ex.com',
    MediaPlatform.medium => 'medium.com',
    MediaPlatform.stackoverflow => 'stackoverflow.com',
    MediaPlatform.quora => 'quora.com',
    MediaPlatform.telegram => 'telegram.org',
    MediaPlatform.whatsapp => 'whatsapp.com',
    MediaPlatform.github => 'github.com',
    MediaPlatform.wikipedia => 'wikipedia.org',
    MediaPlatform.apple => 'apple.com',
    MediaPlatform.onetrust => 'onetrust.com',
    MediaPlatform.gitlab => 'gitlab.com',
    MediaPlatform.npm => 'npmjs.org',
    MediaPlatform.cdnjs => 'cdnjs.cloudflare.com',
    MediaPlatform.unpkg => 'unpkg.com',
    MediaPlatform.nodejs => 'nodejs.org',
    MediaPlatform.dockerHub => 'docker.com',
    MediaPlatform.pypi => 'pypi.org',
    MediaPlatform.huggingFace => 'huggingface.co',
    MediaPlatform.steam => 'steampowered.com',
    MediaPlatform.epic => 'epicgames.com',
    MediaPlatform.ubisoft => 'ubisoft.com',
    MediaPlatform.humblebundle => 'humblebundle.com',
    MediaPlatform.xbox => 'xbox.com',
    MediaPlatform.playstation => 'playstation.com',
    MediaPlatform.coinbase => 'coinbase.com',
    MediaPlatform.okx => 'okx.com',
    MediaPlatform.kraken => 'kraken.com',
    MediaPlatform.cryptocom => 'crypto.com',
    MediaPlatform.phantom => 'phantom.com',
    MediaPlatform.binance => 'binance.com',
    MediaPlatform.bybit => 'bybit.com',
    MediaPlatform.paypal => 'paypal.com',
    MediaPlatform.wise => 'wise.com',
    MediaPlatform.stripe => 'stripe.com',
    MediaPlatform.revolut => 'revolut.com',
  };

  bool get isMonochrome => switch (this) {
    MediaPlatform.opencode ||
    MediaPlatform.github ||
    MediaPlatform.wikipedia ||
    MediaPlatform.apple ||
    MediaPlatform.medium ||
    MediaPlatform.grok ||
    MediaPlatform.epic ||
    MediaPlatform.onetrust ||
    MediaPlatform.openrouter ||
    MediaPlatform.suno ||
    MediaPlatform.v2ex ||
    MediaPlatform.unpkg ||
    MediaPlatform.ubisoft ||
    MediaPlatform.okx => true,
    _ => false,
  };

  bool get pinColoBadge => this == MediaPlatform.telegram;

  Size get iconSize => switch (this) {
    MediaPlatform.youtube ||
    MediaPlatform.youtubemusic ||
    MediaPlatform.disney ||
    MediaPlatform.onetrust ||
    MediaPlatform.iqiyi ||
    MediaPlatform.okx => const Size(19, 19),
    MediaPlatform.netflix ||
    MediaPlatform.gemini ||
    MediaPlatform.cloudflare ||
    MediaPlatform.mytvsuper ||
    MediaPlatform.viutv ||
    MediaPlatform.hoytv ||
    MediaPlatform.rthk => const Size(18, 18),
    MediaPlatform.ehentai ||
    MediaPlatform.npm ||
    MediaPlatform.unpkg ||
    MediaPlatform.v2ex => const Size(16, 16),
    _ => const Size(17, 17),
  };
}

enum MediaUnlockStatus {
  unlocked,
  limited,
  flagged,
  blocked,
  failed,
  testing,
  unknown,
}

extension MediaUnlockStatusExt on MediaUnlockStatus {
  Color statusColor(ColorScheme colorScheme) => switch (this) {
    MediaUnlockStatus.unlocked => mediaUnlockGreen,
    MediaUnlockStatus.limited || MediaUnlockStatus.flagged => mediaUnlockOrange,
    MediaUnlockStatus.blocked || MediaUnlockStatus.failed => colorScheme.error,
    MediaUnlockStatus.testing => colorScheme.primary,
    MediaUnlockStatus.unknown => colorScheme.outlineVariant,
  };
}

class MediaUnlockResult {
  final MediaPlatform platform;
  final MediaUnlockStatus status;
  final String? region;
  final int? latency;
  final String? colo;
  final String? ip;
  final bool isWarp;

  const MediaUnlockResult({
    required this.platform,
    required this.status,
    this.region,
    this.latency,
    this.colo,
    this.ip,
    this.isWarp = false,
  });

  MediaUnlockResult copyWith({
    MediaPlatform? platform,
    MediaUnlockStatus? status,
    String? region,
    int? latency,
    String? colo,
    String? ip,
    bool? isWarp,
  }) {
    return MediaUnlockResult(
      platform: platform ?? this.platform,
      status: status ?? this.status,
      region: region ?? this.region,
      latency: latency ?? this.latency,
      colo: colo ?? this.colo,
      ip: ip ?? this.ip,
      isWarp: isWarp ?? this.isWarp,
    );
  }
}

class MediaUnlockState {
  final bool isLoading;
  final Map<MediaPlatform, MediaUnlockResult> results;
  final Set<MediaPlatform> testingPlatforms;
  final DateTime? lastChecked;

  const MediaUnlockState({
    this.isLoading = false,
    this.results = const {},
    this.testingPlatforms = const {},
    this.lastChecked,
  });

  MediaUnlockState copyWith({
    bool? isLoading,
    Map<MediaPlatform, MediaUnlockResult>? results,
    Set<MediaPlatform>? testingPlatforms,
    DateTime? lastChecked,
  }) {
    return MediaUnlockState(
      isLoading: isLoading ?? this.isLoading,
      results: results ?? this.results,
      testingPlatforms: testingPlatforms ?? this.testingPlatforms,
      lastChecked: lastChecked ?? this.lastChecked,
    );
  }
}

/// User-added unlock target (v3): name + https URL, stored
/// locally only, checked through the app proxy like the
/// built-in platforms. Import/export is plain JSON text.
class CustomUnlockTarget {
  final String name;
  final String url;
  const CustomUnlockTarget({required this.name, required this.url});

  static CustomUnlockTarget? tryParse(String name, String rawUrl) {
    var u = rawUrl.trim();
    if (u.isEmpty) return null;
    if (!u.contains('://')) u = 'https://$u';
    final uri = Uri.tryParse(u);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty ||
        !uri.host.contains('.')) {
      return null;
    }
    final n = name.trim().isEmpty ? uri.host : name.trim();
    return CustomUnlockTarget(name: n, url: uri.toString());
  }

  Map<String, String> toJson() => {'name': name, 'url': url};

  static String encodeList(List<CustomUnlockTarget> list) =>
      jsonEncode([for (final t in list) t.toJson()]);

  static List<CustomUnlockTarget> decodeList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final e in decoded)
          if (e is Map) ?tryParse('${e['name'] ?? ''}', '${e['url'] ?? ''}'),
      ];
    } catch (_) {
      return const [];
    }
  }
}

String unlockRuleText(String domain, String group) =>
    'DOMAIN-SUFFIX,$domain,$group';

/// Replace (or clear, when [group] is null) the routing
/// assignment rule for [domain] in an override rule list.
List<String> replaceUnlockRule(
  List<String> existing,
  String domain,
  String? group,
) {
  final prefix = 'DOMAIN-SUFFIX,$domain,';
  return [
    for (final r in existing)
      if (!r.startsWith(prefix)) r,
    if (group != null && group.isNotEmpty) unlockRuleText(domain, group),
  ];
}
