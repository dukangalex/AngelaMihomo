// Rule-file URLs for local conversion (T656): maps each rule
// file the clash skeleton references under the reference
// converter's own /rules/ mirror to the same file in the
// project's own data repository (dukangalex/angelamihomo-geo,
// geo-data release line), where the .mrs sets are stored flat
// as '<kind>-<name>.mrs' with '!' in the name served as '.'
// (GitHub rewrites it in release asset names, so
// category-ai-!cn is geosite-category-ai-.cn.mrs). Local conversion
// substitutes these own-repository URLs for the mirror origin,
// so a generated config never points at an upstream source.
// Keys mirror the reference converter's rules_manifest.json
// (subscription-chain-converter-cf); when the geo-data release
// line rolls, update the tag here and in managed.js together.

const Map<String, String> kConverterRuleUrls = {
  'clash/GeoLite2-ASN.mmdb': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/ASN.mmdb',
  'clash/anthropic.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-anthropic.mrs',
  'clash/apple.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-apple.mrs',
  'clash/apple@cn.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-apple@cn.mrs',
  'clash/bilibili.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-bilibili.mrs',
  'clash/biliintl.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-biliintl.mrs',
  'clash/category-ads-all.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-category-ads-all.mrs',
  'clash/category-ai-!cn.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-category-ai-.cn.mrs',
  'clash/category-cryptocurrency.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-category-cryptocurrency.mrs',
  'clash/category-emby.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-category-emby.mrs',
  'clash/category-games@cn.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-category-games@cn.mrs',
  'clash/category-stun.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-category-stun.mrs',
  'clash/cn-domain.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-cn.mrs',
  'clash/cn.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geoip-cn.mrs',
  'clash/disney.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-disney.mrs',
  'clash/ehentai.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-ehentai.mrs',
  'clash/facebook.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geoip-facebook.mrs',
  'clash/geoip.dat': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geoip.dat',
  'clash/geoip.metadb': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geoip.metadb',
  'clash/geolocation-!cn.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-geolocation-.cn.mrs',
  'clash/geolocation-cn.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-geolocation-cn.mrs',
  'clash/geosite.dat': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite.dat',
  'clash/github.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-github.mrs',
  'clash/google.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-google.mrs',
  'clash/google_ip.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geoip-google.mrs',
  'clash/googlefcm.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-googlefcm.mrs',
  'clash/line.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-line.mrs',
  'clash/meta.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-meta.mrs',
  'clash/microsoft.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-microsoft.mrs',
  'clash/microsoft@cn.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-microsoft@cn.mrs',
  'clash/netflix.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-netflix.mrs',
  'clash/netflix_ip.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geoip-netflix.mrs',
  'clash/nvidia@cn.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-nvidia@cn.mrs',
  'clash/pikpak.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-pikpak.mrs',
  'clash/private.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-private.mrs',
  'clash/private_ip.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geoip-private.mrs',
  'clash/spotify.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-spotify.mrs',
  'clash/steam.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-steam.mrs',
  'clash/telegram.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-telegram.mrs',
  'clash/telegram_ip.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geoip-telegram.mrs',
  'clash/tiktok.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-tiktok.mrs',
  'clash/twitter.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-twitter.mrs',
  'clash/twitter_ip.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geoip-twitter.mrs',
  'clash/youtube.mrs': 'https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite-youtube.mrs',
};
