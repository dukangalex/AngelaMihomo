// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_TC locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'zh_TC';

  static String m0(log) => "分析Angela Mihomo(Mihomo)日誌:${log}";

  static String m1(error) => "自動備份失敗：${error}";

  static String m2(mode) => "使用全域預設（目前為：${mode}）";

  static String m3(count) => "重複，略過（${count}）";

  static String m4(count) => "無法辨識，略過（${count}）";

  static String m5(count) => "將匯入（${count}）";

  static String m6(count, rejected) => "已匯入 ${count} 條，${rejected} 條無法辨識";

  static String m7(count) => "提醒：有 ${count} 條規則可能讓國外流量直連。是否處理由你決定。";

  static String m8(count) => "${count} 個分流組";

  static String m9(version) => "版本 ${version}";

  static String m10(rule, target) => "命中你的規則：${rule} → ${target}";

  static String m11(count) => "另有 ${count} 條需核心資料判定（GEOIP/規則集等），此處不猜";

  static String m12(count) => "模式回到原樣使用，此處的 ${count} 條規則將被清除；可在變更紀錄中復原。";

  static String m13(count) => "有 ${count} 條你的分流規則未能生效（走向或規則集不存在）";

  static String m14(count) => "共 ${count} 條訂閱規則";

  static String m15(count) => "已剔除 ${count} 個無法解析的節點";

  static String m16(count) => "${count} 個失敗";

  static String m17(message) => "上次生成失敗：${message}";

  static String m18(count) => "最多合併 ${count} 個訂閱";

  static String m19(count) => "${count} 個節點";

  static String m20(proxies, duplicates, time) =>
      "${proxies} 個節點 · 去重 ${duplicates} 個 · ${time}";

  static String m21(count) => "合併 ${count} 個配置";

  static String m22(time) => "更新於 ${time}";

  static String m23(age) => "檢查於：${age}";

  static String m24(value) => "均值 ${value}";

  static String m25(count) => "${Intl.plural(count, other: '天')}";

  static String m26(size, count, nodes) =>
      "${size} · ${count} 條記錄 · ${nodes} 個節點";

  static String m27(label) => "該配置已合併到「${label}」，刪除後會從合併訂閱中移除。";

  static String m28(label) => "確定刪除選取的 ${label} 嗎？";

  static String m29(label) => "確定刪除目前的 ${label} 嗎？";

  static String m30(reason) => "Fake-IP · ${reason}：將返回真實 IP";

  static String m31(reason, range) => "Fake-IP · ${reason}：將返回 ${range} 段虛擬位址";

  static String m32(ips) => "命中 Hosts：將返回 ${ips}";

  static String m33(outbound) => "最終走「${outbound}」出口，由節點解析網域";

  static String m34(outbound) => "最終走「${outbound}」出口，由節點解析網域，Hosts 不生效";

  static String m35(label) => "${label}不能為空";

  static String m36(label) => "${label}目前已存在";

  static String m37(name) => "前置 ${name} 不存在，已直連";

  static String m38(label) => "${label} 已更新";

  static String m39(count) => "${count} 個節點";

  static String m40(latin, sign) => "${latin} · ${sign}守護神";

  static String m41(dimension, points) => "${dimension} −${points}";

  static String m42(grade) => "${grade} 級";

  static String m43(unlocked, limited, blocked, failed) =>
      "${unlocked} 已解鎖 · ${limited} 受限 · ${blocked} 被攔 · ${failed} 檢測失敗";

  static String m44(count) => "${count} 次測速";

  static String m45(scored, total) => "已評分 ${scored} / ${total}";

  static String m46(count) => "${Intl.plural(count, other: '${count} 次')}";

  static String m47(count) => "${Intl.plural(count, other: '小時')}";

  static String m48(count) => "${count} 個圖示";

  static String m49(inbound, user) => "${inbound}（使用者 ${user}）";

  static String m50(score) =>
      "Scamalytics 能直接觀測到該 IP 的網頁流量，欺詐值 ${score} 代表其中疑似欺詐流量所佔的比例。";

  static String m51(score, isp) =>
      "Scamalytics 無法直接觀測該 IP 的網頁流量，欺詐值 ${score} 是依據 ${isp} 旗下 IP 的整體風險估算的。";

  static String m52(port) => "連接埠 ${port} 已被佔用，請換一個連接埠";

  static String m53(code) => "伺服器拒絕了本次測試（錯誤碼 ${code}）";

  static String m54(lost, total) => "${lost}/${total} 個封包";

  static String m55(name) => "已掃碼：${name}";

  static String m56(value) => "${value} 秒";

  static String m57(port) => "正在監聽連接埠 ${port}";

  static String m58(count) => "${count} 條串流";

  static String m59(count) => "${count}";

  static String m60(count) => "${count} 位元組";

  static String m61(address) => "來自 ${address}";

  static String m62(count) => "僅顯示最近 ${count} 筆，複製結果可查看全部";

  static String m63(min, avg, max, jitter) =>
      "往返時間：最短 ${min} / 平均 ${avg} / 最長 ${max} / 抖動 ${jitter} ms";

  static String m64(target) => "${target} 的 Ping 統計";

  static String m65(sent, received, lost, loss) =>
      "已傳送 ${sent}，已接收 ${received}，遺失 ${lost}（${loss}% 遺失）";

  static String m66(level) => "${level}模式適合網路偵錯，日常使用建議關閉";

  static String m67(version) => "內建 ${version}";

  static String m68(enabled, total) => "已開啟 ${enabled} / ${total} 項";

  static String m69(done, total, unlocked) =>
      "已檢測 ${done}/${total} · 可用 ${unlocked}";

  static String m70(size) => "已釋放 ${size}";

  static String m71(index) => "合併訂閱${index}";

  static String m72(count) => "${Intl.plural(count, other: '分鐘')}";

  static String m73(error) => "模式與系統顯式設定的實際應用狀態不確定：${error}";

  static String m74(count) => "${Intl.plural(count, other: '月')}";

  static String m75(count) => "${count} 條";

  static String m76(ip) => "經 ${ip} 比對";

  static String m77(count) => "${count} 則新日誌";

  static String m78(added, skipped) => "已添加 ${added} 個，跳過 ${skipped} 個";

  static String m79(count) => "已略過 ${count} 個無效節點";

  static String m80(prefix) => "節點前綴：${prefix}";

  static String m81(label) => "暫無 ${label}";

  static String m82(min, max) => "請輸入 ${min}–${max} 之間的整數";

  static String m83(label) => "${label}必須為數字";

  static String m84(label) => "只看 ${label}";

  static String m85(label) => "${label} 必須在 1024 到 49151 之間，0 為關閉";

  static String m86(name, reason) =>
      "配置${name}自動更新失敗。原因：${reason}。怎麼辦：確認手機網路能正常開啟網頁、訂閱連結未過期（向提供方確認）；急用時可手動點該配置的更新按鈕。";

  static String m87(count) => "另有${count}個配置也更新失敗。";

  static String m88(statusCode) =>
      "配置導入失敗，請檢查網路狀況或嘗試重置訂閱連結( HTTP錯誤代碼: ${statusCode} )";

  static String m89(reason) =>
      "配置切換失敗，目前配置未更改。原因：${reason}。怎麼辦：先重新匯入這份配置再切換；訂閱配置請先更新到最新內容再切換；仍失敗，請把這條提示截圖發給我們排查。";

  static String m90(reason) =>
      "新配置切換失敗，已切回原來的配置。原因：${reason}。怎麼辦：先重新匯入這份配置再切換；訂閱配置請先更新到最新內容再切換；仍失敗，請把這條提示截圖發給我們排查。";

  static String m91(changed, unchanged, skipped) =>
      "訂閱同步完成：已更新 ${changed} 個，已是最新 ${unchanged} 個，跳過 ${skipped} 個";

  static String m92(changed, unchanged, skipped, failed) =>
      "訂閱同步完成：已更新 ${changed} 個，已是最新 ${unchanged} 個，跳過 ${skipped} 個，失敗 ${failed} 個";

  static String m93(name, reason) =>
      "配置${name}更新失敗。原因：${reason}。怎麼辦：確認手機網路能正常開啟網頁、訂閱連結未過期（向提供方確認），再點該配置的更新按鈕重試。";

  static String m94(name) => "${name} 是簽名包規則集，上傳內容未採用，仍使用簽名版";

  static String m95(name) => "${name} 已載入";

  static String m96(name) => "${name} 已更新";

  static String m97(name) => "${name} 已是最新";

  static String m98(count) => "${count} 個提供者";

  static String m99(count) => "提供者已更新（${count} 個）";

  static String m100(count) => "代理集已更新（${count} 個）";

  static String m101(count) => "規則集已更新（${count} 個）";

  static String m102(changed, verified) =>
      "已更新 ${changed} 個提供者，校驗 ${verified} 個為最新";

  static String m103(changed, verified) =>
      "已更新 ${changed} 個代理集，校驗 ${verified} 個為最新";

  static String m104(changed, verified) =>
      "已更新 ${changed} 個規則集，校驗 ${verified} 個為最新";

  static String m105(count) => "已校驗 ${count} 個提供者，均為最新";

  static String m106(count) => "已校驗 ${count} 個代理集，均為最新";

  static String m107(count) => "已校驗 ${count} 個規則集，均為最新";

  static String m108(terms) => "將向 Cloudflare 註冊一個新的 WARP 裝置，繼續即表示你同意${terms}。";

  static String m109(size) => "正在下載備份（${size}）…";

  static String m110(count) => "新增 ${count} 項";

  static String m111(count) => "移除 ${count} 項";

  static String m112(index, time) => "第 ${index} 條規則觸發解析 · ${time} ms";

  static String m113(ips) => "命中 Hosts：${ips}";

  static String m114(total, index) => "共 ${total} 條規則，命中第 ${index} 條";

  static String m115(total) => "共 ${total} 條規則";

  static String m116(count) => "${count} 條規則";

  static String m117(count, group) => "${count} 條規則，已包含在 ${group} 策略組";

  static String m118(rule) => "${rule}\n\n將加到目前訂閱「附加規則」最前面（同時開啟覆寫）並立即生效，其它不變。";

  static String m119(name) =>
      "載入失敗：配置引用了規則集「${name}」，但最終配置裡沒有這個規則集，內核無法載入。怎麼辦：① 若是這份訂閱自帶的引用，請向提供方索取包含完整 rule-providers 段的配置，或換一份完整配置匯入；② 也可能是 DNS 設定裡殘留的引用——到「更多 → 內核配置 → DNS」，檢查 fake-ip-filter 和 nameserver-policy，刪掉含「${name}」的條目後重試。";

  static String m120(count) => "規則已檢查 ${count} 條";

  static String m121(count) => "已移除 ${count} 條";

  static String m122(count) => "已選擇 ${count} 項";

  static String m123(reason) =>
      "服務啟動或停止失敗。原因：${reason}。怎麼辦：若原因提到連接埠被占用，關掉占用該連接埠的其他代理軟體，或到「更多 → 內核配置 → 一般」換一個連接埠再試；若原因提到配置，換一份能正常匯入的配置；仍失敗，請完全退出應用後重新開啟再試。";

  static String m124(count) => "多執行緒會並行 ${count} 條連線以跑滿頻寬";

  static String m125(provider) => "出站節點可能封鎖了 ${provider} 測速，可切換測速源或更換出站";

  static String m126(protocol, fallback) => "${protocol} 不可用，已回退到 ${fallback}";

  static String m127(count) => "${count} 條連線";

  static String m128(provider) => "切換到 ${provider}";

  static String m129(size) => "已釋放 ${size}";

  static String m130(error) => "无法确认设置已应用到当前配置：${error}";

  static String m131(error) => "Tailscale 设置未能生效：${error}";

  static String m132(name) =>
      "Exit active: internet traffic goes through ${name}; proxy routing is paused, LAN stays direct. Pick None to restore proxy routing";

  static String m133(name) => "出口已選擇 ${name}，待驗證：開啟任意網頁，確認真經出口後這裡會顯示「出口生效中」。";

  static String m134(name) => "留空自动（${name}），不用动。";

  static String m135(days) =>
      "本裝置金鑰 ${days} 天後到期，到期會掉線。請在管理後台關閉該裝置金鑰到期，或提前重新登入。";

  static String m136(detail) => "最近一次連線嘗試失敗：${detail}";

  static String m137(front) => "Tailscale 自身連線目前經：${front}";

  static String m138(error) => "Could not log out: ${error}";

  static String m139(suffix) => "MagicDNS 名稱後綴：.${suffix}";

  static String m140(count) => "Offline ${count}";

  static String m141(count) => "Online ${count}";

  static String m142(region, ms) => "Via DERP ${region} - ${ms} ms";

  static String m143(ms) => "Direct - ${ms} ms";

  static String m144(ms) => "Via peer relay - ${ms} ms";

  static String m145(ip) => "本機位址：${ip}";

  static String m146(count) => "${count} subnet routes";

  static String m147(reason) =>
      "更新下載失敗。原因：${reason}。怎麼辦：檢查網路後，在檢查更新裡重試；若一直失敗，改從 GitHub 發布頁下載安裝包。";

  static String m148(reason) =>
      "安裝程式未能啟動。原因：${reason}。怎麼辦：到應用程式快取目錄裡手動打開已下載的檔案，或從 GitHub 發布頁下載安裝包手動安裝。";

  static String m149(success, failed) => "更新完成：成功 ${success} 個，失敗 ${failed} 個";

  static String m150(changed, verified, failed) =>
      "更新完成：已更新 ${changed} 個，校驗為最新 ${verified} 個，失敗 ${failed} 個";

  static String m151(label) => "${label}必須為 URL";

  static String m152(count) => "${Intl.plural(count, other: '年')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("關於"),
    "accessControl": MessageLookupByLibrary.simpleMessage("分應用代理"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "只允許選取的應用進入 VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("設定應用存取黑白名單"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選取的應用將被排除在 VPN 之外",
    ),
    "accessGuideAppListBody": MessageLookupByLibrary.simpleMessage(
      "為了列出上一個頁面的應用程式清單，本應用程式宣告了 Android 的 QUERY_ALL_PACKAGES 權限，可以列舉這台裝置上已安裝的應用程式——只有名稱和套件名稱，沒有其他內容。沒有這項能力，依應用程式分流就無從做起：應用程式得先知道裝置上有哪些應用程式，你才能勾選；核心也需要把每條連線對應到發起它的應用程式。這份已安裝應用程式清單只在本機讀取和使用，只服務於這個功能，絕不上傳、不分享，也不寫進備份或日誌。",
    ),
    "accessGuideAppListTitle": MessageLookupByLibrary.simpleMessage(
      "為什麼本應用程式能看到你安裝了哪些應用程式",
    ),
    "accessGuideTitle": MessageLookupByLibrary.simpleMessage("依應用程式分流說明"),
    "accessGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "依應用程式分流讓你逐個應用程式決定：這個應用程式的流量走代理，還是直連。開啟「應用程式存取控制」，選一個模式——白名單（只有勾選的應用程式走 VPN 隧道）或黑名單（除勾選的應用程式外都走）——再勾選應用程式即可。沒有勾選的應用程式按模式的預設規則走。如果 VPN 已經在運行，改開關、模式或名單後要重連才真正生效——頁面會出現待生效提示，點一下即可重連。",
    ),
    "accessGuideWhatTitle": MessageLookupByLibrary.simpleMessage("什麼是依應用程式分流？"),
    "accessPendingReconnect": MessageLookupByLibrary.simpleMessage("改動需重連後生效"),
    "accessReconnectNow": MessageLookupByLibrary.simpleMessage("立即重連"),
    "account": MessageLookupByLibrary.simpleMessage("帳號"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "action_mode": MessageLookupByLibrary.simpleMessage("切換模式"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("系統代理"),
    "action_start": MessageLookupByLibrary.simpleMessage("啟動 / 停止"),
    "action_tun": MessageLookupByLibrary.simpleMessage("虛擬網卡"),
    "action_view": MessageLookupByLibrary.simpleMessage("顯示 / 隱藏"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("協程數"),
    "add": MessageLookupByLibrary.simpleMessage("新增"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("添加成員"),
    "addNode": MessageLookupByLibrary.simpleMessage("新增節點"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage("剪貼簿、QR 碼、檔案或手動新增"),
    "addProfile": MessageLookupByLibrary.simpleMessage("新增配置"),
    "addRegion": MessageLookupByLibrary.simpleMessage("新增地區"),
    "addRoute": MessageLookupByLibrary.simpleMessage("分流管理"),
    "addRule": MessageLookupByLibrary.simpleMessage("新增規則"),
    "addRuleFromConnection": MessageLookupByLibrary.simpleMessage("為這個目標加規則"),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("新增規則集"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("新增轉發"),
    "addUser": MessageLookupByLibrary.simpleMessage("新增用戶"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("附加到原始規則"),
    "address": MessageLookupByLibrary.simpleMessage("地址"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAV 伺服器位址"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "請輸入以 http:// 或 https:// 開頭的完整 WebDAV 位址。",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("管理員自啟動"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "使用管理員模式開機自動啟動",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("進階設定"),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "密文（-----BEGIN AGE ENCRYPTED FILE-----）",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "解密失敗。請檢查私鑰是否與這份資料相符、是否完整，然後重試。",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "加密失敗。請檢查每個接收方公鑰是否完整、有效，然後重試。",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage("檔案過大（上限 8 MB）"),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("產生新金鑰對"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage("請輸入內容或選擇檔案"),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 生成"),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "後量子混合金鑰，安全性更強，但公鑰較長，需要 age v1.3 及以上版本支援。",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "已生成 X25519 金鑰對，請妥善保存",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("金鑰類型"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage("內容不是 Age 加密格式"),
    "ageOutput": MessageLookupByLibrary.simpleMessage("結果"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("明文"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 私鑰"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "請先輸入正確的 Age 私鑰",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 公鑰"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "請至少填寫一個接收者公鑰",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage("接收者公鑰"),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "可填寫多個，每行一個 age1… 公鑰",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入有效的 Age 私鑰（必須以 AGE-SECRET-KEY- 開頭）",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage("Age 私鑰（可選）"),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("解密"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("加密"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("金鑰"),
    "ageTool": MessageLookupByLibrary.simpleMessage("Age 加解密"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "生成 Age 密鑰，把文本或配置加密後只發給指定的人，也能解密收到的內容",
    ),
    "ageToolDescShort": MessageLookupByLibrary.simpleMessage("生成密鑰加解密文本配置"),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "所有操作都在本機完成，私鑰不會被儲存或上傳。",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage("用於加密"),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage("使用目前設定的私鑰"),
    "ago": MessageLookupByLibrary.simpleMessage("前"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApps": MessageLookupByLibrary.simpleMessage("所有應用程式"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("已分配"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("允許繞過 VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("開啟後部分應用可繞過 VPN"),
    "allowDirectQuic": MessageLookupByLibrary.simpleMessage("放行直連QUIC"),
    "allowDirectQuicDesc": MessageLookupByLibrary.simpleMessage(
      "放行直連 QUIC，只攔代理 QUIC",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("區域網路代理"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("允許透過區域網路存取代理"),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage("目前應用程式已在白名單內"),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("標題按鈕"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "始終顯示右上角的標題欄按鈕",
    ),
    "analyzeLogPrompt": m0,
    "app": MessageLookupByLibrary.simpleMessage("應用"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("分應用代理"),
    "appAccessControlDesc": MessageLookupByLibrary.simpleMessage(
      "給每個應用單獨指定走代理還是直連",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("處理應用相關設定"),
    "appearancePreview": MessageLookupByLibrary.simpleMessage("外觀預覽"),
    "application": MessageLookupByLibrary.simpleMessage("應用程式"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("修改應用程式設定"),
    "applyManaged": MessageLookupByLibrary.simpleMessage("套用到託管設定"),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "所有託管模式下的設定將會同時生效",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("已授權"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("自動備份"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage("設定檔新增或修改後自動備份"),
    "autoBackupFailed": m1,
    "autoBackupNeedsPassword": MessageLookupByLibrary.simpleMessage(
      "自動備份已略過：請先設定備份密碼（未加密上傳已被阻止）",
    ),
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage("已自動備份到 WebDAV"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自動檢查更新"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage("應用啟動時自動檢查更新"),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("自動關閉連線"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "切換節點後自動關閉連線",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("開機啟動"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("跟隨系統自動啟動"),
    "autoLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "開機啟動設定未生效，已恢復為實際狀態",
    ),
    "autoLaunchStaleFailed": MessageLookupByLibrary.simpleMessage(
      "開機啟動工作仍指向舊路徑，未能自動修復；請在設定中重新開關一次開機啟動並允許授權",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("自動連線"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("應用打開後自動連線"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("自動滾動"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("自動設定系統 DNS"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("展開組吸頂"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "autoUpdateDesc": MessageLookupByLibrary.simpleMessage("按設定間隔自動更新訂閱"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔（分鐘）"),
    "autonomousActivateCustom": MessageLookupByLibrary.simpleMessage("切換到自訂"),
    "autonomousAddRule": MessageLookupByLibrary.simpleMessage("新增規則"),
    "autonomousBaseMode": MessageLookupByLibrary.simpleMessage("基礎模式"),
    "autonomousBundleLocked": MessageLookupByLibrary.simpleMessage(
      "合併設定檔的託管分流已烘焙，只能在此基礎上加自訂規則",
    ),
    "autonomousCategoryScope": MessageLookupByLibrary.simpleMessage("適用範圍"),
    "autonomousCategoryTools": MessageLookupByLibrary.simpleMessage("匯入與匯出"),
    "autonomousConditionDomain": MessageLookupByLibrary.simpleMessage("網域"),
    "autonomousConditionDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "網域關鍵字",
    ),
    "autonomousConditionDomainRegex": MessageLookupByLibrary.simpleMessage(
      "域名正規",
    ),
    "autonomousConditionDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "網域後綴",
    ),
    "autonomousConditionGeoip": MessageLookupByLibrary.simpleMessage(
      "國家地區（GEOIP）",
    ),
    "autonomousConditionGeosite": MessageLookupByLibrary.simpleMessage(
      "站點分類（GEOSITE）",
    ),
    "autonomousConditionIpCidr": MessageLookupByLibrary.simpleMessage(
      "IP 段（CIDR）",
    ),
    "autonomousConditionIpCidr6": MessageLookupByLibrary.simpleMessage(
      "IPv6 範圍 (CIDR)",
    ),
    "autonomousConditionNetwork": MessageLookupByLibrary.simpleMessage(
      "網路類型（tcp/udp）",
    ),
    "autonomousConditionPackage": MessageLookupByLibrary.simpleMessage(
      "應用套件名稱",
    ),
    "autonomousConditionPort": MessageLookupByLibrary.simpleMessage("連接埠"),
    "autonomousConditionProcess": MessageLookupByLibrary.simpleMessage("應用程序"),
    "autonomousConditionRuleSet": MessageLookupByLibrary.simpleMessage("規則集"),
    "autonomousCurrentEffective": MessageLookupByLibrary.simpleMessage("目前生效"),
    "autonomousCustom": MessageLookupByLibrary.simpleMessage("自訂分流"),
    "autonomousCustomDesc": MessageLookupByLibrary.simpleMessage(
      "你的規則優先，其餘按所選基礎模式",
    ),
    "autonomousDiversionAction": MessageLookupByLibrary.simpleMessage("走向"),
    "autonomousDiversionActionCurrent": MessageLookupByLibrary.simpleMessage(
      "目前選擇",
    ),
    "autonomousDiversionActionGroup": MessageLookupByLibrary.simpleMessage(
      "指定組",
    ),
    "autonomousDiversionActionProxy": MessageLookupByLibrary.simpleMessage(
      "走代理",
    ),
    "autonomousDiversionAddCondition": MessageLookupByLibrary.simpleMessage(
      "新增條件",
    ),
    "autonomousDiversionConditions": MessageLookupByLibrary.simpleMessage("條件"),
    "autonomousDiversionGroupAdd": MessageLookupByLibrary.simpleMessage(
      "新增分流組",
    ),
    "autonomousDiversionGroupEdit": MessageLookupByLibrary.simpleMessage(
      "編輯分流組",
    ),
    "autonomousDiversionGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "還沒有分流組。新增一個，即可把一類流量統一走向。",
    ),
    "autonomousDiversionGroupName": MessageLookupByLibrary.simpleMessage(
      "分流組名稱",
    ),
    "autonomousDiversionGroups": MessageLookupByLibrary.simpleMessage("分流組"),
    "autonomousDiversionGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "一組條件配一個走向，排在前面的先算。",
    ),
    "autonomousDiversionHidden": MessageLookupByLibrary.simpleMessage("在代理頁隱藏"),
    "autonomousDiversionInvalid": MessageLookupByLibrary.simpleMessage(
      "請填寫名稱、至少一個條件，並選好走向。",
    ),
    "autonomousDiversionLogic": MessageLookupByLibrary.simpleMessage("條件關係"),
    "autonomousDiversionLogicAnd": MessageLookupByLibrary.simpleMessage(
      "全部命中（AND）",
    ),
    "autonomousDiversionLogicOr": MessageLookupByLibrary.simpleMessage(
      "任一命中（OR）",
    ),
    "autonomousDiversionTargetGroup": MessageLookupByLibrary.simpleMessage(
      "指定組名稱",
    ),
    "autonomousDragToReorder": MessageLookupByLibrary.simpleMessage("拖動排序"),
    "autonomousDuplicateRule": MessageLookupByLibrary.simpleMessage("已有相同規則"),
    "autonomousEditRule": MessageLookupByLibrary.simpleMessage("編輯規則"),
    "autonomousExport": MessageLookupByLibrary.simpleMessage("匯出規則"),
    "autonomousExported": MessageLookupByLibrary.simpleMessage("已複製到剪貼簿"),
    "autonomousFollowGlobal": MessageLookupByLibrary.simpleMessage("跟隨全域"),
    "autonomousFollowGlobalDesc": m2,
    "autonomousFromGlobal": MessageLookupByLibrary.simpleMessage("來自全域預設"),
    "autonomousGenerateRule": MessageLookupByLibrary.simpleMessage("生成分流規則"),
    "autonomousGenerateRuleDesc": MessageLookupByLibrary.simpleMessage(
      "已按這條連線預填。確認內容、選好走向後儲存。",
    ),
    "autonomousGenerateRuleNoProfile": MessageLookupByLibrary.simpleMessage(
      "請先選擇一個設定，再從連線生成規則。",
    ),
    "autonomousGenerateRuleSaved": MessageLookupByLibrary.simpleMessage(
      "規則已加入本設定的自訂分流",
    ),
    "autonomousGlobal": MessageLookupByLibrary.simpleMessage("全域預設"),
    "autonomousGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "對所有未單獨設定的設定檔生效",
    ),
    "autonomousGuideGroupsBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：一個組同時匹配多個條件，統一走向。預設：預設組全關。怎麼操作：開啟預設組，或新增自己的組；順序即優先級。動了會怎樣：自訂模式下，組排在普通規則之前生效。常見問題：走向不存在的代理組無法承載流量。",
    ),
    "autonomousGuideGroupsTitle": MessageLookupByLibrary.simpleMessage(
      "分流組與預設組",
    ),
    "autonomousGuideInboundBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：決定哪些應用進入代理。預設：跟隨分應用設定。怎麼操作：Android 列套件名、桌面列程序名，選只許列出的進入或列出的不進入。動了會怎樣：不進入的應用在出站規則之前就直連。常見問題：名字寫錯只是永不命中。",
    ),
    "autonomousGuideInboundTitle": MessageLookupByLibrary.simpleMessage("入站分流"),
    "autonomousGuideManagedBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：啟用託管前，預覽列出將調整、無法核實、不動三類。\n預設：無法核實的一律不動。\n怎麼操作：看完三類再確認或取消——取消什麼都不改。\n動了會怎樣：國外直連改走代理；中國直連、手動選擇與節點不動。\n常見問題：合併設定檔的託管已烘焙，只能在其上加自訂規則。",
    ),
    "autonomousGuideManagedTitle": MessageLookupByLibrary.simpleMessage("託管預覽"),
    "autonomousGuideModesBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：原樣使用完全按訂閱原文運行；託管是中國直連、國外代理，啟用前先預覽確認；自訂是你的規則優先，底下墊原樣或託管。\n預設：原樣使用——你不選擇，就不改任何分流。\n怎麼操作：在本頁選模式；每個設定檔可跟隨全域，也可單獨設定。\n動了會怎樣：選擇只是你自己的一層，訂閱原文永不被改。\n常見問題：流量不對勁時，先看頁首的目前生效模式。",
    ),
    "autonomousGuideModesTitle": MessageLookupByLibrary.simpleMessage(
      "模式：原樣、託管、自訂",
    ),
    "autonomousGuidePackagesBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：可分享的規則包，帶可填參數。預設：裝了也不自動啟用。怎麼操作：匯入 YAML、先看預覽、填參數、再啟用。動了會怎樣：前置、後置或替換決定合併位置；替換與高風險包會再次確認。常見問題：匯出永不帶你的參數值。",
    ),
    "autonomousGuidePackagesTitle": MessageLookupByLibrary.simpleMessage("覆寫包"),
    "autonomousGuidePriorityBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：你的規則最優先（先本設定檔、後全域），其次所選模式，最後訂閱兜底。\n預設：設定檔未單獨設定時跟隨全域。\n怎麼操作：全域規則到全域頁改；設定檔頁裡唯讀顯示。\n動了會怎樣：規則只在自訂模式生效，其他模式下休眠、不刪除。\n常見問題：規則像沒生效，多半是休眠中，先看目前生效模式。",
    ),
    "autonomousGuidePriorityTitle": MessageLookupByLibrary.simpleMessage(
      "優先級與繼承",
    ),
    "autonomousGuideRulesBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：每條規則匹配一個對象（域名、IP、程序、連接埠等），走向 DIRECT、REJECT，或本設定檔真實存在的代理群組。\n預設：新規則預設指向本設定檔的主代理群組，找不到時為 DIRECT。\n怎麼操作：可新增、編輯、排序、開關；順序即優先級。\n動了會怎樣：啟用的規則排在訂閱規則之前。\n常見問題：走向不存在的群組無法承載流量，請從建議的群組裡選。",
    ),
    "autonomousGuideRulesTitle": MessageLookupByLibrary.simpleMessage(
      "你的規則與走向",
    ),
    "autonomousGuideSceneBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：Wi-Fi 名稱或行動網路狀態命中時，切組、連線或斷開。預設：關閉，未啟用場景前不讀取任何網路資訊。怎麼操作：新增場景，按提示授予 Wi-Fi 權限。動了會怎樣：首個命中場景生效；SSID 只留本機，日誌脫敏。常見問題：沒權限時明示讀不到，絕不猜測。",
    ),
    "autonomousGuideSceneTitle": MessageLookupByLibrary.simpleMessage(
      "SSID 場景",
    ),
    "autonomousGuideSubscriptionBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：全域、本設定或逐條關掉訂閱規則。預設：全部開啟。怎麼操作：用開關即可；訂閱原文永不被改。動了會怎樣：關掉的規則只是不執行。常見問題：關錯會讓流量走錯路，確定再關。",
    ),
    "autonomousGuideSubscriptionTitle": MessageLookupByLibrary.simpleMessage(
      "訂閱規則開關",
    ),
    "autonomousGuideTitle": MessageLookupByLibrary.simpleMessage("自主分流指引"),
    "autonomousGuideToolsBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：匯入先預覽——將匯入、重複、無法辨識各多少——確認才落盤。測一測只判定你的規則層，並明示未判定項。\n預設：未經確認，什麼都不寫。\n怎麼操作：匯出把規則複製為 JSON；每次變更都進紀錄。\n動了會怎樣：恢復原樣清除此處的規則並回到原樣使用。\n常見問題：恢復可在變更紀錄中復原。",
    ),
    "autonomousGuideToolsTitle": MessageLookupByLibrary.simpleMessage(
      "匯入、測一測、紀錄與恢復",
    ),
    "autonomousHistory": MessageLookupByLibrary.simpleMessage("變更紀錄"),
    "autonomousImport": MessageLookupByLibrary.simpleMessage("匯入規則"),
    "autonomousImportConfirm": MessageLookupByLibrary.simpleMessage("確認匯入"),
    "autonomousImportDuplicates": m3,
    "autonomousImportHint": MessageLookupByLibrary.simpleMessage(
      "貼上規則行、YAML 清單或匯出的 JSON",
    ),
    "autonomousImportPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "匯入預覽",
    ),
    "autonomousImportRejected": m4,
    "autonomousImportWillAdd": m5,
    "autonomousImported": m6,
    "autonomousInboundAndroidOnly": MessageLookupByLibrary.simpleMessage(
      "目前平台不支援分應用入站控制，該能力僅 Android 可用。",
    ),
    "autonomousInboundDesc": MessageLookupByLibrary.simpleMessage(
      "決定哪些應用能進入代理，在出站分流之前生效。",
    ),
    "autonomousInboundListHint": MessageLookupByLibrary.simpleMessage("每行一個"),
    "autonomousInboundMode": MessageLookupByLibrary.simpleMessage("哪些應用進入代理"),
    "autonomousInboundModeAccept": MessageLookupByLibrary.simpleMessage(
      "只有列出的進入",
    ),
    "autonomousInboundModeFollow": MessageLookupByLibrary.simpleMessage(
      "跟隨分應用設定",
    ),
    "autonomousInboundModeReject": MessageLookupByLibrary.simpleMessage(
      "列出的不進入",
    ),
    "autonomousInboundPackageDesc": MessageLookupByLibrary.simpleMessage(
      "Android 套件名稱，每行一個。",
    ),
    "autonomousInboundPerAppDesc": MessageLookupByLibrary.simpleMessage(
      "逐個應用選擇走代理還是直連（Android）。",
    ),
    "autonomousInboundProcessDesc": MessageLookupByLibrary.simpleMessage(
      "桌面端按程序名稱識別。列出的程序整體按此處理，這是桌面端的分應用等價方式。",
    ),
    "autonomousInboundSection": MessageLookupByLibrary.simpleMessage("入站分流"),
    "autonomousInheritedRules": MessageLookupByLibrary.simpleMessage(
      "繼承自全域（唯讀）",
    ),
    "autonomousInheritedRulesDesc": MessageLookupByLibrary.simpleMessage(
      "自訂模式下，全域規則在本設定檔規則之後生效；請到全域頁修改。",
    ),
    "autonomousLeakFound": m7,
    "autonomousLeakReminder": MessageLookupByLibrary.simpleMessage("直連提醒"),
    "autonomousLeakReminderDesc": MessageLookupByLibrary.simpleMessage(
      "發現國外流量可能直連時只提醒，不自動改",
    ),
    "autonomousLegacyManagedOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "託管分流使用的預設與走向。",
    ),
    "autonomousLegacyNoProfile": MessageLookupByLibrary.simpleMessage(
      "開啟某個設定的自主分流，即可編輯它的覆寫規則。",
    ),
    "autonomousLegacyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "舊的覆寫規則與託管選項現在收進自主分流統一進入，不再是三套並行系統。",
    ),
    "autonomousLegacyOverrideRulesDesc": MessageLookupByLibrary.simpleMessage(
      "編輯本設定的覆寫規則（原覆寫頁）。",
    ),
    "autonomousLegacyOverrideTitle": MessageLookupByLibrary.simpleMessage(
      "覆寫與託管選項",
    ),
    "autonomousManagedDesc": MessageLookupByLibrary.simpleMessage(
      "中國直連、國外代理，啟用前先預覽",
    ),
    "autonomousModeSection": MessageLookupByLibrary.simpleMessage("分流模式"),
    "autonomousMoreSettings": MessageLookupByLibrary.simpleMessage("更多分流設定"),
    "autonomousMoreSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "分流組、覆寫包、訂閱規則、場景與入站分應用。",
    ),
    "autonomousMoveDown": MessageLookupByLibrary.simpleMessage("下移"),
    "autonomousMoveUp": MessageLookupByLibrary.simpleMessage("上移"),
    "autonomousMyRules": MessageLookupByLibrary.simpleMessage("我的規則"),
    "autonomousNoGroupsHint": MessageLookupByLibrary.simpleMessage(
      "本設定檔暫未讀到代理群組；DIRECT 與 REJECT 仍可使用。",
    ),
    "autonomousNoRules": MessageLookupByLibrary.simpleMessage("還沒有你的規則"),
    "autonomousOriginal": MessageLookupByLibrary.simpleMessage("原樣使用"),
    "autonomousOriginalDesc": MessageLookupByLibrary.simpleMessage(
      "完全按原訂閱運行，不改任何分流",
    ),
    "autonomousOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "決定流量進來之後走向哪裡：模式、你的規則、訂閱規則與場景。",
    ),
    "autonomousOutboundSection": MessageLookupByLibrary.simpleMessage("出站分流"),
    "autonomousOverridePackages": MessageLookupByLibrary.simpleMessage("覆寫包"),
    "autonomousOverridePackagesDesc": MessageLookupByLibrary.simpleMessage(
      "一個包就是一組分流組，再加幾個要填的參數。",
    ),
    "autonomousPackageChanges": MessageLookupByLibrary.simpleMessage("將發生的變化"),
    "autonomousPackageEmpty": MessageLookupByLibrary.simpleMessage(
      "還沒有覆寫包。匯入一個即可開始。",
    ),
    "autonomousPackageExport": MessageLookupByLibrary.simpleMessage("匯出為 YAML"),
    "autonomousPackageGlobal": MessageLookupByLibrary.simpleMessage("所有設定都用"),
    "autonomousPackageGroupsCount": m8,
    "autonomousPackageHighRiskConfirm": MessageLookupByLibrary.simpleMessage(
      "這個包宣告了指令碼或 MITM 能力。本應用不會執行它的指令碼或 MITM，仍要啟用嗎？",
    ),
    "autonomousPackageImport": MessageLookupByLibrary.simpleMessage("匯入覆寫包"),
    "autonomousPackageImportHint": MessageLookupByLibrary.simpleMessage(
      "把覆寫包的 YAML 貼到這裡",
    ),
    "autonomousPackageInstall": MessageLookupByLibrary.simpleMessage("安裝並啟用"),
    "autonomousPackageInstallOnly": MessageLookupByLibrary.simpleMessage(
      "只安裝，不啟用",
    ),
    "autonomousPackageInstalled": MessageLookupByLibrary.simpleMessage(
      "覆寫包已安裝",
    ),
    "autonomousPackageInvalid": MessageLookupByLibrary.simpleMessage(
      "這段 YAML 讀不成覆寫包，請檢查名稱與分流組。",
    ),
    "autonomousPackageManagedPreset": MessageLookupByLibrary.simpleMessage(
      "託管分流預置包",
    ),
    "autonomousPackageMergeAppend": MessageLookupByLibrary.simpleMessage(
      "排在你的規則之後",
    ),
    "autonomousPackageMergePosition": MessageLookupByLibrary.simpleMessage(
      "生效位置",
    ),
    "autonomousPackageMergePrepend": MessageLookupByLibrary.simpleMessage(
      "排在你的規則之前",
    ),
    "autonomousPackageMergeReplace": MessageLookupByLibrary.simpleMessage(
      "取代訂閱規則",
    ),
    "autonomousPackageNoPermissions": MessageLookupByLibrary.simpleMessage("無"),
    "autonomousPackageParamMissing": MessageLookupByLibrary.simpleMessage(
      "請先填好必填參數。",
    ),
    "autonomousPackageParams": MessageLookupByLibrary.simpleMessage("參數"),
    "autonomousPackagePermissions": MessageLookupByLibrary.simpleMessage(
      "它需要的權限",
    ),
    "autonomousPackagePreview": MessageLookupByLibrary.simpleMessage("匯入預覽"),
    "autonomousPackagePreviewDesc": MessageLookupByLibrary.simpleMessage(
      "安裝之前，先看清會發生什麼。",
    ),
    "autonomousPackageProfile": MessageLookupByLibrary.simpleMessage("本設定使用"),
    "autonomousPackageReplaceConfirm": MessageLookupByLibrary.simpleMessage(
      "這個包會取代全部訂閱規則。確定啟用嗎？",
    ),
    "autonomousPackageRequired": MessageLookupByLibrary.simpleMessage("必填"),
    "autonomousPackageVersion": m9,
    "autonomousPerProfile": MessageLookupByLibrary.simpleMessage("本設定檔"),
    "autonomousPresetGroups": MessageLookupByLibrary.simpleMessage("預設組"),
    "autonomousPresetGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "每個預設單獨開關，互不影響。",
    ),
    "autonomousPreviewAdjust": MessageLookupByLibrary.simpleMessage(
      "將調整（國外直連改走代理）",
    ),
    "autonomousPreviewConfirm": MessageLookupByLibrary.simpleMessage("確認啟用託管"),
    "autonomousPreviewTitle": MessageLookupByLibrary.simpleMessage("啟用託管前預覽"),
    "autonomousPreviewUncertain": MessageLookupByLibrary.simpleMessage(
      "無法在此核實（仍可能被調整）",
    ),
    "autonomousPreviewUntouched": MessageLookupByLibrary.simpleMessage(
      "不動（中國直連、手動選擇、節點）",
    ),
    "autonomousPriority": MessageLookupByLibrary.simpleMessage(
      "優先級：你的規則 ＞ 所選模式 ＞ 兜底規則",
    ),
    "autonomousProbe": MessageLookupByLibrary.simpleMessage("測一測"),
    "autonomousProbeHint": MessageLookupByLibrary.simpleMessage(
      "輸入域名、IP、程序或連接埠，看命中哪條",
    ),
    "autonomousProbeLayerNote": MessageLookupByLibrary.simpleMessage(
      "此處只判定你的規則層；託管層與訂閱層未判定。",
    ),
    "autonomousProbeMatched": m10,
    "autonomousProbeNoMatch": MessageLookupByLibrary.simpleMessage(
      "未命中你的規則，按所選模式與原訂閱繼續",
    ),
    "autonomousProbeUndecidable": m11,
    "autonomousProbeUndecidedLayer": MessageLookupByLibrary.simpleMessage(
      "本層未判定（需核心資料）：",
    ),
    "autonomousQuestionGlobal": MessageLookupByLibrary.simpleMessage(
      "全域預設怎麼分流？",
    ),
    "autonomousQuestionProfile": MessageLookupByLibrary.simpleMessage(
      "本設定怎麼分流？",
    ),
    "autonomousRestoreOriginal": MessageLookupByLibrary.simpleMessage("恢復原樣"),
    "autonomousRestoreOriginalDesc": m12,
    "autonomousRouting": MessageLookupByLibrary.simpleMessage("自主分流"),
    "autonomousRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "你的訂閱，你做主。原樣使用不改分流；託管與自訂都由你主動選擇。",
    ),
    "autonomousRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "規則不完整或格式不對，請檢查",
    ),
    "autonomousRuleNote": MessageLookupByLibrary.simpleMessage("備註"),
    "autonomousRuleOptions": MessageLookupByLibrary.simpleMessage(
      "選項（如 no-resolve）",
    ),
    "autonomousRuleTarget": MessageLookupByLibrary.simpleMessage("走向"),
    "autonomousRuleType": MessageLookupByLibrary.simpleMessage("類型"),
    "autonomousRuleValue": MessageLookupByLibrary.simpleMessage("匹配內容"),
    "autonomousRulesDormant": MessageLookupByLibrary.simpleMessage(
      "這些規則目前休眠：只有自訂模式下才生效，不會被刪除。",
    ),
    "autonomousRulesNotApplied": m13,
    "autonomousSceneActionConnect": MessageLookupByLibrary.simpleMessage("連線"),
    "autonomousSceneActionDirect": MessageLookupByLibrary.simpleMessage("直連"),
    "autonomousSceneActionDisconnect": MessageLookupByLibrary.simpleMessage(
      "中斷連線",
    ),
    "autonomousSceneActionKeep": MessageLookupByLibrary.simpleMessage("保持目前分流"),
    "autonomousSceneActionProxy": MessageLookupByLibrary.simpleMessage("代理"),
    "autonomousSceneActionReject": MessageLookupByLibrary.simpleMessage("攔截"),
    "autonomousSceneActionSwitchGroup": MessageLookupByLibrary.simpleMessage(
      "切換一個分組",
    ),
    "autonomousSceneAdd": MessageLookupByLibrary.simpleMessage("新增場景"),
    "autonomousSceneCellular": MessageLookupByLibrary.simpleMessage("行動網路"),
    "autonomousSceneCellularAction": MessageLookupByLibrary.simpleMessage(
      "行動網路時",
    ),
    "autonomousSceneCurrentNetwork": MessageLookupByLibrary.simpleMessage(
      "目前網路",
    ),
    "autonomousSceneDesc": MessageLookupByLibrary.simpleMessage(
      "按目前 Wi-Fi 名稱或行動網路切換分流。",
    ),
    "autonomousSceneEdit": MessageLookupByLibrary.simpleMessage("編輯場景"),
    "autonomousSceneEmpty": MessageLookupByLibrary.simpleMessage(
      "還沒有場景。新增一個，即可按 Wi-Fi 名稱切換分流。",
    ),
    "autonomousSceneEnable": MessageLookupByLibrary.simpleMessage("啟用 SSID 場景"),
    "autonomousSceneEnableDesc": MessageLookupByLibrary.simpleMessage(
      "預設關閉。打開並新增場景之前，什麼都不會切換。",
    ),
    "autonomousSceneExcludeSsids": MessageLookupByLibrary.simpleMessage(
      "排除的 SSID",
    ),
    "autonomousSceneInvalid": MessageLookupByLibrary.simpleMessage(
      "請填寫場景名稱，並至少填一個 Wi-Fi 名稱。",
    ),
    "autonomousSceneName": MessageLookupByLibrary.simpleMessage("場景名稱"),
    "autonomousSceneOffline": MessageLookupByLibrary.simpleMessage("離線 / 未知"),
    "autonomousSceneOnCellular": MessageLookupByLibrary.simpleMessage(
      "行動網路時也符合",
    ),
    "autonomousScenePermission": MessageLookupByLibrary.simpleMessage(
      "讀取目前 Wi-Fi 名稱在許多系統上需要定位或 Wi-Fi 資訊權限。拒絕授權時，場景只是不切換。",
    ),
    "autonomousScenePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "讀不到 Wi-Fi 名稱（未授權或不可用）。Wi-Fi 場景不會切換；行動網路場景仍可用。",
    ),
    "autonomousScenePlatformNote": MessageLookupByLibrary.simpleMessage(
      "平台差異：Android 與 iOS 把 Wi-Fi 名稱放在定位權限之後；桌面系統可能根本不提供。讀不到名稱時，分流保持原樣。",
    ),
    "autonomousSceneRequestPermission": MessageLookupByLibrary.simpleMessage(
      "允許讀取 Wi-Fi 名稱",
    ),
    "autonomousSceneSsidHint": MessageLookupByLibrary.simpleMessage("每行一個名稱"),
    "autonomousSceneSsids": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 名稱（SSID）",
    ),
    "autonomousSceneTargetGroup": MessageLookupByLibrary.simpleMessage(
      "要切換的分組",
    ),
    "autonomousSceneTargetMember": MessageLookupByLibrary.simpleMessage(
      "要選取的成員（選填）",
    ),
    "autonomousSceneTitle": MessageLookupByLibrary.simpleMessage("SSID 場景"),
    "autonomousSceneWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi 網路"),
    "autonomousSceneWifiAction": MessageLookupByLibrary.simpleMessage(
      "命中 SSID 時",
    ),
    "autonomousSearchDesc": MessageLookupByLibrary.simpleMessage(
      "託管分流、自訂規則或原樣使用，由你決定",
    ),
    "autonomousSelectedEffectiveHint": MessageLookupByLibrary.simpleMessage(
      "選中即生效，不用再儲存。",
    ),
    "autonomousSubscriptionRuleDisabled": MessageLookupByLibrary.simpleMessage(
      "已被你停用",
    ),
    "autonomousSubscriptionRules": MessageLookupByLibrary.simpleMessage("訂閱規則"),
    "autonomousSubscriptionRulesCount": m14,
    "autonomousSubscriptionRulesDesc": MessageLookupByLibrary.simpleMessage(
      "訂閱自帶的規則，在這裡唯讀展示。可以整組開關，也可以逐條停用。",
    ),
    "autonomousSubscriptionRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "還沒有讀到本設定的訂閱規則。",
    ),
    "autonomousSubscriptionRulesEnable": MessageLookupByLibrary.simpleMessage(
      "本設定啟用訂閱規則",
    ),
    "autonomousSubscriptionRulesEnableDesc":
        MessageLookupByLibrary.simpleMessage("關閉後本設定跳過訂閱規則；你自己的規則仍然生效。"),
    "autonomousSubscriptionRulesErrorHint":
        MessageLookupByLibrary.simpleMessage("只有某條規則確實讓流量走錯時才單獨停用；不確定時保持啟用。"),
    "autonomousSubscriptionRulesGlobalDisable":
        MessageLookupByLibrary.simpleMessage("全域停用訂閱規則"),
    "autonomousSubscriptionRulesGlobalDisableDesc":
        MessageLookupByLibrary.simpleMessage("開啟後所有設定都跳過訂閱規則，不看各設定自己的開關。"),
    "autonomousSubscriptionRulesReadOnly": MessageLookupByLibrary.simpleMessage(
      "訂閱原文永不被改。停用只是本機一層，隨時可恢復。",
    ),
    "autonomousToolsCategory": MessageLookupByLibrary.simpleMessage("工具"),
    "autonomousToolsCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "測一測、變更記錄、匯入匯出規則。",
    ),
    "autonomousUndo": MessageLookupByLibrary.simpleMessage("復原到此之前"),
    "back": MessageLookupByLibrary.simpleMessage("返回"),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage("背景浮水印"),
    "backgroundWatermarkDesc": MessageLookupByLibrary.simpleMessage(
      "在每個站面頁右下角顯示守護者線稿浮水印。",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("備份"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("備份與還原"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "透過 WebDAV 或本地同步資料",
    ),
    "backupEnableAnyway": MessageLookupByLibrary.simpleMessage("仍要啟用"),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "已使用 AES-256 加密備份",
    ),
    "backupExportAnyway": MessageLookupByLibrary.simpleMessage("仍要匯出"),
    "backupPassword": MessageLookupByLibrary.simpleMessage("備份密碼"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256 加密，留空不加密",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "該備份已加密，請輸入密碼",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "至少 12 位；僅支援英文字母、數字和符號",
    ),
    "backupPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "備份密碼至少 12 位；留空則不加密。",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "備份密碼不正確。請核對密碼後重試；沒有建立備份時設定的密碼，這份備份無法還原。",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("備份成功"),
    "backupUnencryptedLocalWarning": MessageLookupByLibrary.simpleMessage(
      "未設定備份密碼，本次匯出的備份檔案將不加密。備份中包含你的訂閱位址與帳號憑據，任何能讀到該檔案的人都能讀到它們。若該檔案可能離開本機、或存放在不完全可信的位置，請取消並先設定備份密碼。",
    ),
    "backupUnencryptedTip": MessageLookupByLibrary.simpleMessage(
      "本次備份未加密（未設定備份口令）",
    ),
    "backupUnencryptedTitle": MessageLookupByLibrary.simpleMessage("未加密備份"),
    "backupUnencryptedWarning": MessageLookupByLibrary.simpleMessage(
      "未設定備份口令，本次備份將不加密傳送。備份中包含你的訂閱位址與帳號憑據，任何能讀到伺服器上該檔案的人都能讀到它們。若該儲存不完全可信，請取消並先設定備份口令。",
    ),
    "backupUploadAnyway": MessageLookupByLibrary.simpleMessage("仍要上傳"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("內核配置"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("全域修改內核配置"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("電池優化"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "請求 Android 電池最佳化白名單權限",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("綁定"),
    "blacklist": MessageLookupByLibrary.simpleMessage("黑名單"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("黑名單模式"),
    "blockComment": MessageLookupByLibrary.simpleMessage("註解"),
    "blockConnection": MessageLookupByLibrary.simpleMessage("阻斷連線"),
    "bpf2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "停止代理時 BPF 程序會被卸載；異常退出後由規則守護清掃。與其它 Root 模式一樣，核心自身流量按標記跳過。本模式與 VPN 模式不會同時運行。",
    ),
    "bpf2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的設備並已給本應用超級用戶授權，且內核開啟 eBPF（不支援時該模式在選擇器裡會置灰並寫明原因）。",
    ),
    "bpf2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "最精簡的接管路徑：掛在網卡上的 eBPF 程序把流量直接送進核心 SOCKS5 端口，沒有 TUN 設備、沒有 iptables 鏈。內核支援時，想開銷最低就選它。",
    ),
    "bpf2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在設定裡把運行模式選為 BPF2SOCKS（Root）。\n2. 回到首頁照常啟動代理；彈出超級用戶授權時允許。\n3. 要換模式，先停止代理，再選其它模式重新啟動。",
    ),
    "bpf2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "選項置灰：你的內核沒有開放 eBPF，改用 TPROXY 或 TUN（Root），這不是應用能修的。\n載入器啟動失敗：看應用日誌；個別廠商內核即使有 Root 也限制 BPF 載入。\n某個網卡的流量沒被接管：熱點網卡會動態出現消失，規則守護會在變化時重新掛載——若守護被關，去設定裡打開。",
    ),
    "builtIn": MessageLookupByLibrary.simpleMessage("內建"),
    "builtInManagedMode": MessageLookupByLibrary.simpleMessage("內建託管模式"),
    "builtInScript": MessageLookupByLibrary.simpleMessage("內建腳本"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("訂閱連結"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage("匯入為新訂閱並加入成員"),
    "bundleCheckFailed": MessageLookupByLibrary.simpleMessage("內置數據校驗失敗"),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("收起成員訂閱"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後配置列表中只顯示合併後的訂閱資訊，點按卡片右下角可展開或收起",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "內容相同的節點只保留一份，按成員順序優先",
    ),
    "bundleDroppedDesc": m15,
    "bundleExpand": MessageLookupByLibrary.simpleMessage("展開"),
    "bundleFailures": m16,
    "bundleMemberFailed": m17,
    "bundleMemberLimit": m18,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("成員配置"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "點按修改節點前綴，拖動調整順序",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage("請至少添加一個成員"),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage("待匯入"),
    "bundleProxies": m19,
    "bundleReportDesc": m20,
    "bundleSummary": m21,
    "bundleVerified": MessageLookupByLibrary.simpleMessage("資料包已驗證"),
    "bundledRuleSetsRestored": MessageLookupByLibrary.simpleMessage(
      "部分隨包規則檔案與簽名包內的已驗證副本不一致（檔案內容與包內副本不同，可能是檔案損壞或被竄改），已從隨包副本復原，未經驗證的副本未被使用。無需任何操作：此保護自動生效。若反覆出現，請從官方發佈重新安裝應用。",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除網域"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage("僅在系統代理啟用時生效"),
    "bypassDomainEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "暫無排除網域，匹配的主機將走系統代理。點下方恢復內建預設，或點 + 自行新增。",
    ),
    "bypassDomainGuideBody": MessageLookupByLibrary.simpleMessage(
      "列在這裡的主機不走系統代理、直接連線，僅在系統代理啟用時生效。內建預設包含 localhost 與區域網路網段，保證本地服務可用。可用 * 通配，如 *.example.com。主動清空會被尊重、不會自動塞回；需要時點「恢復預設」找回內建列表。",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage("繞過私有網路"),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "自動繞過私有網路 IP 位址",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("快取演算法"),
    "cacheAlgorithmArcDesc": MessageLookupByLibrary.simpleMessage(
      "自適應快取，兼顧最近使用與高頻條目。",
    ),
    "cacheAlgorithmLruDesc": MessageLookupByLibrary.simpleMessage(
      "先淘汰最久未使用的條目。",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("快取已損壞，是否清空？"),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "相機權限未開啟。請到系統設定裡允許本應用程式使用相機，然後重新掃碼。",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "掃描二維碼需要相機權限，請在設定中授予相機權限。",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage("取消過濾系統應用程式"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("取消全選"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("全部"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("國內直連"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("加密貨幣"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("開發者"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("遊戲中心"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("社群平台"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("串流媒體"),
    "chainAddExit": MessageLookupByLibrary.simpleMessage("添加出口"),
    "chainAttention": MessageLookupByLibrary.simpleMessage("链式设置未就绪"),
    "chainBadge": MessageLookupByLibrary.simpleMessage("鏈式"),
    "chainChooseOtherProfile": MessageLookupByLibrary.simpleMessage("请选择其它配置"),
    "chainChooseTarget": MessageLookupByLibrary.simpleMessage("选择节点或策略组"),
    "chainCoreInternal": MessageLookupByLibrary.simpleMessage("核心內部"),
    "chainDiagnosis": MessageLookupByLibrary.simpleMessage("鏈路診斷"),
    "chainEnable": MessageLookupByLibrary.simpleMessage("启用"),
    "chainEnableDesc": MessageLookupByLibrary.simpleMessage("入口到出口的真鏈式代理"),
    "chainEntry": MessageLookupByLibrary.simpleMessage("入口"),
    "chainExit": MessageLookupByLibrary.simpleMessage("出口"),
    "chainExitProfile": MessageLookupByLibrary.simpleMessage("出口配置"),
    "chainExitScriptHint": MessageLookupByLibrary.simpleMessage("出口配置請不要啟用腳本。"),
    "chainForm": MessageLookupByLibrary.simpleMessage("鏈式形態"),
    "chainFormDirect": MessageLookupByLibrary.simpleMessage("直達（入口 → 出口）"),
    "chainFormUnsupported": MessageLookupByLibrary.simpleMessage(
      "不支援（Cloudflare自建類前置 → WireGuard/IPv6落地）",
    ),
    "chainFormWarpRelay": MessageLookupByLibrary.simpleMessage(
      "翻譯中轉（入口 → WARP中轉 → 出口）",
    ),
    "chainIssueIncomplete": MessageLookupByLibrary.simpleMessage(
      "请先选择入口和出口，再启用链式代理。",
    ),
    "chainIssueOtherProfile": MessageLookupByLibrary.simpleMessage(
      "出口必须来自当前配置以外的另一份配置，请重新选择。",
    ),
    "chainIssueSameNode": MessageLookupByLibrary.simpleMessage(
      "入口和出口不能是同一个节点或策略组。",
    ),
    "chainIssueUnavailable": MessageLookupByLibrary.simpleMessage(
      "所选节点、策略组或配置已不可用，请重新选择。",
    ),
    "chainLivePaths": MessageLookupByLibrary.simpleMessage("當前實際路徑"),
    "chainLocalDevice": MessageLookupByLibrary.simpleMessage("本機"),
    "chainNoActive": MessageLookupByLibrary.simpleMessage("暫無活動連接"),
    "chainNoEntry": MessageLookupByLibrary.simpleMessage("当前配置没有可选项"),
    "chainNoEntryDesc": MessageLookupByLibrary.simpleMessage("当前配置没有可用节点或策略组。"),
    "chainNoExitChoices": MessageLookupByLibrary.simpleMessage("出口配置没有可选项"),
    "chainNoExitChoicesDesc": MessageLookupByLibrary.simpleMessage(
      "所选配置中没有可用节点或策略组。",
    ),
    "chainNoExits": MessageLookupByLibrary.simpleMessage("这份配置没有可选出口。"),
    "chainNoOtherProfiles": MessageLookupByLibrary.simpleMessage("没有其它配置"),
    "chainNoOtherProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "出口須來自其它配置",
    ),
    "chainNoRecent": MessageLookupByLibrary.simpleMessage("暫無記錄"),
    "chainNotInProfile": MessageLookupByLibrary.simpleMessage("当前配置中已不存在"),
    "chainNotInSelectedProfile": MessageLookupByLibrary.simpleMessage(
      "所选配置中已不存在",
    ),
    "chainPath": MessageLookupByLibrary.simpleMessage("鏈路"),
    "chainPathUnknown": MessageLookupByLibrary.simpleMessage("路徑未知"),
    "chainPublicNat64": MessageLookupByLibrary.simpleMessage(
      "IPv4 經公共 NAT64 閘道",
    ),
    "chainPublicNat64Desc": MessageLookupByLibrary.simpleMessage(
      "預設關閉。純 IPv6 鏈式出口沒有自帶 NAT64 時，開啟後 IPv4 目的地會經第三方公共 NAT64 閘道（nat64.net 等）翻譯，仍全程走鏈式出口；閘道能看到目的地 IPv4 位址與出口 IPv6 位址，可能留日誌。介意就保持關閉，此時 IPv4 目的地無法存取。",
    ),
    "chainRecentRecords": MessageLookupByLibrary.simpleMessage("最近記錄"),
    "chainSettingsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "儲存的鏈式設定無法讀取（儲存資料可能已損壞），鏈式落地目前未生效。怎麼辦：到鏈式設定重新選擇入口和出口，或清除鏈式設定後重試。",
    ),
    "chainStaleEntry": MessageLookupByLibrary.simpleMessage(
      "鏈式入口所選的分組或節點已不在目前配置中。請到鏈式設定重新選擇入口。",
    ),
    "chainStaleExitProfile": MessageLookupByLibrary.simpleMessage(
      "鏈式出口所選的配置已不存在。請到鏈式設定重新選擇出口配置。",
    ),
    "chainStaleExitSameProfile": MessageLookupByLibrary.simpleMessage(
      "鏈式出口必須從其它配置中選擇。請到鏈式設定重新選擇出口。",
    ),
    "chainStaleExitTarget": MessageLookupByLibrary.simpleMessage(
      "鏈式出口所選的分組或節點已不在出口配置中。請到鏈式設定重新選擇出口。",
    ),
    "chainTarget": MessageLookupByLibrary.simpleMessage("目標"),
    "chainTargetGroup": MessageLookupByLibrary.simpleMessage("策略组"),
    "chainTargetProxy": MessageLookupByLibrary.simpleMessage("节点"),
    "chainTitle": MessageLookupByLibrary.simpleMessage("链式代理"),
    "chainUpdatedAt": m22,
    "chainUserTraffic": MessageLookupByLibrary.simpleMessage("用戶流量"),
    "chainWarnCfEntryWgUnsupported": MessageLookupByLibrary.simpleMessage(
      "不支援：Cloudflare 自建類前置 + WireGuard/IPv6 落地。CF 入口不轉發 UDP，握手過不去，已回落直達、可能不通。請換機場/原生 UDP 入口作前置，或 CF 前置配 TCP 落地。",
    ),
    "chainWarnEntryTcpOnly": MessageLookupByLibrary.simpleMessage(
      "入口為 TCP 傳輸、出口需 UDP，已自動啟用 WARP 中轉。若入口是 Cloudflare 自建類，則與 WireGuard/IPv6 落地組合不支援（CF 入口不轉發 UDP）；請換機場/原生 UDP 入口，或 CF 前置配 TCP 落地。",
    ),
    "chainWarnIpv6OnlyOff": MessageLookupByLibrary.simpleMessage(
      "這個組合現在用不了：出口是純 IPv6 隧道，但全域 IPv6 開關關著，它的伺服器位址都解析不出來。請先在設定裡開啟 IPv6。開啟後 IPv6 流量走出口，IPv4 流量經出口側 NAT64 翻譯、全程走鏈式出口；出口網路沒有 NAT64 時 IPv4 目的地將無法存取。",
    ),
    "chainWarnWarpRelayFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 中轉註冊失敗，已回落直達、可能不通。若入口是 Cloudflare 自建類，則與 WireGuard/IPv6 落地組合不支援（CF 入口不轉發 UDP）。請換機場/原生 UDP 入口，或 CF 前置配 TCP 落地；點此可手動重試，不會自動周期重試。",
    ),
    "chainWarnWgNoUdp": MessageLookupByLibrary.simpleMessage(
      "這個組合用不了：出口是 WireGuard，需要入口轉發 UDP，但所選入口是純 TCP（如 Reality、AnyTLS 或 ws/xhttp 傳輸）。請換支援 UDP 的入口（Hysteria2、TUIC 或開啟了 UDP 的節點）。",
    ),
    "chainWarnWgUdpUnknown": MessageLookupByLibrary.simpleMessage(
      "注意：出口是 WireGuard，需要入口轉發 UDP。所選入口是否支援 UDP 從設定裡看不出來；若出口逾時，請換 Hysteria2/TUIC 入口或開啟了 UDP 的節點。",
    ),
    "chainWarpRelayRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 中轉註冊失敗，已回落直達、可能不通；若入口是 Cloudflare 自建類，該組合不支援",
    ),
    "changeRoutingModeDesc": MessageLookupByLibrary.simpleMessage(
      "全域或直連模式會暫停系統顯式的直連例外（中國直連、區域網路直連）。攔截類選項（防隱私、阻斷 WebRTC、廣告攔截）在新模式下繼續生效。選項會保留，切回規則模式時例外恢復。",
    ),
    "changeRoutingModeTitle": MessageLookupByLibrary.simpleMessage("切換模式？"),
    "chasingDots": MessageLookupByLibrary.simpleMessage("雙星追逐"),
    "checkError": MessageLookupByLibrary.simpleMessage("檢測失敗"),
    "checkFailed": MessageLookupByLibrary.simpleMessage(
      "檢測未能完成。網路或目前出口可能無法使用；請稍等片刻後重試。",
    ),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage("請先新增配置"),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("檢查更新"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("目前的應用程式已經是最新版了"),
    "checkUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "檢查更新失敗，請檢查網絡後重試。",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage("請檢查 URL 是否正確"),
    "checkedAgo": m23,
    "checking": MessageLookupByLibrary.simpleMessage("檢測中..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage("選擇節點或代理群組"),
    "circle": MessageLookupByLibrary.simpleMessage("圓環流轉"),
    "clear": MessageLookupByLibrary.simpleMessage("清空"),
    "clearCache": MessageLookupByLibrary.simpleMessage("清理快取"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "是否需要清理 FakeIP & DNS 快取？",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("清理快取"),
    "clearData": MessageLookupByLibrary.simpleMessage("清除應用設定"),
    "clearDataDone": MessageLookupByLibrary.simpleMessage("已清除應用設定（訂閱檔案保留）"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "此操作將把所有應用設定重置為預設值，訂閱、腳本和節點會保留。確定要繼續嗎？",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("危險操作"),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("清除歷史"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "刪除本機全部測速歷史記錄？此操作不可復原。",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("清除篩選"),
    "clipboard": MessageLookupByLibrary.simpleMessage("剪貼簿"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage("自動獲取剪貼簿訂閱連結"),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("匯出剪貼簿"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("剪貼簿匯入"),
    "clipboardReadFailed": MessageLookupByLibrary.simpleMessage(
      "讀取剪貼簿失敗。展開下方原始資訊可查看或複製。",
    ),
    "close": MessageLookupByLibrary.simpleMessage("關閉"),
    "closeAll": MessageLookupByLibrary.simpleMessage("關閉全部"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage("Cloudflare 的服務條款"),
    "coexistAttention": MessageLookupByLibrary.simpleMessage("需留意"),
    "coexistExitDns": MessageLookupByLibrary.simpleMessage("出口 DNS"),
    "coexistExitDnsDesc": MessageLookupByLibrary.simpleMessage(
      "選了出口節點後，網域名稱解析跟隨出口，解析結果與流量出口一致。",
    ),
    "coexistMagicDnsDesc": MessageLookupByLibrary.simpleMessage("裝置名經組網解析器解析。"),
    "coexistOff": MessageLookupByLibrary.simpleMessage("關 / 不適用"),
    "coexistOk": MessageLookupByLibrary.simpleMessage("已生效"),
    "coexistPacBypass": MessageLookupByLibrary.simpleMessage("系統代理繞過"),
    "coexistPacBypassDesc": MessageLookupByLibrary.simpleMessage(
      "組網開啟時，組網網域（*.ts.net）與網段（100.64.0.0/10、fd7a:115c:a1e0::/48）會自動補進系統代理繞過名單；你自己的名單保留，關閉後原樣恢復。",
    ),
    "coexistTailnetRoute": MessageLookupByLibrary.simpleMessage("組網路由"),
    "coexistTailnetRouteDesc": MessageLookupByLibrary.simpleMessage(
      "組網地址走內建組網入口，不走代理節點。",
    ),
    "coexistTunExclude": MessageLookupByLibrary.simpleMessage("TUN 接管"),
    "coexistTunExcludeDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 開時組網網段被接管並路由到組網入口；TUN 關時其它應用可能夠不到組網地址。",
    ),
    "coexistenceTitle": MessageLookupByLibrary.simpleMessage("共存仲裁"),
    "collapse": MessageLookupByLibrary.simpleMessage("收起"),
    "color": MessageLookupByLibrary.simpleMessage("顏色"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("配色方案"),
    "columns": MessageLookupByLibrary.simpleMessage("列數"),
    "compatible": MessageLookupByLibrary.simpleMessage("相容模式"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "開啟將失去部分應用能力，獲得全量的 Clash 支援",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("並發限制"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage("延遲測試的最大並發數量"),
    "configProtectionFailed": MessageLookupByLibrary.simpleMessage(
      "憑據加密失敗，本次設定未儲存。此前已儲存的設定保持不變。請確認系統安全儲存（鑰匙圈）可用後重試。",
    ),
    "configRollbackNotice": MessageLookupByLibrary.simpleMessage(
      "新設定未能生效，已保留上一份可用設定",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("確定"),
    "congestionController": MessageLookupByLibrary.simpleMessage("擁塞控制"),
    "connection": MessageLookupByLibrary.simpleMessage("活躍連線"),
    "connectionCloseFailed": MessageLookupByLibrary.simpleMessage("關閉連接失敗，請重試"),
    "connections": MessageLookupByLibrary.simpleMessage("連線"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("活動"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("已關閉"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("查看活動和已關閉的連線"),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("連接排序"),
    "connectionsSortDefaultDesc": MessageLookupByLibrary.simpleMessage(
      "按建立時間，新連接在前。",
    ),
    "connectionsSortRealTimeSpeedDesc": MessageLookupByLibrary.simpleMessage(
      "按目前即時速度從高到低。",
    ),
    "connectionsSortTotalTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "按累計流量從高到低。",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("連通性："),
    "connectivityAllReachable": MessageLookupByLibrary.simpleMessage("全部可達"),
    "connectivityDomesticTargets": MessageLookupByLibrary.simpleMessage("國內檢測"),
    "connectivityExitTargets": MessageLookupByLibrary.simpleMessage("出口檢測"),
    "connectivityFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "無法連接：請檢查網絡與代理狀態，確認核心正在運行後重試",
    ),
    "connectivityNoneReachable": MessageLookupByLibrary.simpleMessage("全部不可達"),
    "connectivityNotTested": MessageLookupByLibrary.simpleMessage("尚未測試"),
    "connectivityPartiallyReachable": MessageLookupByLibrary.simpleMessage(
      "部分可達",
    ),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("連通檢測"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "檢測目前節點線路是否正常",
    ),
    "connectivityTesting": MessageLookupByLibrary.simpleMessage("測試中…"),
    "connectivityTimeoutRemedy": MessageLookupByLibrary.simpleMessage(
      "連接超時：請檢查當前出口節點是否可用，或切換節點後重試",
    ),
    "connectivityUnreachable": MessageLookupByLibrary.simpleMessage("不可達"),
    "contactMe": MessageLookupByLibrary.simpleMessage("聯絡我"),
    "content": MessageLookupByLibrary.simpleMessage("內容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("內容主題"),
    "continent": MessageLookupByLibrary.simpleMessage("大洲"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("控制密碼"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API 的存取密碼",
    ),
    "converterConverting": MessageLookupByLibrary.simpleMessage("轉換中…"),
    "converterDesc": MessageLookupByLibrary.simpleMessage(
      "在本機把訂閱直接轉成可用的設定——不用帳號、不用令牌、中間沒有任何伺服器。",
    ),
    "converterDescShort": MessageLookupByLibrary.simpleMessage("在本機轉換訂閱"),
    "converterErrFetchFailed": MessageLookupByLibrary.simpleMessage(
      "訂閱地址打不開。請檢查網路連線和訂閱地址後重試。",
    ),
    "converterErrNoNodes": MessageLookupByLibrary.simpleMessage(
      "沒有找到可用節點。請確認來源是有效的訂閱、連結完整無缺。",
    ),
    "converterErrSourcesRequired": MessageLookupByLibrary.simpleMessage(
      "至少填寫一個來源訂閱連結。",
    ),
    "converterErrTooBig": MessageLookupByLibrary.simpleMessage(
      "訂閱內容太大，無法在本機轉換（上限：單一來源 32MB、合計 64MB）。請減少來源後重試。",
    ),
    "converterErrTooManyNodes": MessageLookupByLibrary.simpleMessage(
      "節點數量太多（超過 20000 個）。請拆分來源後分開轉換。",
    ),
    "converterErrUnrecognized": MessageLookupByLibrary.simpleMessage(
      "無法識別這份內容的格式。請貼上訂閱連結、Clash 或 sing-box 訂閱文件，或節點連結。",
    ),
    "converterExpireLabel": MessageLookupByLibrary.simpleMessage("到期日期（可選）"),
    "converterGuideChainBody": MessageLookupByLibrary.simpleMessage(
      "早先的轉換方案是在伺服器上拼鏈式設定（入口訂閱 → 出口訂閱）。在這個應用裡，鏈式是原生功能：把訂閱正常匯入，再到應用的鏈式設定裡選落地組、入口和出口，由核心直接生效。轉換出的訂閱和任何普通訂閱一樣，都能參與鏈式。",
    ),
    "converterGuideChainTitle": MessageLookupByLibrary.simpleMessage("關於鏈式"),
    "converterGuideDataBody": MessageLookupByLibrary.simpleMessage(
      "一切都在本機發生。你貼上的來源、其中的節點、轉換出的設定都不會離開裝置，只有一件事例外：拉取你自己的訂閱地址——這和任何一次訂閱更新發出的請求沒有區別。不涉及帳號、令牌或任何第三方服務，你的訂閱資訊不會發給開發者。匯入的訂閱會把來源保存在本機，以便更新時本地重新轉換；刪掉訂閱，來源也隨之刪除。",
    ),
    "converterGuideDataTitle": MessageLookupByLibrary.simpleMessage("隱私與你的資料"),
    "converterGuideErrorsBody": MessageLookupByLibrary.simpleMessage(
      "沒有可用節點：所有來源都沒能產出節點——連結可能不完整、訂閱為空或已過期，或者格式不在支援範圍內。可以先在瀏覽器裡打開來源連結，確認它能正常應答。\n訂閱地址打不開：裝置根本拉不到訂閱。檢查網路（應用走的是和訂閱下載同一條受保護的通道）和地址本身。\n某個來源返回錯誤頁時，轉換器會換幾種用戶端身分多試幾次，最後跳過它；只要有一個來源產出節點，轉換就用這些節點完成。\n轉換出的設定被應用拒絕：請向來源提供方回報——轉換器只產出標準佈局的設定，被拒絕通常意味著來源本身格式有問題。",
    ),
    "converterGuideErrorsTitle": MessageLookupByLibrary.simpleMessage("出錯了怎麼辦"),
    "converterGuideImportBody": MessageLookupByLibrary.simpleMessage(
      "填入來源——訂閱連結或單個節點連結，一行一個（也可以用 | 分隔）。多個來源會合併成一份設定。也可以點「選已有訂閱」，從應用裡已有的訂閱開始。願意的話起個名字，然後點「轉換並匯入」。支援的輸入：訂閱地址（Clash YAML、sing-box JSON、base64 清單、proxy-providers 文件都會自動識別），以及直接的節點連結（Shadowsocks、VMess、VLESS、Trojan、Hysteria2、TUIC、AnyTLS 和 HTTP(S) 代理端點）。轉換出的設定是標準佈局：地區組自動選擇、服務分組、規則集，預設代理以自動選擇打頭。",
    ),
    "converterGuideImportTitle": MessageLookupByLibrary.simpleMessage("轉換與匯入"),
    "converterGuideRemovedBody": MessageLookupByLibrary.simpleMessage(
      "早期版本可以把轉換器一鍵部署到你自己的 Cloudflare 帳號，該功能現已下線：轉換全部在本機完成——不需要帳號、不需要令牌，除了拉取你自己的訂閱之外不向任何地方傳送資料。如果你在早期版本部署過轉換器，它仍在你自己的 Cloudflare 帳號裡運行，本應用不再與它連接。你可以繼續在其他應用裡使用它的地址，也可以在 Cloudflare 控制台刪除它：Workers & Pages → subscription-chain-converter → 設定 → 刪除。本地轉換沒有任何變化。",
    ),
    "converterGuideRemovedTitle": MessageLookupByLibrary.simpleMessage(
      "雲端部署（已下線）",
    ),
    "converterGuideTitle": MessageLookupByLibrary.simpleMessage("訂閱轉換指引"),
    "converterGuideUsageBody": MessageLookupByLibrary.simpleMessage(
      "來源訂閱自帶用量時，轉換器會把所有來源的用量加總（到期取最早的一個），顯示在匯入的訂閱上。三個可選項只是給沒報用量的來源兜底：流量總量（純數字按 GB 算，也可寫 1.5TB、500GB 這類帶單位的值）、已用流量、到期日期（YYYY-MM-DD，按北京時間當天結束算）。來源有用量就留空不用填。",
    ),
    "converterGuideUsageTitle": MessageLookupByLibrary.simpleMessage("流量與到期"),
    "converterGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "有些訂閱要先轉換，這個應用才能用：格式各不相同、節點需要分組、流量和到期資訊也要帶過來。這個轉換器完全在本機執行——和獨立轉換服務做的是同一套轉換，只是搬到了本地。不用註冊帳號、不用貼上令牌、中間沒有任何伺服器：貼上訂閱連結（或選一個已有的訂閱），點轉換，結果就作為一個普通訂閱匯入。之後更新這個訂閱時，會在本機重新轉換一遍，新節點帶著同樣的分組和規則回來。",
    ),
    "converterGuideWhatTitle": MessageLookupByLibrary.simpleMessage("這是什麼"),
    "converterImport": MessageLookupByLibrary.simpleMessage("轉換匯入"),
    "converterImportButton": MessageLookupByLibrary.simpleMessage("轉換並匯入"),
    "converterImportDesc": MessageLookupByLibrary.simpleMessage("在本機轉換訂閱並匯入"),
    "converterImportDone": MessageLookupByLibrary.simpleMessage("已轉換並匯入為訂閱。"),
    "converterLocalNote": MessageLookupByLibrary.simpleMessage(
      "轉換全程在本機完成，來源不會上傳到任何地方；唯一的網路請求是拉取你自己的訂閱地址。",
    ),
    "converterNameLabel": MessageLookupByLibrary.simpleMessage("訂閱名稱（可選）"),
    "converterPickExisting": MessageLookupByLibrary.simpleMessage("選已有訂閱"),
    "converterPreviewDroppedLabel": MessageLookupByLibrary.simpleMessage(
      "已丟棄的無效節點",
    ),
    "converterPreviewFailClosedDialerLabel":
        MessageLookupByLibrary.simpleMessage("已阻斷的鏈式節點（入口缺失）"),
    "converterPreviewGroupsLabel": MessageLookupByLibrary.simpleMessage("代理組"),
    "converterPreviewNodesLabel": MessageLookupByLibrary.simpleMessage("節點數"),
    "converterPreviewTitle": MessageLookupByLibrary.simpleMessage("轉換結果"),
    "converterReadinessDanglingMember": MessageLookupByLibrary.simpleMessage(
      "分組引用了不存在的成員",
    ),
    "converterReadinessDanglingProvider": MessageLookupByLibrary.simpleMessage(
      "規則引用了不存在的規則集",
    ),
    "converterReadinessDanglingTarget": MessageLookupByLibrary.simpleMessage(
      "規則指向不存在的分組",
    ),
    "converterReadinessDuplicate": MessageLookupByLibrary.simpleMessage("節點重名"),
    "converterReadinessEmptyGroup": MessageLookupByLibrary.simpleMessage(
      "有空分組",
    ),
    "converterReadinessIssues": MessageLookupByLibrary.simpleMessage(
      "就緒自檢發現問題：",
    ),
    "converterReadinessMissingMatch": MessageLookupByLibrary.simpleMessage(
      "缺少 MATCH 兜底規則",
    ),
    "converterReadinessNoProxies": MessageLookupByLibrary.simpleMessage(
      "沒有可用節點",
    ),
    "converterReadinessOk": MessageLookupByLibrary.simpleMessage(
      "就緒自檢：通過，節點、分組與規則引用完整。",
    ),
    "converterSourcesHint": MessageLookupByLibrary.simpleMessage(
      "訂閱連結或節點連結，一行一個，也可以用 | 分隔；多個來源會合併成一份設定",
    ),
    "converterSourcesLabel": MessageLookupByLibrary.simpleMessage("來源訂閱連結"),
    "converterTitle": MessageLookupByLibrary.simpleMessage("訂閱轉換"),
    "converterTrafficLabel": MessageLookupByLibrary.simpleMessage("流量總量（可選）"),
    "converterUsageHint": MessageLookupByLibrary.simpleMessage(
      "只在來源沒有自帶用量時生效——例如總量 1.5TB、已用 200GB、到期 2027-01-01。",
    ),
    "converterUsedLabel": MessageLookupByLibrary.simpleMessage("已用流量（可選）"),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage("已複製包名"),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage("已複製到剪貼簿"),
    "copy": MessageLookupByLibrary.simpleMessage("複製"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("複製環境變數"),
    "copyLink": MessageLookupByLibrary.simpleMessage("複製連結"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("複製成功"),
    "core": MessageLookupByLibrary.simpleMessage("內核"),
    "coreAuthorizeFailed": MessageLookupByLibrary.simpleMessage(
      "未能完成核心授權。展開下方原始資訊可查看手動處理命令。",
    ),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "核心授權未生效：執行中的核心缺少 CAP_NET_ADMIN，TUN 可能無法運作",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("已連線"),
    "coreErrorUnknown": MessageLookupByLibrary.simpleMessage(
      "核心報告了一個錯誤，原因未能識別。展開下方原始資訊可查看或複製。",
    ),
    "coreInfo": MessageLookupByLibrary.simpleMessage("內核資訊"),
    "coreLostRestarting": MessageLookupByLibrary.simpleMessage(
      "代理核心意外停止，正在自動重新啟動。重新啟動完成前流量不受代理保護。",
    ),
    "coreLostStopped": MessageLookupByLibrary.simpleMessage(
      "代理核心已停止，自動重新啟動未能執行，目前流量不受代理保護。請手動重新啟動核心或應用程式。",
    ),
    "coreMasqueTunnelClosed": MessageLookupByLibrary.simpleMessage(
      "連線失敗：MASQUE（WARP）隧道連線已斷開，資料未能送出。請稍後重試；若反覆出現，請換一個入口或出口節點。",
    ),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "核心所在檔案系統以 nosuid 掛載，檔案能力與 setuid 均無法生效",
    ),
    "coreNodeConnectCanceled": MessageLookupByLibrary.simpleMessage(
      "連線失敗：這次連線嘗試被取消。請稍後重試；若反覆出現，請換一個入口或出口節點。",
    ),
    "coreNodeConnectFailed": MessageLookupByLibrary.simpleMessage(
      "連線失敗：無法連上伺服器。請檢查網路，或換一個節點再試。",
    ),
    "coreNodeConnectRefused": MessageLookupByLibrary.simpleMessage(
      "連線失敗：伺服器拒絕了連線。節點可能已失效，請換一個節點再試。",
    ),
    "coreNodeConnectTimeout": MessageLookupByLibrary.simpleMessage(
      "連線失敗：連接伺服器逾時。節點可能不可用，請換一個節點或稍後再試。",
    ),
    "coreNodeConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "連線失敗：與節點的連線已被關閉，資料未能送出。請稍後重試；若反覆出現，請換一個入口或出口節點。",
    ),
    "coreNodeDnsFailed": MessageLookupByLibrary.simpleMessage(
      "連線失敗：DNS 解析失敗。請檢查網路與 DNS 設定，或換一個節點再試。",
    ),
    "coreNodeDnsTunTransition": MessageLookupByLibrary.simpleMessage(
      "連線失敗：隧道切換中，DNS 解析未完成。等切換完成後再試；若反覆出現，請檢查節點與網路。",
    ),
    "coreNodeTlsFailed": MessageLookupByLibrary.simpleMessage(
      "連線失敗：與伺服器的安全連線（TLS）未能建立。節點設定可能有誤，請檢查或換一個節點。",
    ),
    "coreSocketError": MessageLookupByLibrary.simpleMessage(
      "與核心的本地連線出現問題。展開下方原始資訊可查看或複製；若反覆出現，請重新啟動應用程式。",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("核心負載詳情"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("已掛起"),
    "coreWireGuardHandshakeFailed": MessageLookupByLibrary.simpleMessage(
      "連線失敗：WireGuard 出口握手未完成，請稍後重試或換一個入口/出口節點。",
    ),
    "coreWireGuardServerDnsFailed": MessageLookupByLibrary.simpleMessage(
      "連線失敗：WireGuard 出口的伺服器位址解析不出來，請檢查出口設定或稍後重試。",
    ),
    "coreXhttpTransportRejected": MessageLookupByLibrary.simpleMessage(
      "連線失敗：入口節點的傳輸方式被伺服器拒絕（xhttp 請求未被接受）。請換一個入口節點，或檢查該節點的傳輸設定後重試。",
    ),
    "country": MessageLookupByLibrary.simpleMessage("區域"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("國家 / 地區"),
    "crashTest": MessageLookupByLibrary.simpleMessage("崩潰測試"),
    "create": MessageLookupByLibrary.simpleMessage("建立"),
    "creationTime": MessageLookupByLibrary.simpleMessage("建立時間"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("九宮爍影"),
    "currentNode": MessageLookupByLibrary.simpleMessage("當前節點"),
    "currentNodeAvailable": MessageLookupByLibrary.simpleMessage("當前節點可用"),
    "currentNodeUnavailable": MessageLookupByLibrary.simpleMessage("當前節點不可用"),
    "currentNodeUnknown": MessageLookupByLibrary.simpleMessage("節點狀態未知"),
    "currentRulesAutonomous": MessageLookupByLibrary.simpleMessage("目前規則為自主分流"),
    "currentRulesManaged": MessageLookupByLibrary.simpleMessage("目前規則為託管模式"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("目前選擇"),
    "currentTheme": MessageLookupByLibrary.simpleMessage("當前主題"),
    "custom": MessageLookupByLibrary.simpleMessage("自訂"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("個性標題"),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage("自訂規則集位址"),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("自訂規則開關"),
    "customUrl": MessageLookupByLibrary.simpleMessage("自訂 URL"),
    "cut": MessageLookupByLibrary.simpleMessage("剪下"),
    "daemonGuideNotes": MessageLookupByLibrary.simpleMessage(
      "守護只動本應用自己的鏈、規則與程序，永不改其它應用的防火牆狀態。它隨代理一同停止。",
    ),
    "daemonGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "只需有 Root 模式在運行：規則守護是每個 Root 模式的一部分，在 VPN 模式下不工作。無需另裝任何東西。",
    ),
    "daemonGuideScenes": MessageLookupByLibrary.simpleMessage(
      "常用熱點共享或頻繁切換網路時就讓它開著：熱點網卡會動態出現消失，沒有守護，規則會悄悄漏掉新網卡。",
    ),
    "daemonGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 它預設開啟（設定：規則守護）。\n2. Root 模式運行期間，它盯著本機地址與熱點共享介面，變化時自動重新應用該模式的規則。\n3. 只在排查問題時關它；關後模式照常工作，但網路變化時不再自動刷新規則。",
    ),
    "daemonGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "網路變化後規則像沒更新：確認規則守護是開著的，然後把代理停掉再啟動一次。\n異常退出後有殘留：下次啟動時守護會先跑一遍該模式的清理；若還有殘留，在首頁停止一次代理也會執行同樣的清理。",
    ),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("方塊起舞"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("深色圖示"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage("手動切換深色系桌面應用程式圖示"),
    "dashboard": MessageLookupByLibrary.simpleMessage("星軌"),
    "dashboardAverage": m24,
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("合計"),
    "dataAutoUpdate": MessageLookupByLibrary.simpleMessage("資料自動更新"),
    "dataAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "每天自動更新地理資料與內置腳本",
    ),
    "davCredentialsNotRestored": MessageLookupByLibrary.simpleMessage(
      "備份中的 WebDAV 帳號密碼無法解密（該備份可能來自另一台裝置或另一次安裝），已留空，請在備份設定中重新填寫。",
    ),
    "davHttpWarning": MessageLookupByLibrary.simpleMessage(
      "該 WebDAV 位址使用未加密的 HTTP：你的帳號、口令與備份資料將以明文傳輸，路徑上的他人可能讀取。請改用 HTTPS 位址，或僅在完全可信的網路上繼續。",
    ),
    "davUseHttpAnyway": MessageLookupByLibrary.simpleMessage("仍要使用 HTTP"),
    "days": m25,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("閘道"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("預設網域名稱伺服器"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "用於解析 DNS 伺服器",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("按預設排序"),
    "defaultText": MessageLookupByLibrary.simpleMessage("預設"),
    "delay": MessageLookupByLibrary.simpleMessage("延遲"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("延遲動畫"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage("自訂測試過程中的動畫顯示"),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "還沒有記錄。跑一次測速，結果就會出現在這裡。",
    ),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("記錄未開啟"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後，從現在起每次測速結果都只保存在本機、保留 7 天，方便看哪些節點長期又快又穩。資料不會離開這台裝置。",
    ),
    "delayHistoryUsage": m26,
    "delaySort": MessageLookupByLibrary.simpleMessage("按延遲排序"),
    "delete": MessageLookupByLibrary.simpleMessage("刪除"),
    "deleteMemberTip": m27,
    "deleteMultipTip": m28,
    "deleteTip": m29,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("刪除轉發"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Angela Mihomo 是基於 Mihomo 內核的跨平台代理客戶端，專注鏈式代理、系統級防洩漏與開箱即用體驗，遵循 GPL-3.0 開源協議，獨立開發與發布。",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("目標地址"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("目標地理定位"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("目標 IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("詳情"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("依賴第三方 API，僅供參考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("開發者模式"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "打開後會多出日誌和調試選項，一般不用開",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("開發者模式已啟用。"),
    "diagnosisAdviceFailed": MessageLookupByLibrary.simpleMessage(
      "記錄顯示斷在標出的階段，證據行是記錄原文。先修這一段，或在下方帶預覽加一條規則。",
    ),
    "diagnosisAdviceUnknown": MessageLookupByLibrary.simpleMessage(
      "這條記錄裡沒有任何階段有失敗證據，所以不猜。應用若仍失敗，再跑一次看最新連線。",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("啟用撥號 IP4P 位址轉換"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "IP4P 位址轉普通 IPv6",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("直連"),
    "directNameserver": MessageLookupByLibrary.simpleMessage("直連網域名稱伺服器"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage("用於解析直連出口的網域"),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "直連 DNS 遵循規則",
    ),
    "directNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "直連 DNS 也按分流規則選伺服器",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("禁用QUIC"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "停用 QUIC 以緩解特定網路問題",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "啟用腳本時停用 QUIC 功能不生效",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("已關閉"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免責聲明"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "本軟體為開源免費軟體，僅供學習交流等非商業性質的個人測試使用，代理服務商的行為均與本軟體無關，同意聲明代表您已完全知曉並確認了這一點，如不同意，請選擇退出！",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage("發現新版本"),
    "discovery": MessageLookupByLibrary.simpleMessage("發現新版本"),
    "discussionGroup": MessageLookupByLibrary.simpleMessage("交流群"),
    "dnsCacheClearFailed": MessageLookupByLibrary.simpleMessage(
      "DNS 快取未能清除，核心未就緒或拒絕了請求",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "已清理 FakeIP 與 DNS 快取",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("更新 DNS 相關設定"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS 劫持"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage("接管系統 DNS 並導入到內核處理"),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage("允許 DNS 回傳 IPv6 位址"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS 模式"),
    "dnsModeFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "分配 FakeIP 並按域名匹配規則（目前預設）。",
    ),
    "dnsModeHostsDesc": MessageLookupByLibrary.simpleMessage("按 hosts 配置解析域名。"),
    "dnsModeNormalDesc": MessageLookupByLibrary.simpleMessage(
      "返回真實 IP，按 IP 匹配規則。",
    ),
    "dnsModeRedirHostDesc": MessageLookupByLibrary.simpleMessage(
      "像 FakeIP 一樣按域名匹配規則，但返回真實 IP。",
    ),
    "dnsQuery": MessageLookupByLibrary.simpleMessage("DNS 查詢"),
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("對比解析"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "同時以跟隨規則、系統 DNS 與指定伺服器解析，便於發現污染與分流差異",
    ),
    "dnsQueryDesc": MessageLookupByLibrary.simpleMessage(
      "查一個域名真正連到哪個 IP，可對比不同 DNS 的結果，看有沒有被污染",
    ),
    "dnsQueryDescShort": MessageLookupByLibrary.simpleMessage("查域名解析對比 DNS 結果"),
    "dnsQueryFakeIpOff": m30,
    "dnsQueryFakeIpOn": m31,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage("黑名單已命中"),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage("黑名單未命中"),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "規則判定為 fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "規則判定為 real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage("白名單已命中"),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage("白名單未命中"),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("輸入網域"),
    "dnsQueryHostsHit": m32,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("沒有記錄"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal：將返回真實 IP，規則依 IP 比對",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host：將返回真實 IP，連線時還原為網域",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS 伺服器"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "如 223.5.5.5、https://dns.alidns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "DNS 伺服器格式無效",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage("代理未啟動，「跟隨規則」不可用"),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("系統 DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "最終走 DIRECT 出口，由核心本機解析後直連",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "最終走 DIRECT 出口，直連 Hosts 位址",
    ),
    "dnsQueryViaProxy": m33,
    "dnsQueryViaProxyHosts": m34,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage("被規則拒絕"),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("DNS 解析"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("是否要通過"),
    "domain": MessageLookupByLibrary.simpleMessage("網域"),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("雙重彈奏"),
    "download": MessageLookupByLibrary.simpleMessage("下載"),
    "downloadSpeed": MessageLookupByLibrary.simpleMessage("下行速度"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("休眠支援"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後同步系統 Doze 休眠模式",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("雙環迴旋"),
    "dualSwitchGuideBody": MessageLookupByLibrary.simpleMessage(
      "桌面上兩者同時開啟是預設用法，是分工、不是重複。\n\n認系統代理的應用直連本機混合連接埠，核心直接拿到完整域名；不認代理的應用（遊戲、UDP、自帶網路堆疊等）由虛擬網卡在 IP 層兜住。連回本機連接埠的回環流量不進虛擬網卡，不會繞圈、也不會被處理兩次。\n\n只開系統代理：不認代理的應用會繞過核心直連，等於漏走。只開虛擬網卡：能用，但少了域名直達這一路，域名只能靠 fake-ip 對應或嗅探補回，規則精度低一檔。\n\n安卓不同：系統代理只能透過 VPN 服務（VpnService）下發。只開系統代理、關 VPN 時，會建立一個無路由的 VPN 服務只下發代理位址，不接管流量（狀態列仍會出現 VPN 圖示）；認代理的應用走核心，不認的直連漏走，與桌面只開系統代理相同。安卓 10 以下不支援此模式。",
    ),
    "dualSwitchGuideTitle": MessageLookupByLibrary.simpleMessage(
      "虛擬網卡與系統代理：雙開分工",
    ),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("莫奈取色"),
    "edit": MessageLookupByLibrary.simpleMessage("編輯"),
    "editRoute": MessageLookupByLibrary.simpleMessage("編輯分流"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("編輯轉發"),
    "editUser": MessageLookupByLibrary.simpleMessage("編輯用戶"),
    "emptyTip": m35,
    "enableOverride": MessageLookupByLibrary.simpleMessage("啟用覆寫"),
    "enableOverrideDesc": MessageLookupByLibrary.simpleMessage("執行前先用覆寫改一遍配置"),
    "enableRecording": MessageLookupByLibrary.simpleMessage("開啟記錄"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("網速顯示"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "在選單欄顯示上傳和下載速率",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("已開啟"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage("NAT 增強"),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "啟用 Endpoint-Independent NAT 功能，性能可能會略有下降，此功能僅建議您在必要且熟悉的情況下開啟",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "優化 UDP/P2P 應用體驗",
    ),
    "enhanceCatBackground": MessageLookupByLibrary.simpleMessage("後台與保活"),
    "enhanceCatConnection": MessageLookupByLibrary.simpleMessage("連接與流量"),
    "enhanceCatEngine": MessageLookupByLibrary.simpleMessage("引擎與效能"),
    "enhanceCatSystem": MessageLookupByLibrary.simpleMessage("系統與通知"),
    "entries": MessageLookupByLibrary.simpleMessage("個項目"),
    "exclude": MessageLookupByLibrary.simpleMessage("背景隱藏"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("排除國內"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "放行中國 QUIC 流量而非全部停用",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("從最近任務中隱藏應用程式"),
    "existsTip": m36,
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "exitHealthConsistency": MessageLookupByLibrary.simpleMessage("出口一致性"),
    "exitHealthConsistent": MessageLookupByLibrary.simpleMessage("一致"),
    "exitHealthDesc": MessageLookupByLibrary.simpleMessage(
      "只連 Cloudflare 與 ip.sb 的 trace 回顯端點看出口，ASN 與國家在本機本地庫判定，不把出口發給第三方體檢站。點按才檢測。",
    ),
    "exitHealthFailed": MessageLookupByLibrary.simpleMessage(
      "體檢失敗：探針均未應答，請確認已連接後重試",
    ),
    "exitHealthInconsistent": MessageLookupByLibrary.simpleMessage(
      "不一致（兩源所見國家不同）",
    ),
    "exitHealthIpv4Exit": MessageLookupByLibrary.simpleMessage("IPv4 出口"),
    "exitHealthIpv6Exit": MessageLookupByLibrary.simpleMessage("IPv6 出口"),
    "exitHealthIpv6Leak": MessageLookupByLibrary.simpleMessage("IPv6 洩漏"),
    "exitHealthLeakConfirmed": MessageLookupByLibrary.simpleMessage(
      "已洩漏（IPv6 出口在異 ASN、異國家）",
    ),
    "exitHealthNoAnswer": MessageLookupByLibrary.simpleMessage("未應答"),
    "exitHealthNoIpv4": MessageLookupByLibrary.simpleMessage("無 IPv4 出口，無法比對"),
    "exitHealthNoIpv6": MessageLookupByLibrary.simpleMessage("無 IPv6 出口"),
    "exitHealthNoLeak": MessageLookupByLibrary.simpleMessage(
      "未洩漏（與 IPv4 出口同一 ASN）",
    ),
    "exitHealthRun": MessageLookupByLibrary.simpleMessage("開始體檢"),
    "exitHealthSourceCloudflare": MessageLookupByLibrary.simpleMessage(
      "Cloudflare 所見",
    ),
    "exitHealthSourceIpSb": MessageLookupByLibrary.simpleMessage("ip.sb 所見"),
    "exitHealthSuspicious": MessageLookupByLibrary.simpleMessage(
      "可疑（異 ASN、同國家）",
    ),
    "exitHealthTitle": MessageLookupByLibrary.simpleMessage("出口體檢"),
    "exitHealthUnknown": MessageLookupByLibrary.simpleMessage(
      "無法判定（ASN 或國家缺失）",
    ),
    "expand": MessageLookupByLibrary.simpleMessage("標準"),
    "experimental": MessageLookupByLibrary.simpleMessage("Experimental"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage("實驗性配置請謹慎使用"),
    "expirationTime": MessageLookupByLibrary.simpleMessage("到期時間"),
    "expired": MessageLookupByLibrary.simpleMessage("已過期"),
    "export": MessageLookupByLibrary.simpleMessage("匯出"),
    "exportFile": MessageLookupByLibrary.simpleMessage("匯出檔案"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("匯出日誌"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("匯出成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("表現力"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部控制"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "預設關閉。開啟後僅監聽本機 127.0.0.1，且必須使用下方密鑰；其他裝置無法連接。",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部連結"),
    "externalResources": MessageLookupByLibrary.simpleMessage("外部資源"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("環影隱漸"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("方影微漾"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("四方爍動"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("柵格隱現"),
    "fakeIpDisableMapping": MessageLookupByLibrary.simpleMessage(
      "禁用 FakeIP 映射",
    ),
    "fakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage(
      "不再記錄假 IP 對應的域名",
    ),
    "fakeIpFilterBlacklistDesc": MessageLookupByLibrary.simpleMessage(
      "名單內域名返回真實 IP，其餘返回 FakeIP。",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIP 過濾模式"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "指定 FakeIP 過濾模式",
    ),
    "fakeIpFilterRuleDesc": MessageLookupByLibrary.simpleMessage(
      "把過濾名單當作規則，逐個域名決定。",
    ),
    "fakeIpFilterWhitelistDesc": MessageLookupByLibrary.simpleMessage(
      "僅名單內域名返回 FakeIP，其餘返回真實 IP。",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP 過濾列表"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage("名單域名不用虛擬 IP"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP 範圍"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6 範圍"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP 有效時間"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("Fallback併發"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "使用預設 DNS 和 Fallback 同步查詢",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("一般情況下使用境外 DNS"),
    "fallbackDomainDesc": MessageLookupByLibrary.simpleMessage(
      "名單裡的域名總是用後備 DNS 解析",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback 過濾"),
    "fallbackIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "這些網段視為污染，改用後備 DNS",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("快"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      "因系統權限原因，Android 端您可能需要關閉網路中的“允許繞過 VPN”選項，以獲得更加準確的結果",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM 優化"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "增強 FCM 直連時的網路穩定性",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) 是一種跨平台訊息傳遞解決方案，其連接支援取決於裝置和網路本身，顯示結果僅供參考。",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("高保真"),
    "file": MessageLookupByLibrary.simpleMessage("檔案"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("直接上傳設定檔"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage("檔案有修改，是否儲存修改"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("過濾系統應用程式"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "每條連接都查所屬進程，進程名規則最準，略多開銷。",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("尋找處理程序"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後可以匹配尋找處理程序",
    ),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "不查進程，進程名類規則不生效，最省資源。",
    ),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "僅當規則用到進程名時才查（目前預設）。",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("已標記"),
    "flushDnsOnNetworkChange": MessageLookupByLibrary.simpleMessage(
      "清理 DNS 快取",
    ),
    "flushDnsOnNetworkChangeDesc": MessageLookupByLibrary.simpleMessage(
      "網路發生變化時主動清理 DNS 快取",
    ),
    "foldingCube": MessageLookupByLibrary.simpleMessage("魔方翻折"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("字體"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("強制 DNS 映射"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "按 DNS 結果把域名對應回連接",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("強制嗅探網域"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage("對名單域名強制流量識別"),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "是否進行強制內核垃圾回收？實驗性功能，請謹慎使用",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("強制垃圾回收"),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "格式不正確。請對照輸入框的提示修正後再試。",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("四列"),
    "frontMissing": m37,
    "frontProxy": MessageLookupByLibrary.simpleMessage("前置代理"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "目前前置節點不支援UDP，請檢查設定",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("果繽紛"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("冷重啟"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage("完整重啟內核，記憶體釋放更加徹底"),
    "gcStats": MessageLookupByLibrary.simpleMessage("GC 次數 / CPU"),
    "general": MessageLookupByLibrary.simpleMessage("一般"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("修改全域一般設定"),
    "generate": MessageLookupByLibrary.simpleMessage("生成"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "從 Age 私鑰生成",
    ),
    "generateSecret": MessageLookupByLibrary.simpleMessage("產生"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage("GEO 內建資源"),
    "geoData": MessageLookupByLibrary.simpleMessage("地理資料"),
    "geoDataNotDownloaded": MessageLookupByLibrary.simpleMessage("尚未下載"),
    "geoDataUpToDate": MessageLookupByLibrary.simpleMessage("地理資料已是最新"),
    "geoDataUpdate": MessageLookupByLibrary.simpleMessage("更新地理資料"),
    "geoDataUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "地理資料更新失敗，請檢查網路後重試",
    ),
    "geoDataUpdated": MessageLookupByLibrary.simpleMessage("地理資料已更新"),
    "geoDataVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "下載的地理資料校驗不通過，已丟棄，請重試",
    ),
    "geoItemUpdated": m38,
    "geoSyncAllDone": MessageLookupByLibrary.simpleMessage("地理數據已全部同步"),
    "geoSyncCancelled": MessageLookupByLibrary.simpleMessage("城市資料同步已取消"),
    "geoSyncFailed": MessageLookupByLibrary.simpleMessage("地理資料同步失敗"),
    "geoSyncFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "以上項目未能下載完成。請確認代理連線正常後重試。",
    ),
    "geoUnsignedCustomSource": MessageLookupByLibrary.simpleMessage(
      "自訂來源 · 未簽名（無專案簽名）",
    ),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO 節能"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage("使用 GEO 低記憶體載入器"),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO載入"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP 代碼"),
    "geoipFilterDesc": MessageLookupByLibrary.simpleMessage("按 IP 歸屬地校驗後備 DNS"),
    "gestureHintCollapseGroups": MessageLookupByLibrary.simpleMessage(
      "雙擊標題收起全部組",
    ),
    "gestureHintCopy": MessageLookupByLibrary.simpleMessage("長按或右鍵複製"),
    "gestureHintDelete": MessageLookupByLibrary.simpleMessage("長按刪除"),
    "gestureHintDragMove": MessageLookupByLibrary.simpleMessage("長按拖拽移動"),
    "gestureHintDragSort": MessageLookupByLibrary.simpleMessage("拖拽排序"),
    "gestureHintEdit": MessageLookupByLibrary.simpleMessage("長按編輯"),
    "gestureHintExitDetail": MessageLookupByLibrary.simpleMessage("長按查看出口詳情"),
    "gestureHintModeSheet": MessageLookupByLibrary.simpleMessage("長按開啟模式設定"),
    "gestureHintNodeActions": MessageLookupByLibrary.simpleMessage("長按預覽，右鍵選單"),
    "gestureHintProfileActions": MessageLookupByLibrary.simpleMessage(
      "長按預覽設定，右鍵選單",
    ),
    "gestureHintRestartCore": MessageLookupByLibrary.simpleMessage("長按重啟核心"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("獲取原始規則"),
    "global": MessageLookupByLibrary.simpleMessage("全域"),
    "globalDelayTest": MessageLookupByLibrary.simpleMessage("全局聯動測速"),
    "globalDelayTestDone": MessageLookupByLibrary.simpleMessage("測速完成"),
    "globalDelayTestFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "globalDelayTesting": MessageLookupByLibrary.simpleMessage("測速中"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "goDownload": MessageLookupByLibrary.simpleMessage("前往下載"),
    "groupNodeCount": m39,
    "groupOrderTip": MessageLookupByLibrary.simpleMessage("由上而下依序比對，拖曳調整順序"),
    "guardianAphrodite": MessageLookupByLibrary.simpleMessage("阿佛洛狄忒"),
    "guardianApollo": MessageLookupByLibrary.simpleMessage("阿波羅"),
    "guardianAres": MessageLookupByLibrary.simpleMessage("阿瑞斯"),
    "guardianArtemis": MessageLookupByLibrary.simpleMessage("阿爾忒彌斯"),
    "guardianAstraea": MessageLookupByLibrary.simpleMessage("阿斯翠亞"),
    "guardianHades": MessageLookupByLibrary.simpleMessage("哈迪斯"),
    "guardianHermes": MessageLookupByLibrary.simpleMessage("赫爾墨斯"),
    "guardianKronos": MessageLookupByLibrary.simpleMessage("克洛諾斯"),
    "guardianLine": m40,
    "guardianPoseidon": MessageLookupByLibrary.simpleMessage("波塞冬"),
    "guardianThemis": MessageLookupByLibrary.simpleMessage("忒彌斯"),
    "guardianUranus": MessageLookupByLibrary.simpleMessage("烏拉諾斯"),
    "guardianZeus": MessageLookupByLibrary.simpleMessage("宙斯"),
    "guideAcademicBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：學會會議、科研資料庫、期刊與科研工具（如 Hugging Face、Docker、Stack Overflow）單獨成組，方便給期刊登入和科研下載選一個穩定的出口。\n預設：預設代理，匯入訂閱就能用，不用設定。\n怎麼操作：在代理頁點「學術科研」，選一個長期穩定的節點或地區組；不選就一直隨預設代理。\n動了會怎樣：只影響學術科研域名，國內學術站點仍直連，其他分流不變。\n常見問題：期刊提示地區不對時，把本組換到機構所在地區的出口再重新整理；下載慢時換自動選擇。",
    ),
    "guideAcademicTitle": MessageLookupByLibrary.simpleMessage("學術科研組"),
    "guideClearHealthBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：刪掉全部記錄樣本和本機歷史檔案。換訂閱或想清零時用。不影響節點、設定和目前連線。",
    ),
    "guideClearHealthTitle": MessageLookupByLibrary.simpleMessage("清除歷史"),
    "guideCoexistenceBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：內建組網與代理共用一個 TUN、一條 DNS 路徑和一份系統代理設定。這份清單逐面顯示目前誰說了算：組網路由、MagicDNS 裝置名、系統代理繞過、TUN 接管、出口 DNS。預設：組網每次啟動都是關的；關時組網流量直連、不受影響。打開組網後，組網地址走組網入口、裝置名經它解析，組網網域與網段自動補進系統代理繞過名單，瀏覽器不會先把它們交給代理埠；你自己的繞過名單不被改動，關閉組網後原樣恢復。哪一行需留意，行內就寫了改什麼；這裡不會自動改任何設定。",
    ),
    "guideCoexistenceTitle": MessageLookupByLibrary.simpleMessage("共存仲裁"),
    "guideConcurrencyBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：一次測速同時測多少個節點。預設：最大。測速時網路卡頓就調小；調大測得快但瞬間流量大。只影響測速，不影響正常使用。",
    ),
    "guideConcurrencyTitle": MessageLookupByLibrary.simpleMessage("併發限制"),
    "guideDelayAnimationBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：測速時延遲數字的動畫樣子。預設：脈衝、同步。純視覺，不影響測速和切換。",
    ),
    "guideDelayAnimationTitle": MessageLookupByLibrary.simpleMessage("延遲動畫"),
    "guideHistoryHealthBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：把你自己的測速結果留 7 天，按節點彙總成健康分、可用率和中位延遲，點節點看走勢。健康分至少要 3 次測速；可用率權重最高，其次典型速度，再次穩定性。記錄只存在本機，永不上傳。詳情還顯示 A–F 等級、扣分明細、p90 與穩定性，以及目前出口可達性；吞吐只在手動測速時測。智能接管（預設關）開啟後，自動優選按健康分選節點，靈敏度分遲鈍/均衡/靈敏三檔；按網路分開記錄時，家裡 Wi-Fi 與行動數據各記各的。",
    ),
    "guideHistoryHealthTitle": MessageLookupByLibrary.simpleMessage("歷史健康度"),
    "guideIconBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：按名字規律給組配圖示。預設：內建規則。純視覺；清圖示快取只是讓圖示重新下載。",
    ),
    "guideIconTitle": MessageLookupByLibrary.simpleMessage("圖示設定"),
    "guideIntervalBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：自動選擇組在背景多久重新測一輪節點。預設：各組自己的設定（生成的組是 3 分鐘）。調短反應快但更費流量和電；調長更安靜。鏈式入口/出口自動組始終保留防抖下限。",
    ),
    "guideIntervalTitle": MessageLookupByLibrary.simpleMessage("測速間隔"),
    "guideNodeExclusionBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：名字符合這個表示式的節點會從所有組裡移除。預設：空，不排除任何節點。只有訂閱裡有你永遠不想用的節點時才需要動它。改完會重新套用設定；被排空的組會拒絕流量，不會偷偷直連。",
    ),
    "guideNodeExclusionTitle": MessageLookupByLibrary.simpleMessage("節點排除"),
    "guidePrivacyModeBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：一鍵遮罩介面裡出現的訂閱、節點與組名、網域、IP、出口城市與帳號標識，截圖或投屏不洩漏。預設關。只遮顯示：連線、已存設定與本機診斷仍是真實值，關掉即原樣恢復。開啟期間頂部有橫幅提醒，不會誤以為資料丟了。重啟應用自動關閉。快捷入口：長按首頁標題進入隱私模式（桌面端右鍵標題）；退出點頂部橫幅。已開啟時再長按不會關閉。",
    ),
    "guidePrivacyModeTitle": MessageLookupByLibrary.simpleMessage("隱私模式"),
    "guideRecordHealthBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：開始保存測速結果的開關。預設：關，不記錄任何東西。開啟後從那一刻起記錄手動、整組、全域和切換觸發的測速，之前的不會補。關閉只是停記，已有記錄保留到你清除或滿 7 天過期。關閉時同時刪掉已記錄的歷史，關就是不留資料。",
    ),
    "guideRecordHealthTitle": MessageLookupByLibrary.simpleMessage("記錄測速歷史"),
    "guideRuleTargetsBody": MessageLookupByLibrary.simpleMessage(
      "從連接加規則時各指向的後果：直連不經代理直接連接，國內、內網、組網目標預設直連；未判定為國內的目標選直連必須先確認警告，因為直連會暴露你的真實網路位址。拒絕是直接攔截這個目標。指向策略組是把流量交給該組、按組內當前選擇走。預設選中永不為 GLOBAL：國內目標預設直連，其餘預設該連接當前命中的策略組，沒有則預設「預設代理」。",
    ),
    "guideTimeoutBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：節點在這個時間內沒回應就算測速失敗。預設：5 秒。想測得快就調短；慢但能用的節點總顯示超時就調長。",
    ),
    "guideTimeoutTitle": MessageLookupByLibrary.simpleMessage("超時時間"),
    "guideToleranceBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：別的節點要比目前節點快出超過這個數，自動組才切換。預設：各組自己的設定（生成的組是 200 毫秒，防來回跳）。調小更追最快；調大更穩。鏈式入口/出口自動組始終保留 200 毫秒下限。",
    ),
    "guideToleranceTitle": MessageLookupByLibrary.simpleMessage("延遲容差"),
    "guideWeakNetworkBody": MessageLookupByLibrary.simpleMessage(
      "本意：在物理弱網裡保持流暢——地鐵、隧道、地下室、高鐵上訊號衰減，WiFi 與蜂窩之間切換、基地台之間切換、5G/4G 降級回升、IP 變化、間歇斷續、高延遲抖動丟包時，盡量不斷流、卡頓短、出隧道或切換後秒恢復，不用手動重連。預設開，好網時不做任何調整。\n\n訊號切換時怎麼做：短時間斷續又回到同一網路（進出隧道、訊號短暫消失）不殺連線、不清 DNS 快取，連線靠重傳自己接上，只提前預熱目前節點；真切換（WiFi 切蜂窩、斷得太久）立即關掉舊連線、清 DNS、預熱新路，幾秒內恢復；切換太頻繁（訊號邊緣來回跳）不再反覆斷開，穩住等它安定。\n\n弱網期間還會：保活更勤，防電信業者把閒置連線掐掉；測速判定放寬，抖動不誤殺好節點、不來回換節點；DNS 給足時間，丟包時也能解析成功，快取保留抗斷續；若 UDP 節點全失敗而 TCP 節點正常，判定網路限制 UDP，自動組優先 TCP 類節點。判斷來自訊號切換/斷續事件和多節點同時變差的跡象，單個節點壞不觸發。\n\n你手動設的檢查間隔、容差、逾時和手動選的節點都不動。不想自動調整可以關，關後恢復原來的切換處理。",
    ),
    "guideWeakNetworkTitle": MessageLookupByLibrary.simpleMessage("弱網自適應"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("字體修復"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage("使用內建字體解決顯示異常問題"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否快取修改"),
    "health": MessageLookupByLibrary.simpleMessage("健康度"),
    "healthAvailability": MessageLookupByLibrary.simpleMessage("可用率"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("超時時間"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "節點健康檢查超時時間",
    ),
    "healthDeductionLine": m41,
    "healthDeductions": MessageLookupByLibrary.simpleMessage("扣分明細"),
    "healthExcellent": MessageLookupByLibrary.simpleMessage("優秀"),
    "healthFair": MessageLookupByLibrary.simpleMessage("一般"),
    "healthGrade": m42,
    "healthInsufficient": MessageLookupByLibrary.simpleMessage("資料還不夠"),
    "healthLatencyDim": MessageLookupByLibrary.simpleMessage("典型延遲"),
    "healthMedian": MessageLookupByLibrary.simpleMessage("中位延遲"),
    "healthPoor": MessageLookupByLibrary.simpleMessage("較差"),
    "healthReachability": MessageLookupByLibrary.simpleMessage("目前出口可達性"),
    "healthReachabilityLine": m43,
    "healthReachabilityNone": MessageLookupByLibrary.simpleMessage(
      "目前出口還沒有解鎖檢測結論。這裡說的是檢測那一刻的出口，不是某個節點。",
    ),
    "healthSamples": m44,
    "healthScore": MessageLookupByLibrary.simpleMessage("健康分"),
    "healthScored": m45,
    "healthSettings": MessageLookupByLibrary.simpleMessage("健康度設定"),
    "healthSort": MessageLookupByLibrary.simpleMessage("按健康度排序"),
    "healthStability": MessageLookupByLibrary.simpleMessage("穩定性"),
    "healthThroughputNote": MessageLookupByLibrary.simpleMessage(
      "吞吐只在你手動測速時才測，絕不自動偷跑。自動切換只發生在已有的自動組裡，絕不覆蓋你的手動選擇。",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("堆積物件"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("隱藏失效節點"),
    "highPriority": MessageLookupByLibrary.simpleMessage("高優先級"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "提升主程式和核心處理程序的優先級",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage("高重新整理率"),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "啟用裝置最高重新整理率支援",
    ),
    "historyEntries": MessageLookupByLibrary.simpleMessage("日誌/請求歷史"),
    "historyHealth": MessageLookupByLibrary.simpleMessage("歷史健康度"),
    "hitCount": m46,
    "homeBandOpacity": MessageLookupByLibrary.simpleMessage("版面透明度"),
    "homeClear": MessageLookupByLibrary.simpleMessage("清除"),
    "homeCustomBackground": MessageLookupByLibrary.simpleMessage("自訂背景"),
    "homeDownloadLabel": MessageLookupByLibrary.simpleMessage("下行速率"),
    "homeDurationLabel": MessageLookupByLibrary.simpleMessage("連接時長"),
    "homeFollowDefault": MessageLookupByLibrary.simpleMessage("跟隨預設"),
    "homeFontScale": MessageLookupByLibrary.simpleMessage("字號大小"),
    "homeGroupLabel": MessageLookupByLibrary.simpleMessage("節點選擇"),
    "homeIntranetFootnote": MessageLookupByLibrary.simpleMessage("半隱顯示"),
    "homeLabelColor": MessageLookupByLibrary.simpleMessage("字體顏色"),
    "homeLayoutSettings": MessageLookupByLibrary.simpleMessage("版面設定"),
    "homeMemoryFootnote": MessageLookupByLibrary.simpleMessage("核心占用"),
    "homeModeLabel": MessageLookupByLibrary.simpleMessage("運行模式"),
    "homeModuleSpacing": MessageLookupByLibrary.simpleMessage("模塊間距"),
    "homePickImage": MessageLookupByLibrary.simpleMessage("選擇圖片"),
    "homePowerHint": MessageLookupByLibrary.simpleMessage("長按重啟核心"),
    "homeResetItem": MessageLookupByLibrary.simpleMessage("恢復預設"),
    "homeSloganHint": MessageLookupByLibrary.simpleMessage(
      "和 Angela Mihomo 一起玩得開心",
    ),
    "homeStatusLabel": MessageLookupByLibrary.simpleMessage("連接狀態"),
    "homeSubscriptionLabel": MessageLookupByLibrary.simpleMessage("當前訂閱"),
    "homeSwitchOff": MessageLookupByLibrary.simpleMessage("關"),
    "homeSwitchOn": MessageLookupByLibrary.simpleMessage("開"),
    "homeTrackWidth": MessageLookupByLibrary.simpleMessage("軌道寬度"),
    "homeUploadLabel": MessageLookupByLibrary.simpleMessage("上行速率"),
    "homeZodiacLabel": MessageLookupByLibrary.simpleMessage("主題"),
    "host": MessageLookupByLibrary.simpleMessage("主機"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("追加目前設定 Hosts"),
    "hotReload": MessageLookupByLibrary.simpleMessage("熱重載"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage("保持內核運行，訂閱切換更加快速"),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("快捷鍵衝突"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("快捷鍵管理"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage("使用鍵盤控制應用程式"),
    "hourGlass": MessageLookupByLibrary.simpleMessage("沙漏翻轉"),
    "hours": m47,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTP 連接埠嗅探"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP 轉發"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將支援 ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("圖示"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("圖示設定"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "自訂代理組 ICON 圖示",
    ),
    "iconCount": m48,
    "iconSets": MessageLookupByLibrary.simpleMessage("圖示集"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("圖示樣式"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("圖示 URL"),
    "import": MessageLookupByLibrary.simpleMessage("匯入"),
    "importFailed": MessageLookupByLibrary.simpleMessage(
      "匯入失敗。請檢查內容是否完整、格式是否受支援，然後重試。",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("透過檔案匯入"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("透過程式碼匯入"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("從 URL 匯入"),
    "importUrl": MessageLookupByLibrary.simpleMessage("透過 URL 匯入"),
    "inUse": MessageLookupByLibrary.simpleMessage("當前使用"),
    "inbound": MessageLookupByLibrary.simpleMessage("入站"),
    "inboundWithUser": m49,
    "independentNodes": MessageLookupByLibrary.simpleMessage("獨立節點"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("長期有效"),
    "init": MessageLookupByLibrary.simpleMessage("初始化"),
    "injectNode": MessageLookupByLibrary.simpleMessage("注入到此設定"),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage("非託管模式下僅對目前設定生效"),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage("目前設定載入後可選擇代理群組"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage("請輸入正確的快捷鍵"),
    "installTime": MessageLookupByLibrary.simpleMessage("安裝時間"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("智慧選擇"),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("內部流量"),
    "internet": MessageLookupByLibrary.simpleMessage("網際網路"),
    "interval": MessageLookupByLibrary.simpleMessage("間隔"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("內網與閘道"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("內網 IP"),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("不是有效的圖示集"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "IP 或 CIDR 格式不正確。請輸入如 192.168.1.1 的位址，或如 192.168.1.0/24 的網段。",
    ),
    "invalidUrl": MessageLookupByLibrary.simpleMessage(
      "地址無效，請輸入完整的 http:// 或 https:// 地址。",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 位址"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("顯示切換"),
    "ipLookup": MessageLookupByLibrary.simpleMessage("IP 全能查"),
    "ipLookupDesc": MessageLookupByLibrary.simpleMessage(
      "看你現在的出口 IP 在哪個城市、哪家運營商，也能查任意 IP 或域名",
    ),
    "ipLookupDescShort": MessageLookupByLibrary.simpleMessage("查出口 IP 的城市與運營商"),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage("國內本地 IP"),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("輸入 IP 或網域"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage("請輸入有效的 IP 或網域"),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("本機網路"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("我的 IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage("預設節點 IP"),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage("無法解析該網域"),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("查詢結果"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("隱藏 IP 顯示"),
    "ipQueryFailed": MessageLookupByLibrary.simpleMessage("查詢失敗。請檢查網絡後重試。"),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("IP 風險提示"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("較多"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("較少"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("中等"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("匿名 VPN"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage("黑名單標記"),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("純淨度檢測"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage("商業伺服器"),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("資料中心"),
    "ipRiskDisclosure": MessageLookupByLibrary.simpleMessage(
      "開啟後，應用會把目前出口 IP 發送給第三方服務 Scamalytics 查詢風險評分；關閉時不會發送。",
    ),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("高風險"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage("輸入要查詢的 IP"),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage("優質原生 IP"),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage("機房或代理"),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("主機名稱"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage("請輸入有效的公網 IP"),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("低風險"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("中風險"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage("觀測流量"),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage("營運商流量"),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("連線類型"),
    "ipRiskNoteDirect": m50,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "以上評估僅針對網頁流量，其他類型流量的風險可能不同。",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "欺詐值代表 Scamalytics 認為來自該 IP 的網頁流量中疑似欺詐流量所佔的比例，範圍為 0–100。",
    ),
    "ipRiskNoteIndirect": m51,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("擁有者"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "可能在代理來自其他地區的流量，實際使用者可能位於任何地方",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("疑似欺詐"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage("欺詐值說明"),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "如果看到來自該 IP 的網頁流量，很可能是欺詐分子在活動。",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "如果看到來自該 IP 的網頁流量，極有可能是欺詐分子在活動。",
    ),
    "ipRiskParseFailed": MessageLookupByLibrary.simpleMessage(
      "風險結果讀取失敗。請稍後重試。",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("代理類型"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("公共代理"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage("住宅代理"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("欺詐值"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage("搜尋引擎爬蟲"),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("伺服器"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("幾乎全部"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("極少"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("部分"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("資料來源"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Tor 出口節點"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("極高風險"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("Web 代理"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / 遮罩"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "伺服器位址，例如 192.168.1.5",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage("請輸入伺服器位址"),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("本機位址"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("傳送速率"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("雙向"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("用戶端"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("官方 iperf3 指令"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("正在連線…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("方向"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("測試完成"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("時長"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "伺服器正忙，正在進行其他測試，請稍後再試",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage("測試被中斷"),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "伺服器啟動失敗。請確認沒有其他應用程式佔用這個連接埠，或換一個連接埠，然後重試。",
    ),
    "iperfErrorPortInUse": m52,
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "通訊異常，對方可能不是 iPerf3 伺服端",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "連線被拒絕，請確認對方已啟動 iPerf3 伺服端",
    ),
    "iperfErrorServer": m53,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage("連線逾時，請檢查位址和網路"),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage("UDP 交握失敗，可能被防火牆攔截"),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage("無法連線到伺服器"),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "如果其他裝置無法連線，請在系統防火牆中允許 AngelaMihomo 核心的傳入連線。",
    ),
    "iperfLostPackets": m54,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "未偵測到區域網路位址，請確認已連線 Wi-Fi 或有線網路",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("並行"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("對端"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("連接埠"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "請輸入 1–65535 之間的連接埠",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("協定"),
    "iperfReady": MessageLookupByLibrary.simpleMessage("輸入伺服器位址或掃碼後開始測試"),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("接收"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("測試結果"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("重新測試"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("重傳"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("往返延遲"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("測試中"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("掃碼連線"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "在另一台裝置的 Angela Mihomo 中掃碼，即可一鍵連線",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "這不是 iPerf3 連線 QR 碼",
    ),
    "iperfScanned": m55,
    "iperfSeconds": m56,
    "iperfSend": MessageLookupByLibrary.simpleMessage("傳送"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("伺服端"),
    "iperfServerListening": m57,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("伺服端未啟動"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "啟動後，其他裝置掃碼或輸入本機位址即可連線",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("啟動伺服端"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("停止伺服端"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "伺服端只在本頁面開啟時執行，離開頁面後會自動停止；執行期間螢幕保持常亮。",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("開始測試"),
    "iperfStopFailed": MessageLookupByLibrary.simpleMessage(
      "iperf 伺服器未能停止，連接埠可能仍被占用",
    ),
    "iperfStreams": m58,
    "iperfTest": MessageLookupByLibrary.simpleMessage("iPerf3 工具"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "測兩台設備之間實際能跑多快，比如手機和電腦在局域網裡的速度（兼容 iperf3）",
    ),
    "iperfTestDescShort": MessageLookupByLibrary.simpleMessage("測兩台設備間實際速度"),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("吞吐"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("傳輸量"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "UDP 連接埠已被佔用，只能進行 TCP 測試。",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage("等待用戶端連線"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("開啟後將可以接收 IPv6 流量"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("允許 IPv6 入站"),
    "isp": MessageLookupByLibrary.simpleMessage("電信業者"),
    "itemsCount": m59,
    "joinGroups": MessageLookupByLibrary.simpleMessage("加入代理群組"),
    "just": MessageLookupByLibrary.simpleMessage("剛剛"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage("TCP 保持活動間隔"),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("常駐DOCK"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage("在 Dock 欄保留應用圖標"),
    "key": MessageLookupByLibrary.simpleMessage("鍵"),
    "lanSharing": MessageLookupByLibrary.simpleMessage("區域網路共享"),
    "landingNode": MessageLookupByLibrary.simpleMessage("落地節點"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "經由所選前置代理連線，並加入所選代理群組",
    ),
    "language": MessageLookupByLibrary.simpleMessage("語言"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage("規則集較大，會佔用更多記憶體"),
    "lastEdit": MessageLookupByLibrary.simpleMessage("上次編輯"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("上次生成"),
    "layout": MessageLookupByLibrary.simpleMessage("版面配置"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("左鍵點擊"),
    "legacyBackupCredentialsWarning": MessageLookupByLibrary.simpleMessage(
      "這份備份來自舊版本：其中的 WebDAV 憑據只是簡單混淆、並未真正加密，任何能讀到該備份檔案的人都能還原它們。請把舊備份檔案當作明文口令保管或刪除；若舊備份可能曾被分享，請更換 WebDAV 口令。",
    ),
    "light": MessageLookupByLibrary.simpleMessage("淺色"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("僅自製"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("自動換行"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("連結打不開，可複製後到瀏覽器打開。"),
    "listEmptyDesc": MessageLookupByLibrary.simpleMessage("列表為空，點右下角 + 新增一條。"),
    "listen": MessageLookupByLibrary.simpleMessage("監聽"),
    "liveConnections": MessageLookupByLibrary.simpleMessage("活躍連接"),
    "liveHeap": MessageLookupByLibrary.simpleMessage("活集堆"),
    "loadingFailed": MessageLookupByLibrary.simpleMessage("載入失敗，請重試。"),
    "loadingTimedOut": MessageLookupByLibrary.simpleMessage("載入逾時，請檢查連線後重試。"),
    "local": MessageLookupByLibrary.simpleMessage("本機"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("備份資料到本機"),
    "localFile": MessageLookupByLibrary.simpleMessage("本地檔案"),
    "localPing": MessageLookupByLibrary.simpleMessage("本機 Ping"),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("平均延遲"),
    "localPingBytes": m60,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("連接埠關閉"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("次數"),
    "localPingDesc": MessageLookupByLibrary.simpleMessage(
      "不經過代理，直接測某個地址通不通、延遲多高、丟不丟包",
    ),
    "localPingDescShort": MessageLookupByLibrary.simpleMessage("直連測延遲與丟包"),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping 完成"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "系統不允許傳送 ICMP，請改用 TCP 或 UDP Ping",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "無法傳送 Ping 封包",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage("無法解析該網域"),
    "localPingFailed": MessageLookupByLibrary.simpleMessage(
      "Ping 傳送失敗。請檢查網路連線，然後重試。",
    ),
    "localPingFrom": m61,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("閘道"),
    "localPingListLimit": m62,
    "localPingMax": MessageLookupByLibrary.simpleMessage("最長"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("最短"),
    "localPingReady": MessageLookupByLibrary.simpleMessage("選擇目標後開始 Ping"),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("已接收"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage("正在解析"),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Ping 結果"),
    "localPingRttSummary": m63,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("正在 Ping"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("已傳送"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("封包大小"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("開始 Ping"),
    "localPingStats": m64,
    "localPingSummary": m65,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage("網域或 IP 位址"),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP Ping 測量建立連線的耗時；連接埠關閉時對方會立即拒絕，同樣代表主機可達",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage("請求逾時"),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "連接埠 53 會傳送 DNS 查詢並等待回應；其他連接埠大多不會回應，逾時不代表不通",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage("目標無法連線"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("透過檔案還原資料"),
    "locate": MessageLookupByLibrary.simpleMessage("定位"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("鎖定節點"),
    "log": MessageLookupByLibrary.simpleMessage("日誌"),
    "logClearFailed": MessageLookupByLibrary.simpleMessage(
      "日誌未能完全清除，重新啟動後可能恢復顯示",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("日誌等級"),
    "logLevelDebugDesc": MessageLookupByLibrary.simpleMessage(
      "最詳細，含除錯輸出，排查問題時用。",
    ),
    "logLevelDebugHint": m66,
    "logLevelErrorDesc": MessageLookupByLibrary.simpleMessage("只記錄錯誤。"),
    "logLevelInfoDesc": MessageLookupByLibrary.simpleMessage("常規運行記錄及更嚴重的級別。"),
    "logLevelSilentDesc": MessageLookupByLibrary.simpleMessage("不記錄任何內核日誌。"),
    "logLevelWarningDesc": MessageLookupByLibrary.simpleMessage("只記錄警告與錯誤。"),
    "logcat": MessageLookupByLibrary.simpleMessage("日誌捕獲"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("開啟後將會顯示日誌入口"),
    "logs": MessageLookupByLibrary.simpleMessage("日誌"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("查看日誌擷取記錄"),
    "logsTest": MessageLookupByLibrary.simpleMessage("日誌測試"),
    "loopback": MessageLookupByLibrary.simpleMessage("迴環解鎖工具"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("用於 UWP 迴環解鎖"),
    "loopbackLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "回環解鎖工具未能啟動，請以管理員身分執行後重試",
    ),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage("迴環保護"),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "阻斷網路錯誤引起的迴環流量",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("寬鬆"),
    "managedBundled": m67,
    "managedMode": MessageLookupByLibrary.simpleMessage("託管模式"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "使用內建腳本產生代理組與規則；未開啟時按訂閱原文分流",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage("地區群組不存在時按一般節點使用"),
    "managedOptions": MessageLookupByLibrary.simpleMessage("預設選項"),
    "managedOptionsDesc": m68,
    "managedRestoreTip": MessageLookupByLibrary.simpleMessage(
      "恢復內建版本，並重新生成所有合併訂閱",
    ),
    "managedVersion": MessageLookupByLibrary.simpleMessage("版本資訊"),
    "manualInput": MessageLookupByLibrary.simpleMessage("手動輸入"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("重新取得 IP"),
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("全部節點"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "檢測所有節點，不含 DIRECT",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("檢測"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage("沒有可檢測的節點"),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage("選擇檢測範圍"),
    "mediaBatchSummary": m69,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("節點批次檢測"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("串流解鎖"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "預設顯示彩色 ICON 圖示",
    ),
    "mediaUnlockColorfulIconsDesc": MessageLookupByLibrary.simpleMessage(
      "平台圖標使用品牌彩色樣式，關閉則為單色。",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("顯示設定"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "返回更多 IP 詳細資訊",
    ),
    "mediaUnlockExtraDetailsDesc": MessageLookupByLibrary.simpleMessage(
      "在結果中顯示每個平台的額外詳情，如地區、IP 類型等。",
    ),
    "mediaUnlockFailed": MessageLookupByLibrary.simpleMessage("檢測失敗"),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("雜項設定"),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "更多串流媒體解鎖項目",
    ),
    "mediaUnlockMoreStreamingPlatformsDesc":
        MessageLookupByLibrary.simpleMessage("在常用平台之外，一併檢測更多流媒體平台。"),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "可選 3 個在小組件常駐展示的項目",
    ),
    "mediaUnlockProxyFailed": MessageLookupByLibrary.simpleMessage(
      "檢測通道未能啟動，本輪未檢測",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "根據當前分組狀態局部重新整理",
    ),
    "mediaUnlockRefreshByCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "刷新時按分類逐組檢測，而不是全部平台一起刷新。",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "節點變化時自動重新整理檢測",
    ),
    "mediaUnlockRefreshOnNodeChangeDesc": MessageLookupByLibrary.simpleMessage(
      "切換所選節點後自動重新檢測解鎖狀態。",
    ),
    "mediaUnlockRunAll": MessageLookupByLibrary.simpleMessage("全部測試"),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "最多只能選擇 3 個項目",
    ),
    "mediaUnlockTitle": MessageLookupByLibrary.simpleMessage("串流解鎖"),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("已解鎖"),
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage("記憶體已處於最佳狀態"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("記憶體與執行時"),
    "memoryFreed": m70,
    "memoryGcUnknown": MessageLookupByLibrary.simpleMessage("記憶體清理已執行，但結果未能確認"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("記憶體資訊"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "目前記憶體資訊數值顯示為核心運作時的動態堆疊記憶體佔用，非完整 App 記憶體統計，僅供參考。",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("訂閱合併"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "將多個訂閱合併，統一管理分流設定",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "至少需要兩個配置才能合併",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("已合併"),
    "mergedSubscriptionName": m71,
    "messageTest": MessageLookupByLibrary.simpleMessage("訊息測試"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("這是一條訊息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("退出最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage("修改系統預設退出事件"),
    "minutes": m72,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合連接埠"),
    "mode": MessageLookupByLibrary.simpleMessage("模式"),
    "modeDirectDesc": MessageLookupByLibrary.simpleMessage("全部流量直連，不走代理。"),
    "modeExplicitApplyUncertain": m73,
    "modeExplicitNotApplied": MessageLookupByLibrary.simpleMessage(
      "模式和系統顯式設定未應用：沒有目前設定或 TUN 準備失敗。",
    ),
    "modeGlobalDesc": MessageLookupByLibrary.simpleMessage("全部流量都走所選代理組。"),
    "modeRuleDesc": MessageLookupByLibrary.simpleMessage(
      "按規則分流，命中規則決定走代理還是直連。",
    ),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("單色"),
    "months": m74,
    "more": MessageLookupByLibrary.simpleMessage("查看"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("更多 IP 資訊"),
    "mrsCopyRawLink": MessageLookupByLibrary.simpleMessage("複製為 GitHub Raw 連結"),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("複製連結 URL"),
    "mrsLookup": MessageLookupByLibrary.simpleMessage("MRS 速查"),
    "mrsLookupDesc": MessageLookupByLibrary.simpleMessage(
      "輸入域名或 IP，查它被哪些分流規則收錄——用來確認某個網站為什麼走代理或直連",
    ),
    "mrsLookupDescShort": MessageLookupByLibrary.simpleMessage("查域名被哪些規則收錄"),
    "mrsLookupHint": MessageLookupByLibrary.simpleMessage("輸入網域或 IP"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage("未找到內建的 BundleMRS"),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("未比對到任何規則集"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "內置規則集載入失敗。請重新啟動應用程式後重試。",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("使用中"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage("使用 DNS 規則解析網域"),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後，針對網域依目前 DNS 設定解析出 IP 並進行比對",
    ),
    "mrsRules": m75,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("自訂點擊行為"),
    "mrsVia": m76,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("檢視規則清單"),
    "mtuCustomDesc": MessageLookupByLibrary.simpleMessage("手動輸入 MTU 數值。"),
    "mtuJumboDesc": MessageLookupByLibrary.simpleMessage(
      "巨型幀，包數量更少，需全鏈路支持 9000。",
    ),
    "mtuMediumDesc": MessageLookupByLibrary.simpleMessage("較大的 MTU，兼顧開銷與兼容性。"),
    "name": MessageLookupByLibrary.simpleMessage("名稱"),
    "nameSort": MessageLookupByLibrary.simpleMessage("按名稱排序"),
    "nameserver": MessageLookupByLibrary.simpleMessage("網域名稱伺服器"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("用於解析網域"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("網域名稱伺服器策略"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "指定對應網域名稱伺服器策略",
    ),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("複製結果"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "沒有收到 STUN 回應：UDP 可能被防火牆、電信商或出站節點阻斷。",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "大部分 P2P 和連線遊戲都能正常使用。目前伺服器無法細分是 NAT1–3 中的哪一種，換個伺服器可以測得更準。",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1：任何外部主機都可以連入，P2P、連線遊戲與語音通話最友善。",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "沒有 NAT，外部可直接存取本機，P2P 與連線體驗最佳。",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3：僅限你聯繫過的位址和連接埠回連，部分 P2P 與連線可能需要中繼。",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2：只有你主動聯繫過的位址才能回連，大多數 P2P 與遊戲可正常使用。",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4：每個目標使用不同的映射連接埠，P2P 直連很難成功，通常需要中繼。",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage("無法判斷 NAT 類型。"),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法連線 STUN 伺服器",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage("目前出站不支援 UDP"),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("外部 IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("外部連接埠"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("過濾行為"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("本機 IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("映射行為"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage("位址相關"),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage("位址和連接埠相關"),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage("目標相關"),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage("端點無關"),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("綁定"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("過濾"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("映射"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("連接埠保持"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("保持"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "經代理檢測時，結果反映的是出站節點一側的 NAT，而不是本機網路。",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("隨機"),
    "natReady": MessageLookupByLibrary.simpleMessage("點擊下方按鈕開始檢測"),
    "natResult": MessageLookupByLibrary.simpleMessage("檢測結果"),
    "natRetest": MessageLookupByLibrary.simpleMessage("重新檢測"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN 伺服器"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("自訂伺服器"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "主機:連接埠，例如 stun.example.com:3478",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage("請輸入有效的 主機:連接埠"),
    "natStart": MessageLookupByLibrary.simpleMessage("開始檢測"),
    "natTest": MessageLookupByLibrary.simpleMessage("NAT 檢測"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "測你的網絡是哪種 NAT 類型——決定遊戲聯機、P2P 能不能直接連上對方",
    ),
    "natTestDescShort": MessageLookupByLibrary.simpleMessage(
      "測 NAT 類型與 UDP 連通性",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("NAT 類型"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP 被阻斷"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("圓錐型 NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("完全圓錐型 NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("公網直連"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "連接埠受限圓錐型 NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage("受限圓錐型 NAT"),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("對稱型 NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("未知"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage("動效回饋"),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "底部導覽列動畫觸感回饋",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("軌跡"),
    "navHome": MessageLookupByLibrary.simpleMessage("首頁"),
    "navPalace": MessageLookupByLibrary.simpleMessage("星宮"),
    "navTools": MessageLookupByLibrary.simpleMessage("設定"),
    "network": MessageLookupByLibrary.simpleMessage("網路"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("修改網路相關設定"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("網路檢測"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "網路異常，請稍後再試",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("網路修復"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage("修復系統網路檢測地球圖示問題"),
    "networkFixFailed": MessageLookupByLibrary.simpleMessage(
      "網路修復設定失敗。展開下方原始資訊可查看或複製。",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("網卡選擇"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("網路匹配"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "輸入 IP、CIDR 或 Gateway:IP/CIDR",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("網路速度"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("網速通知"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "在通知欄顯示網速和訂閱資訊",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("網路類型"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "newLogsCount": m77,
    "noAnimation": MessageLookupByLibrary.simpleMessage("預設"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage("未找到備份檔案"),
    "noData": MessageLookupByLibrary.simpleMessage("暫無資料"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("暫無快捷鍵"),
    "noIcon": MessageLookupByLibrary.simpleMessage("無圖示"),
    "noImportableFiles": MessageLookupByLibrary.simpleMessage(
      "沒有可匯入的設定檔。支援非空的 .yaml、.yml、.json、.txt 檔案。",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("暫無資訊"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage("沒有符合條件的日誌"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("暫無更多資訊"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("無網路"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("無網路應用程式"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("不加前綴"),
    "noProxy": MessageLookupByLibrary.simpleMessage("暫無代理"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage("請建立配置或新增有效的設定檔"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析 IP"),
    "noSettingsAvailable": MessageLookupByLibrary.simpleMessage("暫無可用設定"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("未獲取到狀態"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("無用量統計"),
    "node": MessageLookupByLibrary.simpleMessage("節點"),
    "nodeAdd": MessageLookupByLibrary.simpleMessage("添加節點"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "支援分享連結、Base64 與 YAML 片段",
    ),
    "nodeCopied": MessageLookupByLibrary.simpleMessage("已複製"),
    "nodeDefinition": MessageLookupByLibrary.simpleMessage("節點定義（YAML）"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("節點排除"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage("排除所有匹配到的節點"),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|香港|🇭🇰",
    ),
    "nodeExportAll": MessageLookupByLibrary.simpleMessage("全部導出為 YAML"),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage("讀取檔案中的節點"),
    "nodeFrontProxy": MessageLookupByLibrary.simpleMessage("前置代理"),
    "nodeFrontProxyHint": MessageLookupByLibrary.simpleMessage(
      "落地節點經此代理或分組出去，留空為直連",
    ),
    "nodeImport": MessageLookupByLibrary.simpleMessage("導入節點"),
    "nodeImportClipboard": MessageLookupByLibrary.simpleMessage("從剪貼簿"),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage("未找到有效節點"),
    "nodeImportFile": MessageLookupByLibrary.simpleMessage("從文件導入"),
    "nodeImportImage": MessageLookupByLibrary.simpleMessage("從圖片識別"),
    "nodeImportNothing": MessageLookupByLibrary.simpleMessage("沒有找到可導入的節點"),
    "nodeImportPaste": MessageLookupByLibrary.simpleMessage("手動粘貼"),
    "nodeImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "一行一條鏈接，或 Base64、YAML",
    ),
    "nodeImportResultDesc": m78,
    "nodeImportResultTitle": MessageLookupByLibrary.simpleMessage("導入結果"),
    "nodeImportScan": MessageLookupByLibrary.simpleMessage("掃碼導入"),
    "nodeImportSkipped": m79,
    "nodeInvalidDefinition": MessageLookupByLibrary.simpleMessage(
      "不是完整的節點：名稱、類型、伺服器與端口必填",
    ),
    "nodeLibrary": MessageLookupByLibrary.simpleMessage("節點庫"),
    "nodeLibraryEmpty": MessageLookupByLibrary.simpleMessage(
      "暫無節點，從右上角 + 導入第一個",
    ),
    "nodeLibraryMountDesc": MessageLookupByLibrary.simpleMessage(
      "保存的單節點、前置代理與分享",
    ),
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "支援分享連結、Base64 與 YAML",
    ),
    "nodeName": MessageLookupByLibrary.simpleMessage("節點名稱"),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("節點前綴"),
    "nodePrefixValue": m80,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage("掃描節點分享 QR Code"),
    "nodeRole": MessageLookupByLibrary.simpleMessage("節點用途"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("複製節點鏈接"),
    "nodeShareYaml": MessageLookupByLibrary.simpleMessage("複製 YAML"),
    "nodeShareYamlOnly": MessageLookupByLibrary.simpleMessage(
      "這種節點沒有鏈接形式，未複製；請改用 YAML",
    ),
    "nodeSwitchFailedRestored": MessageLookupByLibrary.simpleMessage(
      "節點切換失敗，已恢復原來的節點。怎麼辦：先更新訂閱再切換；仍失敗，請把這條提示截圖發給我們排查。",
    ),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("不可用"),
    "nodesSort": MessageLookupByLibrary.simpleMessage("節點排序"),
    "none": MessageLookupByLibrary.simpleMessage("無"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("不推薦"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("目前的代理群組無法選取"),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("未解鎖"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("高優先級"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "調整目前通知欄為前台高優先級",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "高優先級通知在有些自訂系統上可以緩解後台核心保活的問題，如果你的 VPN 服務目前運行正常，這個選項建議繼續保持關閉，確定要開啟嗎",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("使用 NTP 時間服務"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("更新時間"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("連接埠"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("伺服器"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("狀態"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("開啟 NTP 時間服務"),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage("沒有節點，請先新增節點"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("沒有設定檔，請先新增設定檔"),
    "nullTip": m81,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage("暫無 UDP 連線"),
    "numberRangeInvalid": m82,
    "numberTip": m83,
    "officialChannel": MessageLookupByLibrary.simpleMessage("官方頻道"),
    "officialWebsite": MessageLookupByLibrary.simpleMessage("官方網站"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("一列"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("線上面板"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("僅圖示"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("僅第三方應用程式"),
    "onlyShow": m84,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("代理流量統計"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將只統計代理流量",
    ),
    "openDashboard": MessageLookupByLibrary.simpleMessage("打開 Zashboard"),
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("開啟後台閘道"),
    "openSettings": MessageLookupByLibrary.simpleMessage("打開設定"),
    "operationFailedDetail": MessageLookupByLibrary.simpleMessage(
      "操作失敗，原因未能識別。展開下方原始資訊可查看或複製。",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("歸屬 / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("選項"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage("組織 / 域名"),
    "other": MessageLookupByLibrary.simpleMessage("其他"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("增強工具"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("修改增強工具設定"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("出站模式"),
    "override": MessageLookupByLibrary.simpleMessage("覆寫"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("覆寫代理相關配置"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("覆蓋目標地址"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "以識別出的真實域名選線路",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("覆寫 DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 DNS 選項",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "覆寫 Experimental",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋配置中的實驗性配置",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("覆寫 NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 NTP 選項",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage("覆蓋原始規則"),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("覆寫 Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 Sniffer 選項",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("覆蓋配置"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("覆寫 Tunnel"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 Tunnel 選項",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "權限被拒絕。沒有權限無法存取應用程式清單。",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "此功能需要存取已安裝應用程式清單的權限。是否授予此權限？",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("調色盤"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("解析純 IP 連線"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("只有 IP 時也識別目標"),
    "password": MessageLookupByLibrary.simpleMessage("密碼"),
    "paste": MessageLookupByLibrary.simpleMessage("貼上"),
    "pianoWave": MessageLookupByLibrary.simpleMessage("琴鍵律動"),
    "pin": MessageLookupByLibrary.simpleMessage("置頂"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("請綁定 WebDAV"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "請先關閉系統代理",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage("請先關閉虛擬網卡"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("請輸入腳本名稱"),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "請輸入管理員密碼",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("請上傳檔案"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "請上傳有效的二維碼",
    ),
    "port": MessageLookupByLibrary.simpleMessage("連接埠"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("請輸入不同的連接埠"),
    "portTip": m85,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("流沙傾注"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage("玉漏凝光"),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("啟動開關"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("優先使用 DoH 的 HTTP/3"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("請按下按鍵"),
    "preview": MessageLookupByLibrary.simpleMessage("預覽"),
    "privacyCopyMasked": MessageLookupByLibrary.simpleMessage(
      "隱私模式已開——已複製遮罩值，不是原文。",
    ),
    "privacyMode": MessageLookupByLibrary.simpleMessage("隱私模式"),
    "privacyModeAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "隱私模式已開啟——點頂部橫幅關閉。",
    ),
    "privacyModeDesc": MessageLookupByLibrary.simpleMessage("遮罩敏感資訊，方便截圖分享"),
    "privacyModeOnBanner": MessageLookupByLibrary.simpleMessage(
      "隱私模式已開——名稱與地址已遮罩，點此關閉。",
    ),
    "privacyModeTitleHint": MessageLookupByLibrary.simpleMessage("長按或右鍵進入隱私模式"),
    "privacyPermInstallBody": MessageLookupByLibrary.simpleMessage(
      "本應用程式宣告 Android 的 REQUEST_INSTALL_PACKAGES 權限，只為在你選擇應用程式內更新時，把已下載並驗證通過的更新包交給系統安裝程式。它絕不靜默安裝任何東西：Android 會跳出自己的確認，你可以拒絕。此權限不會用來安裝其他任何套件。",
    ),
    "privacyPermInstallTitle": MessageLookupByLibrary.simpleMessage(
      "安裝更新（Android）",
    ),
    "privacyPermLocalNetworkBody": MessageLookupByLibrary.simpleMessage(
      "本應用程式宣告 Android 的 ACCESS_LOCAL_NETWORK 權限，是為了讓核心能到達你自己本地網路裡的裝置——例如家裡的路由器、NAS、印表機，或你 tailnet 裡的另一台裝置——當你的規則讓這類流量直連、或經內建 Tailscale 入口時。它不用於掃描或盤點你的網路，你本地裝置的資訊也不會被上傳，或寫進備份與日誌。",
    ),
    "privacyPermLocalNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "本地網路存取（Android）",
    ),
    "privacyPermissionsTitle": MessageLookupByLibrary.simpleMessage("權限說明"),
    "privateIp": MessageLookupByLibrary.simpleMessage("私有 / 區域網路 IP 位址"),
    "process": MessageLookupByLibrary.simpleMessage("進程"),
    "processPath": MessageLookupByLibrary.simpleMessage("處理程序路徑"),
    "processPriorityFailed": MessageLookupByLibrary.simpleMessage(
      "設定程序優先順序失敗。展開下方原始資訊可查看或複製。",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("設定檔規則"),
    "profileAutoUpdateFailed": m86,
    "profileAutoUpdateFailedMore": m87,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("請輸入有效間隔時間格式"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("請輸入自動更新間隔時間"),
    "profileCurrent": MessageLookupByLibrary.simpleMessage("當前"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "設定檔已經修改，是否關閉自動更新？",
    ),
    "profileImportFailed": m88,
    "profileManage": MessageLookupByLibrary.simpleMessage("配置管理"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入配置名稱",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "設定解析失敗。內容可能已損壞或格式不受支援；請重新匯入，或向服務商索取一份新的設定。",
    ),
    "profileSwitchFailedReason": m89,
    "profileSwitchFailedRollbackReason": m90,
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage("網路配置切換"),
    "profileSyncSummary": m91,
    "profileSyncSummaryWithFailures": m92,
    "profileUpdateFailed": m93,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入以 http:// 或 https:// 開頭的完整連結。",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入設定 URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "progress": MessageLookupByLibrary.simpleMessage("處理程序"),
    "project": MessageLookupByLibrary.simpleMessage("專案"),
    "projectLinks": MessageLookupByLibrary.simpleMessage("項目入口"),
    "providerSideLoadEmpty": MessageLookupByLibrary.simpleMessage(
      "所選檔案為空，未載入任何內容",
    ),
    "providerSideLoadSeeded": m94,
    "providerSideLoaded": m95,
    "providerUpdated": m96,
    "providerVerifiedLatest": m97,
    "providers": MessageLookupByLibrary.simpleMessage("提供者"),
    "providersCount": m98,
    "providersNoneToUpdate": MessageLookupByLibrary.simpleMessage("沒有可更新的提供者"),
    "providersNoneToUpdateProxy": MessageLookupByLibrary.simpleMessage(
      "沒有可更新的代理集",
    ),
    "providersNoneToUpdateRule": MessageLookupByLibrary.simpleMessage(
      "沒有可更新的規則集",
    ),
    "providersUpdated": m99,
    "providersUpdatedProxy": m100,
    "providersUpdatedRule": m101,
    "providersUpdatedVerified": m102,
    "providersUpdatedVerifiedProxy": m103,
    "providersUpdatedVerifiedRule": m104,
    "providersVerified": m105,
    "providersVerifiedProxy": m106,
    "providersVerifiedRule": m107,
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("省份 / 城市"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("代理節點"),
    "proxiesGuideTitle": MessageLookupByLibrary.simpleMessage("代理頁指引"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("代理設定"),
    "proxy": MessageLookupByLibrary.simpleMessage("代理"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("代理鏈"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("代理群組"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("代理組"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("代理網域名稱伺服器"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("用於解析代理節點的網域"),
    "proxyPort": MessageLookupByLibrary.simpleMessage("代理連接埠"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("設定 Clash 監聽埠"),
    "proxyProviderNodes": MessageLookupByLibrary.simpleMessage("代理集節點"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("代理提供者"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("代理集"),
    "proxyTraffic": MessageLookupByLibrary.simpleMessage("代理流量"),
    "pulse": MessageLookupByLibrary.simpleMessage("脈衝律動"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("矩陣脈動"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("怦然心動"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("純黑模式"),
    "pureBlackModeDesc": MessageLookupByLibrary.simpleMessage("深色模式下頁面背景使用純黑"),
    "qrcode": MessageLookupByLibrary.simpleMessage("二維碼"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("掃描二維碼導入設定檔"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("停用 QUIC 顯式壅塞通知"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC 不用擁塞通知標記",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("停用 QUIC 通用分段卸載"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC 不用分段卸載加速",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUIC 連接埠嗅探"),
    "quickResponse": MessageLookupByLibrary.simpleMessage("快速響應"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "網路變化或切換節點時主動斷開連線",
    ),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("彩虹"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("實時速度"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("可回收"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage("記錄測速歷史"),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "只在本機保留最近 7 天測速結果",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("還原"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("還原所有資料"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage("已使用目前密碼解密還原"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("僅還原設定檔"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("還原策略"),
    "recoveryStrategyCompatibleDesc": MessageLookupByLibrary.simpleMessage(
      "把備份合併進現有數據，盡量保留現有內容。",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "保留本機已有的設定檔和腳本，按 ID 合併備份中的內容",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "清空本機的設定檔和腳本，完全替換為備份中的內容",
    ),
    "recoveryStrategyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "用備份完全覆蓋現有數據。",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("相容"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("覆蓋"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("還原成功"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir 連接埠"),
    "redo": MessageLookupByLibrary.simpleMessage("重做"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("重新整理應用程式清單"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "是否重新整理應用程式清單？",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("正規表示式"),
    "regenerate": MessageLookupByLibrary.simpleMessage("重新生成"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage("規則運算式格式錯誤"),
    "regionGroups": MessageLookupByLibrary.simpleMessage("地區分組"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "沒有符合節點的地區不會產生策略組，未符合任何地區的節點歸入「其他节点」",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("國家名稱"),
    "regionRegex": MessageLookupByLibrary.simpleMessage("匹配正則"),
    "registerWarp": MessageLookupByLibrary.simpleMessage("註冊 Cloudflare WARP"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "產生 WireGuard 落地節點",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage("WARP 註冊失敗"),
    "registerWarpTip": m108,
    "regularNode": MessageLookupByLibrary.simpleMessage("常規節點"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage("直接連線，加入所選代理群組即可"),
    "reject": MessageLookupByLibrary.simpleMessage("攔截"),
    "relatedSettings": MessageLookupByLibrary.simpleMessage("相關設定"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("剩餘流量"),
    "remote": MessageLookupByLibrary.simpleMessage("遠端"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("備份資料到 WebDAV"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("遠端目標"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "透過 WebDAV 恢復資料",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("移除"),
    "rename": MessageLookupByLibrary.simpleMessage("重新命名"),
    "replace": MessageLookupByLibrary.simpleMessage("替換"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("全部替換"),
    "request": MessageLookupByLibrary.simpleMessage("請求"),
    "reset": MessageLookupByLibrary.simpleMessage("重設"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("重置圖示快取"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "是否重置本機圖示快取？這個操作是安全的，因為應用會再次從遠端連結自動取得。",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("確定要重設嗎？"),
    "resizeTile": MessageLookupByLibrary.simpleMessage("調整模組大小"),
    "resourceBundled": MessageLookupByLibrary.simpleMessage("內置"),
    "resourceChannel": MessageLookupByLibrary.simpleMessage("頻道"),
    "resources": MessageLookupByLibrary.simpleMessage("外部資源"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("查看外部資源或規則集合"),
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守規則"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage("DNS 也按分流規則選伺服器"),
    "restart": MessageLookupByLibrary.simpleMessage("重啟"),
    "restartApp": MessageLookupByLibrary.simpleMessage("重啟軟件"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage("是否手動重啟內核？"),
    "restartCoreFailedSolution": MessageLookupByLibrary.simpleMessage(
      "怎麼辦：等幾秒再試一次；反覆失敗請完全退出應用後重新開啟；仍不行，請把本提示截圖發給我們排查。",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("重啟內核"),
    "restartTip": MessageLookupByLibrary.simpleMessage("重啟 TUN 後生效"),
    "restore": MessageLookupByLibrary.simpleMessage("還原"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage("恢復內建版本"),
    "restoreDefaults": MessageLookupByLibrary.simpleMessage("恢復預設"),
    "restoreInProgress": MessageLookupByLibrary.simpleMessage(
      "已有還原正在進行，請等它完成後再試。",
    ),
    "restoreStageApplying": MessageLookupByLibrary.simpleMessage(
      "正在套用備份，請保持應用開啟…",
    ),
    "restoreStageDecrypting": MessageLookupByLibrary.simpleMessage(
      "正在解密並讀取備份…",
    ),
    "restoreStageDownloading": m109,
    "restoreStageListing": MessageLookupByLibrary.simpleMessage(
      "正在從伺服器拉取備份清單…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("重試"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("右鍵點擊"),
    "ring": MessageLookupByLibrary.simpleMessage("光環流轉"),
    "ripple": MessageLookupByLibrary.simpleMessage("水波蕩漾"),
    "rootDaemonWatch": MessageLookupByLibrary.simpleMessage("規則守護"),
    "rootDaemonWatchDesc": MessageLookupByLibrary.simpleMessage(
      "Root 模式運行期間，本機地址或熱點共享介面變化時自動刷新規則，異常退出後清掃殘留規則。",
    ),
    "rootEbpfHelp": MessageLookupByLibrary.simpleMessage(
      "目前內核沒有開放 eBPF，BPF2SOCKS 無法運行。請選擇其它 Root 模式，或換用開啟 eBPF 的內核。",
    ),
    "rootGuide": MessageLookupByLibrary.simpleMessage("操作說明"),
    "rootGuideNotes": MessageLookupByLibrary.simpleMessage("注意事項"),
    "rootGuidePrereq": MessageLookupByLibrary.simpleMessage("前置條件"),
    "rootGuideScenes": MessageLookupByLibrary.simpleMessage("適用場景與選型"),
    "rootGuideSteps": MessageLookupByLibrary.simpleMessage("開啟與切換步驟"),
    "rootGuideTroubles": MessageLookupByLibrary.simpleMessage("常見問題"),
    "rootNoRootHelp": MessageLookupByLibrary.simpleMessage(
      "沒有 Root 權限：請在你的 Root 管理器（Magisk、KernelSU 或 APatch）裡給本應用授權超級用戶，然後重試。",
    ),
    "rootStatusEbpfNo": MessageLookupByLibrary.simpleMessage("eBPF：不支援"),
    "rootStatusEbpfOk": MessageLookupByLibrary.simpleMessage("eBPF：支援"),
    "rootStatusNoRoot": MessageLookupByLibrary.simpleMessage("Root 權限：不可用"),
    "rootStatusRooted": MessageLookupByLibrary.simpleMessage("Root 權限：已獲得"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("單圓自轉"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("靈板翻轉"),
    "routeAddCount": m110,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage("開發工具"),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("金融支付"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("遊戲"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("社交通訊"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("串流媒體"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("科技平台"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage("名稱不能包含逗號或換行"),
    "routeRemoveCount": m111,
    "routeTarget": MessageLookupByLibrary.simpleMessage("預設出口"),
    "routeTrace": MessageLookupByLibrary.simpleMessage("路由追蹤"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("代理鏈"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage("已檢查的規則"),
    "routeTraceDesc": MessageLookupByLibrary.simpleMessage(
      "跟蹤一個域名在 App 裡的全過程：怎麼解析、命中哪條規則、最後走代理還是直連",
    ),
    "routeTraceDescShort": MessageLookupByLibrary.simpleMessage("追蹤域名解析與分流過程"),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("DNS 解析"),
    "routeTraceDnsBy": m112,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage("目標本身是 IP，無需解析"),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "比對過程中無需解析 IP",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("最終出站"),
    "routeTraceHint": MessageLookupByLibrary.simpleMessage("輸入網域、IP 或網址"),
    "routeTraceHostsHit": m113,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("目標"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage("直連模式：所有流量直連"),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "全域模式：所有流量走 GLOBAL",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage("沒有規則命中，以直連處理"),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("規則比對"),
    "routeTraceRulesSummary": m114,
    "routeTraceRulesTotal": m115,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage("目標不存在，略過"),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage("PASS 略過"),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage("不支援 UDP，略過"),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage("代理未啟動，無法模擬核心路由"),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("觸發解析"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage("僅顯示前 3000 條"),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "該出站不支援 UDP",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage("檢視已檢查的規則"),
    "rule": MessageLookupByLibrary.simpleMessage("規則"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("規則已添加並生效"),
    "ruleAlreadyExists": MessageLookupByLibrary.simpleMessage("這條規則已存在"),
    "ruleCount": m116,
    "ruleCountIncluded": m117,
    "ruleDescAnd": MessageLookupByLibrary.simpleMessage("所有子條件同時滿足：((A),(B))。"),
    "ruleDescDomain": MessageLookupByLibrary.simpleMessage("只匹配這個完整域名。"),
    "ruleDescDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "匹配包含這段文字的域名。",
    ),
    "ruleDescDomainRegex": MessageLookupByLibrary.simpleMessage("用正規表示式匹配域名。"),
    "ruleDescDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "匹配這個域名及其所有子域名。",
    ),
    "ruleDescDscp": MessageLookupByLibrary.simpleMessage("匹配 DSCP 值。"),
    "ruleDescDstPort": MessageLookupByLibrary.simpleMessage("匹配目標連接埠。"),
    "ruleDescGeoip": MessageLookupByLibrary.simpleMessage("匹配目標 IP 的國家/地區代碼。"),
    "ruleDescGeosite": MessageLookupByLibrary.simpleMessage(
      "匹配 GeoSite 分類，如 cn、google。",
    ),
    "ruleDescInName": MessageLookupByLibrary.simpleMessage("匹配入站名稱。"),
    "ruleDescInPort": MessageLookupByLibrary.simpleMessage("匹配入站（監聽）連接埠。"),
    "ruleDescInType": MessageLookupByLibrary.simpleMessage(
      "匹配入站類型，如 SOCKS、TUN。",
    ),
    "ruleDescInUser": MessageLookupByLibrary.simpleMessage("匹配入站使用者名稱。"),
    "ruleDescIpAsn": MessageLookupByLibrary.simpleMessage(
      "匹配目標 IP 所屬的 ASN 編號。",
    ),
    "ruleDescIpCidr": MessageLookupByLibrary.simpleMessage(
      "匹配 IPv4 網段，如 203.0.113.0/24。",
    ),
    "ruleDescIpCidr6": MessageLookupByLibrary.simpleMessage(
      "匹配 IPv6 網段，如 2001:db8::/32。",
    ),
    "ruleDescIpSuffix": MessageLookupByLibrary.simpleMessage("匹配以這段結尾的 IP。"),
    "ruleDescMatch": MessageLookupByLibrary.simpleMessage("匹配其餘全部流量（最後兜底）。"),
    "ruleDescNetwork": MessageLookupByLibrary.simpleMessage(
      "匹配網路類型：tcp 或 udp。",
    ),
    "ruleDescNot": MessageLookupByLibrary.simpleMessage("子條件不滿足時命中：((A))。"),
    "ruleDescOr": MessageLookupByLibrary.simpleMessage("任一子條件滿足即可：((A),(B))。"),
    "ruleDescProcessName": MessageLookupByLibrary.simpleMessage("匹配程序（應用）名稱。"),
    "ruleDescProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "用正規表示式匹配程序名稱。",
    ),
    "ruleDescProcessPath": MessageLookupByLibrary.simpleMessage("匹配程序的完整路徑。"),
    "ruleDescProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "用正規表示式匹配程序路徑。",
    ),
    "ruleDescRuleSet": MessageLookupByLibrary.simpleMessage(
      "匹配一個規則集（rule-provider）。",
    ),
    "ruleDescSrcGeoip": MessageLookupByLibrary.simpleMessage(
      "匹配來源 IP 的國家/地區代碼。",
    ),
    "ruleDescSrcIpAsn": MessageLookupByLibrary.simpleMessage(
      "匹配來源 IP 所屬的 ASN 編號。",
    ),
    "ruleDescSrcIpCidr": MessageLookupByLibrary.simpleMessage("匹配來源 IP 網段。"),
    "ruleDescSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "匹配以這段結尾的來源 IP。",
    ),
    "ruleDescSrcPort": MessageLookupByLibrary.simpleMessage("匹配來源連接埠。"),
    "ruleDescSubRule": MessageLookupByLibrary.simpleMessage("把命中的流量交給一個子規則集。"),
    "ruleDescUid": MessageLookupByLibrary.simpleMessage("匹配應用的使用者 ID（UID）。"),
    "ruleDirectConfirmAction": MessageLookupByLibrary.simpleMessage("仍要直連"),
    "ruleDirectConsequence": MessageLookupByLibrary.simpleMessage(
      "直連：不經代理，直接連接。這個目標判定為國內、內網或組網，直連符合分流規則。",
    ),
    "ruleDirectForeignWarning": MessageLookupByLibrary.simpleMessage(
      "警告：這個目標未判定為國內。直連會繞過代理，你的真實網路位址會直接暴露給目標，這條規則也會改掉「非中國流量必須走代理」的分流。確定要直連嗎？",
    ),
    "ruleDirectWarningTitle": MessageLookupByLibrary.simpleMessage("繞過代理直連？"),
    "ruleGroupConsequence": MessageLookupByLibrary.simpleMessage(
      "指向策略組：這個目標的流量交給所選策略組，按組內當前選擇走。",
    ),
    "ruleHits": MessageLookupByLibrary.simpleMessage("規則命中"),
    "ruleName": MessageLookupByLibrary.simpleMessage("規則名稱"),
    "rulePreviewBody": m118,
    "rulePreviewTitle": MessageLookupByLibrary.simpleMessage("預覽規則"),
    "ruleProviderEntries": MessageLookupByLibrary.simpleMessage("規則條目"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("規則提供者"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("規則集"),
    "ruleRejectConsequence": MessageLookupByLibrary.simpleMessage(
      "拒絕：攔截這個目標，連接會被直接斷開，應用將無法存取它。",
    ),
    "ruleSendTo": MessageLookupByLibrary.simpleMessage("指向"),
    "ruleSetFileMismatch": MessageLookupByLibrary.simpleMessage(
      "該規則集下發的檔案與設定宣告的類型不一致，多半是訂閱或轉換服務產生的檔案有誤。解決辦法：向來源方反映，或改用其他來源後重新同步。",
    ),
    "ruleSetMissing": m119,
    "ruleSets": MessageLookupByLibrary.simpleMessage("規則集"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("規則排序"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("規則目標"),
    "ruleTargetDirect": MessageLookupByLibrary.simpleMessage("直連"),
    "ruleTargetReject": MessageLookupByLibrary.simpleMessage("拒絕"),
    "ruleTypeAnd": MessageLookupByLibrary.simpleMessage("與"),
    "ruleTypeDomain": MessageLookupByLibrary.simpleMessage("域名"),
    "ruleTypeDomainKeyword": MessageLookupByLibrary.simpleMessage("域名關鍵詞"),
    "ruleTypeDomainRegex": MessageLookupByLibrary.simpleMessage("域名正則"),
    "ruleTypeDomainSuffix": MessageLookupByLibrary.simpleMessage("域名後綴"),
    "ruleTypeDscp": MessageLookupByLibrary.simpleMessage("DSCP"),
    "ruleTypeDstPort": MessageLookupByLibrary.simpleMessage("目標端口"),
    "ruleTypeGeoip": MessageLookupByLibrary.simpleMessage("GeoIP"),
    "ruleTypeGeosite": MessageLookupByLibrary.simpleMessage("GeoSite"),
    "ruleTypeInName": MessageLookupByLibrary.simpleMessage("入站名"),
    "ruleTypeInPort": MessageLookupByLibrary.simpleMessage("入站端口"),
    "ruleTypeInType": MessageLookupByLibrary.simpleMessage("入站類型"),
    "ruleTypeInUser": MessageLookupByLibrary.simpleMessage("入站用戶"),
    "ruleTypeIpAsn": MessageLookupByLibrary.simpleMessage("IP ASN"),
    "ruleTypeIpCidr": MessageLookupByLibrary.simpleMessage("IP 段"),
    "ruleTypeIpCidr6": MessageLookupByLibrary.simpleMessage("IPv6 段"),
    "ruleTypeIpSuffix": MessageLookupByLibrary.simpleMessage("IP 後綴"),
    "ruleTypeMatch": MessageLookupByLibrary.simpleMessage("兜底"),
    "ruleTypeNetwork": MessageLookupByLibrary.simpleMessage("網絡"),
    "ruleTypeNot": MessageLookupByLibrary.simpleMessage("非"),
    "ruleTypeOr": MessageLookupByLibrary.simpleMessage("或"),
    "ruleTypeProcessName": MessageLookupByLibrary.simpleMessage("進程名"),
    "ruleTypeProcessNameRegex": MessageLookupByLibrary.simpleMessage("進程名正則"),
    "ruleTypeProcessPath": MessageLookupByLibrary.simpleMessage("進程路徑"),
    "ruleTypeProcessPathRegex": MessageLookupByLibrary.simpleMessage("進程路徑正則"),
    "ruleTypeRuleSet": MessageLookupByLibrary.simpleMessage("規則集"),
    "ruleTypeSrcGeoip": MessageLookupByLibrary.simpleMessage("源 GeoIP"),
    "ruleTypeSrcIpAsn": MessageLookupByLibrary.simpleMessage("源 IP ASN"),
    "ruleTypeSrcIpCidr": MessageLookupByLibrary.simpleMessage("源 IP 段"),
    "ruleTypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage("源 IP 後綴"),
    "ruleTypeSrcPort": MessageLookupByLibrary.simpleMessage("源端口"),
    "ruleTypeSubRule": MessageLookupByLibrary.simpleMessage("子規則"),
    "ruleTypeUid": MessageLookupByLibrary.simpleMessage("UID"),
    "rulesCheckedCount": m120,
    "rulesCount": MessageLookupByLibrary.simpleMessage("路由規則"),
    "rulesRemovedCount": m121,
    "rulesetCheckFailed": MessageLookupByLibrary.simpleMessage("規則集校驗失敗"),
    "runMode": MessageLookupByLibrary.simpleMessage("運行模式"),
    "runModeBpf2socks": MessageLookupByLibrary.simpleMessage("BPF2SOCKS（Root）"),
    "runModeBpf2socksDesc": MessageLookupByLibrary.simpleMessage(
      "eBPF 抓取流量送入核心 SOCKS5 端口，開銷低，需要內核支援 eBPF。",
    ),
    "runModeDesc": MessageLookupByLibrary.simpleMessage(
      "代理在安卓上的運行方式。VPN 模式無需 Root；其餘模式讓核心以 Root 運行，須手動選擇。",
    ),
    "runModeTproxy": MessageLookupByLibrary.simpleMessage("TPROXY（Root）"),
    "runModeTproxyDesc": MessageLookupByLibrary.simpleMessage(
      "核心以 Root 運行，iptables 把流量透明轉發給它，不占用 VPN 名額。",
    ),
    "runModeTun2socks": MessageLookupByLibrary.simpleMessage("TUN2SOCKS（Root）"),
    "runModeTun2socksDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 設備把流量送進核心的 SOCKS5 端口，TUN 模式異常時的備選。",
    ),
    "runModeTunRoot": MessageLookupByLibrary.simpleMessage("TUN（Root）"),
    "runModeTunRootDesc": MessageLookupByLibrary.simpleMessage(
      "核心以 Root 運行，自建 TUN 設備並管理路由。",
    ),
    "runModeVpn": MessageLookupByLibrary.simpleMessage("VPN 模式"),
    "runModeVpnDesc": MessageLookupByLibrary.simpleMessage(
      "透過安卓 VPN 服務運行，無需 Root，預設模式。",
    ),
    "runTime": MessageLookupByLibrary.simpleMessage("啟動時間"),
    "runningMode": MessageLookupByLibrary.simpleMessage("運行模式"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("執行時配置"),
    "rustEngineGuideBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：決定每條連線走哪個節點的規則匹配，預設由更快的 Rust 引擎做；Go 引擎始終在旁校驗。\n預設：開啟，不用動。每次設定載入後先做探針校驗：Rust 與 Go 的判定逐條一致（零不一致）才由 Rust 決定；有任何不一致或引擎不可用，整套自動回退 Go，日誌會寫明原因。\n怎麼操作：1. 在增強工具頁找到「Rust 規則引擎」開關。2. 關掉它即回純 Go；再打開即恢復預設替代。3. 切換後核心自動重載，數秒內生效，不用重啟應用。\n動了會怎樣：關掉後分流結果不變，只是匹配回到 Go 的速度；打開後同樣先探針校驗、通過才生效。已建立的連線不受影響，新連線按新狀態判定。\n常見問題：日誌出現 Rust 回退警告時，先看警告裡的原因；想徹底不用 Rust 就關掉本開關。開關狀態保存在本機，備份還原不會替你打開它。",
    ),
    "rustEngineGuideTitle": MessageLookupByLibrary.simpleMessage("Rust 規則引擎說明"),
    "rustEngineSwitch": MessageLookupByLibrary.simpleMessage("Rust 規則引擎"),
    "rustEngineSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "規則匹配由 Rust 引擎決定",
    ),
    "rustEngineSwitchFailed": MessageLookupByLibrary.simpleMessage(
      "Rust 引擎開關未能儲存，狀態未改變。",
    ),
    "rustEngineSwitchOffToast": MessageLookupByLibrary.simpleMessage(
      "已關閉：核心重載後全部由純 Go 決定。",
    ),
    "rustEngineSwitchOnToast": MessageLookupByLibrary.simpleMessage(
      "已開啟：核心重載後先探針校驗，零不一致才由 Rust 決定；校驗不過自動回退 Go。",
    ),
    "save": MessageLookupByLibrary.simpleMessage("儲存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("是否儲存更改？"),
    "saveTip": MessageLookupByLibrary.simpleMessage("確定要儲存嗎？"),
    "script": MessageLookupByLibrary.simpleMessage("覆寫腳本"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage("配置 JavaScript 覆寫腳本"),
    "scriptFileEmpty": MessageLookupByLibrary.simpleMessage(
      "所選腳本檔案為空，未匯入任何內容。",
    ),
    "scriptOptAcademic": MessageLookupByLibrary.simpleMessage("學術科研"),
    "scriptOptAddAllNodes": MessageLookupByLibrary.simpleMessage("分流組加入所有節點"),
    "scriptOptAllowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "放行直連 QUIC",
    ),
    "scriptOptAutoSelect": MessageLookupByLibrary.simpleMessage("自動選擇"),
    "scriptOptBlockForeignQuic": MessageLookupByLibrary.simpleMessage(
      "封鎖國外 QUIC",
    ),
    "scriptOptBlockWebRtc": MessageLookupByLibrary.simpleMessage("封鎖 WebRTC"),
    "scriptOptFailover": MessageLookupByLibrary.simpleMessage("故障轉移"),
    "scriptOptFilterHighMultiplier": MessageLookupByLibrary.simpleMessage(
      "過濾高倍率節點",
    ),
    "scriptOptFilterLowMultiplier": MessageLookupByLibrary.simpleMessage(
      "過濾低倍率節點",
    ),
    "scriptOptFilterNonRegion": MessageLookupByLibrary.simpleMessage("過濾非地區節點"),
    "scriptOptForceTun": MessageLookupByLibrary.simpleMessage("強制 TUN"),
    "scriptOptHideRegionManualGroups": MessageLookupByLibrary.simpleMessage(
      "隱藏地區手動選擇組",
    ),
    "scriptOptHighLowMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "產生高低倍率組",
    ),
    "scriptOptLoadBalance": MessageLookupByLibrary.simpleMessage("負載均衡"),
    "scriptOptManualSelect": MessageLookupByLibrary.simpleMessage("手動選擇"),
    "scriptOptMinimalCnGlobal": MessageLookupByLibrary.simpleMessage(
      "極簡國內外分流模式",
    ),
    "scriptOptMinimalMode": MessageLookupByLibrary.simpleMessage("極簡模式"),
    "scriptOptMultiplierGroups": MessageLookupByLibrary.simpleMessage("產生倍率組"),
    "scriptOptPreferCnDns": MessageLookupByLibrary.simpleMessage("優先國內 DNS 加速"),
    "scriptOptPreferIpv6Nodes": MessageLookupByLibrary.simpleMessage(
      "優先連線 IPv6 節點",
    ),
    "scriptOptProxyIpv4First": MessageLookupByLibrary.simpleMessage(
      "代理 IPv4 優先",
    ),
    "scriptOptProxyIpv6First": MessageLookupByLibrary.simpleMessage(
      "代理 IPv6 優先",
    ),
    "scriptOptRegionAutoGroups": MessageLookupByLibrary.simpleMessage(
      "產生地區自動選擇組",
    ),
    "scriptOptRemoteTools": MessageLookupByLibrary.simpleMessage("遠控工具"),
    "scriptOptResidentialGroups": MessageLookupByLibrary.simpleMessage(
      "產生家寬節點組",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage("其他設定"),
    "scriptPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "腳本只對你為其指定的設定運行（預設不指定）。它能讀取並改寫該設定的全部內容，包括節點憑據，但不能聯網或存取檔案。只指定你信任的腳本。",
    ),
    "search": MessageLookupByLibrary.simpleMessage("搜尋"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("搜尋圖示"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage("搜尋規則集"),
    "searchServices": MessageLookupByLibrary.simpleMessage("搜尋服務名稱"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secretCopied": MessageLookupByLibrary.simpleMessage("密碼已複製到剪貼簿"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全選"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage("選擇備份版本"),
    "selectIcon": MessageLookupByLibrary.simpleMessage("選擇圖示"),
    "selected": MessageLookupByLibrary.simpleMessage("已選擇"),
    "selectedCountTitle": m122,
    "serviceReady": MessageLookupByLibrary.simpleMessage("服務已就緒"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("服務正在執行中"),
    "serviceStartStopFailed": m123,
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "無法授予檔案能力，已回退到 setuid",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "未安裝 setcap，已回退到 setuid",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("共享位址"),
    "show": MessageLookupByLibrary.simpleMessage("顯示"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("顯示隱藏策略"),
    "showMenu": MessageLookupByLibrary.simpleMessage("打開選單"),
    "showPanel": MessageLookupByLibrary.simpleMessage("顯示視窗"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("連動開關"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage("首頁顯示獨立的開關按鈕"),
    "shrink": MessageLookupByLibrary.simpleMessage("緊湊"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("懸浮面板"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("觸發延遲"),
    "sidebarFlyoutDelayDesc": MessageLookupByLibrary.simpleMessage(
      "指標在導航上懸停多久後彈出浮層選單。",
    ),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage("顯示導航懸浮卡片設定"),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("顯示入口"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "僅在非「更多」頁面展示",
    ),
    "sidebarToggle": MessageLookupByLibrary.simpleMessage("展開或收起側邊欄"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("靜默啟動"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage("不打開軟體直接在背景啟動"),
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("跳過網域"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage("名單裡的域名不做流量識別，直接放行"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("跳過目標 IP"),
    "skipDstAddressDesc": MessageLookupByLibrary.simpleMessage(
      "發往這些 IP 的連接不做流量識別",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("跳過本機驗證"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage("允許本機免密存取代理"),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("跳過來源 IP"),
    "skipSrcAddressDesc": MessageLookupByLibrary.simpleMessage(
      "來自這些 IP 的連接不做流量識別",
    ),
    "slow": MessageLookupByLibrary.simpleMessage("慢"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("智慧啟停"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage("連線指定網路後停止代理服務"),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "智慧啟停服務執行中",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("智慧延遲"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "仅在網路成功連線以後啟動",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("按網路分開記錄"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "家裡 Wi-Fi 和行動數據各記各的健康度",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage("切換靈敏度"),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("靈敏"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "有更好節點就盡快換",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage("均衡"),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "適合大多數網路，推薦",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("遲鈍"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "很少換，只有明顯更好才換",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("智能接管"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "自動優選按 7 天健康度選節點，不只看單次最快",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("嗅探網域"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("每行一個地址"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("修改網域嗅探配置"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("每行一個網域"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("連接埠"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "例如: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("狀態"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage("開啟嗅探服務設定"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks 連接埠"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("來源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("來源 IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊代理"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊規則"),
    "speedTest": MessageLookupByLibrary.simpleMessage("網速測試"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("重新測速"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage("更換出站"),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "確定清空全部測速記錄？",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("連線中"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("連線方式"),
    "speedTestConnectionsDesc": m124,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage("未啟動 · 直連測速"),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "測速伺服器由網路上公開的第三方提供，特別感謝 Apple、Cloudflare 以及 Speedtest by Ookla。",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("已用流量"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("測試時長"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage("測速服務不可用"),
    "speedTestErrorBlockedDesc": m125,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "請檢查出站是否可用後重試",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage("測速請求被規則攔截"),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "目前規則將測速網域指向了 REJECT，可更換出站後重試",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage("連線測速服務逾時"),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法連線測速服務",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("出站節點"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("跟隨規則"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("測速記錄"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage("暫無測速記錄"),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "保留 14 天",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("抖動"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage("負載延遲"),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("手動指定"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "目前正在使用行動數據，一次測速可能消耗數百 MB 流量，是否繼續？",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("多執行緒"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("出站"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("丟包"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage("正在探測出站…"),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("協定"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 基於 QUIC (UDP)，不可用時依次回退到 HTTP/2、（HTTP/2 不可用時）HTTP/1.1",
    ),
    "speedTestProtocolFallback": m126,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("網路品質"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("準備就緒"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage("即時速率"),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage("響應性"),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("路由規則"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("測速伺服器"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "自動選擇 Speedtest 伺服器",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage("測速設定"),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("單執行緒"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("開始測速"),
    "speedTestStreams": m127,
    "speedTestSwitchProvider": m128,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "使用系統 DNS 解析",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後，強制使用系統 DNS 來解析選中的測速伺服器，這在某些情況下會很有用",
    ),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("圓盤翻轉"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("流光旋繞"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("方圓化境"),
    "stackMode": MessageLookupByLibrary.simpleMessage("堆疊模式"),
    "stageAttention": MessageLookupByLibrary.simpleMessage("留意"),
    "stageDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "stageExit": MessageLookupByLibrary.simpleMessage("出口 / 目標"),
    "stageFailed": MessageLookupByLibrary.simpleMessage("斷在這裡"),
    "stageGroup": MessageLookupByLibrary.simpleMessage("策略組"),
    "stageNode": MessageLookupByLibrary.simpleMessage("節點 / 真鏈式"),
    "stageOk": MessageLookupByLibrary.simpleMessage("正常"),
    "stageProcess": MessageLookupByLibrary.simpleMessage("行程 / 應用"),
    "stageRule": MessageLookupByLibrary.simpleMessage("規則"),
    "stageUnknown": MessageLookupByLibrary.simpleMessage("無證據"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "start": MessageLookupByLibrary.simpleMessage("啟動"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage("關閉時文字"),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("開啟時文字"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("描邊"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage("個人化顯示"),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("樣式"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("淡色"),
    "startTest": MessageLookupByLibrary.simpleMessage("延遲測試"),
    "startVpn": MessageLookupByLibrary.simpleMessage("正在啟動"),
    "status": MessageLookupByLibrary.simpleMessage("狀態"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("關閉後將使用系統 DNS"),
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止"),
    "storageAuditFailed": MessageLookupByLibrary.simpleMessage("統計失敗，請重試"),
    "storageAuditing": MessageLookupByLibrary.simpleMessage("正在統計儲存構成…"),
    "storageCatGeo": MessageLookupByLibrary.simpleMessage("Geo 資料"),
    "storageCatIconCache": MessageLookupByLibrary.simpleMessage("圖示快取"),
    "storageCatLogs": MessageLookupByLibrary.simpleMessage("日誌"),
    "storageCatOther": MessageLookupByLibrary.simpleMessage("其他資料"),
    "storageCatProfiles": MessageLookupByLibrary.simpleMessage("訂閱檔案"),
    "storageCatProviders": MessageLookupByLibrary.simpleMessage("訂閱資源檔案"),
    "storageCatScripts": MessageLookupByLibrary.simpleMessage("腳本"),
    "storageCatSnapshots": MessageLookupByLibrary.simpleMessage("復原快照遺留"),
    "storageCatTemp": MessageLookupByLibrary.simpleMessage("暫存檔案"),
    "storageCleared": m129,
    "storageClearing": MessageLookupByLibrary.simpleMessage("清理中…"),
    "storageEmpty": MessageLookupByLibrary.simpleMessage("暫無可統計的儲存占用"),
    "storageTotal": MessageLookupByLibrary.simpleMessage("合計"),
    "storageUsage": MessageLookupByLibrary.simpleMessage("儲存構成"),
    "storageUsageDesc": MessageLookupByLibrary.simpleMessage("逐項體積，快取可清"),
    "storeFix": MessageLookupByLibrary.simpleMessage("商店修復"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "修復 Google Play 商店下載異常",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("嚴格路由"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage("使用 TUN 嚴格路由模式"),
    "subRule": MessageLookupByLibrary.simpleMessage("子規則"),
    "subdomains": MessageLookupByLibrary.simpleMessage("子網域"),
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "subscriptionRemaining": MessageLookupByLibrary.simpleMessage("訂閱剩餘"),
    "success": MessageLookupByLibrary.simpleMessage("成功"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("開關"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage("獲取國內 IP"),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "syncAll": MessageLookupByLibrary.simpleMessage("全部同步"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage("同步動畫到其他頁面"),
    "syncFailed": MessageLookupByLibrary.simpleMessage(
      "同步失敗。請檢查網路，以及 WebDAV 位址、帳號和密碼是否正確，然後重試。",
    ),
    "system": MessageLookupByLibrary.simpleMessage("系統"),
    "systemApp": MessageLookupByLibrary.simpleMessage("系統應用程式"),
    "systemDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "systemExplicitAdapt": MessageLookupByLibrary.simpleMessage("自适应通路"),
    "systemExplicitAdaptDesc": MessageLookupByLibrary.simpleMessage(
      "发出数据却收不到回包时会立刻复查。只切换正在走流量的手动组。连续两次、并且换过探测地址仍测不通，才换节点，并放开旧节点上卡住的连接。自动测速组不再把直连当作失败后的退路。不改订阅。",
    ),
    "systemExplicitApplyState": MessageLookupByLibrary.simpleMessage(
      "设置应用状态待确认",
    ),
    "systemExplicitApplyUnconfirmed": m130,
    "systemExplicitBlockAds": MessageLookupByLibrary.simpleMessage("广告拦截"),
    "systemExplicitBlockAdsDesc": MessageLookupByLibrary.simpleMessage(
      "默认关闭。按 Mihomo 的 GEOSITE category-ads-all 分类阻断广告域名；仅替换配置中同类广告规则，其它规则保留。",
    ),
    "systemExplicitBlockTunUdp": MessageLookupByLibrary.simpleMessage(
      "阻断 VPN 内全部 UDP",
    ),
    "systemExplicitBlockTunUdpDesc": MessageLookupByLibrary.simpleMessage(
      "默认关闭。仅阻断进入本应用 TUN 的 IPv4/IPv6 UDP，包括 UDP DNS，不受路由模式影响；可能影响通话、视频、QUIC、游戏和 DNS。TCP/TLS、伪装流量与 VPN 之外不受此项保护；未启动 VPN 时不生效。",
    ),
    "systemExplicitBlockWebRtc": MessageLookupByLibrary.simpleMessage(
      "阻断 WebRTC/STUN/TURN",
    ),
    "systemExplicitBlockWebRtcDesc": MessageLookupByLibrary.simpleMessage(
      "默认关闭。按域名阻断含 stun/turn 的主机名与 Google STUN，并阻断 UDP 3478-3480、5349-5355、19302-19305；可能影响语音/视频，伪装流量不在覆盖内，不能保证阻断所有 WebRTC。",
    ),
    "systemExplicitChinaDirect": MessageLookupByLibrary.simpleMessage(
      "中国 IP 和域名直连",
    ),
    "systemExplicitChinaDirectDesc": MessageLookupByLibrary.simpleMessage(
      "按 Mihomo 的 GEOIP/GEOSITE 中国规则直连；仅替换配置中同类中国 IP/域名规则，其它规则保留。",
    ),
    "systemExplicitDirectExceptionModeDesc":
        MessageLookupByLibrary.simpleMessage(
          "中国直连、局域直连只在规则模式下生效，与全局/直连的路由方式冲突。切换后会恢复已保存的选择。拦截类选项在所有模式下都生效，不受影响。",
        ),
    "systemExplicitExceptionsInactive": MessageLookupByLibrary.simpleMessage(
      "直连例外在当前模式下未生效",
    ),
    "systemExplicitExceptionsInactiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "中国直连、局域直连只在规则模式下生效。拦截类选项（防隐私、WebRTC、广告）在所有模式下都保持生效。",
        ),
    "systemExplicitInactive": MessageLookupByLibrary.simpleMessage("当前路由选项未生效"),
    "systemExplicitInactiveDesc": MessageLookupByLibrary.simpleMessage(
      "当前模式绕过这些规则，已保存的选择将在规则模式恢复；隐私通知隐藏仍保留。",
    ),
    "systemExplicitInterceptionActive": MessageLookupByLibrary.simpleMessage(
      "拦截类选项在当前模式下生效",
    ),
    "systemExplicitInterceptionActiveDesc":
        MessageLookupByLibrary.simpleMessage(
          "防隐私、阻断 WebRTC、广告拦截在全局/直连模式下同样生效。",
        ),
    "systemExplicitIntro": MessageLookupByLibrary.simpleMessage(
      "写在脚本和配置之后，不改订阅原文。全局或直连模式会暂停规则选项，切回规则模式时恢复已保存的选择。",
    ),
    "systemExplicitLanDirect": MessageLookupByLibrary.simpleMessage(
      "局域网 IP 和域名直连",
    ),
    "systemExplicitLanDirectDesc": MessageLookupByLibrary.simpleMessage(
      "仅匹配私网/本机/链路本地网段及 .local、.lan、home.arpa；直连流量不经过代理。",
    ),
    "systemExplicitLastSwitch": MessageLookupByLibrary.simpleMessage("最近一次切换"),
    "systemExplicitLimits": MessageLookupByLibrary.simpleMessage(
      "DNS 与 VPN 断开保护范围",
    ),
    "systemExplicitLimitsDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 仅在流量经过本应用 TUN 且被 DNS 劫持/核心处理时受控；系统绕过 VPN、应用排除项及应用自行加密的 DoH/DoT 不在通用保证内。断开保护需在 Android 系统 VPN 设置中启用“始终开启”和“阻止未使用 VPN 的连接”（若系统提供）；本应用不能代替系统锁定。",
    ),
    "systemExplicitNoneYet": MessageLookupByLibrary.simpleMessage("还没有切换"),
    "systemExplicitPrivacy": MessageLookupByLibrary.simpleMessage("防隐私"),
    "systemExplicitPrivacyDesc": MessageLookupByLibrary.simpleMessage(
      "通知不显示配置名，并阻断局域网发现。",
    ),
    "systemExplicitRecommend": MessageLookupByLibrary.simpleMessage("推薦組合"),
    "systemExplicitRecommendAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "推薦組合已全部開啟",
    ),
    "systemExplicitRecommendDesc": MessageLookupByLibrary.simpleMessage(
      "一鍵開啟推薦組合：防隱私、阻斷常見 WebRTC 洩漏、廣告攔截；其餘開關的現有狀態保持不變。自動設定系統 DNS 位於「設定 → 網路」，僅在桌面端生效。",
    ),
    "systemExplicitRecommendEnabled": MessageLookupByLibrary.simpleMessage(
      "推薦組合已開啟",
    ),
    "systemExplicitRuleModeDesc": MessageLookupByLibrary.simpleMessage(
      "此选项需要规则模式。切换后会恢复已保存的系统显式路由选项。",
    ),
    "systemExplicitRuleModeNotApplied": MessageLookupByLibrary.simpleMessage(
      "未切换到规则模式，选项未启用。",
    ),
    "systemExplicitRuleModeTitle": MessageLookupByLibrary.simpleMessage(
      "切换到规则模式？",
    ),
    "systemExplicitSubtitle": MessageLookupByLibrary.simpleMessage(
      "自适应通路、防隐私、中国直连",
    ),
    "systemExplicitSwitch": MessageLookupByLibrary.simpleMessage("切换"),
    "systemExplicitTitle": MessageLookupByLibrary.simpleMessage("中國自適應性"),
    "systemExplicitTurnOnRecommended": MessageLookupByLibrary.simpleMessage(
      "開啟推薦組合",
    ),
    "systemFont": MessageLookupByLibrary.simpleMessage("系統字體"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系統代理"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("與虛擬網卡雙開為預設分工"),
    "systemProxyRecovered": MessageLookupByLibrary.simpleMessage(
      "已清除異常退出殘留的系統代理",
    ),
    "tailscale": MessageLookupByLibrary.simpleMessage("Tailscale"),
    "tailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage("接受子网路由"),
    "tailscaleAcceptRoutesConflictNote": MessageLookupByLibrary.simpleMessage(
      "已開啟「接受子網路由」，同時「繞過私有網路」也開著：私有子網路由可能被繞過而無法存取。",
    ),
    "tailscaleAcceptRoutesDesc": MessageLookupByLibrary.simpleMessage(
      "访问设备背后的局域网，默认关。",
    ),
    "tailscaleAdvanced": MessageLookupByLibrary.simpleMessage("進階"),
    "tailscaleApplyFailed": m131,
    "tailscaleAuthKey": MessageLookupByLibrary.simpleMessage("Auth Key"),
    "tailscaleAuthKeyDesc": MessageLookupByLibrary.simpleMessage("备选登录，一般不用。"),
    "tailscaleAuthKeyEmpty": MessageLookupByLibrary.simpleMessage(
      "先貼上 auth key，再打開開關。點 ⓘ 指引看在哪裡建立。",
    ),
    "tailscaleAuthKeyFormatWarn": MessageLookupByLibrary.simpleMessage(
      "这看起来不像 Tailscale auth key（tskey-auth-...）。已按原样保存；若连接失败，请核对密钥。",
    ),
    "tailscaleAuthKeyHint": MessageLookupByLibrary.simpleMessage(
      "貼上 auth key（tskey-auth-...）",
    ),
    "tailscaleAuthKeyRetired": MessageLookupByLibrary.simpleMessage(
      "保存的 Auth Key 已退役（已登入、已失效或已登出後自動停用），不會再被發送。用瀏覽器登入即可；要再用密鑰，重新儲存一次。",
    ),
    "tailscaleCanExitNode": MessageLookupByLibrary.simpleMessage("可作出口"),
    "tailscaleChangeReconnect": MessageLookupByLibrary.simpleMessage(
      "修改此設定將重新連接 Tailscale。",
    ),
    "tailscaleChangeReconnectTitle": MessageLookupByLibrary.simpleMessage(
      "重新連接？",
    ),
    "tailscaleChangeRelogin": MessageLookupByLibrary.simpleMessage(
      "修改此設定將重新連接 Tailscale，並需要重新登入。",
    ),
    "tailscaleConnectingHint": MessageLookupByLibrary.simpleMessage(
      "正在連接你的 tailnet…",
    ),
    "tailscaleControlCustom": MessageLookupByLibrary.simpleMessage(
      "自定义（在下面填地址）",
    ),
    "tailscaleControlOfficial": MessageLookupByLibrary.simpleMessage(
      "官方（Tailscale）",
    ),
    "tailscaleControlOfflineHint": MessageLookupByLibrary.simpleMessage(
      "還沒連上 Tailscale 控制面，本機其實未真正連接，出口也未生效；上網流量先經代理回落。若長時間不恢復，請重新登入。",
    ),
    "tailscaleControlServer": MessageLookupByLibrary.simpleMessage("控制服务器"),
    "tailscaleControlUrl": MessageLookupByLibrary.simpleMessage("控制伺服器位址"),
    "tailscaleControlUrlDesc": MessageLookupByLibrary.simpleMessage(
      "登录服务器，默认官方不用动。",
    ),
    "tailscaleCurrentExitNode": MessageLookupByLibrary.simpleMessage("目前出口"),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage("加入你的 tailnet"),
    "tailscaleDisableConfirm": MessageLookupByLibrary.simpleMessage(
      "本機將斷開與 tailnet 的連接；設定與登入狀態會保留，下次打開直接恢復。",
    ),
    "tailscaleDisableConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "關閉 Tailscale？",
    ),
    "tailscaleEnable": MessageLookupByLibrary.simpleMessage("連接 Tailscale"),
    "tailscaleEnableDesc": MessageLookupByLibrary.simpleMessage(
      "加入你的设备网络，默认关。",
    ),
    "tailscaleEphemeral": MessageLookupByLibrary.simpleMessage("临时设备"),
    "tailscaleEphemeralDesc": MessageLookupByLibrary.simpleMessage(
      "默认关，保留设备，不用动。",
    ),
    "tailscaleExitActiveDesc": m132,
    "tailscaleExitDialFailingDesc": MessageLookupByLibrary.simpleMessage(
      "出口未生效：經出口的連接連續失敗，請檢查前置代理與網路，或選「無」恢復代理分流。",
    ),
    "tailscaleExitGrantGuideAction": MessageLookupByLibrary.simpleMessage(
      "去複製授權（已填本裝置名）",
    ),
    "tailscaleExitNode": MessageLookupByLibrary.simpleMessage("出口節點"),
    "tailscaleExitNodeAllowLan": MessageLookupByLibrary.simpleMessage(
      "出口节点：允许局域网访问",
    ),
    "tailscaleExitNodeAllowLanDesc": MessageLookupByLibrary.simpleMessage(
      "用出口时仍通本地局域网，默认开。",
    ),
    "tailscaleExitNodeClear": MessageLookupByLibrary.simpleMessage(
      "清除已儲存的出口節點",
    ),
    "tailscaleExitNodeDesc": MessageLookupByLibrary.simpleMessage(
      "可选。让上网流量经你 tailnet 里的一台设备出去，而不是走代理",
    ),
    "tailscaleExitNodeManual": MessageLookupByLibrary.simpleMessage("手動輸入"),
    "tailscaleExitNodeManualHint": MessageLookupByLibrary.simpleMessage(
      "裝置名稱或 tailnet 位址",
    ),
    "tailscaleExitNodeMismatch": MessageLookupByLibrary.simpleMessage(
      "已儲存的出口節點與目前實際使用的不一致。",
    ),
    "tailscaleExitNodeNoDevice": MessageLookupByLibrary.simpleMessage("無可用裝置"),
    "tailscaleExitNodeNone": MessageLookupByLibrary.simpleMessage(
      "無（僅存取 tailnet）",
    ),
    "tailscaleExitNodeNoneReason": MessageLookupByLibrary.simpleMessage(
      "還沒有上線且已批准的出口裝置。在 Tailscale 管理後台批准一台（Machines -> Edit route settings -> Use as exit node）後回來再看。",
    ),
    "tailscaleExitNodeNotConnected": MessageLookupByLibrary.simpleMessage(
      "先連接上才能看到出口裝置",
    ),
    "tailscaleExitNodeSwitching": MessageLookupByLibrary.simpleMessage("切換中…"),
    "tailscaleExitNotGrantedDesc": MessageLookupByLibrary.simpleMessage(
      "出口未生效：tailnet 策略還沒授予本裝置經出口上網（缺 autogroup:internet），出口路由到不了本機。請在 Tailscale 管理後台確認出口裝置已開啟 Use as exit node，並在 Access controls 加一條目的地為 autogroup:internet 的 grant。授予後會自動生效；期間走代理分流。",
    ),
    "tailscaleExitPausedDesc": MessageLookupByLibrary.simpleMessage(
      "出口已選但 Tailscale 未連接：上網流量先走代理分流，連上後自動經出口出去。",
    ),
    "tailscaleExitRelayUnreachableDesc": MessageLookupByLibrary.simpleMessage(
      "中繼不可達，出口未生效：請檢查前置代理與網路（換一個前置節點或網路後再看），中繼恢復後會自動經出口出去。",
    ),
    "tailscaleExitUnverifiedDesc": m133,
    "tailscaleFrontProxy": MessageLookupByLibrary.simpleMessage("前置代理"),
    "tailscaleFrontProxyAuto": MessageLookupByLibrary.simpleMessage(
      "自動（只走代理，預設代理群組）",
    ),
    "tailscaleFrontProxyDesc": MessageLookupByLibrary.simpleMessage(
      "连服务器走哪条路，默认不用动。",
    ),
    "tailscaleFrontProxyDirect": MessageLookupByLibrary.simpleMessage(
      "直连（无前置代理）",
    ),
    "tailscaleFrontProxyDirectFirst": MessageLookupByLibrary.simpleMessage(
      "直連優先，代理兜底（預設）",
    ),
    "tailscaleGroupLogin": MessageLookupByLibrary.simpleMessage("登入"),
    "tailscaleGroupRouting": MessageLookupByLibrary.simpleMessage("路由"),
    "tailscaleGroupSelf": MessageLookupByLibrary.simpleMessage("本機"),
    "tailscaleGuideAcceptRoutesBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：能不能存取別的裝置共享出來的整個區域網路，比如經家裡電腦存取家裡所有裝置。\n預設：關。只有你在別的裝置上設定了子網路共享才開。\n怎麼操作：1. 在共享的那台裝置上公布子網路路由。2. 後台 Machines 裡批准這條路由。3. 回這裡打開開關。\n動了會怎樣：共享子網路裡的位址從這台裝置就能存取了。連接中改動會重連 Tailscale。\n常見問題：共享網路還是不通，先查路由批沒批、共享裝置在不線上。若同時開了「繞過私有路由」，私有子網路可能被繞過而始終不通，頁面會提示這個組合。",
    ),
    "tailscaleGuideAcceptRoutesTitle": MessageLookupByLibrary.simpleMessage(
      "接受子網路路由",
    ),
    "tailscaleGuideControlServerBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：由哪台伺服器協調你的裝置網路——Tailscale 官方的，或你自建的（如 Headscale）。\n預設：官方（Tailscale）。絕大多數人不用動。\n怎麼操作：點這一行選「官方」；或選「自訂」，按你的伺服器給的位址原樣填 https 位址。\n動了會怎樣：換伺服器會重連並要在新伺服器重新登入；另一台伺服器上的裝置看不到。\n常見問題：位址填錯會卡在登入之前，改回「官方」即可。自訂伺服器只用自己建的或信得過的，它協調你的整個裝置網路。",
    ),
    "tailscaleGuideControlServerTitle": MessageLookupByLibrary.simpleMessage(
      "控制伺服器",
    ),
    "tailscaleGuideCreateKeyBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：不用瀏覽器、改用金鑰登入的備選方式，一般人用不上。\n預設：留空，正常走瀏覽器登入。\n怎麼操作：1. 打開 login.tailscale.com 登入。2. 進 Settings → Keys → Generate auth key。3. Reusable 開、Ephemeral 關，生成後複製（只顯示一次）。4. 回本應用點 Auth Key，貼上並確認。\n動了會怎樣：儲存金鑰會重連並用它登入；登入成功後金鑰即退役、不會再傳送，想再用要重新貼上儲存。\n常見問題：金鑰過期、被撤銷或已用過，狀態會停在「需要登入」——改用瀏覽器登入，或重新生成一把。金鑰只加密存本機。",
    ),
    "tailscaleGuideCreateKeyTitle": MessageLookupByLibrary.simpleMessage(
      "备选：用密钥登录（一般不用）",
    ),
    "tailscaleGuideEphemeralBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：這台裝置在裝置列表裡是不是臨時的。\n預設：關，保留裝置。自己的手機電腦就該關，不用動。\n怎麼操作：只有用完即棄、不想事後清理的裝置才開；點開關並確認重連。\n動了會怎樣：開著時裝置離線就從列表消失，每次重連都是新裝置、可能要重新批准。開關切換都會重連並需要重新登入。\n常見問題：這台裝置老是變成新裝置、反覆要批准，多半是這個開關開著——關掉再登入一次。",
    ),
    "tailscaleGuideEphemeralTitle": MessageLookupByLibrary.simpleMessage(
      "臨時裝置",
    ),
    "tailscaleGuideExitNodeAllowLanBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：用出口節點上網時，這台裝置還能不能直達本地區域網路（路由器頁面、印表機、NAS）。\n預設：開，不用動。\n怎麼操作：只在狀態詳情頁選了出口節點時才起作用。只有想讓本地位址也全走出口節點時才關。\n動了會怎樣：關掉後，出口節點生效期間本地裝置可能打不開。連接中改動會重連 Tailscale。\n常見問題：選了出口節點後路由器頁面打不開，把這個打開。沒選出口節點時它不起任何作用。",
    ),
    "tailscaleGuideExitNodeAllowLanTitle": MessageLookupByLibrary.simpleMessage(
      "出口節點：允許區域網路存取",
    ),
    "tailscaleGuideExitNodeBody": MessageLookupByLibrary.simpleMessage(
      "想让上网流量经自己一台设备（比如家里电脑）出去：1. 那台设备开启「作为出口节点」。2. 后台 Machines 里批准它的 Use as exit node。3. 回这里在「出口节点」选它；选「无」恢复代理分流。\n若选了却提示未授权（你改过访问策略时才会）：后台 Access controls 里照抄加一条，只授权本设备：{\"src\": [\"本设备名\"], \"dst\": [\"autogroup:internet\"], \"ip\": [\"*\"]}，把「本设备名」换成本页显示的设备名，保存即可，不用改其他规则。\n資料流向：選了出口後，應用會定期經出口向公共 anycast 解析位址（如 1.1.1.1、8.8.8.8）發無載荷的 TCP 連線探活，確認出口真的能通；對方只看到出口裝置的位址，不帶你的流量內容和網域。不選出口就不探。",
    ),
    "tailscaleGuideExitNodeTitle": MessageLookupByLibrary.simpleMessage(
      "可选：出口节点",
    ),
    "tailscaleGuideFrontProxyBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：Tailscale 自己連伺服器（登入和中繼）走哪條路。不影響你平時上網流量走哪。\n預設：「直連優先，代理兜底」。先試直連；約一秒內連不上，自動改走預設代理群組。哪條先通就用哪條，所以登入不會因為直連不通而卡住。\n怎麼操作：保持預設即可。確有需要才改：「自動（只走代理）」永遠走預設代理群組；「直連」永遠不用代理；選某個群組或節點就永遠走它。點這一行選擇；連接中改動會重連 Tailscale。\n動了會怎樣：狀態詳情頁會顯示實際在走的路（直連，或代理名），不只是設定值。直連通時登入更快，Tailscale 自己的連接也不占代理。\n常見問題：改完卡在「需要登入」或「連接中」，說明選的路到不了伺服器，改回「直連優先」。伺服器直連不通的網路裡選「直連」必然失敗，兜底就是為這種情況準備的。",
    ),
    "tailscaleGuideFrontProxyTitle": MessageLookupByLibrary.simpleMessage(
      "前置代理：Tailscale 自己怎麼連伺服器",
    ),
    "tailscaleGuideHostnameBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：這台裝置在裝置列表裡顯示的名字，也是其他裝置找它用的名字。\n預設：自動，按平台生成（如 angelamihomo-android）。想好認才改。\n怎麼操作：點這一行，輸入名字（字母、數字、連字號，不能以連字號開頭或結尾），確認。清空即恢復自動。\n動了會怎樣：改名會重連並需要重新登入，後台裡可能多出一條新裝置記錄，舊的可在後台刪掉。\n常見問題：名字和別的裝置重了，伺服器會自動加後綴。改完其他裝置按名字找不到它時，去狀態詳情頁核對新名字。",
    ),
    "tailscaleGuideHostnameTitle": MessageLookupByLibrary.simpleMessage("裝置名稱"),
    "tailscaleGuideLogoutBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：讓這台裝置退出你的裝置網路。只在已連接時出現這一行。\n預設：不用設定，重新啟動也保持登入。\n怎麼操作：點「登出」並確認。想回來時打開開關，重新用瀏覽器登入。\n動了會怎樣：本裝置斷開，其他裝置再也找不到它；這裡的設定保留。已儲存的金鑰在登出時退役，不會悄悄把裝置又登回去。\n常見問題：只是臨時斷開不用登出，用主開關即可，還保留登入。換帳號或把裝置給別人時才用登出。",
    ),
    "tailscaleGuideLogoutTitle": MessageLookupByLibrary.simpleMessage("登出"),
    "tailscaleGuideMagicDnsBody": MessageLookupByLibrary.simpleMessage(
      "连上后可用设备名字（如 my-pc.xxx.ts.net）访问，不用记地址。解析不了时检查后台 MagicDNS 是否开启、对方是否在线。",
    ),
    "tailscaleGuideMagicDnsTitle": MessageLookupByLibrary.simpleMessage(
      "用名字访问设备",
    ),
    "tailscaleGuideOverviewSubtitle": MessageLookupByLibrary.simpleMessage(
      "三步連上 · 其餘照舊走代理 · 預設不用動",
    ),
    "tailscaleGuideOverviewTitle": MessageLookupByLibrary.simpleMessage(
      "連上自己的裝置，不用另裝應用",
    ),
    "tailscaleGuidePasteBody": MessageLookupByLibrary.simpleMessage(
      "1. 打开「连接 Tailscale」开关。2. 点「在浏览器打开并登录」，用你的 Tailscale 账号登录并确认。3. 回到本应用，等状态变成「已连接」。就这么简单：设备名、分流全自动，不用写规则。访问自己设备走 Tailscale，其余照旧走代理。",
    ),
    "tailscaleGuidePasteTitle": MessageLookupByLibrary.simpleMessage(
      "三步连上（推荐）",
    ),
    "tailscaleGuideSelfHostBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：連線總走中繼且延遲高時，可自建 DERP 中繼；不想用官方帳號時，可自建 Headscale 控制伺服器。\n預設：都不用建，官方中繼與官方伺服器開箱可用。\n怎麼操作：DERP 按官方 derper 文件部署一台帶網域與憑證的伺服器，再在管理後台的 DERP map 裡加入它；Headscale 按其文件部署後，在本頁「控制伺服器」選自訂、填它的 https 地址，再用瀏覽器或 auth key 登入。\n動了會怎樣：自建 DERP 只改變中繼路徑，不改變裝置身分；換控制伺服器等於換一個裝置網路，要在新伺服器重新登入，原網路的裝置看不到。\n常見問題：自建伺服器只用自己建的或信得過的，它協調整個裝置網路。備份不含本裝置金鑰與登入狀態，登出即清淨；換裝置或重裝後需重新登入，裝置名相同則地址通常不變。",
    ),
    "tailscaleGuideSelfHostTitle": MessageLookupByLibrary.simpleMessage(
      "自建 DERP / Headscale",
    ),
    "tailscaleGuideStatusBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：這台裝置現在到底有沒有真正連上你的裝置網路。\n預設：不用設定，每幾秒自動重新整理。\n怎麼操作：點狀態行進詳情頁，看帳號、流量、本裝置、出口節點和全部裝置。在瀏覽器登入完回來盯著這一行，它會自己變成「已連接」。\n動了會怎樣：「已連接」表示真的聯繫上了伺服器、裝置也同步到了；「連接中」是還在連；「需要登入」是沒登入或登入被拒；「等待批准」要管理員在後台 Machines 裡批准這台裝置。\n常見問題：一直「連接中」，先確認代理本身是通的，再重進本頁。這裡說已連接、後台卻顯示離線時，以後台為準，去詳情頁重新登入。",
    ),
    "tailscaleGuideStatusTitle": MessageLookupByLibrary.simpleMessage(
      "狀態：每個詞是什麼意思",
    ),
    "tailscaleGuideTitle": MessageLookupByLibrary.simpleMessage("Tailscale 指引"),
    "tailscaleGuideTroubleBody": MessageLookupByLibrary.simpleMessage(
      "登录没反应：重新获取登录链接再打开。\n等待批准：后台 Machines 里批准这台设备。\n超时：先让代理连通，再点「立即检查」。\n某台设备没回应：确认它在线。\n关开关即断开；下次开不用重新登录。",
    ),
    "tailscaleGuideTroubleTitle": MessageLookupByLibrary.simpleMessage(
      "连不上时怎么办",
    ),
    "tailscaleGuideUsesBody": MessageLookupByLibrary.simpleMessage(
      "先分清兩件事：存取自己的電腦不用選出口節點，連上後按裝置名或位址直接存取即可；選出口節點是讓全部上網流量經那台裝置出去。裝置名和位址在狀態詳情頁點開那台裝置就能看到，名字打不開時換位址試。\n1. 用電腦上的本機大模型：電腦先啟動 Ollama、LM Studio 等服務，並在服務設定裡允許其他裝置存取（只監聽本機 127.0.0.1 時手機連不上），防火牆彈出時允許。手機瀏覽器或聊天應用裡填 http://電腦名:11434（Ollama）；要用 OpenAI 相容介面填 http://電腦名:11434/v1。LM Studio 常用連接埠 1234，以它介面顯示的為準。模型在電腦上跑，手機只發問題、收回答，不用把資料發給雲端。\n2. 傳檔案、看電腦檔案：電腦把資料夾設為共享（Windows：資料夾右鍵 → 內容 → 共用；Mac：系統設定 → 一般 → 共享 → 檔案共享），手機檔案管理員選 SMB/網路儲存，位址填 smb://電腦名/共享名，輸入電腦帳號密碼。NAS 同理，填 NAS 的裝置名即可。\n3. 遠端桌面：Windows 專業版在設定裡開啟遠端桌面，手機裝遠端桌面應用，位址填電腦名，登入電腦帳號；Mac 開啟螢幕共享後用 VNC 應用連電腦名。電腦要保持開機、不休眠。\n4. 存取家裡區域網路裝置：路由器、印表機、攝影機、NAS 在電腦背後時，讓電腦共享子網路路由，再回本應用打開「接受子網路路由」（步驟見該章節），之後按它們原來的區域網路位址存取。\n5. 出口節點首選近裝置：選出口時優先選離你近、線上穩定、最好有線聯網的裝置，如身邊的電腦；哪怕最終出口 IP 和遠方伺服器一樣，第一段路近，整體也更快、更不卡。遠方伺服器只作備用。日常上網想最快，選「無」恢復代理分流。\n6. 其他常用：預覽電腦上正在開發的網頁填 http://電腦名:連接埠；SSH 登入電腦、連家裡遊戲伺服器、備份照片到 NAS，都是把位址換成裝置名，其餘照舊。\n安全：只連自己的裝置；共享和遠端桌面設強密碼，不用的共享關掉；不要為這些服務在路由器上做連接埠轉發到公網，經 Tailscale 存取已經夠了。\n打不開時按序查：兩台裝置都線上 → 服務已啟動且允許其他裝置存取 → 防火牆放行 → 連接埠填對 → 名字換位址再試。",
    ),
    "tailscaleGuideUsesTitle": MessageLookupByLibrary.simpleMessage(
      "常用玩法：大模型、檔案、遠端桌面、區域網路",
    ),
    "tailscaleGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "是什麼：不用另裝 Tailscale 應用，這台裝置就能加入你自己的裝置網路，存取家裡的電腦等裝置。\n預設：關閉。不開，什麼都不發。\n怎麼操作：1. 打開「連接 Tailscale」開關。2. 點狀態行，打開瀏覽器登入連結並登入。3. 回到本應用，等狀態變成「已連接」。\n動了會怎樣：關開關即斷開；設定和登入都保留，下次開不用重新登入。連接中改設定會先問你，因為 Tailscale 要重連。\n常見問題：這台裝置已裝 Tailscale 應用的，二選一，不要同時開。登入憑證只加密存在本機，不進備份、日誌打碼。",
    ),
    "tailscaleGuideWhatTitle": MessageLookupByLibrary.simpleMessage("这是做什么的"),
    "tailscaleHealthWarning": MessageLookupByLibrary.simpleMessage("健康警告"),
    "tailscaleHostname": MessageLookupByLibrary.simpleMessage("裝置名"),
    "tailscaleHostnameAuto": MessageLookupByLibrary.simpleMessage("自動"),
    "tailscaleHostnameDesc": m134,
    "tailscaleIdleHint": MessageLookupByLibrary.simpleMessage(
      "已啟用，但代理尚未啟動；啟動代理後本頁會自動連接。",
    ),
    "tailscaleInvalidControlUrl": MessageLookupByLibrary.simpleMessage(
      "请输入完整的 http(s) 地址，或留空使用 Tailscale 官方。",
    ),
    "tailscaleInvalidHostname": MessageLookupByLibrary.simpleMessage(
      "设备名只能用字母、数字和连字符，且不能以连字符开头或结尾。",
    ),
    "tailscaleKeyExpiryExpired": MessageLookupByLibrary.simpleMessage(
      "本裝置金鑰已到期，請重新登入，或在管理後台關閉金鑰到期。",
    ),
    "tailscaleKeyExpirySoon": m135,
    "tailscaleLastDialFailure": m136,
    "tailscaleLogin": MessageLookupByLibrary.simpleMessage("登入"),
    "tailscaleLoginFailed": MessageLookupByLibrary.simpleMessage(
      "沒拿到登入連結，請檢查網絡後重試；也可以複製連結到瀏覽器開啟。",
    ),
    "tailscaleLoginFrontPath": m137,
    "tailscaleLoginHint": MessageLookupByLibrary.simpleMessage(
      "在瀏覽器完成登入後，本頁自動連上，無需填寫金鑰。",
    ),
    "tailscaleLoginKeyHint": MessageLookupByLibrary.simpleMessage(
      "已儲存 Auth Key，正在用它登入。若長時間停在需要登入，密鑰可能已過期或被撤銷——請用瀏覽器登入，或換一個新密鑰。",
    ),
    "tailscaleLoginLink": MessageLookupByLibrary.simpleMessage("浏览器登录链接"),
    "tailscaleLoginLinkCopied": MessageLookupByLibrary.simpleMessage("登录链接已复制"),
    "tailscaleLoginLinkCopy": MessageLookupByLibrary.simpleMessage("复制登录链接"),
    "tailscaleLoginLinkDesc": MessageLookupByLibrary.simpleMessage(
      "点刷新获取登录链接，再打开登录",
    ),
    "tailscaleLoginLinkExpiredHint": MessageLookupByLibrary.simpleMessage(
      "連結失效時點「取得新連結」重新取得。",
    ),
    "tailscaleLoginLinkGet": MessageLookupByLibrary.simpleMessage(
      "获取 / 重新获取登录链接",
    ),
    "tailscaleLoginLinkNotReady": MessageLookupByLibrary.simpleMessage(
      "還沒拿到登入連結。先點「登入」等連結出來，再複製。",
    ),
    "tailscaleLoginLinkOpen": MessageLookupByLibrary.simpleMessage("在浏览器打开并登录"),
    "tailscaleLoginLinkReady": MessageLookupByLibrary.simpleMessage(
      "登入連結已就緒——可複製，或點「登入」直接開啟。",
    ),
    "tailscaleLoginNewLink": MessageLookupByLibrary.simpleMessage("取得新連結"),
    "tailscaleLogout": MessageLookupByLibrary.simpleMessage("退出登录"),
    "tailscaleLogoutConfirm": MessageLookupByLibrary.simpleMessage(
      "登出後本機將離開 tailnet，需要重新登入才能連上。",
    ),
    "tailscaleLogoutFailed": m138,
    "tailscaleLogoutKeyWarn": MessageLookupByLibrary.simpleMessage(
      "你是用認證金鑰登入的非臨時裝置：登出後該金鑰將失效。",
    ),
    "tailscaleMagicDnsSuffix": m139,
    "tailscaleOffHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale 未開啟，在設定裡打開開關即可加入你的 tailnet。",
    ),
    "tailscaleOfflineCount": m140,
    "tailscaleOnlineCount": m141,
    "tailscalePeerAddresses": MessageLookupByLibrary.simpleMessage("位址"),
    "tailscalePeerDnsName": MessageLookupByLibrary.simpleMessage("域名"),
    "tailscalePeerKeyExpiry": MessageLookupByLibrary.simpleMessage("金鑰到期"),
    "tailscalePeerLastSeen": MessageLookupByLibrary.simpleMessage("最後上線"),
    "tailscalePeerNotExit": MessageLookupByLibrary.simpleMessage("不能作出口"),
    "tailscalePeerOffline": MessageLookupByLibrary.simpleMessage("離線"),
    "tailscalePeerOnline": MessageLookupByLibrary.simpleMessage("上線"),
    "tailscalePeerOs": MessageLookupByLibrary.simpleMessage("系統"),
    "tailscalePeerPathDirect": MessageLookupByLibrary.simpleMessage("直連"),
    "tailscalePeerPathPeerRelay": MessageLookupByLibrary.simpleMessage(
      "經 peer 中繼",
    ),
    "tailscalePeerPathRelay": MessageLookupByLibrary.simpleMessage("經 DERP 中繼"),
    "tailscalePeerPathUnknown": MessageLookupByLibrary.simpleMessage("路徑未建立"),
    "tailscalePeerSubnetRoutes": MessageLookupByLibrary.simpleMessage("子網路由"),
    "tailscalePhaseFailed": MessageLookupByLibrary.simpleMessage("連接失敗"),
    "tailscalePhaseIdle": MessageLookupByLibrary.simpleMessage("未啟動"),
    "tailscalePhaseNeedsApproval": MessageLookupByLibrary.simpleMessage("等待批准"),
    "tailscalePhaseNeedsLogin": MessageLookupByLibrary.simpleMessage("需要登入"),
    "tailscalePingDerp": m142,
    "tailscalePingDirect": m143,
    "tailscalePingFailed": MessageLookupByLibrary.simpleMessage("Ping 失敗"),
    "tailscalePingPeerRelay": m144,
    "tailscalePinging": MessageLookupByLibrary.simpleMessage("正在 Ping…"),
    "tailscaleReceived": MessageLookupByLibrary.simpleMessage("接收"),
    "tailscaleRelogin": MessageLookupByLibrary.simpleMessage("重新登入"),
    "tailscaleReloginConfirm": MessageLookupByLibrary.simpleMessage(
      "將登出目前登入並重新走瀏覽器登入。儲存的登入已失效（例如密鑰被撤銷）時用它。",
    ),
    "tailscaleSelfIp": m145,
    "tailscaleSent": MessageLookupByLibrary.simpleMessage("傳送"),
    "tailscaleStatus": MessageLookupByLibrary.simpleMessage("狀態"),
    "tailscaleStatusCheck": MessageLookupByLibrary.simpleMessage("立即檢查"),
    "tailscaleStatusConnected": MessageLookupByLibrary.simpleMessage("已連接"),
    "tailscaleStatusConnecting": MessageLookupByLibrary.simpleMessage("連接中…"),
    "tailscaleStatusNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "等待批准：需要在 Tailscale 管理后台批准这台设备。",
    ),
    "tailscaleStatusNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "需要登录：打开下面的登录链接完成登录，登录后本页自动连上。",
    ),
    "tailscaleStatusNotRunning": MessageLookupByLibrary.simpleMessage(
      "尚未运行：先启动代理，再查一次。",
    ),
    "tailscaleStatusOff": MessageLookupByLibrary.simpleMessage("未開啟"),
    "tailscaleStatusUnreachable": MessageLookupByLibrary.simpleMessage(
      "未能确认连接（超时）。请检查网络与 auth key 后再查一次。",
    ),
    "tailscaleSubnetRoutesCount": m146,
    "tailscaleTunOffNote": MessageLookupByLibrary.simpleMessage(
      "TUN 未開啟：開啟 TUN 前，其他應用可能無法存取 tailnet 位址。",
    ),
    "tailscaleUseBrowserLogin": MessageLookupByLibrary.simpleMessage("使用瀏覽器登入"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP 並發"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("開啟後允許 TCP 併發連接"),
    "testInterval": MessageLookupByLibrary.simpleMessage("測速間隔"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage("自動組多久重新測一輪節點"),
    "testTolerance": MessageLookupByLibrary.simpleMessage("延遲容差"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage("別的節點快出這麼多才切換"),
    "testUrl": MessageLookupByLibrary.simpleMessage("測試連結"),
    "testing": MessageLookupByLibrary.simpleMessage("檢測中"),
    "textScale": MessageLookupByLibrary.simpleMessage("文字縮放"),
    "textScaleDesc": MessageLookupByLibrary.simpleMessage(
      "縮放應用內文字大小，100% 為設計尺寸。",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("主題"),
    "themeColor": MessageLookupByLibrary.simpleMessage("主題色彩"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("設定主題色彩相關"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主題模式"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("本月"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("本週"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("靈珠躍動"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("三列"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("三星舒合"),
    "tight": MessageLookupByLibrary.simpleMessage("緊湊"),
    "time": MessageLookupByLibrary.simpleMessage("時間"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("逾時"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("太長了，最多支援 20 個字元"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS 連接埠嗅探"),
    "toastHideDetail": MessageLookupByLibrary.simpleMessage("收起原始資訊"),
    "toastViewDetail": MessageLookupByLibrary.simpleMessage("查看原始資訊"),
    "today": MessageLookupByLibrary.simpleMessage("今日"),
    "todayTraffic": MessageLookupByLibrary.simpleMessage("今日流量"),
    "toggle": MessageLookupByLibrary.simpleMessage("切換"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("調性點綴"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("最多允許 5 個規則"),
    "toolAddRuleDesc": MessageLookupByLibrary.simpleMessage(
      "給目前訂閱加一條自己的分流規則，一頁填完",
    ),
    "toolAddRuleDescShort": MessageLookupByLibrary.simpleMessage("給目前訂閱加分流規則"),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage("清空歷史"),
    "toolRuleMatchDesc": MessageLookupByLibrary.simpleMessage(
      "查一個域名或 IP 會命中哪條規則、走哪個出口",
    ),
    "toolRuleMatchDescShort": MessageLookupByLibrary.simpleMessage(
      "查域名命中的規則與出口",
    ),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage("測量下載、上傳速度與網路延遲"),
    "toolSpeedTestDescShort": MessageLookupByLibrary.simpleMessage("測下載、上傳與延遲"),
    "toolbox": MessageLookupByLibrary.simpleMessage("工具箱"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage("網路診斷調試與實用工具"),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage("拖動卡片右側的手柄調整位置"),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage("拖動手柄調整位置"),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage("拖動調整位置"),
    "tools": MessageLookupByLibrary.simpleMessage("更多"),
    "toolsSectionApp": MessageLookupByLibrary.simpleMessage("應用"),
    "toolsSectionAppearance": MessageLookupByLibrary.simpleMessage("外觀主題"),
    "toolsSectionDataPrivacy": MessageLookupByLibrary.simpleMessage("數據與隱私"),
    "toolsSectionMesh": MessageLookupByLibrary.simpleMessage("組網"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("傳輸總量"),
    "tproxyGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TPROXY 與 VPN 模式不會同時運行，切換模式必須先完整停止。停止代理時，本模式加的 ANGELA 鏈、規則與路由會被全部清掉，不留殘留。局域網與私有地址永遠不被接管。",
    ),
    "tproxyGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的設備（Magisk、KernelSU 或 APatch），並已給本應用超級用戶授權；內核需帶 iptables 的 TPROXY 目標（現代內核基本都有）。不需要額外模組。",
    ),
    "tproxyGuideScenes": MessageLookupByLibrary.simpleMessage(
      "當另一個應用已經占著 VPN 名額，或你想透過熱點共享代理時選它。它不用 TUN 設備，就能接管本機與熱點轉發的流量。",
    ),
    "tproxyGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在設定裡把運行模式選為 TPROXY（Root）。\n2. 回到首頁照常啟動代理；彈出超級用戶授權時允許。\n3. 要換模式，先停止代理，再選其它模式重新啟動。",
    ),
    "tproxyGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "啟動時報 Root 錯誤：超級用戶授權缺失或被拒，去 Root 管理器裡重新授權。\n已連接但沒流量：個別內核或其它防火牆應用會改寫 mangle 表，停掉其它代理/防火牆工具後重試。\n少數應用會識別透明代理路徑並拒絕連接：在規則裡排除它們，或改用 TUN（Root）。",
    ),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy 連接埠"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("排行"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "確定清除全部流量統計資料嗎？",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "按日、周、月看流量都用在了哪些網站、應用和節點上",
    ),
    "trafficStatsDescShort": MessageLookupByLibrary.simpleMessage(
      "按日、周、月看流量去向",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage("記錄明細"),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "記錄網域、進程、節點和規則的去向，關閉後只記錄總量",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "預設關閉。關閉時只記總量，開啟後記錄各網站、應用和節點的明細，資料只儲存在本機",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage("啟用流量統計"),
    "trafficStatsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後記錄流量用在了哪些網站、應用和節點；關閉後只記總量",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage("資料保留"),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage("顯示網站圖示"),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "從網站自身取得圖示，並快取到本機",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("趨勢"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量統計"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("托盤點擊行為"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("托盤增強"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "在系統托盤區菜單中控制代理組",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("托盤反轉"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "針對目前托盤圖示顏色取反設定",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage("請嘗試手動重新整理"),
    "tun": MessageLookupByLibrary.simpleMessage("虛擬網卡"),
    "tun2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "接管只用核心的 SOCKS5 端口，核心其餘配置不變。停止代理時會停掉助手並移除它的 TUN 設備。本模式與 VPN 模式不會同時運行。",
    ),
    "tun2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的設備，並已給本應用超級用戶授權。內置的 hev-socks5-tunnel 助手（MIT 授權）負責建立 TUN 設備，無需另裝任何東西。",
    ),
    "tun2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "相容性備選：TUN 設備由 hev-socks5-tunnel 提供，流量從核心的 SOCKS5 端口進入。當 TUN（Root）在你的內核上表現異常，或你想讓接管與核心解耦時選它。",
    ),
    "tun2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在設定裡把運行模式選為 TUN2SOCKS（Root）。\n2. 回到首頁照常啟動代理；彈出超級用戶授權時允許。\n3. 要換模式，先停止代理，再選其它模式重新啟動。",
    ),
    "tun2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "助手在啟動時退出：看應用日誌裡 hev-socks5-tunnel 的訊息；多半是上次異常退出留下的 TUN 設備，規則守護清掉後重新啟動即可。\nUDP 為主的應用（遊戲、通話）覺得卡：這條路徑多一跳，TUN（Root）或 TPROXY 更精簡。\n啟動時報 Root 錯誤：重新授權超級用戶。",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage("與系統代理雙開為預設分工"),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "啟用 TUN 虛擬網卡功能需要管理員或 Root 權限",
    ),
    "tunRootGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TUN（Root）與 VPN 模式不會同時運行。核心以 Root 運行時，安卓的 VPN 圖標與按應用 VPN 控制不適用。停止代理時核心會拆掉自己的設備與路由；異常退出後由規則守護清掃殘留。",
    ),
    "tunRootGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的設備，並已給本應用超級用戶授權。核心會自己建立 TUN 設備，不涉及 VPN 授權彈窗。",
    ),
    "tunRootGuideScenes": MessageLookupByLibrary.simpleMessage(
      "它是最接近 VPN 模式的 Root 形態：全機接管，路由由核心自己管理（auto-route 與 auto-redirect）。當 VPN 模式與其它 VPN 應用衝突，或你想讓核心而非安卓來掌管路由時選它。",
    ),
    "tunRootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在設定裡把運行模式選為 TUN（Root）。\n2. 回到首頁照常啟動代理；彈出超級用戶授權時允許。\n3. 要換模式，先停止代理，再選其它模式重新啟動。",
    ),
    "tunRootGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "啟動時報 Root 錯誤：去 Root 管理器裡重新授權超級用戶。\n部分流量沒走代理：檢查是否有其它工具占了衝突路由；在 TUN 設定裡開啟嚴格路由可收緊。\nIPv6 洩漏：在設定裡開啟 IPv6，或在 TUN 設定中排除 IPv6 路由。",
    ),
    "tunStackGvisorDesc": MessageLookupByLibrary.simpleMessage(
      "gVisor 用戶態網絡棧，功能完整、隔離性好。",
    ),
    "tunStackMipsDesc": MessageLookupByLibrary.simpleMessage(
      "輕量用戶態網絡棧，佔用低（目前預設）。",
    ),
    "tunStackMixedDesc": MessageLookupByLibrary.simpleMessage(
      "TCP 走系統棧、UDP 走 gVisor 的混合棧。",
    ),
    "tunStackSystemDesc": MessageLookupByLibrary.simpleMessage("使用作業系統內置的網絡棧。"),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "TUN 啟動失敗：虛擬網卡未能建立，目前流量不受 TUN 代理保護。請檢查管理員權限與 TUN 設定後重試；展開下方原始資訊可查看或複製。",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage("TUN 虛擬網卡位址"),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("監聽地址"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "例如: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("使用流量轉發隧道"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("轉發清單"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("網路協定"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("例如: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("代理名稱"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("例如: proxy (可選)"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("目標地址"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "例如: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage("掃碼 / 局域網導入"),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage(
      "手機掃碼或局域網推送設定檔至電視",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage("也可在手機瀏覽器中直接輸入："),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "未檢測到可用的局域網，請檢查 Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "確保手機與 TV 連接在同一 Wi-Fi 局域網",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage("使用支援的相機或瀏覽器以掃描二維碼"),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage("在網頁中粘貼訂閱連結或上傳設定檔並推送"),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage("設定檔推送成功，正在導入..."),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage("等待手機推送設定檔中..."),
    "twoColumns": MessageLookupByLibrary.simpleMessage("兩列"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "無法更新目前設定。請檢查網路、確認訂閱連結未過期，然後再點一次更新。",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("未授權"),
    "undo": MessageLookupByLibrary.simpleMessage("復原"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("統一延遲"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage("去除交握解析等額外延遲"),
    "unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("解除鎖定"),
    "unlocked": MessageLookupByLibrary.simpleMessage("已完成"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "unpin": MessageLookupByLibrary.simpleMessage("取消置頂"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateDownloadFailedReason": m147,
    "updateDownloading": MessageLookupByLibrary.simpleMessage("正在下載更新"),
    "updateInstallLaunchFailed": m148,
    "updatePartialSummary": m149,
    "updatePartialSummaryDetailed": m150,
    "updatePaused": MessageLookupByLibrary.simpleMessage("已暫停"),
    "updateTime": MessageLookupByLibrary.simpleMessage("更新時間"),
    "updateUnverifiedDownloadAnyway": MessageLookupByLibrary.simpleMessage(
      "仍用瀏覽器下載",
    ),
    "updateUnverifiedDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "無法校驗的下載",
    ),
    "updateUnverifiedDownloadUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法顯示未驗證下載警告，因此沒有開啟下載頁，以免在無提示的情況下下載未驗證檔案。請稍後重新檢查更新；若一直失敗，請自行前往 GitHub 發布頁取得安裝包，安裝前核對來源。",
    ),
    "updateUnverifiedDownloadWarning": MessageLookupByLibrary.simpleMessage(
      "應用無法驗證此版本：應用內校驗所需的簽名校驗清單或安裝包摘要缺失，因此不能像應用內更新那樣核對檔案完整性。改用瀏覽器下載時，檔案是否可信只能依賴 GitHub 網站與網路連線（TLS）本身，應用無法保證下載到的檔案未被竄改。若你不完全信任目前的網路或來源，請取消，稍後重新檢查更新；確認繼續後將開啟瀏覽器下載頁，安裝前請自行核對來源。",
    ),
    "updateVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "下載檔案校驗未通過，已刪除。請重新下載；若一直失敗，改從 GitHub 發布頁取得安裝包。",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage("正在校驗下載檔案"),
    "upload": MessageLookupByLibrary.simpleMessage("上傳"),
    "uploadSpeed": MessageLookupByLibrary.simpleMessage("上行速度"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("透過 URL 獲取設定檔"),
    "urlTip": m151,
    "usageExpiryLabel": MessageLookupByLibrary.simpleMessage("到期"),
    "usageRemainingLabel": MessageLookupByLibrary.simpleMessage("剩餘"),
    "usageStyle": MessageLookupByLibrary.simpleMessage("用量樣式"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("條形"),
    "usageStyleBarDesc": MessageLookupByLibrary.simpleMessage("以進度條顯示訂閱用量。"),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage("同心環"),
    "usageStyleConcentricDesc": MessageLookupByLibrary.simpleMessage(
      "以同心多環顯示訂閱用量。",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("圓環"),
    "usageStyleRingDesc": MessageLookupByLibrary.simpleMessage("以單圓環顯示訂閱用量。"),
    "usageTotalLabel": MessageLookupByLibrary.simpleMessage("總量"),
    "usageUsedLabel": MessageLookupByLibrary.simpleMessage("已用"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage("按配置指定腳本"),
    "useHosts": MessageLookupByLibrary.simpleMessage("使用 Hosts"),
    "useHostsDesc": MessageLookupByLibrary.simpleMessage("先查 hosts 檔案的對應關係"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("使用系統 Hosts"),
    "useSystemHostsDesc": MessageLookupByLibrary.simpleMessage(
      "系統自帶的 hosts 文件也一起生效",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage("用戶驗證"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage("未設定驗證用戶，局域網連線無需憑據"),
    "username": MessageLookupByLibrary.simpleMessage("使用者名稱"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "使用者名稱不能包含冒號",
    ),
    "value": MessageLookupByLibrary.simpleMessage("值"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("活力"),
    "view": MessageLookupByLibrary.simpleMessage("查看"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("檢視詳細 IP 資料"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("修改VPN相關設定"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "透過 VpnService 自動路由系統流量",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN 啟動失敗。請稍後再試；若反覆出現，請重新啟動應用程式。",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage("與 VPN 雙開為預設用法"),
    "vpnSystemProxyGuideBody": MessageLookupByLibrary.simpleMessage(
      "手機上 VPN 與系統代理同時開啟是正常預設用法，兩者不是二選一。\n\nVPN 把應用流量路由進核心；系統代理再給 VPN 附加一個 HTTP 代理（本機混合連接埠），讀取系統 HTTP 代理的應用會經它把請求交給核心，應用也可以忽略它，忽略的應用仍走 VPN。關掉它不會關 VPN，流量仍按 VPN 與分流規則走。\n\n安卓 10 及以上。VPN 關閉、只開系統代理時，會建立無路由的 VPN 服務只下發代理位址、不接管流量（狀態列仍會出現 VPN 圖示）：認代理的應用走核心，不認的直連。執行中改動需重啟才生效。",
    ),
    "vpnSystemProxyGuideTitle": MessageLookupByLibrary.simpleMessage(
      "安卓上的系統代理",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("重啟 VPN 後生效"),
    "wakelock": MessageLookupByLibrary.simpleMessage("亮螢幕鎖"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "本功能不需要任何特殊權限，因為它僅啟用螢幕喚醒鎖，而不是任何 CPU 喚醒鎖，應用會在後台保持必要的活躍，且螢幕不會自動熄滅，這在一些場景下會很有用",
    ),
    "wakelockToggleFailed": MessageLookupByLibrary.simpleMessage(
      "亮屏鎖切換失敗，狀態未改變",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("雙角巡遊"),
    "wave": MessageLookupByLibrary.simpleMessage("波浪起伏"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("波瀾疊轉"),
    "weakNetwork": MessageLookupByLibrary.simpleMessage("弱網自適應"),
    "weakNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "地鐵隧道、訊號切換時自動調整，盡量不斷流、秒恢復",
    ),
    "weakNetworkTierNormal": MessageLookupByLibrary.simpleMessage("目前：網路正常"),
    "weakNetworkTierWeak": MessageLookupByLibrary.simpleMessage(
      "目前：訊號弱/切換中——已自動調整，優先不斷流",
    ),
    "weakNetworkUdpRestricted": MessageLookupByLibrary.simpleMessage(
      "目前網路疑似限制 UDP：自動組已降低 UDP 節點優先級，TCP 類節點更穩",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV 設定"),
    "whitelist": MessageLookupByLibrary.simpleMessage("白名單"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("白名單模式"),
    "windowMaximize": MessageLookupByLibrary.simpleMessage("最大化視窗"),
    "windowMinimize": MessageLookupByLibrary.simpleMessage("最小化視窗"),
    "windowPin": MessageLookupByLibrary.simpleMessage("視窗置頂"),
    "windowRestore": MessageLookupByLibrary.simpleMessage("還原視窗"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("寫入系統"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("需要管理員權限"),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "檔案系統不支援檔案能力（xattr），已回退到 setuid",
    ),
    "years": m152,
    "zygiskEnhance": MessageLookupByLibrary.simpleMessage("Zygisk DNS 增強"),
    "zygiskEnhanceDesc": MessageLookupByLibrary.simpleMessage(
      "按應用分流系統 DNS 並隔離解析快取。需要 Root 與 Zygisk Next（或 Magisk 自帶 Zygisk），並裝好增強模組。",
    ),
    "zygiskGuideNotes": MessageLookupByLibrary.simpleMessage(
      "增強在本應用之外（Zygisk 模組）：卸載本應用不會移除它，移除它也不影響本應用。開關變化在下一次啟動代理時生效。",
    ),
    "zygiskGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的設備，裝好 Zygisk Next（或在 Magisk 裡開啟 Zygisk），增強模組已安裝並啟用，然後重啟一次。本應用負責檢測狀態；模組本身在你的 Root 管理器裡安裝。",
    ),
    "zygiskGuideScenes": MessageLookupByLibrary.simpleMessage(
      "當系統 DNS 洩漏、或應用繞過代理 DNS 時用它：增強會按應用分流系統解析器，並隔離各應用的解析快取，讓域名解析與流量走同一套分流。",
    ),
    "zygiskGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在 Root 管理器裡安裝 Zygisk Next 與增強模組，都啟用後重啟。\n2. 回到這裡，在設定裡打開 Zygisk DNS 增強；狀態行應顯示已檢測到 Zygisk。\n3. 選一個 Root 運行模式（TPROXY、TUN2SOCKS 或 BPF2SOCKS）並啟動代理。",
    ),
    "zygiskGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "狀態顯示未檢測到：模組沒裝/沒啟用，或裝後沒重啟——重啟後再看。\n增強開了但 DNS 沒變化：它只對第 3 步列的 Root 模式生效；VPN 模式與 TUN（Root）自己管理 DNS。\n某個應用開了增強後斷網：在模組的應用列表裡對該應用關閉，或整體關掉增強。",
    ),
    "zygiskStatusMissing": MessageLookupByLibrary.simpleMessage("未檢測到 Zygisk"),
    "zygiskStatusOk": MessageLookupByLibrary.simpleMessage("已檢測到 Zygisk"),
  };
}
