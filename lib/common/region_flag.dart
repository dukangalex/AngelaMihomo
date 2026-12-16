// Local region-group flag recognition (chain.36).
//
// A proxy group named after a region （香港 / 台灣 / Japan / HK-01 /
// 🇯🇵大阪 …) gets the bundled flag SVG that already ships in
// `assets/route_svg/` — the same asset, size and rounded slot the
// 直连 group's China flag uses. Recognition is a pure local table
// lookup: no network fetch, no geolocation, nothing leaves the
// device. Unrecognised names return null and the caller keeps the
// current icon (user icon map first, then the group's own icon).
//
// Matching rules, in order:
// 1. A leading flag emoji in the name decides directly.
// 2. The chain-landing group （链式落地） gets the locally drawn
//    chain mark instead of a flag.
// 3. Han aliases match as substrings (traditional forms are folded
//    to simplified first); latin aliases match whole token
//    sequences, so "india" never fires inside another word and
//    "in" the English word never reads as India.
// 4. ISO codes (HK, JPN, USA …) match only as uppercase tokens in
//    the original name, or when the whole name is the code.
// Longest alias wins, so 印度尼西亚 beats 印度 and 中国台湾 beats
// 中国.

class _Region {
  final String asset;
  final String codes;
  final String aliases;
  const _Region(this.asset, this.codes, this.aliases);
}

const _regions = <_Region>[
  _Region(
    'China_Taiwan.svg',
    'TW TWN',
    '台湾|台北|高雄|台中|台南|新北|桃园|新竹|taiwan|taipei|kaohsiung|hinet|中华台北',
  ),
  _Region('Hong_Kong.svg', 'HK HKG', '香港|hong kong|hongkong'),
  _Region('Macau.svg', 'MO MAC', '澳门|macau|macao'),
  _Region(
    'China.svg',
    'CN CHN',
    '中国|国内|大陆|北京|上海|广州|深圳|china|beijing|shanghai|guangzhou|shenzhen|mainland',
  ),
  _Region(
    'Japan.svg',
    'JP JPN',
    '日本|东京|大阪|名古屋|福冈|札幌|japan|tokyo|osaka|nagoya|fukuoka|sapporo|nihon|nippon',
  ),
  _Region(
    'South_Korea.svg',
    'KR KOR',
    '韩国|首尔|釜山|korea|south korea|seoul|busan',
  ),
  _Region('North_Korea.svg', 'KP PRK', '朝鲜|north korea|dprk|pyongyang|平壤'),
  _Region('Singapore.svg', 'SG SGP', '新加坡|狮城|singapore'),
  _Region(
    'United_States.svg',
    'US USA',
    '美国|洛杉矶|圣何塞|纽约|芝加哥|达拉斯|西雅图|硅谷|矽谷|迈阿密|凤凰城|休斯顿|丹佛|波特兰|亚特兰大|united states|america|los angeles|san jose|new york|chicago|dallas|seattle|silicon valley|miami|phoenix|houston|denver|portland|atlanta|ashburn|virginia',
  ),
  _Region(
    'United_Kingdom.svg',
    'GB GBR UK',
    '英国|伦敦|united kingdom|great britain|britain|england|london',
  ),
  _Region(
    'Germany.svg',
    'DE DEU',
    '德国|法兰克福|柏林|慕尼黑|germany|frankfurt|berlin|munich|deutschland',
  ),
  _Region('France.svg', 'FR FRA', '法国|巴黎|france|paris'),
  _Region(
    'Netherlands.svg',
    'NL NLD',
    '荷兰|阿姆斯特丹|netherlands|holland|amsterdam',
  ),
  _Region(
    'Canada.svg',
    'CA CAN',
    '加拿大|多伦多|温哥华|蒙特利尔|canada|toronto|vancouver|montreal',
  ),
  _Region(
    'Australia.svg',
    'AU AUS',
    '澳大利亚|澳洲|悉尼|墨尔本|australia|sydney|melbourne|brisbane|perth',
  ),
  _Region(
    'New_Zealand.svg',
    'NZ NZL',
    '新西兰|奥克兰|惠灵顿|new zealand|auckland|wellington',
  ),
  _Region(
    'India.svg',
    'IN IND',
    '印度|孟买|德里|班加罗尔|india|mumbai|delhi|bangalore|chennai|hyderabad',
  ),
  _Region('Indonesia.svg', 'ID IDN', '印度尼西亚|印尼|雅加达|indonesia|jakarta'),
  _Region('Malaysia.svg', 'MY MYS', '马来西亚|大马|吉隆坡|malaysia|kuala lumpur'),
  _Region('Thailand.svg', 'TH THA', '泰国|曼谷|thailand|bangkok'),
  _Region(
    'Vietnam.svg',
    'VN VNM',
    '越南|河内|胡志明|vietnam|viet nam|hanoi|ho chi minh|saigon',
  ),
  _Region('Philippines.svg', 'PH PHL', '菲律宾|马尼拉|philippines|manila'),
  _Region(
    'Russia.svg',
    'RU RUS',
    '俄罗斯|莫斯科|圣彼得堡|russia|moscow|saint petersburg|st petersburg',
  ),
  _Region('Turkey.svg', 'TR TUR', '土耳其|伊斯坦布尔|turkey|turkiye|istanbul'),
  _Region(
    'United_Arab_Emirates.svg',
    'AE ARE',
    '阿联酋|迪拜|阿布扎比|united arab emirates|dubai|abu dhabi',
  ),
  _Region('Italy.svg', 'IT ITA', '意大利|罗马|米兰|italy|rome|milan|italia'),
  _Region('Spain.svg', 'ES ESP', '西班牙|马德里|巴塞罗那|spain|madrid|barcelona|espana'),
  _Region('Sweden.svg', 'SE SWE', '瑞典|斯德哥尔摩|sweden|stockholm'),
  _Region('Switzerland.svg', 'CH CHE', '瑞士|苏黎世|日内瓦|switzerland|zurich|geneva'),
  _Region('Ukraine.svg', 'UA UKR', '乌克兰|基辅|ukraine|kyiv|kiev'),
  _Region('Ireland.svg', 'IE IRL', '爱尔兰|都柏林|ireland|dublin'),
  _Region('Poland.svg', 'PL POL', '波兰|华沙|poland|warsaw|polska'),
  _Region('Portugal.svg', 'PT PRT', '葡萄牙|里斯本|portugal|lisbon'),
  _Region('Finland.svg', 'FI FIN', '芬兰|赫尔辛基|finland|helsinki'),
  _Region('Norway.svg', 'NO NOR', '挪威|奥斯陆|norway|oslo'),
  _Region('Denmark.svg', 'DK DNK', '丹麦|哥本哈根|denmark|copenhagen'),
  _Region('Belgium.svg', 'BE BEL', '比利时|布鲁塞尔|belgium|brussels'),
  _Region('Austria.svg', 'AT AUT', '奥地利|维也纳|austria|vienna|osterreich'),
  _Region('Czechia.svg', 'CZ CZE', '捷克|布拉格|czech|czechia|prague'),
  _Region('Greece.svg', 'GR GRC', '希腊|雅典|greece|athens'),
  _Region('Hungary.svg', 'HU HUN', '匈牙利|布达佩斯|hungary|budapest'),
  _Region('Romania.svg', 'RO ROU', '罗马尼亚|布加勒斯特|romania|bucharest'),
  _Region('Bulgaria.svg', 'BG BGR', '保加利亚|索非亚|bulgaria|sofia'),
  _Region('Croatia.svg', 'HR HRV', '克罗地亚|croatia|zagreb'),
  _Region('Serbia.svg', 'RS SRB', '塞尔维亚|serbia|belgrade'),
  _Region('Iceland.svg', 'IS ISL', '冰岛|iceland|reykjavik'),
  _Region('Luxembourg.svg', 'LU LUX', '卢森堡|luxembourg'),
  _Region('Estonia.svg', 'EE EST', '爱沙尼亚|estonia|tallinn'),
  _Region('Latvia.svg', 'LV LVA', '拉脱维亚|latvia|riga'),
  _Region('Lithuania.svg', 'LT LTU', '立陶宛|lithuania|vilnius'),
  _Region('Slovakia.svg', 'SK SVK', '斯洛伐克|slovakia|bratislava'),
  _Region('Slovenia.svg', 'SI SVN', '斯洛文尼亚|slovenia|ljubljana'),
  _Region('Malta.svg', 'MT MLT', '马耳他|malta'),
  _Region('Cyprus.svg', 'CY CYP', '塞浦路斯|cyprus'),
  _Region('Belarus.svg', 'BY BLR', '白俄罗斯|belarus|minsk'),
  _Region('Georgia.svg', 'GE GEO', '格鲁吉亚|georgia|tbilisi'),
  _Region('Kazakhstan.svg', 'KZ KAZ', '哈萨克斯坦|kazakhstan|almaty|astana'),
  _Region('Israel.svg', 'IL ISR', '以色列|特拉维夫|israel|tel aviv'),
  _Region('Egypt.svg', 'EG EGY', '埃及|开罗|egypt|cairo'),
  _Region(
    'South_Africa.svg',
    'ZA ZAF',
    '南非|约翰内斯堡|south africa|johannesburg|cape town',
  ),
  _Region('Nigeria.svg', 'NG NGA', '尼日利亚|拉各斯|nigeria|lagos'),
  _Region('Kenya.svg', 'KE KEN', '肯尼亚|内罗毕|kenya|nairobi'),
  _Region('Morocco.svg', 'MA MAR', '摩洛哥|卡萨布兰卡|morocco|casablanca'),
  _Region('Chile.svg', 'CL CHL', '智利|圣地亚哥|chile|santiago'),
  _Region('Peru.svg', 'PE PER', '秘鲁|利马|peru|lima'),
  _Region('Colombia.svg', 'CO COL', '哥伦比亚|波哥大|colombia|bogota'),
  _Region('Mexico.svg', 'MX MEX', '墨西哥|mexico'),
  _Region('Argentina.svg', 'AR ARG', '阿根廷|布宜诺斯艾利斯|argentina|buenos aires'),
  _Region('Brazil.svg', 'BR BRA', '巴西|圣保罗|brazil|brasil|sao paulo'),
  _Region('Pakistan.svg', 'PK PAK', '巴基斯坦|卡拉奇|pakistan|karachi'),
  _Region('Bangladesh.svg', 'BD BGD', '孟加拉|达卡|bangladesh|dhaka'),
  _Region('Sri_Lanka.svg', 'LK LKA', '斯里兰卡|sri lanka|colombo'),
  _Region('Nepal.svg', 'NP NPL', '尼泊尔|nepal|kathmandu'),
  _Region('Mongolia.svg', 'MN MNG', '蒙古|乌兰巴托|mongolia|ulaanbaatar'),
  _Region('Cambodia.svg', 'KH KHM', '柬埔寨|金边|cambodia|phnom penh'),
  _Region('Laos.svg', 'LA LAO', '老挝|万象|laos|vientiane'),
  _Region('Myanmar.svg', 'MM MMR', '缅甸|仰光|myanmar|yangon|burma'),
  _Region('Brunei_Darussalam.svg', 'BN BRN', '文莱|brunei'),
  _Region('Saudi_Arabia.svg', 'SA SAU', '沙特|利雅得|saudi arabia|riyadh'),
  _Region('Qatar.svg', 'QA QAT', '卡塔尔|多哈|qatar|doha'),
  _Region('Kuwait.svg', 'KW KWT', '科威特|kuwait'),
  _Region('Oman.svg', 'OM OMN', '阿曼|oman|muscat'),
  _Region('Bahrain.svg', 'BH BHR', '巴林|bahrain|manama'),
  _Region('Jordan.svg', 'JO JOR', '约旦|jordan|amman'),
  _Region('Lebanon.svg', 'LB LBN', '黎巴嫩|lebanon|beirut'),
  _Region('Iraq.svg', 'IQ IRQ', '伊拉克|iraq|baghdad'),
  _Region('Iran.svg', 'IR IRN', '伊朗|德黑兰|iran|tehran'),
  _Region('Afghanistan.svg', 'AF AFG', '阿富汗|afghanistan|kabul'),
  _Region('Uzbekistan.svg', 'UZ UZB', '乌兹别克斯坦|uzbekistan|tashkent'),
  _Region('Kyrgyzstan.svg', 'KG KGZ', '吉尔吉斯|kyrgyzstan|bishkek'),
  _Region('Tajikistan.svg', 'TJ TJK', '塔吉克斯坦|tajikistan'),
  _Region('Turkmenistan.svg', 'TM TKM', '土库曼斯坦|turkmenistan'),
  _Region('Azerbaijan.svg', 'AZ AZE', '阿塞拜疆|azerbaijan|baku'),
  _Region('Armenia.svg', 'AM ARM', '亚美尼亚|armenia|yerevan'),
  _Region('Moldova.svg', 'MD MDA', '摩尔多瓦|moldova'),
  _Region('Albania.svg', 'AL ALB', '阿尔巴尼亚|albania|tirana'),
  _Region('Montenegro.svg', 'ME MNE', '黑山|montenegro'),
  _Region(
    'North_Macedonia.svg',
    'MK MKD',
    '北马其顿|马其顿|north macedonia|macedonia|skopje',
  ),
  _Region('Bosnia_and_Herzegovina.svg', 'BA BIH', '波黑|波斯尼亚|bosnia'),
  _Region('Kosovo.svg', 'XK', '科索沃|kosovo'),
  _Region('Algeria.svg', 'DZ DZA', '阿尔及利亚|algeria|algiers'),
  _Region('Tunisia.svg', 'TN TUN', '突尼斯|tunisia|tunis'),
  _Region('Libya.svg', 'LY LBY', '利比亚|libya|tripoli'),
  _Region('Ghana.svg', 'GH GHA', '加纳|ghana|accra'),
  _Region('Ethiopia.svg', 'ET ETH', '埃塞俄比亚|ethiopia|addis ababa'),
  _Region('Tanzania.svg', 'TZ TZA', '坦桑尼亚|tanzania'),
  _Region('Uganda.svg', 'UG UGA', '乌干达|uganda|kampala'),
  _Region('Zambia.svg', 'ZM ZMB', '赞比亚|zambia|lusaka'),
  _Region('Zimbabwe.svg', 'ZW ZWE', '津巴布韦|zimbabwe|harare'),
  _Region('Angola.svg', 'AO AGO', '安哥拉|angola|luanda'),
  _Region('Mozambique.svg', 'MZ MOZ', '莫桑比克|mozambique|maputo'),
  _Region('Madagascar.svg', 'MG MDG', '马达加斯加|madagascar'),
  _Region('Mauritius.svg', 'MU MUS', '毛里求斯|mauritius'),
  _Region('Panama.svg', 'PA PAN', '巴拿马|panama'),
  _Region('Costa_Rica.svg', 'CR CRI', '哥斯达黎加|costa rica'),
  _Region('Dominican_Republic.svg', 'DO DOM', '多米尼加|dominican republic'),
  _Region('Cuba.svg', 'CU CUB', '古巴|cuba|havana'),
  _Region('Jamaica.svg', 'JM JAM', '牙买加|jamaica'),
  _Region('Guatemala.svg', 'GT GTM', '危地马拉|guatemala'),
  _Region('Ecuador.svg', 'EC ECU', '厄瓜多尔|ecuador|quito'),
  _Region('Uruguay.svg', 'UY URY', '乌拉圭|uruguay|montevideo'),
  _Region('Paraguay.svg', 'PY PRY', '巴拉圭|paraguay|asuncion'),
  _Region('Bolivia.svg', 'BO BOL', '玻利维亚|bolivia'),
  _Region('Venezuela.svg', 'VE VEN', '委内瑞拉|venezuela|caracas'),
  _Region('Guam.svg', 'GU GUM', '关岛|guam'),
  _Region('Puerto_Rico.svg', 'PR PRI', '波多黎各|puerto rico'),
  _Region('Fiji.svg', 'FJ FJI', '斐济|fiji'),
  _Region('Papua_New_Guinea.svg', 'PG PNG', '巴布亚新几内亚|papua new guinea'),
];

const _trad2simp = <String, String>{
  '灣': '湾',
  '國': '国',
  '臺': '台',
  '東': '东',
  '島': '岛',
  '亞': '亚',
  '倫': '伦',
  '蘭': '兰',
  '馬': '马',
  '賓': '宾',
  '紐': '纽',
  '約': '约',
  '達': '达',
  '磯': '矶',
  '聖': '圣',
  '門': '门',
  '韓': '韩',
  '羅': '罗',
  '蘇': '苏',
  '聯': '联',
  '愛': '爱',
  '爾': '尔',
  '烏': '乌',
  '薩': '萨',
  '華': '华',
  '頓': '顿',
  '維': '维',
  '緬': '缅',
  '廣': '广',
  '慶': '庆',
  '濟': '济',
  '爾蘭': '尔兰',
  '麼': '么',
  '這': '这',
  '裡': '里',
  '內': '内',
  '陸': '陆',
  '滬': '沪',
  '澳門': '澳门',
};

String _fold(String value) {
  var out = value;
  // Longest keys first so multi-char folds win.
  final keys = _trad2simp.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final key in keys) {
    out = out.replaceAll(key, _trad2simp[key]!);
  }
  return out;
}

final _tokenPattern = RegExp(r'[A-Za-z]+|[\p{Script=Han}]+', unicode: true);
final _hanPattern = RegExp(r'[\p{Script=Han}]', unicode: true);

/// Whether [name] is a chain entry/landing group (including its
/// auto-select subgroup). These groups always render the bundled
/// chain mark, whatever icon the subscription declares.
bool isChainGroupName(String name) {
  final trimmed = name.trim();
  final lower = trimmed.toLowerCase();
  return trimmed.contains('链式落地') ||
      trimmed.contains('鏈式落地') ||
      trimmed.contains('链式入口') ||
      trimmed.contains('鏈式入口') ||
      lower.contains('chain landing') ||
      lower.contains('chain entry');
}

/// The bundled flag asset file name for a region group [name]
/// (e.g. `Hong_Kong.svg`), the chain mark for the chain
/// entry/landing groups, or null when the name carries no region.
String? regionFlagAssetForName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return null;

  // Chain entry/landing: locally drawn chain mark, same slot
  // as a flag.
  if (isChainGroupName(trimmed)) {
    return 'Chain.svg';
  }

  // Leading flag emoji decides directly.
  final runes = trimmed.runes.toList();
  bool isRegional(int r) => r >= 0x1F1E6 && r <= 0x1F1FF;
  if (runes.length >= 2 && isRegional(runes[0]) && isRegional(runes[1])) {
    final code = String.fromCharCodes([
      0x41 + runes[0] - 0x1F1E6,
      0x41 + runes[1] - 0x1F1E6,
    ]);
    for (final region in _regions) {
      if (region.codes.split(' ').first == code) return region.asset;
    }
  }

  final folded = _fold(trimmed);
  final lower = folded.toLowerCase();
  final tokens = _tokenPattern
      .allMatches(folded)
      .map((m) => m.group(0)!)
      .toList();
  final lowerTokens = tokens.map((t) => t.toLowerCase()).toList();

  String? best;
  var bestLength = 0;
  void consider(String asset, int length) {
    if (length > bestLength) {
      bestLength = length;
      best = asset;
    }
  }

  for (final region in _regions) {
    for (final alias in region.aliases.split('|')) {
      if (_hanPattern.hasMatch(alias)) {
        if (folded.contains(alias)) consider(region.asset, alias.length);
      } else {
        final parts = alias.split(' ');
        if (parts.length == 1) {
          if (lowerTokens.contains(alias)) {
            consider(region.asset, alias.length);
          }
        } else {
          // Whole token sequence, e.g. "hong kong" / "new york".
          for (var i = 0; i + parts.length <= lowerTokens.length; i++) {
            var hit = true;
            for (var j = 0; j < parts.length; j++) {
              if (lowerTokens[i + j] != parts[j]) {
                hit = false;
                break;
              }
            }
            if (hit) consider(region.asset, alias.length);
          }
          // Joined form, e.g. "hongkong" already listed; also
          // "newyork" style single tokens.
          if (lowerTokens.contains(parts.join())) {
            consider(region.asset, alias.length);
          }
        }
      }
    }
    for (final code in region.codes.split(' ')) {
      // Uppercase token in the original, or the whole name is the
      // code in any case. Lowercase words that happen to spell a
      // code ("in", "it", "at") never fire.
      if (tokens.contains(code) || lower == code.toLowerCase()) {
        consider(region.asset, code.length);
      }
    }
  }
  return best;
}
