// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_CN locale. All the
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
  String get localeName => 'zh_CN';

  static String m0(log) => "分析Angela Mihomo(Mihomo)日志:${log}";

  static String m1(error) => "自动备份失败：${error}";

  static String m2(mode) => "使用全局默认（当前为：${mode}）";

  static String m3(count) => "重复，跳过（${count}）";

  static String m4(count) => "无法识别，跳过（${count}）";

  static String m5(count) => "将导入（${count}）";

  static String m6(count, rejected) => "已导入 ${count} 条，${rejected} 条无法识别";

  static String m7(count) => "提醒：有 ${count} 条规则可能让国外流量直连。是否处理由你决定。";

  static String m8(count) => "${count} 个分流组";

  static String m9(version) => "版本 ${version}";

  static String m10(rule, target) => "命中你的规则：${rule} → ${target}";

  static String m11(count) => "另有 ${count} 条需内核数据判定（GEOIP/规则集等），此处不猜";

  static String m12(count) => "模式回到原样使用，此处的 ${count} 条规则将被清除；可在变更记录中撤销。";

  static String m13(count) => "有 ${count} 条你的分流规则未能生效（走向或规则集不存在）";

  static String m14(count) => "共 ${count} 条订阅规则";

  static String m15(count) => "已剔除 ${count} 个无法解析的节点";

  static String m16(count) => "${count} 个失败";

  static String m17(message) => "上次生成失败：${message}";

  static String m18(count) => "最多合并 ${count} 个订阅";

  static String m19(count) => "${count} 个节点";

  static String m20(proxies, duplicates, time) =>
      "${proxies} 个节点 · 去重 ${duplicates} 个 · ${time}";

  static String m21(count) => "合并 ${count} 个配置";

  static String m22(time) => "更新于 ${time}";

  static String m23(age) => "检查于：${age}";

  static String m24(value) => "均值 ${value}";

  static String m25(count) => "${Intl.plural(count, other: '天')}";

  static String m26(size, count, nodes) =>
      "${size} · ${count} 条记录 · ${nodes} 个节点";

  static String m27(label) => "该配置已合并到「${label}」，删除后会从合并订阅中移除。";

  static String m28(label) => "确定删除选中的${label}吗？";

  static String m29(label) => "确定删除当前${label}吗？";

  static String m30(reason) => "Fake-IP · ${reason}：将返回真实 IP";

  static String m31(reason, range) => "Fake-IP · ${reason}：将返回 ${range} 段虚拟地址";

  static String m32(ips) => "命中 Hosts：将返回 ${ips}";

  static String m33(outbound) => "最终走「${outbound}」出口，由节点解析域名";

  static String m34(outbound) => "最终走「${outbound}」出口，由节点解析域名，Hosts 不生效";

  static String m35(label) => "${label}不能为空";

  static String m36(label) => "${label}当前已存在";

  static String m37(name) => "前置 ${name} 不存在，已直连";

  static String m38(label) => "${label} 已更新";

  static String m39(count) => "${count} 个节点";

  static String m40(latin, sign) => "${latin} · ${sign}守护神";

  static String m41(dimension, points) => "${dimension} −${points}";

  static String m42(grade) => "${grade} 级";

  static String m43(unlocked, limited, blocked, failed) =>
      "${unlocked} 已解锁 · ${limited} 受限 · ${blocked} 被拦 · ${failed} 检测失败";

  static String m44(count) => "${count} 次测速";

  static String m45(scored, total) => "已评分 ${scored} / ${total}";

  static String m46(count) => "${Intl.plural(count, other: '${count} 次')}";

  static String m47(count) => "${Intl.plural(count, other: '小时')}";

  static String m48(count) => "${count} 个图标";

  static String m49(inbound, user) => "${inbound}（用户 ${user}）";

  static String m50(score) =>
      "Scamalytics 能直接观测到该 IP 的网页流量，欺诈值 ${score} 代表其中疑似欺诈流量所占的比例。";

  static String m51(score, isp) =>
      "Scamalytics 无法直接观测该 IP 的网页流量，欺诈值 ${score} 是依据 ${isp} 旗下 IP 的整体风险估算的。";

  static String m52(port) => "端口 ${port} 已被占用，请换一个端口";

  static String m53(code) => "服务器拒绝了本次测试（错误码 ${code}）";

  static String m54(lost, total) => "${lost}/${total} 个包";

  static String m55(name) => "已扫码：${name}";

  static String m56(value) => "${value} 秒";

  static String m57(port) => "正在监听端口 ${port}";

  static String m58(count) => "${count} 条流";

  static String m59(count) => "${count}";

  static String m60(count) => "${count} 字节";

  static String m61(address) => "来自 ${address}";

  static String m62(count) => "仅显示最近 ${count} 条，复制结果可查看全部";

  static String m63(min, avg, max, jitter) =>
      "往返时间：最短 ${min} / 平均 ${avg} / 最长 ${max} / 抖动 ${jitter} ms";

  static String m64(target) => "${target} 的 Ping 统计";

  static String m65(sent, received, lost, loss) =>
      "已发送 ${sent}，已接收 ${received}，丢失 ${lost}（${loss}% 丢失）";

  static String m66(level) => "${level}模式适合网络调试，日常使用建议关闭";

  static String m67(version) => "内置 ${version}";

  static String m68(enabled, total) => "已开启 ${enabled} / ${total} 项";

  static String m69(done, total, unlocked) =>
      "已检测 ${done}/${total} · 可用 ${unlocked}";

  static String m70(size) => "已释放 ${size}";

  static String m71(index) => "合并订阅${index}";

  static String m72(count) => "${Intl.plural(count, other: '分钟')}";

  static String m73(error) => "模式与系统显式设置的实际应用状态不确定：${error}";

  static String m74(count) => "${Intl.plural(count, other: '月')}";

  static String m75(count) => "${count} 条";

  static String m76(ip) => "经 ${ip} 匹配";

  static String m77(count) => "${count} 条新日志";

  static String m78(added, skipped) => "已添加 ${added} 个，跳过 ${skipped} 个";

  static String m79(count) => "已跳过 ${count} 个无效节点";

  static String m80(prefix) => "节点前缀：${prefix}";

  static String m81(label) => "暂无${label}";

  static String m82(min, max) => "请输入 ${min}–${max} 之间的整数";

  static String m83(label) => "${label}必须为数字";

  static String m84(label) => "只看 ${label}";

  static String m85(label) => "${label} 必须在 1024 到 49151 之间，0 为关闭";

  static String m86(name, reason) =>
      "配置${name}自动更新失败。原因：${reason}。怎么办：确认手机网络能正常打开网页、订阅链接未过期（向提供方确认）；急用时可手动点该配置的更新按钮。";

  static String m87(count) => "另有${count}个配置也更新失败。";

  static String m88(statusCode) =>
      "配置导入失败，请检查网络状况或尝试重置订阅链接( HTTP错误代码: ${statusCode} )";

  static String m89(reason) =>
      "配置切换失败，当前配置未更改。原因：${reason}。怎么办：先重新导入这份配置再切换；订阅配置请先更新到最新内容再切换；仍失败，请把这条提示截图发给我们排查。";

  static String m90(reason) =>
      "新配置切换失败，已切回原来的配置。原因：${reason}。怎么办：先重新导入这份配置再切换；订阅配置请先更新到最新内容再切换；仍失败，请把这条提示截图发给我们排查。";

  static String m91(changed, unchanged, skipped) =>
      "订阅同步完成：已更新 ${changed} 个，已是最新 ${unchanged} 个，跳过 ${skipped} 个";

  static String m92(changed, unchanged, skipped, failed) =>
      "订阅同步完成：已更新 ${changed} 个，已是最新 ${unchanged} 个，跳过 ${skipped} 个，失败 ${failed} 个";

  static String m93(name, reason) =>
      "配置${name}更新失败。原因：${reason}。怎么办：确认手机网络能正常打开网页、订阅链接未过期（向提供方确认），再点该配置的更新按钮重试。";

  static String m94(name) => "${name} 是签名包规则集，上传内容未采用，仍使用签名版";

  static String m95(name) => "${name} 已载入";

  static String m96(name) => "${name} 已更新";

  static String m97(name) => "${name} 已是最新";

  static String m98(count) => "${count} 个提供者";

  static String m99(count) => "提供者已更新（${count} 个）";

  static String m100(count) => "代理集已更新（${count} 个）";

  static String m101(count) => "规则集已更新（${count} 个）";

  static String m102(changed, verified) =>
      "已更新 ${changed} 个提供者，校验 ${verified} 个为最新";

  static String m103(changed, verified) =>
      "已更新 ${changed} 个代理集，校验 ${verified} 个为最新";

  static String m104(changed, verified) =>
      "已更新 ${changed} 个规则集，校验 ${verified} 个为最新";

  static String m105(count) => "已校验 ${count} 个提供者，均为最新";

  static String m106(count) => "已校验 ${count} 个代理集，均为最新";

  static String m107(count) => "已校验 ${count} 个规则集，均为最新";

  static String m108(terms) => "将向 Cloudflare 注册一个新的 WARP 设备，继续即表示你同意${terms}。";

  static String m109(size) => "正在下载备份（${size}）…";

  static String m110(count) => "添加 ${count} 项";

  static String m111(count) => "移除 ${count} 项";

  static String m112(index, time) => "第 ${index} 条规则触发解析 · ${time} ms";

  static String m113(ips) => "命中 Hosts：${ips}";

  static String m114(total, index) => "共 ${total} 条规则，命中第 ${index} 条";

  static String m115(total) => "共 ${total} 条规则";

  static String m116(count) => "${count} 条规则";

  static String m117(count, group) => "${count} 条规则，已包含在 ${group} 策略组";

  static String m118(rule) => "${rule}\n\n将加到当前订阅「附加规则」最前面（同时开启覆写）并立即生效，其它不变。";

  static String m119(name) =>
      "加载失败：配置引用了规则集「${name}」，但最终配置里没有这个规则集，内核无法加载。怎么办：① 若是这份订阅自带的引用，请向提供方索取包含完整 rule-providers 段的配置，或换一份完整配置导入；② 也可能是 DNS 设置里残留的引用——到「更多 → 内核配置 → DNS」，检查 fake-ip-filter 和 nameserver-policy，删掉含「${name}」的条目后重试。";

  static String m120(count) => "规则已检查 ${count} 条";

  static String m121(count) => "已移除 ${count} 条";

  static String m122(count) => "已选择 ${count} 项";

  static String m123(reason) =>
      "服务启动或停止失败。原因：${reason}。怎么办：若原因提到端口被占用，关掉占用该端口的其他代理软件，或到「更多 → 内核配置 → 常规」换一个端口再试；若原因提到配置，换一份能正常导入的配置；仍失败，请完全退出应用后重新打开再试。";

  static String m124(count) => "多线程会并发 ${count} 条连接以跑满带宽";

  static String m125(provider) => "出站节点可能屏蔽了 ${provider} 测速，可切换测速源或更换出站";

  static String m126(protocol, fallback) => "${protocol} 不可用，已回退到 ${fallback}";

  static String m127(count) => "${count} 条连接";

  static String m128(provider) => "切换到 ${provider}";

  static String m129(size) => "已释放 ${size}";

  static String m130(error) => "无法确认设置已应用到当前配置：${error}";

  static String m131(error) => "Tailscale 设置未能生效：${error}";

  static String m132(name) => "出口生效中：上网流量经 ${name} 出去，代理分流暂停，局域网直连；选「无」恢复代理分流";

  static String m133(name) => "出口已选择 ${name}，待验证：打开任意网页，确认真经出口后这里会显示「出口生效中」。";

  static String m134(name) => "留空自动（${name}），不用动。";

  static String m135(days) =>
      "本设备密钥 ${days} 天后到期，到期会掉线。请在管理后台关闭该设备密钥到期，或提前重新登录。";

  static String m136(detail) => "最近一次连接尝试失败：${detail}";

  static String m137(front) => "Tailscale 自身连接当前经：${front}";

  static String m138(error) => "Could not log out: ${error}";

  static String m139(suffix) => "MagicDNS 名称后缀：.${suffix}";

  static String m140(count) => "离线 ${count}";

  static String m141(count) => "在线 ${count}";

  static String m142(region, ms) => "Via DERP ${region} - ${ms} ms";

  static String m143(ms) => "Direct - ${ms} ms";

  static String m144(ms) => "Via peer relay - ${ms} ms";

  static String m145(ip) => "本机地址：${ip}";

  static String m146(count) => "${count} subnet routes";

  static String m147(reason) =>
      "更新下载失败。原因：${reason}。怎么办：检查网络后，在检查更新里重试；若一直失败，改从 GitHub 发布页下载安装包。";

  static String m148(reason) =>
      "安装程序未能启动。原因：${reason}。怎么办：到应用缓存目录里手动打开已下载的文件，或从 GitHub 发布页下载安装包手动安装。";

  static String m149(success, failed) => "更新完成：成功 ${success} 个，失败 ${failed} 个";

  static String m150(changed, verified, failed) =>
      "更新完成：已更新 ${changed} 个，校验为最新 ${verified} 个，失败 ${failed} 个";

  static String m151(label) => "${label}必须为URL";

  static String m152(count) => "${Intl.plural(count, other: '年')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("关于"),
    "accessControl": MessageLookupByLibrary.simpleMessage("分应用代理"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "只允许选中的应用进入 VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("配置应用访问黑白名单"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "选中的应用将被排除在 VPN 之外",
    ),
    "accessGuideAppListBody": MessageLookupByLibrary.simpleMessage(
      "为了列出上一个页面的应用列表，本应用声明了 Android 的 QUERY_ALL_PACKAGES 权限，可以枚举这台设备上已安装的应用——只有名称和包名，没有其他内容。没有这项能力，按应用分流就无从做起：应用得先知道设备上有哪些应用，你才能勾选；核心也需要把每条连接对应到发起它的应用。这份已装应用列表只在本机读取和使用，只服务于这个功能，绝不上传、不分享，也不写进备份或日志。",
    ),
    "accessGuideAppListTitle": MessageLookupByLibrary.simpleMessage(
      "为什么本应用能看到你装了哪些应用",
    ),
    "accessGuideTitle": MessageLookupByLibrary.simpleMessage("按应用分流说明"),
    "accessGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "按应用分流让你逐个应用决定：这个应用的流量走代理，还是直连。打开「应用访问控制」，选一个模式——白名单（只有勾选的应用走 VPN 隧道）或黑名单（除勾选的应用外都走）——再勾选应用即可。没有勾选的应用按模式的默认规则走。如果 VPN 已经在运行，改开关、模式或名单后要重连才真正生效——页面会出现待生效提示，点一下即可重连。",
    ),
    "accessGuideWhatTitle": MessageLookupByLibrary.simpleMessage("什么是按应用分流？"),
    "accessPendingReconnect": MessageLookupByLibrary.simpleMessage("改动需重连后生效"),
    "accessReconnectNow": MessageLookupByLibrary.simpleMessage("立即重连"),
    "account": MessageLookupByLibrary.simpleMessage("账号"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "action_mode": MessageLookupByLibrary.simpleMessage("切换模式"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "action_start": MessageLookupByLibrary.simpleMessage("启动/停止"),
    "action_tun": MessageLookupByLibrary.simpleMessage("虚拟网卡"),
    "action_view": MessageLookupByLibrary.simpleMessage("显示/隐藏"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("协程数"),
    "add": MessageLookupByLibrary.simpleMessage("添加"),
    "addBundleMember": MessageLookupByLibrary.simpleMessage("添加成员"),
    "addNode": MessageLookupByLibrary.simpleMessage("添加节点"),
    "addNodeDesc": MessageLookupByLibrary.simpleMessage("剪贴板、二维码、文件或手动添加"),
    "addProfile": MessageLookupByLibrary.simpleMessage("添加配置"),
    "addRegion": MessageLookupByLibrary.simpleMessage("添加地区"),
    "addRoute": MessageLookupByLibrary.simpleMessage("分流管理"),
    "addRule": MessageLookupByLibrary.simpleMessage("添加规则"),
    "addRuleFromConnection": MessageLookupByLibrary.simpleMessage("为这个目标加规则"),
    "addRuleSet": MessageLookupByLibrary.simpleMessage("添加规则集"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("添加转发"),
    "addUser": MessageLookupByLibrary.simpleMessage("添加用户"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("附加到原始规则"),
    "address": MessageLookupByLibrary.simpleMessage("地址"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAV 服务器地址"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "请输入以 http:// 或 https:// 开头的完整 WebDAV 地址。",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("管理员自启动"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage("使用管理员模式开机自启动"),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("进阶设置"),
    "ageCipherText": MessageLookupByLibrary.simpleMessage(
      "密文（-----BEGIN AGE ENCRYPTED FILE-----）",
    ),
    "ageDecryptFailed": MessageLookupByLibrary.simpleMessage(
      "解密失败。请检查私钥是否与这份数据匹配、是否完整，然后重试。",
    ),
    "ageEncryptFailed": MessageLookupByLibrary.simpleMessage(
      "加密失败。请检查每个接收方公钥是否完整、有效，然后重试。",
    ),
    "ageFileTooLarge": MessageLookupByLibrary.simpleMessage("文件过大（上限 8 MB）"),
    "ageGenerateKeyPair": MessageLookupByLibrary.simpleMessage("生成新密钥对"),
    "ageInputRequired": MessageLookupByLibrary.simpleMessage("请输入内容或选择文件"),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 生成"),
    "ageKeyHybridTip": MessageLookupByLibrary.simpleMessage(
      "后量子混合密钥，安全性更强，但公钥较长，需要 age v1.3 及以上版本支持。",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "已生成 X25519 密钥对，请妥善保存",
    ),
    "ageKeyType": MessageLookupByLibrary.simpleMessage("密钥类型"),
    "ageNotEncrypted": MessageLookupByLibrary.simpleMessage("内容不是 Age 加密格式"),
    "ageOutput": MessageLookupByLibrary.simpleMessage("结果"),
    "agePlainText": MessageLookupByLibrary.simpleMessage("明文"),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 私钥"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "请先输入正确的 Age 私钥",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 公钥"),
    "ageRecipientRequired": MessageLookupByLibrary.simpleMessage(
      "请至少填写一个接收者公钥",
    ),
    "ageRecipients": MessageLookupByLibrary.simpleMessage("接收者公钥"),
    "ageRecipientsHint": MessageLookupByLibrary.simpleMessage(
      "可填写多个，每行一个 age1… 公钥",
    ),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入有效的 Age 私钥（必须以 AGE-SECRET-KEY- 开头）",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage("Age 私钥（可选）"),
    "ageTabDecrypt": MessageLookupByLibrary.simpleMessage("解密"),
    "ageTabEncrypt": MessageLookupByLibrary.simpleMessage("加密"),
    "ageTabKeys": MessageLookupByLibrary.simpleMessage("密钥"),
    "ageTool": MessageLookupByLibrary.simpleMessage("Age 加解密"),
    "ageToolDesc": MessageLookupByLibrary.simpleMessage(
      "生成 Age 密钥，把文本或配置加密后只发给指定的人，也能解密收到的内容",
    ),
    "ageToolDescShort": MessageLookupByLibrary.simpleMessage("生成密钥加解密文本配置"),
    "ageToolTip": MessageLookupByLibrary.simpleMessage(
      "所有操作都在本机完成，私钥不会被保存或上传。",
    ),
    "ageUseForEncrypt": MessageLookupByLibrary.simpleMessage("用于加密"),
    "ageUseProfileKey": MessageLookupByLibrary.simpleMessage("使用当前配置的私钥"),
    "ago": MessageLookupByLibrary.simpleMessage("前"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApps": MessageLookupByLibrary.simpleMessage("所有应用"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("已分配"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("允许绕过VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("开启后部分应用可绕过 VPN"),
    "allowDirectQuic": MessageLookupByLibrary.simpleMessage("放行直连QUIC"),
    "allowDirectQuicDesc": MessageLookupByLibrary.simpleMessage(
      "放行直连 QUIC，只拦代理 QUIC",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("局域网代理"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("允许通过局域网访问代理"),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage("当前应用已在白名单内"),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("标题按钮"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "始终显示右上角的标题栏按钮",
    ),
    "analyzeLogPrompt": m0,
    "app": MessageLookupByLibrary.simpleMessage("应用"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("分应用代理"),
    "appAccessControlDesc": MessageLookupByLibrary.simpleMessage(
      "给每个应用单独指定走代理还是直连",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("处理应用相关设置"),
    "appearancePreview": MessageLookupByLibrary.simpleMessage("外观预览"),
    "application": MessageLookupByLibrary.simpleMessage("应用程序"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("修改应用程序设置"),
    "applyManaged": MessageLookupByLibrary.simpleMessage("应用到托管配置"),
    "applyManagedDesc": MessageLookupByLibrary.simpleMessage(
      "所有托管模式下的配置将会同时生效",
    ),
    "authorized": MessageLookupByLibrary.simpleMessage("已授权"),
    "auto": MessageLookupByLibrary.simpleMessage("自动"),
    "autoBackup": MessageLookupByLibrary.simpleMessage("自动备份"),
    "autoBackupDesc": MessageLookupByLibrary.simpleMessage("配置新增或修改后自动备份"),
    "autoBackupFailed": m1,
    "autoBackupNeedsPassword": MessageLookupByLibrary.simpleMessage(
      "自动备份已跳过：请先设置备份密码（未加密上传已被阻止）",
    ),
    "autoBackupSuccess": MessageLookupByLibrary.simpleMessage("已自动备份到 WebDAV"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自动检查更新"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage("应用启动时自动检查更新"),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("自动关闭连接"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "切换节点后自动关闭连接",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("开机启动"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("跟随系统自启动"),
    "autoLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "开机启动设置未生效，已恢复为实际状态",
    ),
    "autoLaunchStaleFailed": MessageLookupByLibrary.simpleMessage(
      "开机启动任务仍指向旧路径，未能自动修复；请在设置中重新开关一次开机启动并允许授权",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("自动连接"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("应用打开后自动连接"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("自动滚动"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("自动设置系统 DNS"),
    "autoStickyHeader": MessageLookupByLibrary.simpleMessage("展开组吸顶"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自动更新"),
    "autoUpdateDesc": MessageLookupByLibrary.simpleMessage("按设定间隔自动更新订阅"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自动更新间隔（分钟）"),
    "autonomousActivateCustom": MessageLookupByLibrary.simpleMessage("切换到自定义"),
    "autonomousAddRule": MessageLookupByLibrary.simpleMessage("添加规则"),
    "autonomousBaseMode": MessageLookupByLibrary.simpleMessage("基础模式"),
    "autonomousBundleLocked": MessageLookupByLibrary.simpleMessage(
      "合并配置的托管分流已烘焙，只能在此基础上加自定义规则",
    ),
    "autonomousCategoryScope": MessageLookupByLibrary.simpleMessage("适用范围"),
    "autonomousCategoryTools": MessageLookupByLibrary.simpleMessage("导入与导出"),
    "autonomousConditionDomain": MessageLookupByLibrary.simpleMessage("域名"),
    "autonomousConditionDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "域名关键词",
    ),
    "autonomousConditionDomainRegex": MessageLookupByLibrary.simpleMessage(
      "域名正则",
    ),
    "autonomousConditionDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "域名后缀",
    ),
    "autonomousConditionGeoip": MessageLookupByLibrary.simpleMessage(
      "国家地区（GEOIP）",
    ),
    "autonomousConditionGeosite": MessageLookupByLibrary.simpleMessage(
      "站点分类（GEOSITE）",
    ),
    "autonomousConditionIpCidr": MessageLookupByLibrary.simpleMessage(
      "IP 段（CIDR）",
    ),
    "autonomousConditionIpCidr6": MessageLookupByLibrary.simpleMessage(
      "IPv6 范围 (CIDR)",
    ),
    "autonomousConditionNetwork": MessageLookupByLibrary.simpleMessage(
      "网络类型（tcp/udp）",
    ),
    "autonomousConditionPackage": MessageLookupByLibrary.simpleMessage("应用包名"),
    "autonomousConditionPort": MessageLookupByLibrary.simpleMessage("端口"),
    "autonomousConditionProcess": MessageLookupByLibrary.simpleMessage("应用进程"),
    "autonomousConditionRuleSet": MessageLookupByLibrary.simpleMessage("规则集"),
    "autonomousCurrentEffective": MessageLookupByLibrary.simpleMessage("当前生效"),
    "autonomousCustom": MessageLookupByLibrary.simpleMessage("自定义分流"),
    "autonomousCustomDesc": MessageLookupByLibrary.simpleMessage(
      "你的规则优先，其余按所选基础模式",
    ),
    "autonomousDiversionAction": MessageLookupByLibrary.simpleMessage("走向"),
    "autonomousDiversionActionCurrent": MessageLookupByLibrary.simpleMessage(
      "当前选择",
    ),
    "autonomousDiversionActionGroup": MessageLookupByLibrary.simpleMessage(
      "指定组",
    ),
    "autonomousDiversionActionProxy": MessageLookupByLibrary.simpleMessage(
      "走代理",
    ),
    "autonomousDiversionAddCondition": MessageLookupByLibrary.simpleMessage(
      "添加条件",
    ),
    "autonomousDiversionConditions": MessageLookupByLibrary.simpleMessage("条件"),
    "autonomousDiversionGroupAdd": MessageLookupByLibrary.simpleMessage(
      "添加分流组",
    ),
    "autonomousDiversionGroupEdit": MessageLookupByLibrary.simpleMessage(
      "编辑分流组",
    ),
    "autonomousDiversionGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "还没有分流组。添加一个，即可把一类流量统一走向。",
    ),
    "autonomousDiversionGroupName": MessageLookupByLibrary.simpleMessage(
      "分流组名称",
    ),
    "autonomousDiversionGroups": MessageLookupByLibrary.simpleMessage("分流组"),
    "autonomousDiversionGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "一组条件配一个走向，排在前面的先算。",
    ),
    "autonomousDiversionHidden": MessageLookupByLibrary.simpleMessage("在代理页隐藏"),
    "autonomousDiversionInvalid": MessageLookupByLibrary.simpleMessage(
      "请填写名称、至少一个条件，并选好走向。",
    ),
    "autonomousDiversionLogic": MessageLookupByLibrary.simpleMessage("条件关系"),
    "autonomousDiversionLogicAnd": MessageLookupByLibrary.simpleMessage(
      "全部命中（AND）",
    ),
    "autonomousDiversionLogicOr": MessageLookupByLibrary.simpleMessage(
      "任一命中（OR）",
    ),
    "autonomousDiversionTargetGroup": MessageLookupByLibrary.simpleMessage(
      "指定组名称",
    ),
    "autonomousDragToReorder": MessageLookupByLibrary.simpleMessage("拖动排序"),
    "autonomousDuplicateRule": MessageLookupByLibrary.simpleMessage("已有相同规则"),
    "autonomousEditRule": MessageLookupByLibrary.simpleMessage("编辑规则"),
    "autonomousExport": MessageLookupByLibrary.simpleMessage("导出规则"),
    "autonomousExported": MessageLookupByLibrary.simpleMessage("已复制到剪贴板"),
    "autonomousFollowGlobal": MessageLookupByLibrary.simpleMessage("跟随全局"),
    "autonomousFollowGlobalDesc": m2,
    "autonomousFromGlobal": MessageLookupByLibrary.simpleMessage("来自全局默认"),
    "autonomousGenerateRule": MessageLookupByLibrary.simpleMessage("生成分流规则"),
    "autonomousGenerateRuleDesc": MessageLookupByLibrary.simpleMessage(
      "已按这条连接预填。确认内容、选好走向后保存。",
    ),
    "autonomousGenerateRuleNoProfile": MessageLookupByLibrary.simpleMessage(
      "请先选择一个配置，再从连接生成规则。",
    ),
    "autonomousGenerateRuleSaved": MessageLookupByLibrary.simpleMessage(
      "规则已加入本配置的自定义分流",
    ),
    "autonomousGlobal": MessageLookupByLibrary.simpleMessage("全局默认"),
    "autonomousGlobalDesc": MessageLookupByLibrary.simpleMessage(
      "对所有未单独设置的配置生效",
    ),
    "autonomousGuideGroupsBody": MessageLookupByLibrary.simpleMessage(
      "是什么：一个组同时匹配多个条件，统一走向。默认：预设组全关。怎么操作：打开预设组，或添加自己的组；顺序即优先级。动了会怎样：自定义模式下，组排在普通规则之前生效。常见问题：走向不存在的代理组无法承载流量。",
    ),
    "autonomousGuideGroupsTitle": MessageLookupByLibrary.simpleMessage(
      "分流组与预设组",
    ),
    "autonomousGuideInboundBody": MessageLookupByLibrary.simpleMessage(
      "是什么：决定哪些应用进入代理。默认：跟随分应用设置。怎么操作：Android 列包名、桌面列进程名，选只许列出的进入或列出的不进入。动了会怎样：不进入的应用在出站规则之前就直连。常见问题：名字写错只是永不命中。",
    ),
    "autonomousGuideInboundTitle": MessageLookupByLibrary.simpleMessage("入站分流"),
    "autonomousGuideManagedBody": MessageLookupByLibrary.simpleMessage(
      "是什么：启用托管前，预览列出将调整、无法核实、不动三类。\n默认：无法核实的一律不动。\n怎么操作：看完三类再确认或取消——取消什么都不改。\n动了会怎样：国外直连改走代理；中国直连、手动选择与节点不动。\n常见问题：合并配置的托管已烘焙，只能在其上加自定义规则。",
    ),
    "autonomousGuideManagedTitle": MessageLookupByLibrary.simpleMessage("托管预览"),
    "autonomousGuideModesBody": MessageLookupByLibrary.simpleMessage(
      "是什么：原样使用完全按订阅原文运行；托管是中国直连、国外代理，启用前先预览确认；自定义是你的规则优先，底下垫原样或托管。\n默认：原样使用——你不选择，就不改任何分流。\n怎么操作：在本页选模式；每个配置可跟随全局，也可单独设置。\n动了会怎样：选择只是你自己的一层，订阅原文永不被改。\n常见问题：流量不对劲时，先看页首的当前生效模式。",
    ),
    "autonomousGuideModesTitle": MessageLookupByLibrary.simpleMessage(
      "模式：原样、托管、自定义",
    ),
    "autonomousGuidePackagesBody": MessageLookupByLibrary.simpleMessage(
      "是什么：可分享的规则包，带可填参数。默认：装了也不自动启用。怎么操作：导入 YAML、先看预览、填参数、再启用。动了会怎样：前置、后置或替换决定合并位置；替换与高风险包会再次确认。常见问题：导出永不带你的参数值。",
    ),
    "autonomousGuidePackagesTitle": MessageLookupByLibrary.simpleMessage("覆写包"),
    "autonomousGuidePriorityBody": MessageLookupByLibrary.simpleMessage(
      "是什么：你的规则最优先（先本配置、后全局），其次所选模式，最后订阅兜底。\n默认：配置未单独设置时跟随全局。\n怎么操作：全局规则到全局页改；配置页里只读显示。\n动了会怎样：规则只在自定义模式生效，其他模式下休眠、不删除。\n常见问题：规则像没生效，多半是休眠中，先看当前生效模式。",
    ),
    "autonomousGuidePriorityTitle": MessageLookupByLibrary.simpleMessage(
      "优先级与继承",
    ),
    "autonomousGuideRulesBody": MessageLookupByLibrary.simpleMessage(
      "是什么：每条规则匹配一个对象（域名、IP、进程、端口等），走向 DIRECT、REJECT，或本配置真实存在的代理组。\n默认：新规则默认指向本配置的主代理组，找不到时为 DIRECT。\n怎么操作：可添加、编辑、排序、开关；顺序即优先级。\n动了会怎样：启用的规则排在订阅规则之前。\n常见问题：走向不存在的组无法承载流量，请从建议的组里选。",
    ),
    "autonomousGuideRulesTitle": MessageLookupByLibrary.simpleMessage(
      "你的规则与走向",
    ),
    "autonomousGuideSceneBody": MessageLookupByLibrary.simpleMessage(
      "是什么：Wi-Fi 名称或蜂窝状态命中时，切组、连接或断开。默认：关闭，未启用场景前不读取任何网络信息。怎么操作：添加场景，按提示授予 Wi-Fi 权限。动了会怎样：首个命中场景生效；SSID 只留本机，日志脱敏。常见问题：没权限时明示读不到，绝不猜测。",
    ),
    "autonomousGuideSceneTitle": MessageLookupByLibrary.simpleMessage(
      "SSID 场景",
    ),
    "autonomousGuideSubscriptionBody": MessageLookupByLibrary.simpleMessage(
      "是什么：全局、本配置或逐条关掉订阅规则。默认：全部开启。怎么操作：用开关即可；订阅原文永不被改。动了会怎样：关掉的规则只是不运行。常见问题：关错会让流量走错路，确定再关。",
    ),
    "autonomousGuideSubscriptionTitle": MessageLookupByLibrary.simpleMessage(
      "订阅规则开关",
    ),
    "autonomousGuideTitle": MessageLookupByLibrary.simpleMessage("自主分流指引"),
    "autonomousGuideToolsBody": MessageLookupByLibrary.simpleMessage(
      "是什么：导入先预览——将导入、重复、无法识别各多少——确认才落盘。测一测只判定你的规则层，并明示未判定项。\n默认：未经确认，什么都不写。\n怎么操作：导出把规则复制为 JSON；每次变更都进记录。\n动了会怎样：恢复原样清除此处的规则并回到原样使用。\n常见问题：恢复可在变更记录中撤销。",
    ),
    "autonomousGuideToolsTitle": MessageLookupByLibrary.simpleMessage(
      "导入、测一测、记录与恢复",
    ),
    "autonomousHistory": MessageLookupByLibrary.simpleMessage("变更记录"),
    "autonomousImport": MessageLookupByLibrary.simpleMessage("导入规则"),
    "autonomousImportConfirm": MessageLookupByLibrary.simpleMessage("确认导入"),
    "autonomousImportDuplicates": m3,
    "autonomousImportHint": MessageLookupByLibrary.simpleMessage(
      "粘贴规则行、YAML 列表或导出的 JSON",
    ),
    "autonomousImportPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "导入预览",
    ),
    "autonomousImportRejected": m4,
    "autonomousImportWillAdd": m5,
    "autonomousImported": m6,
    "autonomousInboundAndroidOnly": MessageLookupByLibrary.simpleMessage(
      "当前平台不支持分应用入站控制，该能力仅 Android 可用。",
    ),
    "autonomousInboundDesc": MessageLookupByLibrary.simpleMessage(
      "决定哪些应用能进入代理，在出站分流之前生效。",
    ),
    "autonomousInboundListHint": MessageLookupByLibrary.simpleMessage("每行一个"),
    "autonomousInboundMode": MessageLookupByLibrary.simpleMessage("哪些应用进入代理"),
    "autonomousInboundModeAccept": MessageLookupByLibrary.simpleMessage(
      "只有列出的进入",
    ),
    "autonomousInboundModeFollow": MessageLookupByLibrary.simpleMessage(
      "跟随分应用设置",
    ),
    "autonomousInboundModeReject": MessageLookupByLibrary.simpleMessage(
      "列出的不进入",
    ),
    "autonomousInboundPackageDesc": MessageLookupByLibrary.simpleMessage(
      "Android 包名，每行一个。",
    ),
    "autonomousInboundPerAppDesc": MessageLookupByLibrary.simpleMessage(
      "逐个应用选择走代理还是直连（Android）。",
    ),
    "autonomousInboundProcessDesc": MessageLookupByLibrary.simpleMessage(
      "桌面端按进程名识别。列出的进程整体按此处理，这是桌面端的分应用等价方式。",
    ),
    "autonomousInboundSection": MessageLookupByLibrary.simpleMessage("入站分流"),
    "autonomousInheritedRules": MessageLookupByLibrary.simpleMessage(
      "继承自全局（只读）",
    ),
    "autonomousInheritedRulesDesc": MessageLookupByLibrary.simpleMessage(
      "自定义模式下，全局规则在本配置规则之后生效；请到全局页修改。",
    ),
    "autonomousLeakFound": m7,
    "autonomousLeakReminder": MessageLookupByLibrary.simpleMessage("直连提醒"),
    "autonomousLeakReminderDesc": MessageLookupByLibrary.simpleMessage(
      "发现国外流量可能直连时只提醒，不自动改",
    ),
    "autonomousLegacyManagedOptionsDesc": MessageLookupByLibrary.simpleMessage(
      "托管分流使用的预设与走向。",
    ),
    "autonomousLegacyNoProfile": MessageLookupByLibrary.simpleMessage(
      "打开某个配置的自主分流，即可编辑它的覆写规则。",
    ),
    "autonomousLegacyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "旧的覆写规则与托管选项现在收进自主分流统一进入，不再是三套并行系统。",
    ),
    "autonomousLegacyOverrideRulesDesc": MessageLookupByLibrary.simpleMessage(
      "编辑本配置的覆写规则（原覆写页）。",
    ),
    "autonomousLegacyOverrideTitle": MessageLookupByLibrary.simpleMessage(
      "覆写与托管选项",
    ),
    "autonomousManagedDesc": MessageLookupByLibrary.simpleMessage(
      "中国直连、国外代理，启用前先预览",
    ),
    "autonomousModeSection": MessageLookupByLibrary.simpleMessage("分流模式"),
    "autonomousMoreSettings": MessageLookupByLibrary.simpleMessage("更多分流设置"),
    "autonomousMoreSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "分流组、覆写包、订阅规则、场景与入站分应用。",
    ),
    "autonomousMoveDown": MessageLookupByLibrary.simpleMessage("下移"),
    "autonomousMoveUp": MessageLookupByLibrary.simpleMessage("上移"),
    "autonomousMyRules": MessageLookupByLibrary.simpleMessage("我的规则"),
    "autonomousNoGroupsHint": MessageLookupByLibrary.simpleMessage(
      "本配置暂未读到代理组；DIRECT 与 REJECT 仍可使用。",
    ),
    "autonomousNoRules": MessageLookupByLibrary.simpleMessage("还没有你的规则"),
    "autonomousOriginal": MessageLookupByLibrary.simpleMessage("原样使用"),
    "autonomousOriginalDesc": MessageLookupByLibrary.simpleMessage(
      "完全按原订阅运行，不改任何分流",
    ),
    "autonomousOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "决定流量进来之后走向哪里：模式、你的规则、订阅规则与场景。",
    ),
    "autonomousOutboundSection": MessageLookupByLibrary.simpleMessage("出站分流"),
    "autonomousOverridePackages": MessageLookupByLibrary.simpleMessage("覆写包"),
    "autonomousOverridePackagesDesc": MessageLookupByLibrary.simpleMessage(
      "一个包就是一组分流组，再加几个要填的参数。",
    ),
    "autonomousPackageChanges": MessageLookupByLibrary.simpleMessage("将发生的变化"),
    "autonomousPackageEmpty": MessageLookupByLibrary.simpleMessage(
      "还没有覆写包。导入一个即可开始。",
    ),
    "autonomousPackageExport": MessageLookupByLibrary.simpleMessage("导出为 YAML"),
    "autonomousPackageGlobal": MessageLookupByLibrary.simpleMessage("所有配置都用"),
    "autonomousPackageGroupsCount": m8,
    "autonomousPackageHighRiskConfirm": MessageLookupByLibrary.simpleMessage(
      "这个包声明了脚本或 MITM 能力。本应用不会运行它的脚本或 MITM，仍要启用吗？",
    ),
    "autonomousPackageImport": MessageLookupByLibrary.simpleMessage("导入覆写包"),
    "autonomousPackageImportHint": MessageLookupByLibrary.simpleMessage(
      "把覆写包的 YAML 粘贴到这里",
    ),
    "autonomousPackageInstall": MessageLookupByLibrary.simpleMessage("安装并启用"),
    "autonomousPackageInstallOnly": MessageLookupByLibrary.simpleMessage(
      "只安装，不启用",
    ),
    "autonomousPackageInstalled": MessageLookupByLibrary.simpleMessage(
      "覆写包已安装",
    ),
    "autonomousPackageInvalid": MessageLookupByLibrary.simpleMessage(
      "这段 YAML 读不成覆写包，请检查名称与分流组。",
    ),
    "autonomousPackageManagedPreset": MessageLookupByLibrary.simpleMessage(
      "托管分流预置包",
    ),
    "autonomousPackageMergeAppend": MessageLookupByLibrary.simpleMessage(
      "排在你的规则之后",
    ),
    "autonomousPackageMergePosition": MessageLookupByLibrary.simpleMessage(
      "生效位置",
    ),
    "autonomousPackageMergePrepend": MessageLookupByLibrary.simpleMessage(
      "排在你的规则之前",
    ),
    "autonomousPackageMergeReplace": MessageLookupByLibrary.simpleMessage(
      "替代订阅规则",
    ),
    "autonomousPackageNoPermissions": MessageLookupByLibrary.simpleMessage("无"),
    "autonomousPackageParamMissing": MessageLookupByLibrary.simpleMessage(
      "请先填好必填参数。",
    ),
    "autonomousPackageParams": MessageLookupByLibrary.simpleMessage("参数"),
    "autonomousPackagePermissions": MessageLookupByLibrary.simpleMessage(
      "它需要的权限",
    ),
    "autonomousPackagePreview": MessageLookupByLibrary.simpleMessage("导入预览"),
    "autonomousPackagePreviewDesc": MessageLookupByLibrary.simpleMessage(
      "安装之前，先看清会发生什么。",
    ),
    "autonomousPackageProfile": MessageLookupByLibrary.simpleMessage("本配置使用"),
    "autonomousPackageReplaceConfirm": MessageLookupByLibrary.simpleMessage(
      "这个包会替代全部订阅规则。确定启用吗？",
    ),
    "autonomousPackageRequired": MessageLookupByLibrary.simpleMessage("必填"),
    "autonomousPackageVersion": m9,
    "autonomousPerProfile": MessageLookupByLibrary.simpleMessage("本配置"),
    "autonomousPresetGroups": MessageLookupByLibrary.simpleMessage("预设组"),
    "autonomousPresetGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "每个预设单独开关，互不影响。",
    ),
    "autonomousPreviewAdjust": MessageLookupByLibrary.simpleMessage(
      "将调整（只能直连的规则改走代理）",
    ),
    "autonomousPreviewConfirm": MessageLookupByLibrary.simpleMessage("确认启用托管"),
    "autonomousPreviewTitle": MessageLookupByLibrary.simpleMessage("启用托管前预览"),
    "autonomousPreviewUncertain": MessageLookupByLibrary.simpleMessage(
      "无法在此核实（仍可能被调整）",
    ),
    "autonomousPreviewUntouched": MessageLookupByLibrary.simpleMessage(
      "不动（中国/内网直连、拒绝/放行）",
    ),
    "autonomousPriority": MessageLookupByLibrary.simpleMessage(
      "优先级：你的规则 ＞ 所选模式 ＞ 兜底规则",
    ),
    "autonomousProbe": MessageLookupByLibrary.simpleMessage("测一测"),
    "autonomousProbeHint": MessageLookupByLibrary.simpleMessage(
      "输入域名、IP、进程或端口，看命中哪条",
    ),
    "autonomousProbeLayerNote": MessageLookupByLibrary.simpleMessage(
      "此处只判定你的规则层；托管层与订阅层未判定。",
    ),
    "autonomousProbeMatched": m10,
    "autonomousProbeNoMatch": MessageLookupByLibrary.simpleMessage(
      "未命中你的规则，按所选模式与原订阅继续",
    ),
    "autonomousProbeUndecidable": m11,
    "autonomousProbeUndecidedLayer": MessageLookupByLibrary.simpleMessage(
      "本层未判定（需内核数据）：",
    ),
    "autonomousQuestionGlobal": MessageLookupByLibrary.simpleMessage(
      "全局默认怎么分流？",
    ),
    "autonomousQuestionProfile": MessageLookupByLibrary.simpleMessage(
      "本配置怎么分流？",
    ),
    "autonomousRestoreOriginal": MessageLookupByLibrary.simpleMessage("恢复原样"),
    "autonomousRestoreOriginalDesc": m12,
    "autonomousRouting": MessageLookupByLibrary.simpleMessage("自主分流"),
    "autonomousRoutingDesc": MessageLookupByLibrary.simpleMessage(
      "你的订阅，你做主。原样使用不改分流；托管与自定义都由你主动选择。",
    ),
    "autonomousRuleInvalid": MessageLookupByLibrary.simpleMessage(
      "规则不完整或格式不对，请检查",
    ),
    "autonomousRuleNote": MessageLookupByLibrary.simpleMessage("备注"),
    "autonomousRuleOptions": MessageLookupByLibrary.simpleMessage(
      "选项（如 no-resolve）",
    ),
    "autonomousRuleTarget": MessageLookupByLibrary.simpleMessage("走向"),
    "autonomousRuleType": MessageLookupByLibrary.simpleMessage("类型"),
    "autonomousRuleValue": MessageLookupByLibrary.simpleMessage("匹配内容"),
    "autonomousRulesDormant": MessageLookupByLibrary.simpleMessage(
      "这些规则目前休眠：只有自定义模式下才生效，不会被删除。",
    ),
    "autonomousRulesNotApplied": m13,
    "autonomousSceneActionConnect": MessageLookupByLibrary.simpleMessage("连接"),
    "autonomousSceneActionDirect": MessageLookupByLibrary.simpleMessage("直连"),
    "autonomousSceneActionDisconnect": MessageLookupByLibrary.simpleMessage(
      "断开",
    ),
    "autonomousSceneActionKeep": MessageLookupByLibrary.simpleMessage("保持当前分流"),
    "autonomousSceneActionProxy": MessageLookupByLibrary.simpleMessage("代理"),
    "autonomousSceneActionReject": MessageLookupByLibrary.simpleMessage("拦截"),
    "autonomousSceneActionSwitchGroup": MessageLookupByLibrary.simpleMessage(
      "切换一个分组",
    ),
    "autonomousSceneAdd": MessageLookupByLibrary.simpleMessage("添加场景"),
    "autonomousSceneCellular": MessageLookupByLibrary.simpleMessage("蜂窝网络"),
    "autonomousSceneCellularAction": MessageLookupByLibrary.simpleMessage(
      "蜂窝网络时",
    ),
    "autonomousSceneCurrentNetwork": MessageLookupByLibrary.simpleMessage(
      "当前网络",
    ),
    "autonomousSceneDesc": MessageLookupByLibrary.simpleMessage(
      "按当前 Wi-Fi 名称或蜂窝网络切换分流。",
    ),
    "autonomousSceneEdit": MessageLookupByLibrary.simpleMessage("编辑场景"),
    "autonomousSceneEmpty": MessageLookupByLibrary.simpleMessage(
      "还没有场景。添加一个，即可按 Wi-Fi 名称切换分流。",
    ),
    "autonomousSceneEnable": MessageLookupByLibrary.simpleMessage("启用 SSID 场景"),
    "autonomousSceneEnableDesc": MessageLookupByLibrary.simpleMessage(
      "默认关闭。打开并添加场景之前，什么都不会切换。",
    ),
    "autonomousSceneExcludeSsids": MessageLookupByLibrary.simpleMessage(
      "排除的 SSID",
    ),
    "autonomousSceneInvalid": MessageLookupByLibrary.simpleMessage(
      "请填写场景名称，并至少填一个 Wi-Fi 名称。",
    ),
    "autonomousSceneName": MessageLookupByLibrary.simpleMessage("场景名称"),
    "autonomousSceneOffline": MessageLookupByLibrary.simpleMessage("离线 / 未知"),
    "autonomousSceneOnCellular": MessageLookupByLibrary.simpleMessage(
      "蜂窝网络时也匹配",
    ),
    "autonomousScenePermission": MessageLookupByLibrary.simpleMessage(
      "读取当前 Wi-Fi 名称在许多系统上需要定位或 Wi-Fi 信息权限。拒绝授权时，场景只是不切换。",
    ),
    "autonomousScenePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "读不到 Wi-Fi 名称（未授权或不可用）。Wi-Fi 场景不会切换；蜂窝场景仍可用。",
    ),
    "autonomousScenePlatformNote": MessageLookupByLibrary.simpleMessage(
      "平台差异：Android 与 iOS 把 Wi-Fi 名称放在定位权限之后；桌面系统可能根本不提供。读不到名称时，分流保持原样。",
    ),
    "autonomousSceneRequestPermission": MessageLookupByLibrary.simpleMessage(
      "允许读取 Wi-Fi 名称",
    ),
    "autonomousSceneSsidHint": MessageLookupByLibrary.simpleMessage("每行一个名称"),
    "autonomousSceneSsids": MessageLookupByLibrary.simpleMessage(
      "Wi-Fi 名称（SSID）",
    ),
    "autonomousSceneTargetGroup": MessageLookupByLibrary.simpleMessage(
      "要切换的分组",
    ),
    "autonomousSceneTargetMember": MessageLookupByLibrary.simpleMessage(
      "要选中的成员（可选）",
    ),
    "autonomousSceneTitle": MessageLookupByLibrary.simpleMessage("SSID 场景"),
    "autonomousSceneWifi": MessageLookupByLibrary.simpleMessage("Wi-Fi 网络"),
    "autonomousSceneWifiAction": MessageLookupByLibrary.simpleMessage(
      "命中 SSID 时",
    ),
    "autonomousSearchDesc": MessageLookupByLibrary.simpleMessage(
      "托管分流、自定义规则或原样使用，由你决定",
    ),
    "autonomousSelectedEffectiveHint": MessageLookupByLibrary.simpleMessage(
      "选中即生效，不用再保存。",
    ),
    "autonomousSubscriptionRuleDisabled": MessageLookupByLibrary.simpleMessage(
      "已被你停用",
    ),
    "autonomousSubscriptionRules": MessageLookupByLibrary.simpleMessage("订阅规则"),
    "autonomousSubscriptionRulesCount": m14,
    "autonomousSubscriptionRulesDesc": MessageLookupByLibrary.simpleMessage(
      "订阅自带的规则，在这里只读展示。可以整组开关，也可以逐条停用。",
    ),
    "autonomousSubscriptionRulesEmpty": MessageLookupByLibrary.simpleMessage(
      "还没有读到本配置的订阅规则。",
    ),
    "autonomousSubscriptionRulesEnable": MessageLookupByLibrary.simpleMessage(
      "本配置启用订阅规则",
    ),
    "autonomousSubscriptionRulesEnableDesc":
        MessageLookupByLibrary.simpleMessage("关闭后本配置跳过订阅规则；你自己的规则仍然生效。"),
    "autonomousSubscriptionRulesErrorHint":
        MessageLookupByLibrary.simpleMessage("只有某条规则确实让流量走错时才单独停用；不确定时保持启用。"),
    "autonomousSubscriptionRulesGlobalDisable":
        MessageLookupByLibrary.simpleMessage("全局禁用订阅规则"),
    "autonomousSubscriptionRulesGlobalDisableDesc":
        MessageLookupByLibrary.simpleMessage("开启后所有配置都跳过订阅规则，不看各配置自己的开关。"),
    "autonomousSubscriptionRulesReadOnly": MessageLookupByLibrary.simpleMessage(
      "订阅原文永不被改。停用只是本机一层，随时可恢复。",
    ),
    "autonomousToolsCategory": MessageLookupByLibrary.simpleMessage("工具"),
    "autonomousToolsCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "测一测、变更记录、导入导出规则。",
    ),
    "autonomousUndo": MessageLookupByLibrary.simpleMessage("撤销到此之前"),
    "back": MessageLookupByLibrary.simpleMessage("返回"),
    "backgroundWatermark": MessageLookupByLibrary.simpleMessage("背景水印"),
    "backgroundWatermarkDesc": MessageLookupByLibrary.simpleMessage(
      "在每个站面页右下角显示守护者线稿水印。",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("备份"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("备份与恢复"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "通过 WebDAV 或本地同步数据",
    ),
    "backupEnableAnyway": MessageLookupByLibrary.simpleMessage("仍要启用"),
    "backupEncryptedTip": MessageLookupByLibrary.simpleMessage(
      "已使用 AES-256 加密备份",
    ),
    "backupExportAnyway": MessageLookupByLibrary.simpleMessage("仍要导出"),
    "backupPassword": MessageLookupByLibrary.simpleMessage("备份密码"),
    "backupPasswordDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256 加密，留空不加密",
    ),
    "backupPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "该备份已加密，请输入密码",
    ),
    "backupPasswordTip": MessageLookupByLibrary.simpleMessage(
      "至少 12 位；仅支持英文字母、数字和符号",
    ),
    "backupPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "备份密码至少 12 位；留空则不加密。",
    ),
    "backupPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "备份密码不正确。请核对密码后重试；没有创建备份时设置的密码，这份备份无法恢复。",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("备份成功"),
    "backupUnencryptedLocalWarning": MessageLookupByLibrary.simpleMessage(
      "未设置备份口令，本次导出的备份文件将不加密。备份中包含你的订阅地址与账号凭据，任何能读到该文件的人都能读到它们。若该文件可能离开本机、或存放在不完全可信的位置，请取消并先设置备份口令。",
    ),
    "backupUnencryptedTip": MessageLookupByLibrary.simpleMessage(
      "本次备份未加密（未设置备份口令）",
    ),
    "backupUnencryptedTitle": MessageLookupByLibrary.simpleMessage("未加密备份"),
    "backupUnencryptedWarning": MessageLookupByLibrary.simpleMessage(
      "未设置备份口令，本次备份将不加密发送。备份中包含你的订阅地址与账号凭据，任何能读到服务器上该文件的人都能读到它们。若该存储不完全可信，请取消并先设置备份口令。",
    ),
    "backupUploadAnyway": MessageLookupByLibrary.simpleMessage("仍要上传"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("内核配置"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("全局修改内核配置"),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("电池优化"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "请求安卓电池优化白名单权限",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("绑定"),
    "blacklist": MessageLookupByLibrary.simpleMessage("黑名单"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("黑名单模式"),
    "blockComment": MessageLookupByLibrary.simpleMessage("注释"),
    "blockConnection": MessageLookupByLibrary.simpleMessage("阻断连接"),
    "bpf2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "停止代理时 BPF 程序会被卸载；异常退出后由规则守护清扫。与其它 Root 模式一样，核心自身流量按标记跳过。本模式与 VPN 模式不会同时运行。",
    ),
    "bpf2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的设备并已给本应用超级用户授权，且内核开启 eBPF（不支持时该模式在选择器里会置灰并写明原因）。",
    ),
    "bpf2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "最精简的接管路径：挂在网卡上的 eBPF 程序把流量直接送进核心 SOCKS5 端口，没有 TUN 设备、没有 iptables 链。内核支持时，想开销最低就选它。",
    ),
    "bpf2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在设置里把运行模式选为 BPF2SOCKS（Root）。\n2. 回到首页照常启动代理；弹出超级用户授权时允许。\n3. 要换模式，先停止代理，再选其它模式重新启动。",
    ),
    "bpf2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "选项置灰：你的内核没有开放 eBPF，改用 TPROXY 或 TUN（Root），这不是应用能修的。\n加载器启动失败：看应用日志；个别厂商内核即使有 Root 也限制 BPF 加载。\n某个网卡的流量没被接管：热点网卡会动态出现消失，规则守护会在变化时重新挂载——若守护被关，去设置里打开。",
    ),
    "builtIn": MessageLookupByLibrary.simpleMessage("内置"),
    "builtInManagedMode": MessageLookupByLibrary.simpleMessage("内置托管模式"),
    "builtInScript": MessageLookupByLibrary.simpleMessage("内置脚本"),
    "bundleAddUrl": MessageLookupByLibrary.simpleMessage("订阅链接"),
    "bundleAddUrlDesc": MessageLookupByLibrary.simpleMessage("导入为新订阅并加入成员"),
    "bundleCheckFailed": MessageLookupByLibrary.simpleMessage("内置数据校验失败"),
    "bundleCollapse": MessageLookupByLibrary.simpleMessage("收起成员订阅"),
    "bundleCollapseDesc": MessageLookupByLibrary.simpleMessage(
      "开启后配置列表中只显示合并后的订阅信息，点按卡片右下角可展开或收起",
    ),
    "bundleDedupTip": MessageLookupByLibrary.simpleMessage(
      "内容相同的节点只保留一份，按成员顺序优先",
    ),
    "bundleDroppedDesc": m15,
    "bundleExpand": MessageLookupByLibrary.simpleMessage("展开"),
    "bundleFailures": m16,
    "bundleMemberFailed": m17,
    "bundleMemberLimit": m18,
    "bundleMembers": MessageLookupByLibrary.simpleMessage("成员配置"),
    "bundleMembersDesc": MessageLookupByLibrary.simpleMessage(
      "点按修改节点前缀，拖动调整顺序",
    ),
    "bundleNoMembers": MessageLookupByLibrary.simpleMessage("请至少添加一个成员"),
    "bundlePendingImport": MessageLookupByLibrary.simpleMessage("待导入"),
    "bundleProxies": m19,
    "bundleReportDesc": m20,
    "bundleSummary": m21,
    "bundleVerified": MessageLookupByLibrary.simpleMessage("数据包已验证"),
    "bundledRuleSetsRestored": MessageLookupByLibrary.simpleMessage(
      "部分随包规则文件与签名包内的已验证副本不一致（文件内容与包内副本不同，可能是文件损坏或被篡改），已从随包副本恢复，未经验证的副本未被使用。无需任何操作：此保护自动生效。若反复出现，请从官方发布重新安装应用。",
    ),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除域名"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage("仅在系统代理启用时生效"),
    "bypassDomainEmptyDesc": MessageLookupByLibrary.simpleMessage(
      "暂无排除域名，匹配的主机将走系统代理。点下方恢复内置默认，或点 + 自行添加。",
    ),
    "bypassDomainGuideBody": MessageLookupByLibrary.simpleMessage(
      "列在这里的主机不走系统代理、直接连接，仅在系统代理启用时生效。内置默认包含 localhost 与局域网网段，保证本地服务可用。可用 * 通配，如 *.example.com。主动清空会被尊重、不会自动塞回；需要时点「恢复默认」找回内置列表。",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage("绕过私有网络"),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "自动绕过私有网络 IP 地址",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("缓存算法"),
    "cacheAlgorithmArcDesc": MessageLookupByLibrary.simpleMessage(
      "自适应缓存，兼顾最近使用与高频条目。",
    ),
    "cacheAlgorithmLruDesc": MessageLookupByLibrary.simpleMessage(
      "先淘汰最久未使用的条目。",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("缓存已损坏，是否清空？"),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "相机权限未开启。请到系统设置里允许本应用使用相机，然后重新扫码。",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "扫描二维码需要相机权限，请在设置中授予相机权限。",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage("取消过滤系统应用"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("取消全选"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("全部"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("国内直连"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("加密货币"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("开发者"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("游戏中心"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("社区平台"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("流媒体"),
    "chainAddExit": MessageLookupByLibrary.simpleMessage("添加出口"),
    "chainAttention": MessageLookupByLibrary.simpleMessage("链式设置未就绪"),
    "chainBadge": MessageLookupByLibrary.simpleMessage("链式"),
    "chainChooseOtherProfile": MessageLookupByLibrary.simpleMessage("请选择其它配置"),
    "chainChooseTarget": MessageLookupByLibrary.simpleMessage("选择节点或策略组"),
    "chainCoreInternal": MessageLookupByLibrary.simpleMessage("核心内部"),
    "chainDiagnosis": MessageLookupByLibrary.simpleMessage("链路诊断"),
    "chainEnable": MessageLookupByLibrary.simpleMessage("启用"),
    "chainEnableDesc": MessageLookupByLibrary.simpleMessage("入口到出口的真链式代理"),
    "chainEntry": MessageLookupByLibrary.simpleMessage("入口"),
    "chainExit": MessageLookupByLibrary.simpleMessage("出口"),
    "chainExitProfile": MessageLookupByLibrary.simpleMessage("出口配置"),
    "chainExitScriptHint": MessageLookupByLibrary.simpleMessage("出口配置请不要启用脚本。"),
    "chainForm": MessageLookupByLibrary.simpleMessage("链式形态"),
    "chainFormDirect": MessageLookupByLibrary.simpleMessage("直达（入口 → 出口）"),
    "chainFormUnsupported": MessageLookupByLibrary.simpleMessage(
      "不支持（Cloudflare自建类前置 → WireGuard/IPv6落地）",
    ),
    "chainFormWarpRelay": MessageLookupByLibrary.simpleMessage(
      "翻译中转（入口 → WARP中转 → 出口）",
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
    "chainLivePaths": MessageLookupByLibrary.simpleMessage("当前实际路径"),
    "chainLocalDevice": MessageLookupByLibrary.simpleMessage("本机"),
    "chainNoActive": MessageLookupByLibrary.simpleMessage("暂无活动连接"),
    "chainNoEntry": MessageLookupByLibrary.simpleMessage("当前配置没有可选项"),
    "chainNoEntryDesc": MessageLookupByLibrary.simpleMessage("当前配置没有可用节点或策略组。"),
    "chainNoExitChoices": MessageLookupByLibrary.simpleMessage("出口配置没有可选项"),
    "chainNoExitChoicesDesc": MessageLookupByLibrary.simpleMessage(
      "所选配置中没有可用节点或策略组。",
    ),
    "chainNoExits": MessageLookupByLibrary.simpleMessage("这份配置没有可选出口。"),
    "chainNoOtherProfiles": MessageLookupByLibrary.simpleMessage("没有其它配置"),
    "chainNoOtherProfilesDesc": MessageLookupByLibrary.simpleMessage(
      "出口须来自其它配置",
    ),
    "chainNoRecent": MessageLookupByLibrary.simpleMessage("暂无记录"),
    "chainNotInProfile": MessageLookupByLibrary.simpleMessage("当前配置中已不存在"),
    "chainNotInSelectedProfile": MessageLookupByLibrary.simpleMessage(
      "所选配置中已不存在",
    ),
    "chainPath": MessageLookupByLibrary.simpleMessage("链路"),
    "chainPathUnknown": MessageLookupByLibrary.simpleMessage("路径未知"),
    "chainPublicNat64": MessageLookupByLibrary.simpleMessage(
      "IPv4 经公共 NAT64 网关",
    ),
    "chainPublicNat64Desc": MessageLookupByLibrary.simpleMessage(
      "默认关闭。纯 IPv6 链式出口没有自带 NAT64 时，开启后 IPv4 目的地会经第三方公共 NAT64 网关（nat64.net 等）翻译，仍全程走链式出口；网关能看到目的地 IPv4 地址与出口 IPv6 地址，可能留日志。介意就保持关闭，此时 IPv4 目的地无法访问。",
    ),
    "chainRecentRecords": MessageLookupByLibrary.simpleMessage("最近记录"),
    "chainSettingsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "保存的链式设置无法读取（存储数据可能已损坏），链式落地当前未生效。怎么办：到链式设置重新选择入口和出口，或清空链式设置后重试。",
    ),
    "chainStaleEntry": MessageLookupByLibrary.simpleMessage(
      "链式入口所选的分组或节点已不在当前配置中。请到链式设置重新选择入口。",
    ),
    "chainStaleExitProfile": MessageLookupByLibrary.simpleMessage(
      "链式出口所选的配置已不存在。请到链式设置重新选择出口配置。",
    ),
    "chainStaleExitSameProfile": MessageLookupByLibrary.simpleMessage(
      "链式出口必须从其它配置中选择。请到链式设置重新选择出口。",
    ),
    "chainStaleExitTarget": MessageLookupByLibrary.simpleMessage(
      "链式出口所选的分组或节点已不在出口配置中。请到链式设置重新选择出口。",
    ),
    "chainTarget": MessageLookupByLibrary.simpleMessage("目标"),
    "chainTargetGroup": MessageLookupByLibrary.simpleMessage("策略组"),
    "chainTargetProxy": MessageLookupByLibrary.simpleMessage("节点"),
    "chainTitle": MessageLookupByLibrary.simpleMessage("链式代理"),
    "chainUpdatedAt": m22,
    "chainUserTraffic": MessageLookupByLibrary.simpleMessage("用户流量"),
    "chainWarnCfEntryWgUnsupported": MessageLookupByLibrary.simpleMessage(
      "不支持：Cloudflare 自建类前置 + WireGuard/IPv6 落地。CF 入口不转发 UDP，握手过不去，已回落直达、可能不通。请换机场/原生 UDP 入口作前置，或 CF 前置配 TCP 落地。",
    ),
    "chainWarnEntryTcpOnly": MessageLookupByLibrary.simpleMessage(
      "入口为 TCP 传输、出口需 UDP，已自动启用 WARP 中转。若入口是 Cloudflare 自建类，则与 WireGuard/IPv6 落地组合不支持（CF 入口不转发 UDP）；请换机场/原生 UDP 入口，或 CF 前置配 TCP 落地。",
    ),
    "chainWarnIpv6OnlyOff": MessageLookupByLibrary.simpleMessage(
      "这个组合现在用不了：出口是纯 IPv6 隧道，但全局 IPv6 开关关着，它的服务器地址都解析不出来。请先在设置里开启 IPv6。开启后 IPv6 流量走出口，IPv4 流量经出口侧 NAT64 翻译、全程走链式出口；出口网络没有 NAT64 时 IPv4 目的地将无法访问。",
    ),
    "chainWarnWarpRelayFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 中转注册失败，已回落直达、可能不通。若入口是 Cloudflare 自建类，则与 WireGuard/IPv6 落地组合不支持（CF 入口不转发 UDP）。请换机场/原生 UDP 入口，或 CF 前置配 TCP 落地；点此可手动重试，不会自动周期重试。",
    ),
    "chainWarnWgNoUdp": MessageLookupByLibrary.simpleMessage(
      "这个组合用不了：出口是 WireGuard，需要入口转发 UDP，但所选入口是纯 TCP（如 Reality、AnyTLS 或 ws/xhttp 传输）。请换支持 UDP 的入口（Hysteria2、TUIC 或开启了 UDP 的节点）。",
    ),
    "chainWarnWgUdpUnknown": MessageLookupByLibrary.simpleMessage(
      "注意：出口是 WireGuard，需要入口转发 UDP。所选入口是否支持 UDP 从配置里看不出来；若出口超时，请换 Hysteria2/TUIC 入口或开启了 UDP 的节点。",
    ),
    "chainWarpRelayRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 中转注册失败，已回落直达、可能不通；若入口是 Cloudflare 自建类，该组合不支持",
    ),
    "changeRoutingModeDesc": MessageLookupByLibrary.simpleMessage(
      "全局或直连模式会暂停系统显式的直连例外（中国直连、局域直连）。拦截类选项（防隐私、阻断 WebRTC、广告拦截）在新模式下继续生效。选项会保留，切回规则模式时例外恢复。",
    ),
    "changeRoutingModeTitle": MessageLookupByLibrary.simpleMessage("切换模式？"),
    "chasingDots": MessageLookupByLibrary.simpleMessage("双星追逐"),
    "checkError": MessageLookupByLibrary.simpleMessage("检测失败"),
    "checkFailed": MessageLookupByLibrary.simpleMessage(
      "检测未能完成。网络或当前出口可能不可用；请稍等片刻后重试。",
    ),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage("请先添加配置"),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("检查更新"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("当前应用已经是最新版了"),
    "checkUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "检查更新失败，请检查网络后重试。",
    ),
    "checkUrlTip": MessageLookupByLibrary.simpleMessage("请检查 URL 是否正确"),
    "checkedAgo": m23,
    "checking": MessageLookupByLibrary.simpleMessage("检测中..."),
    "chooseFront": MessageLookupByLibrary.simpleMessage("选择节点或代理组"),
    "circle": MessageLookupByLibrary.simpleMessage("圆环流转"),
    "clear": MessageLookupByLibrary.simpleMessage("清空"),
    "clearCache": MessageLookupByLibrary.simpleMessage("清理缓存"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "是否需要清理 FakeIP & DNS 缓存？",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("清理缓存"),
    "clearData": MessageLookupByLibrary.simpleMessage("清除应用设置"),
    "clearDataDone": MessageLookupByLibrary.simpleMessage("已清除应用设置（订阅文件保留）"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "此操作将把所有应用设置重置为默认值，订阅、脚本和节点会保留。确定要继续吗？",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("危险操作"),
    "clearDelayHistory": MessageLookupByLibrary.simpleMessage("清除历史"),
    "clearDelayHistoryTip": MessageLookupByLibrary.simpleMessage(
      "删除本机全部测速历史记录？此操作不可撤销。",
    ),
    "clearFilter": MessageLookupByLibrary.simpleMessage("清除筛选"),
    "clipboard": MessageLookupByLibrary.simpleMessage("剪切板"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage("自动获取剪切板订阅链接"),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("导出剪贴板"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("剪贴板导入"),
    "clipboardReadFailed": MessageLookupByLibrary.simpleMessage(
      "读取剪贴板失败。展开下方原始信息可查看或复制。",
    ),
    "close": MessageLookupByLibrary.simpleMessage("关闭"),
    "closeAll": MessageLookupByLibrary.simpleMessage("关闭全部"),
    "cloudflareTerms": MessageLookupByLibrary.simpleMessage("Cloudflare 的服务条款"),
    "coexistAttention": MessageLookupByLibrary.simpleMessage("需留意"),
    "coexistExitDns": MessageLookupByLibrary.simpleMessage("出口 DNS"),
    "coexistExitDnsDesc": MessageLookupByLibrary.simpleMessage(
      "选了出口节点后，域名解析跟随出口，解析结果与流量出口一致。",
    ),
    "coexistMagicDnsDesc": MessageLookupByLibrary.simpleMessage("设备名经组网解析器解析。"),
    "coexistOff": MessageLookupByLibrary.simpleMessage("关 / 不适用"),
    "coexistOk": MessageLookupByLibrary.simpleMessage("已生效"),
    "coexistPacBypass": MessageLookupByLibrary.simpleMessage("系统代理绕过"),
    "coexistPacBypassDesc": MessageLookupByLibrary.simpleMessage(
      "组网开启时，组网域名（*.ts.net）与网段（100.64.0.0/10、fd7a:115c:a1e0::/48）会自动补进系统代理绕过名单；你自己的名单保留，关闭后原样恢复。",
    ),
    "coexistTailnetRoute": MessageLookupByLibrary.simpleMessage("组网路由"),
    "coexistTailnetRouteDesc": MessageLookupByLibrary.simpleMessage(
      "组网地址走内置组网入口，不走代理节点。",
    ),
    "coexistTunExclude": MessageLookupByLibrary.simpleMessage("TUN 接管"),
    "coexistTunExcludeDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 开时组网网段被接管并路由到组网入口；TUN 关时其它应用可能够不到组网地址。",
    ),
    "coexistenceTitle": MessageLookupByLibrary.simpleMessage("共存仲裁"),
    "collapse": MessageLookupByLibrary.simpleMessage("收起"),
    "color": MessageLookupByLibrary.simpleMessage("颜色"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("配色方案"),
    "columns": MessageLookupByLibrary.simpleMessage("列数"),
    "compatible": MessageLookupByLibrary.simpleMessage("兼容模式"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "开启将失去部分应用能力，获得全量的 Clash 支持",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("并发限制"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage("延迟测试的最大并发数量"),
    "configProtectionFailed": MessageLookupByLibrary.simpleMessage(
      "凭据加密失败，本次配置未保存。此前已保存的配置保持不变。请确认系统安全存储（钥匙串）可用后重试。",
    ),
    "configRollbackNotice": MessageLookupByLibrary.simpleMessage(
      "新配置未能生效，已保留上一份可用配置",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("确定"),
    "congestionController": MessageLookupByLibrary.simpleMessage("拥塞控制"),
    "connection": MessageLookupByLibrary.simpleMessage("活跃连接"),
    "connectionCloseFailed": MessageLookupByLibrary.simpleMessage("关闭连接失败，请重试"),
    "connections": MessageLookupByLibrary.simpleMessage("连接"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("活动"),
    "connectionsClosed": MessageLookupByLibrary.simpleMessage("已关闭"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("查看活动和已关闭的连接"),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("连接排序"),
    "connectionsSortDefaultDesc": MessageLookupByLibrary.simpleMessage(
      "按建立时间，新连接在前。",
    ),
    "connectionsSortRealTimeSpeedDesc": MessageLookupByLibrary.simpleMessage(
      "按当前实时速度从高到低。",
    ),
    "connectionsSortTotalTrafficDesc": MessageLookupByLibrary.simpleMessage(
      "按累计流量从高到低。",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("连通性："),
    "connectivityAllReachable": MessageLookupByLibrary.simpleMessage("全部可达"),
    "connectivityDomesticTargets": MessageLookupByLibrary.simpleMessage("国内检测"),
    "connectivityExitTargets": MessageLookupByLibrary.simpleMessage("出口检测"),
    "connectivityFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "无法连接：请检查网络与代理状态，确认核心正在运行后重试",
    ),
    "connectivityNoneReachable": MessageLookupByLibrary.simpleMessage("全部不可达"),
    "connectivityNotTested": MessageLookupByLibrary.simpleMessage("尚未测试"),
    "connectivityPartiallyReachable": MessageLookupByLibrary.simpleMessage(
      "部分可达",
    ),
    "connectivityTest": MessageLookupByLibrary.simpleMessage("连通检测"),
    "connectivityTestDesc": MessageLookupByLibrary.simpleMessage(
      "检测当前节点线路是否正常",
    ),
    "connectivityTesting": MessageLookupByLibrary.simpleMessage("测试中…"),
    "connectivityTimeoutRemedy": MessageLookupByLibrary.simpleMessage(
      "连接超时：请检查当前出口节点是否可用，或切换节点后重试",
    ),
    "connectivityUnreachable": MessageLookupByLibrary.simpleMessage("不可达"),
    "contactMe": MessageLookupByLibrary.simpleMessage("联系我"),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("内容主题"),
    "continent": MessageLookupByLibrary.simpleMessage("大洲"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("控制密码"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API 的访问密码",
    ),
    "converterConverting": MessageLookupByLibrary.simpleMessage("转换中…"),
    "converterDesc": MessageLookupByLibrary.simpleMessage(
      "在本机把订阅直接转成可用的配置——不用账号、不用令牌、中间没有任何服务器。",
    ),
    "converterDescShort": MessageLookupByLibrary.simpleMessage("在本机转换订阅"),
    "converterErrFetchFailed": MessageLookupByLibrary.simpleMessage(
      "订阅地址打不开。请检查网络连接和订阅地址后重试。",
    ),
    "converterErrNoNodes": MessageLookupByLibrary.simpleMessage(
      "没有找到可用节点。请确认来源是有效的订阅、链接完整无缺。",
    ),
    "converterErrSourcesRequired": MessageLookupByLibrary.simpleMessage(
      "先填至少一个订阅来源。",
    ),
    "converterErrTooBig": MessageLookupByLibrary.simpleMessage(
      "订阅内容太大，无法在本机转换（上限：单个来源 32MB、合计 64MB）。请减少来源后重试。",
    ),
    "converterErrTooManyNodes": MessageLookupByLibrary.simpleMessage(
      "节点数量太多（超过 20000 个）。请拆分来源后分开转换。",
    ),
    "converterErrUnrecognized": MessageLookupByLibrary.simpleMessage(
      "无法识别这份内容的格式。请粘贴订阅链接、Clash 或 sing-box 订阅文档，或节点链接。",
    ),
    "converterExpireLabel": MessageLookupByLibrary.simpleMessage("到期日期（可选）"),
    "converterGuideChainBody": MessageLookupByLibrary.simpleMessage(
      "早先的转换方案是在服务器上拼链式配置（入口订阅 → 出口订阅）。在这个应用里，链式是原生功能：把订阅正常导入，再到应用的链式设置里选落地组、入口和出口，由内核直接生效。转换出的订阅和任何普通订阅一样，都能参与链式。",
    ),
    "converterGuideChainTitle": MessageLookupByLibrary.simpleMessage("关于链式"),
    "converterGuideDataBody": MessageLookupByLibrary.simpleMessage(
      "一切都在本机发生。你粘贴的来源、其中的节点、转换出的配置都不会离开设备，只有一件事例外：拉取你自己的订阅地址——这和任何一次订阅更新发出的请求没有区别。不涉及账号、令牌或任何第三方服务，你的订阅信息不会发给开发者。导入的订阅会把来源保存在本机，以便更新时本地重新转换；删掉订阅，来源也随之删除。",
    ),
    "converterGuideDataTitle": MessageLookupByLibrary.simpleMessage("隐私与你的数据"),
    "converterGuideErrorsBody": MessageLookupByLibrary.simpleMessage(
      "没有可用节点：所有来源都没能产出节点——链接可能不完整、订阅为空或已过期，或者格式不在支持范围内。可以先在浏览器里打开来源链接，确认它能正常应答。\\n订阅地址打不开：设备根本拉不到订阅。检查网络（应用走的是和订阅下载同一条受保护的通道）和地址本身。\\n某个来源返回错误页时，转换器会换几种客户端身份多试几次，最后跳过它；只要有一个来源产出节点，转换就用这些节点完成。\\n转换出的配置被应用拒绝：请向来源提供方反馈——转换器只产出标准布局的配置，被拒绝通常意味着来源本身格式有问题。",
    ),
    "converterGuideErrorsTitle": MessageLookupByLibrary.simpleMessage("出问题时"),
    "converterGuideImportBody": MessageLookupByLibrary.simpleMessage(
      "填入来源——订阅链接或单个节点链接，一行一个（也可以用 | 分隔）。多个来源会合并成一份配置。也可以点“选已有订阅”，从应用里已有的订阅开始。愿意的话起个名字，然后点“转换并导入”。支持的输入：订阅地址（Clash YAML、sing-box JSON、base64 列表、proxy-providers 文档都会自动识别），以及直接的节点链接（Shadowsocks、VMess、VLESS、Trojan、Hysteria2、TUIC、AnyTLS 和 HTTP(S) 代理端点）。转换出的配置是标准布局：地区组自动选择、服务分组、规则集，默认代理以自动选择打头。",
    ),
    "converterGuideImportTitle": MessageLookupByLibrary.simpleMessage("转换与导入"),
    "converterGuideRemovedBody": MessageLookupByLibrary.simpleMessage(
      "早期版本可以把转换器一键部署到你自己的 Cloudflare 账号，该功能现已下线：转换全部在本机完成——不需要账号、不需要令牌，除了拉取你自己的订阅之外不向任何地方发送数据。如果你在早期版本部署过转换器，它仍在你自己的 Cloudflare 账号里运行，本应用不再与它连接。你可以继续在其他应用里使用它的地址，也可以在 Cloudflare 控制台删除它：Workers & Pages → subscription-chain-converter → 设置 → 删除。本地转换没有任何变化。",
    ),
    "converterGuideRemovedTitle": MessageLookupByLibrary.simpleMessage(
      "云端部署（已下线）",
    ),
    "converterGuideTitle": MessageLookupByLibrary.simpleMessage("转换说明"),
    "converterGuideUsageBody": MessageLookupByLibrary.simpleMessage(
      "来源订阅自带用量时，转换器会把所有来源的用量加总（到期取最早的一个），显示在导入的订阅上。三个可选项只是给没报用量的来源兜底：流量总量（纯数字按 GB 算，也可写 1.5TB、500GB 这类带单位的值）、已用流量、到期日期（YYYY-MM-DD，按北京时间当天结束算）。来源有用量就留空不用填。",
    ),
    "converterGuideUsageTitle": MessageLookupByLibrary.simpleMessage("流量与到期"),
    "converterGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "有些订阅要先转换，这个应用才能用：格式各不相同、节点需要分组、流量和到期信息也要带过来。这个转换器完全在本机运行——和独立转换服务做的是同一套转换，只是搬到了本地。不用注册账号、不用粘贴令牌、中间没有任何服务器：粘贴订阅链接（或选一个已有的订阅），点转换，结果就作为一个普通订阅导入。之后更新这个订阅时，会在本机重新转换一遍，新节点带着同样的分组和规则回来。",
    ),
    "converterGuideWhatTitle": MessageLookupByLibrary.simpleMessage("这是做什么的？"),
    "converterImport": MessageLookupByLibrary.simpleMessage("转换导入"),
    "converterImportButton": MessageLookupByLibrary.simpleMessage("转换并导入"),
    "converterImportDesc": MessageLookupByLibrary.simpleMessage("在本机转换订阅并导入"),
    "converterImportDone": MessageLookupByLibrary.simpleMessage("已转换并导入为订阅。"),
    "converterLocalNote": MessageLookupByLibrary.simpleMessage(
      "转换全程在本机完成，来源不会上传到任何地方；唯一的网络请求是拉取你自己的订阅地址。",
    ),
    "converterNameLabel": MessageLookupByLibrary.simpleMessage("订阅名称（可选）"),
    "converterPickExisting": MessageLookupByLibrary.simpleMessage("选已有订阅"),
    "converterPreviewDroppedLabel": MessageLookupByLibrary.simpleMessage(
      "已丢弃的无效节点",
    ),
    "converterPreviewFailClosedDialerLabel":
        MessageLookupByLibrary.simpleMessage("已阻断的链式节点（入口缺失）"),
    "converterPreviewGroupsLabel": MessageLookupByLibrary.simpleMessage("代理组"),
    "converterPreviewNodesLabel": MessageLookupByLibrary.simpleMessage("节点数"),
    "converterPreviewTitle": MessageLookupByLibrary.simpleMessage("转换结果"),
    "converterReadinessDanglingMember": MessageLookupByLibrary.simpleMessage(
      "分组引用了不存在的成员",
    ),
    "converterReadinessDanglingProvider": MessageLookupByLibrary.simpleMessage(
      "规则引用了不存在的规则集",
    ),
    "converterReadinessDanglingTarget": MessageLookupByLibrary.simpleMessage(
      "规则指向不存在的分组",
    ),
    "converterReadinessDuplicate": MessageLookupByLibrary.simpleMessage("节点重名"),
    "converterReadinessEmptyGroup": MessageLookupByLibrary.simpleMessage(
      "有空分组",
    ),
    "converterReadinessIssues": MessageLookupByLibrary.simpleMessage(
      "就绪自检发现问题：",
    ),
    "converterReadinessMissingMatch": MessageLookupByLibrary.simpleMessage(
      "缺少 MATCH 兜底规则",
    ),
    "converterReadinessNoProxies": MessageLookupByLibrary.simpleMessage(
      "没有可用节点",
    ),
    "converterReadinessOk": MessageLookupByLibrary.simpleMessage(
      "就绪自检：通过，节点、分组与规则引用完整。",
    ),
    "converterSourcesHint": MessageLookupByLibrary.simpleMessage(
      "订阅链接或节点链接，一行一个，也可以用 | 分隔；多个来源会合并成一份配置",
    ),
    "converterSourcesLabel": MessageLookupByLibrary.simpleMessage("订阅来源"),
    "converterTitle": MessageLookupByLibrary.simpleMessage("订阅转换"),
    "converterTrafficLabel": MessageLookupByLibrary.simpleMessage("流量总量（可选）"),
    "converterUsageHint": MessageLookupByLibrary.simpleMessage(
      "只在来源没有自带用量时生效——例如总量 1.5TB、已用 200GB、到期 2027-01-01。",
    ),
    "converterUsedLabel": MessageLookupByLibrary.simpleMessage("已用流量（可选）"),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage("已复制包名"),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage("已复制到剪贴板"),
    "copy": MessageLookupByLibrary.simpleMessage("复制"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("复制环境变量"),
    "copyLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("复制成功"),
    "core": MessageLookupByLibrary.simpleMessage("内核"),
    "coreAuthorizeFailed": MessageLookupByLibrary.simpleMessage(
      "未能完成核心授权。展开下方原始信息可查看手动处理命令。",
    ),
    "coreCapabilityNotEffective": MessageLookupByLibrary.simpleMessage(
      "内核授权未生效：运行中的内核缺少 CAP_NET_ADMIN，TUN 可能无法工作",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("已连接"),
    "coreErrorUnknown": MessageLookupByLibrary.simpleMessage(
      "核心报告了一个错误，原因未能识别。展开下方原始信息可查看或复制。",
    ),
    "coreInfo": MessageLookupByLibrary.simpleMessage("内核信息"),
    "coreLostRestarting": MessageLookupByLibrary.simpleMessage(
      "代理核心意外停止，正在自动重启。重启完成前流量不受代理保护。",
    ),
    "coreLostStopped": MessageLookupByLibrary.simpleMessage(
      "代理核心已停止，自动重启未能执行，当前流量不受代理保护。请手动重启核心或应用。",
    ),
    "coreMasqueTunnelClosed": MessageLookupByLibrary.simpleMessage(
      "连接失败：MASQUE（WARP）隧道连接已断开，数据未能送出。请稍后重试；若反复出现，请换一个入口或出口节点。",
    ),
    "coreMountNosuid": MessageLookupByLibrary.simpleMessage(
      "内核所在文件系统以 nosuid 挂载，文件能力与 setuid 均无法生效",
    ),
    "coreNodeConnectCanceled": MessageLookupByLibrary.simpleMessage(
      "连接失败：这次连接尝试被取消。请稍后重试；若反复出现，请换一个入口或出口节点。",
    ),
    "coreNodeConnectFailed": MessageLookupByLibrary.simpleMessage(
      "连接失败：无法连上服务器。请检查网络，或换一个节点再试。",
    ),
    "coreNodeConnectRefused": MessageLookupByLibrary.simpleMessage(
      "连接失败：服务器拒绝了连接。节点可能已失效，请换一个节点再试。",
    ),
    "coreNodeConnectTimeout": MessageLookupByLibrary.simpleMessage(
      "连接失败：连接服务器超时。节点可能不可用，请换一个节点或稍后再试。",
    ),
    "coreNodeConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "连接失败：与节点的连接已被关闭，数据未能送出。请稍后重试；若反复出现，请换一个入口或出口节点。",
    ),
    "coreNodeDnsFailed": MessageLookupByLibrary.simpleMessage(
      "连接失败：DNS 解析失败。请检查网络与 DNS 设置，或换一个节点再试。",
    ),
    "coreNodeDnsTunTransition": MessageLookupByLibrary.simpleMessage(
      "连接失败：隧道切换中，DNS 解析未完成。等切换完成后再试；若反复出现，请检查节点与网络。",
    ),
    "coreNodeTlsFailed": MessageLookupByLibrary.simpleMessage(
      "连接失败：与服务器的安全连接（TLS）未能建立。节点配置可能有误，请检查或换一个节点。",
    ),
    "coreSocketError": MessageLookupByLibrary.simpleMessage(
      "与核心的本地连接出现问题。展开下方原始信息可查看或复制；若反复出现，请重启应用。",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("内核负载详情"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("已挂起"),
    "coreWireGuardHandshakeFailed": MessageLookupByLibrary.simpleMessage(
      "连接失败：WireGuard 出口握手未完成，请稍后重试或换一个入口/出口节点。",
    ),
    "coreWireGuardServerDnsFailed": MessageLookupByLibrary.simpleMessage(
      "连接失败：WireGuard 出口的服务器地址解析不出来，请检查出口配置或稍后重试。",
    ),
    "coreXhttpTransportRejected": MessageLookupByLibrary.simpleMessage(
      "连接失败：入口节点的传输方式被服务器拒绝（xhttp 请求未被接受）。请换一个入口节点，或检查该节点的传输设置后重试。",
    ),
    "country": MessageLookupByLibrary.simpleMessage("区域"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("国家 / 地区"),
    "crashTest": MessageLookupByLibrary.simpleMessage("崩溃测试"),
    "create": MessageLookupByLibrary.simpleMessage("创建"),
    "creationTime": MessageLookupByLibrary.simpleMessage("创建时间"),
    "cubeGrid": MessageLookupByLibrary.simpleMessage("九宫烁影"),
    "currentNode": MessageLookupByLibrary.simpleMessage("当前节点"),
    "currentNodeAvailable": MessageLookupByLibrary.simpleMessage("当前节点可用"),
    "currentNodeUnavailable": MessageLookupByLibrary.simpleMessage("当前节点不可用"),
    "currentNodeUnknown": MessageLookupByLibrary.simpleMessage("节点状态未知"),
    "currentRulesAutonomous": MessageLookupByLibrary.simpleMessage("当前规则为自主分流"),
    "currentRulesManaged": MessageLookupByLibrary.simpleMessage("当前规则为托管模式"),
    "currentSelection": MessageLookupByLibrary.simpleMessage("当前选择"),
    "currentTheme": MessageLookupByLibrary.simpleMessage("当前主题"),
    "custom": MessageLookupByLibrary.simpleMessage("自定义"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("个性标题"),
    "customRuleSetUrl": MessageLookupByLibrary.simpleMessage("自定义规则集地址"),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("自定义规则开关"),
    "customUrl": MessageLookupByLibrary.simpleMessage("自定义URL"),
    "cut": MessageLookupByLibrary.simpleMessage("剪切"),
    "daemonGuideNotes": MessageLookupByLibrary.simpleMessage(
      "守护只动本应用自己的链、规则与程序，永不改其它应用的防火墙状态。它随代理一同停止。",
    ),
    "daemonGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "只需有 Root 模式在运行：规则守护是每个 Root 模式的一部分，在 VPN 模式下不工作。无需另装任何东西。",
    ),
    "daemonGuideScenes": MessageLookupByLibrary.simpleMessage(
      "常用热点共享或频繁切换网络时就让它开着：热点网卡会动态出现消失，没有守护，规则会悄悄漏掉新网卡。",
    ),
    "daemonGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 它默认开启（设置：规则守护）。\n2. Root 模式运行期间，它盯着本机地址与热点共享接口，变化时自动重新应用该模式的规则。\n3. 只在排查问题时关它；关后模式照常工作，但网络变化时不再自动刷新规则。",
    ),
    "daemonGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "网络变化后规则像没更新：确认规则守护是开着的，然后把代理停掉再启动一次。\n异常退出后有残留：下次启动时守护会先跑一遍该模式的清理；若还有残留，在首页停止一次代理也会执行同样的清理。",
    ),
    "dancingSquare": MessageLookupByLibrary.simpleMessage("方块起舞"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("深色图标"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage("手动切换深色系桌面 APP 图标"),
    "dashboard": MessageLookupByLibrary.simpleMessage("星轨"),
    "dashboardAverage": m24,
    "dashboardTotal": MessageLookupByLibrary.simpleMessage("合计"),
    "dataAutoUpdate": MessageLookupByLibrary.simpleMessage("数据自动更新"),
    "dataAutoUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "每天自动更新地理数据与内置脚本",
    ),
    "davCredentialsNotRestored": MessageLookupByLibrary.simpleMessage(
      "备份中的 WebDAV 账号密码无法解密（该备份可能来自另一台设备或另一次安装），已留空，请在备份设置中重新填写。",
    ),
    "davHttpWarning": MessageLookupByLibrary.simpleMessage(
      "该 WebDAV 地址使用未加密的 HTTP：你的账号、口令与备份数据将以明文传输，路径上的他人可能读取。请改用 HTTPS 地址，或仅在完全可信的网络上继续。",
    ),
    "davUseHttpAnyway": MessageLookupByLibrary.simpleMessage("仍要使用 HTTP"),
    "days": m25,
    "defaultGateway": MessageLookupByLibrary.simpleMessage("网关"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("默认域名服务器"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "用于解析 DNS 服务器",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("按默认排序"),
    "defaultText": MessageLookupByLibrary.simpleMessage("默认"),
    "delay": MessageLookupByLibrary.simpleMessage("延迟"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("延迟动画"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage("自定义测试过程中的动画显示"),
    "delayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "还没有记录。跑一次测速，结果就会出现在这里。",
    ),
    "delayHistoryOff": MessageLookupByLibrary.simpleMessage("记录未开启"),
    "delayHistoryOffDesc": MessageLookupByLibrary.simpleMessage(
      "开启后，从现在起每次测速结果都只保存在本机、保留 7 天，方便看哪些节点长期又快又稳。数据不会离开这台设备。",
    ),
    "delayHistoryUsage": m26,
    "delaySort": MessageLookupByLibrary.simpleMessage("按延迟排序"),
    "delete": MessageLookupByLibrary.simpleMessage("删除"),
    "deleteMemberTip": m27,
    "deleteMultipTip": m28,
    "deleteTip": m29,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("删除转发"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Angela Mihomo 是基于 Mihomo 内核的跨平台代理客户端，专注链式代理、系统级防泄漏与开箱即用体验，遵循 GPL-3.0 开源协议，独立开发与发布。",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("目标地址"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("目标地理定位"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("目标 IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("详情"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("依赖第三方 API，仅供参考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("开发者模式"),
    "developerModeDesc": MessageLookupByLibrary.simpleMessage(
      "打开后会多出日志和调试选项，一般不用开",
    ),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("开发者模式已启用。"),
    "diagnosisAdviceFailed": MessageLookupByLibrary.simpleMessage(
      "记录显示断在标出的阶段，证据行是记录原文。先修这一段，或在下方带预览加一条规则。",
    ),
    "diagnosisAdviceUnknown": MessageLookupByLibrary.simpleMessage(
      "这条记录里没有任何阶段有失败证据，所以不猜。应用若仍失败，再跑一次看最新连接。",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("启用拨号 IP4P 地址转换"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "IP4P 地址转普通 IPv6",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("直连"),
    "directNameserver": MessageLookupByLibrary.simpleMessage("直连域名服务器"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析直连出口的域名"),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "直连DNS遵循规则",
    ),
    "directNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "直连 DNS 也按分流规则选服务器",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("禁用QUIC"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "禁用 QUIC 以缓解特定网络问题",
    ),
    "disableQuicManagedDesc": MessageLookupByLibrary.simpleMessage(
      "启用脚本时禁用 QUIC 功能不生效",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("已关闭"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免责声明"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "本软件为开源免费软件，仅供学习交流等非商业性质的个人测试使用，代理服务商的行为均与本软件无关，同意声明代表您已完全知晓并确认了这一点，如不同意，请选择退出！",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage("发现新版本"),
    "discovery": MessageLookupByLibrary.simpleMessage("发现新版本"),
    "discussionGroup": MessageLookupByLibrary.simpleMessage("交流群"),
    "dnsCacheClearFailed": MessageLookupByLibrary.simpleMessage(
      "DNS 缓存未能清除，核心未就绪或拒绝了请求",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "已清理 FakeIP 与 DNS 缓存",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("更新DNS相关设置"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS 劫持"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage("接管系统 DNS 并导入到内核处理"),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage("允许 DNS 返回 IPv6 地址"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS模式"),
    "dnsModeFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "分配 FakeIP 并按域名匹配规则（当前默认）。",
    ),
    "dnsModeHostsDesc": MessageLookupByLibrary.simpleMessage("按 hosts 配置解析域名。"),
    "dnsModeNormalDesc": MessageLookupByLibrary.simpleMessage(
      "返回真实 IP，按 IP 匹配规则。",
    ),
    "dnsModeRedirHostDesc": MessageLookupByLibrary.simpleMessage(
      "像 FakeIP 一样按域名匹配规则，但返回真实 IP。",
    ),
    "dnsQuery": MessageLookupByLibrary.simpleMessage("DNS 查询"),
    "dnsQueryCompare": MessageLookupByLibrary.simpleMessage("对比解析"),
    "dnsQueryCompareDesc": MessageLookupByLibrary.simpleMessage(
      "同时用跟随规则、系统 DNS 与指定服务器解析，便于发现污染与分流差异",
    ),
    "dnsQueryDesc": MessageLookupByLibrary.simpleMessage(
      "查一个域名真正连到哪个 IP，可对比不同 DNS 的结果，看有没有被污染",
    ),
    "dnsQueryDescShort": MessageLookupByLibrary.simpleMessage("查域名解析对比 DNS 结果"),
    "dnsQueryFakeIpOff": m30,
    "dnsQueryFakeIpOn": m31,
    "dnsQueryFilterBlackHit": MessageLookupByLibrary.simpleMessage("黑名单已命中"),
    "dnsQueryFilterBlackMiss": MessageLookupByLibrary.simpleMessage("黑名单未命中"),
    "dnsQueryFilterRuleFake": MessageLookupByLibrary.simpleMessage(
      "规则判定为 fake-ip",
    ),
    "dnsQueryFilterRuleReal": MessageLookupByLibrary.simpleMessage(
      "规则判定为 real-ip",
    ),
    "dnsQueryFilterWhiteHit": MessageLookupByLibrary.simpleMessage("白名单已命中"),
    "dnsQueryFilterWhiteMiss": MessageLookupByLibrary.simpleMessage("白名单未命中"),
    "dnsQueryHint": MessageLookupByLibrary.simpleMessage("输入域名"),
    "dnsQueryHostsHit": m32,
    "dnsQueryNoRecords": MessageLookupByLibrary.simpleMessage("没有记录"),
    "dnsQueryNormalMode": MessageLookupByLibrary.simpleMessage(
      "Normal：将返回真实 IP，规则按 IP 匹配",
    ),
    "dnsQueryRedirHost": MessageLookupByLibrary.simpleMessage(
      "Redir-Host：将返回真实 IP，连接时还原为域名",
    ),
    "dnsQueryServer": MessageLookupByLibrary.simpleMessage("DNS 服务器"),
    "dnsQueryServerHint": MessageLookupByLibrary.simpleMessage(
      "如 223.5.5.5、https://dns.alidns.com/dns-query",
    ),
    "dnsQueryServerInvalid": MessageLookupByLibrary.simpleMessage(
      "DNS 服务器格式无效",
    ),
    "dnsQueryStopped": MessageLookupByLibrary.simpleMessage("代理未启动，「跟随规则」不可用"),
    "dnsQuerySystem": MessageLookupByLibrary.simpleMessage("系统 DNS"),
    "dnsQueryViaDirect": MessageLookupByLibrary.simpleMessage(
      "最终走 DIRECT 出口，由内核本地解析后直连",
    ),
    "dnsQueryViaDirectHosts": MessageLookupByLibrary.simpleMessage(
      "最终走 DIRECT 出口，直连 Hosts 地址",
    ),
    "dnsQueryViaProxy": m33,
    "dnsQueryViaProxyHosts": m34,
    "dnsQueryViaReject": MessageLookupByLibrary.simpleMessage("被规则拒绝"),
    "dnsResolution": MessageLookupByLibrary.simpleMessage("DNS 解析"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("是否要通过"),
    "domain": MessageLookupByLibrary.simpleMessage("域名"),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("双重弹奏"),
    "download": MessageLookupByLibrary.simpleMessage("下载"),
    "downloadSpeed": MessageLookupByLibrary.simpleMessage("下行速度"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("休眠支持"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "开启后同步系统 Doze 休眠模式",
    ),
    "dualRing": MessageLookupByLibrary.simpleMessage("双环回旋"),
    "dualSwitchGuideBody": MessageLookupByLibrary.simpleMessage(
      "桌面上两者同时开启是默认用法，是分工、不是重复。\n\n认系统代理的应用直连本机混合端口，核心直接拿到完整域名；不认代理的应用（游戏、UDP、自带网络栈等）由虚拟网卡在 IP 层兜住。连回本机端口的回环流量不进虚拟网卡，不会绕圈、也不会被处理两次。\n\n只开系统代理：不认代理的应用会绕过核心直连，等于漏走。只开虚拟网卡：能用，但少了域名直达这一路，域名只能靠 fake-ip 映射或嗅探补回，规则精度低一档。\n\n安卓不同：系统代理只能通过 VPN 服务（VpnService）下发。只开系统代理、关 VPN 时，会建立一个无路由的 VPN 服务只下发代理地址，不接管流量（状态栏仍会出现 VPN 图标）；认代理的应用走核心，不认的直连漏走，与桌面只开系统代理相同。安卓 10 以下不支持此模式。",
    ),
    "dualSwitchGuideTitle": MessageLookupByLibrary.simpleMessage(
      "虚拟网卡与系统代理：双开分工",
    ),
    "dynamicColor": MessageLookupByLibrary.simpleMessage("莫奈取色"),
    "edit": MessageLookupByLibrary.simpleMessage("编辑"),
    "editRoute": MessageLookupByLibrary.simpleMessage("编辑分流"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("编辑转发"),
    "editUser": MessageLookupByLibrary.simpleMessage("编辑用户"),
    "emptyTip": m35,
    "enableOverride": MessageLookupByLibrary.simpleMessage("启用覆写"),
    "enableOverrideDesc": MessageLookupByLibrary.simpleMessage("运行前先用覆写改一遍配置"),
    "enableRecording": MessageLookupByLibrary.simpleMessage("开启记录"),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("网速显示"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "在菜单栏显示上传和下载速率",
    ),
    "enabled": MessageLookupByLibrary.simpleMessage("已开启"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage("NAT增强"),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "启用 Endpoint-Independent NAT 功能，性能可能会略有下降，此功能仅建议您在必要且熟悉的情况下开启",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "优化 UDP/P2P 应用体验",
    ),
    "enhanceCatBackground": MessageLookupByLibrary.simpleMessage("后台与保活"),
    "enhanceCatConnection": MessageLookupByLibrary.simpleMessage("连接与流量"),
    "enhanceCatEngine": MessageLookupByLibrary.simpleMessage("引擎与性能"),
    "enhanceCatSystem": MessageLookupByLibrary.simpleMessage("系统与通知"),
    "entries": MessageLookupByLibrary.simpleMessage("个条目"),
    "exclude": MessageLookupByLibrary.simpleMessage("后台隐藏"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("排除国内"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "放行中国 QUIC 流量而非全部禁用",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("从最近任务中隐藏应用"),
    "existsTip": m36,
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "exitHealthConsistency": MessageLookupByLibrary.simpleMessage("出口一致性"),
    "exitHealthConsistent": MessageLookupByLibrary.simpleMessage("一致"),
    "exitHealthDesc": MessageLookupByLibrary.simpleMessage(
      "只连 Cloudflare 与 ip.sb 的 trace 回显端点看出口，ASN 与国家在本机本地库判定，不把出口发给第三方体检站。点按才检测。",
    ),
    "exitHealthFailed": MessageLookupByLibrary.simpleMessage(
      "体检失败：探针均未应答，请确认已连接后重试",
    ),
    "exitHealthInconsistent": MessageLookupByLibrary.simpleMessage(
      "不一致（两源所见国家不同）",
    ),
    "exitHealthIpv4Exit": MessageLookupByLibrary.simpleMessage("IPv4 出口"),
    "exitHealthIpv6Exit": MessageLookupByLibrary.simpleMessage("IPv6 出口"),
    "exitHealthIpv6Leak": MessageLookupByLibrary.simpleMessage("IPv6 泄漏"),
    "exitHealthLeakConfirmed": MessageLookupByLibrary.simpleMessage(
      "已泄漏（IPv6 出口在异 ASN、异国家）",
    ),
    "exitHealthNoAnswer": MessageLookupByLibrary.simpleMessage("未应答"),
    "exitHealthNoIpv4": MessageLookupByLibrary.simpleMessage("无 IPv4 出口，无法比对"),
    "exitHealthNoIpv6": MessageLookupByLibrary.simpleMessage("无 IPv6 出口"),
    "exitHealthNoLeak": MessageLookupByLibrary.simpleMessage(
      "未泄漏（与 IPv4 出口同一 ASN）",
    ),
    "exitHealthRun": MessageLookupByLibrary.simpleMessage("开始体检"),
    "exitHealthSourceCloudflare": MessageLookupByLibrary.simpleMessage(
      "Cloudflare 所见",
    ),
    "exitHealthSourceIpSb": MessageLookupByLibrary.simpleMessage("ip.sb 所见"),
    "exitHealthSuspicious": MessageLookupByLibrary.simpleMessage(
      "可疑（异 ASN、同国家）",
    ),
    "exitHealthTitle": MessageLookupByLibrary.simpleMessage("出口体检"),
    "exitHealthUnknown": MessageLookupByLibrary.simpleMessage(
      "无法判定（ASN 或国家缺失）",
    ),
    "expand": MessageLookupByLibrary.simpleMessage("标准"),
    "experimental": MessageLookupByLibrary.simpleMessage("Experimental"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage("实验性配置请谨慎使用"),
    "expirationTime": MessageLookupByLibrary.simpleMessage("到期时间"),
    "expired": MessageLookupByLibrary.simpleMessage("已过期"),
    "export": MessageLookupByLibrary.simpleMessage("导出"),
    "exportFile": MessageLookupByLibrary.simpleMessage("导出文件"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("导出日志"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("导出成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("表现力"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部控制"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "默认关闭。开启后仅监听本机 127.0.0.1，且必须使用下方密钥；其他设备无法连接。",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部链接"),
    "externalResources": MessageLookupByLibrary.simpleMessage("外部资源"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("环影隐渐"),
    "fadingCube": MessageLookupByLibrary.simpleMessage("方影微漾"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("四方烁动"),
    "fadingGrid": MessageLookupByLibrary.simpleMessage("栅格隐现"),
    "fakeIpDisableMapping": MessageLookupByLibrary.simpleMessage(
      "禁用 FakeIP 映射",
    ),
    "fakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage(
      "不再记录假 IP 对应的域名",
    ),
    "fakeIpFilterBlacklistDesc": MessageLookupByLibrary.simpleMessage(
      "名单内域名返回真实 IP，其余返回 FakeIP。",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIP过滤模式"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "指定 FakeIP 过滤模式",
    ),
    "fakeIpFilterRuleDesc": MessageLookupByLibrary.simpleMessage(
      "把过滤名单当作规则，逐个域名决定。",
    ),
    "fakeIpFilterWhitelistDesc": MessageLookupByLibrary.simpleMessage(
      "仅名单内域名返回 FakeIP，其余返回真实 IP。",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP 过滤列表"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage("名单域名不用虚拟 IP"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP 范围"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6范围"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP 有效时间"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("Fallback并发"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "使用默认 DNS 和 Fallback 同步查询",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("一般情况下使用境外 DNS"),
    "fallbackDomainDesc": MessageLookupByLibrary.simpleMessage(
      "名单里的域名总是用后备 DNS 解析",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback过滤"),
    "fallbackIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "这些网段视为污染，改用后备 DNS",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("快"),
    "fcmAndroidTip": MessageLookupByLibrary.simpleMessage(
      "因系统权限原因，Android 端您可能需要关闭网络中的\"允许绕过 VPN\"选项，以获得更加准确的结果",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM优化"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "增强 FCM 直连时的网络稳定性",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "Firebase Cloud Messaging (FCM) 是一种跨平台消息传递解决方案，其连接支持取决于设备和网络本身，显示结果仅供参考。",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("高保真"),
    "file": MessageLookupByLibrary.simpleMessage("文件"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("直接上传配置文件"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage("文件有修改，是否保存修改"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("过滤系统应用"),
    "findProcessAlwaysDesc": MessageLookupByLibrary.simpleMessage(
      "每条连接都查所属进程，进程名规则最准，略多开销。",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("查找进程"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage("开启后可以匹配查找进程"),
    "findProcessOffDesc": MessageLookupByLibrary.simpleMessage(
      "不查进程，进程名类规则不生效，最省资源。",
    ),
    "findProcessStrictDesc": MessageLookupByLibrary.simpleMessage(
      "仅当规则用到进程名时才查（当前默认）。",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("已标记"),
    "flushDnsOnNetworkChange": MessageLookupByLibrary.simpleMessage(
      "清理 DNS 缓存",
    ),
    "flushDnsOnNetworkChangeDesc": MessageLookupByLibrary.simpleMessage(
      "网络发生变化时主动清理 DNS 缓存",
    ),
    "foldingCube": MessageLookupByLibrary.simpleMessage("魔方翻折"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("字体"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("强制 DNS 映射"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "按 DNS 结果把域名对应回连接",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("强制嗅探域名"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage("对名单域名强制流量识别"),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "是否进行强制内核垃圾回收？实验性功能，请谨慎使用",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("强制垃圾回收"),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "格式不正确。请对照输入框的提示修正后再试。",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("四列"),
    "frontMissing": m37,
    "frontProxy": MessageLookupByLibrary.simpleMessage("前置代理"),
    "frontUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "当前前置节点不支持UDP，请检查配置",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("果缤纷"),
    "fullRestart": MessageLookupByLibrary.simpleMessage("冷重启"),
    "fullRestartDesc": MessageLookupByLibrary.simpleMessage("完整重启内核，内存释放更加彻底"),
    "gcStats": MessageLookupByLibrary.simpleMessage("GC 次数 / CPU"),
    "general": MessageLookupByLibrary.simpleMessage("常规"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("修改全局通用设置"),
    "generate": MessageLookupByLibrary.simpleMessage("生成"),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "从 Age 私钥生成",
    ),
    "generateSecret": MessageLookupByLibrary.simpleMessage("生成"),
    "geoBuiltInResources": MessageLookupByLibrary.simpleMessage("GEO 内置资源"),
    "geoData": MessageLookupByLibrary.simpleMessage("地理数据"),
    "geoDataNotDownloaded": MessageLookupByLibrary.simpleMessage("尚未下载"),
    "geoDataUpToDate": MessageLookupByLibrary.simpleMessage("地理数据已是最新"),
    "geoDataUpdate": MessageLookupByLibrary.simpleMessage("更新地理数据"),
    "geoDataUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "地理数据更新失败，请检查网络后重试",
    ),
    "geoDataUpdated": MessageLookupByLibrary.simpleMessage("地理数据已更新"),
    "geoDataVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "下载的地理数据校验不通过，已丢弃，请重试",
    ),
    "geoItemUpdated": m38,
    "geoSyncAllDone": MessageLookupByLibrary.simpleMessage("地理数据已全部同步"),
    "geoSyncCancelled": MessageLookupByLibrary.simpleMessage("城市数据同步已取消"),
    "geoSyncFailed": MessageLookupByLibrary.simpleMessage("地理数据同步失败"),
    "geoSyncFailedRemedy": MessageLookupByLibrary.simpleMessage(
      "以上项目未能下载完成。请确认代理连接正常后重试。",
    ),
    "geoUnsignedCustomSource": MessageLookupByLibrary.simpleMessage(
      "自定义源 · 未签名（无项目签名）",
    ),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO 节能"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage("使用 GEO 低内存加载器"),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO加载"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP 代码"),
    "geoipFilterDesc": MessageLookupByLibrary.simpleMessage("按 IP 归属地校验后备 DNS"),
    "gestureHintCollapseGroups": MessageLookupByLibrary.simpleMessage(
      "双击标题收起全部组",
    ),
    "gestureHintCopy": MessageLookupByLibrary.simpleMessage("长按或右键复制"),
    "gestureHintDelete": MessageLookupByLibrary.simpleMessage("长按删除"),
    "gestureHintDragMove": MessageLookupByLibrary.simpleMessage("长按拖拽移动"),
    "gestureHintDragSort": MessageLookupByLibrary.simpleMessage("拖拽排序"),
    "gestureHintEdit": MessageLookupByLibrary.simpleMessage("长按编辑"),
    "gestureHintExitDetail": MessageLookupByLibrary.simpleMessage("长按查看出口详情"),
    "gestureHintModeSheet": MessageLookupByLibrary.simpleMessage("长按打开模式设置"),
    "gestureHintNodeActions": MessageLookupByLibrary.simpleMessage("长按预览，右键菜单"),
    "gestureHintProfileActions": MessageLookupByLibrary.simpleMessage(
      "长按预览配置，右键菜单",
    ),
    "gestureHintRestartCore": MessageLookupByLibrary.simpleMessage("长按重启核心"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("获取原始规则"),
    "global": MessageLookupByLibrary.simpleMessage("全局"),
    "globalDelayTest": MessageLookupByLibrary.simpleMessage("全局联动测速"),
    "globalDelayTestDone": MessageLookupByLibrary.simpleMessage("测速完成"),
    "globalDelayTestFailed": MessageLookupByLibrary.simpleMessage("失败"),
    "globalDelayTesting": MessageLookupByLibrary.simpleMessage("测速中"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "goDownload": MessageLookupByLibrary.simpleMessage("前往下载"),
    "groupNodeCount": m39,
    "groupOrderTip": MessageLookupByLibrary.simpleMessage("自上而下依次匹配，拖动调整顺序"),
    "guardianAphrodite": MessageLookupByLibrary.simpleMessage("阿佛洛狄忒"),
    "guardianApollo": MessageLookupByLibrary.simpleMessage("阿波罗"),
    "guardianAres": MessageLookupByLibrary.simpleMessage("阿瑞斯"),
    "guardianArtemis": MessageLookupByLibrary.simpleMessage("阿尔忒弥斯"),
    "guardianAstraea": MessageLookupByLibrary.simpleMessage("阿斯翠亚"),
    "guardianHades": MessageLookupByLibrary.simpleMessage("哈迪斯"),
    "guardianHermes": MessageLookupByLibrary.simpleMessage("赫尔墨斯"),
    "guardianKronos": MessageLookupByLibrary.simpleMessage("克洛诺斯"),
    "guardianLine": m40,
    "guardianPoseidon": MessageLookupByLibrary.simpleMessage("波塞冬"),
    "guardianThemis": MessageLookupByLibrary.simpleMessage("忒弥斯"),
    "guardianUranus": MessageLookupByLibrary.simpleMessage("乌拉诺斯"),
    "guardianZeus": MessageLookupByLibrary.simpleMessage("宙斯"),
    "guideAcademicBody": MessageLookupByLibrary.simpleMessage(
      "是什么：学会会议、科研数据库、期刊与科研工具（如 Hugging Face、Docker、Stack Overflow）单独成组，方便给期刊登录和科研下载选一个稳定的出口。\n默认：默认代理，导入订阅就能用，不用设置。\n怎么操作：在代理页点「学术科研」，选一个长期稳定的节点或地区组；不选就一直随默认代理。\n动了会怎样：只影响学术科研域名，国内学术站点仍直连，其他分流不变。\n常见问题：期刊提示地区不对时，把本组换到机构所在地区的出口再刷新；下载慢时换自动选择。",
    ),
    "guideAcademicTitle": MessageLookupByLibrary.simpleMessage("学术科研组"),
    "guideClearHealthBody": MessageLookupByLibrary.simpleMessage(
      "是什么：删掉全部记录样本和本机历史文件。换订阅或想清零时用。不影响节点、设置和当前连接。",
    ),
    "guideClearHealthTitle": MessageLookupByLibrary.simpleMessage("清除历史"),
    "guideCoexistenceBody": MessageLookupByLibrary.simpleMessage(
      "是什么：内置组网与代理共用一个 TUN、一条 DNS 路径和一份系统代理设置。这份清单逐面显示当前谁说了算：组网路由、MagicDNS 设备名、系统代理绕过、TUN 接管、出口 DNS。默认：组网每次启动都是关的；关时组网流量直连、不受影响。打开组网后，组网地址走组网入口、设备名经它解析，组网域名与网段自动补进系统代理绕过名单，浏览器不会先把它们交给代理端口；你自己的绕过名单不被改动，关闭组网后原样恢复。哪一行需留意，行内就写了改什么；这里不会自动改任何设置。",
    ),
    "guideCoexistenceTitle": MessageLookupByLibrary.simpleMessage("共存仲裁"),
    "guideConcurrencyBody": MessageLookupByLibrary.simpleMessage(
      "是什么：一次测速同时测多少个节点。默认：最大。测速时网络卡顿或路由器吃力就调小；调大测得快但瞬间流量大。只影响测速，不影响正常使用。",
    ),
    "guideConcurrencyTitle": MessageLookupByLibrary.simpleMessage("并发限制"),
    "guideDelayAnimationBody": MessageLookupByLibrary.simpleMessage(
      "是什么：测速时延迟数字的动画样子。默认：脉冲、同步。纯视觉，不影响测速和切换。",
    ),
    "guideDelayAnimationTitle": MessageLookupByLibrary.simpleMessage("延迟动画"),
    "guideHistoryHealthBody": MessageLookupByLibrary.simpleMessage(
      "是什么：把你自己的测速结果留 7 天，按节点汇总成健康分、可用率和中位延迟，点节点看走势。健康分至少要 3 次测速；可用率权重最高，其次典型速度，再次稳定性。记录只存在本机，永不上传。详情还显示 A–F 等级、扣分明细、p90 与稳定性，以及当前出口可达性；吞吐只在手动测速时测。智能接管（默认关）开启后，自动优选按健康分选节点，灵敏度分迟钝/均衡/灵敏三档；按网络分开记录时，家里 Wi-Fi 与移动数据各记各的。",
    ),
    "guideHistoryHealthTitle": MessageLookupByLibrary.simpleMessage("历史健康度"),
    "guideIconBody": MessageLookupByLibrary.simpleMessage(
      "是什么：按名字规律给组配图标。默认：内置规则。纯视觉；清图标缓存只是让图标重新下载。",
    ),
    "guideIconTitle": MessageLookupByLibrary.simpleMessage("图标配置"),
    "guideIntervalBody": MessageLookupByLibrary.simpleMessage(
      "是什么：自动选择组在后台多久重新测一轮节点。默认：各组自己的设置（生成的组是 3 分钟）。调短对死节点反应快，但更费流量和电；调长更安静。链式入口/出口自动组始终保留防抖下限。",
    ),
    "guideIntervalTitle": MessageLookupByLibrary.simpleMessage("测速间隔"),
    "guideNodeExclusionBody": MessageLookupByLibrary.simpleMessage(
      "是什么：名字匹配这个表达式的节点会从所有组里移除。默认：空，不排除任何节点。只有订阅里有你永远不想用的节点时才需要动它（比如某个不用地区）。改完会重新应用配置；被排空的组会拒绝流量，不会偷偷直连。",
    ),
    "guideNodeExclusionTitle": MessageLookupByLibrary.simpleMessage("节点排除"),
    "guidePrivacyModeBody": MessageLookupByLibrary.simpleMessage(
      "是什么：一键遮罩界面里出现的订阅、节点与组名、域名、IP、出口城市与账号标识，截图或投屏不泄漏。默认关。只遮显示：连接、已存设置与本机诊断仍是真实值，关掉即原样恢复。开启期间顶部有横幅提醒，不会误以为数据丢了。重启应用自动关闭。快捷入口：长按首页标题进入隐私模式（桌面端右键标题）；退出点顶部横幅。已开启时再长按不会关闭。",
    ),
    "guidePrivacyModeTitle": MessageLookupByLibrary.simpleMessage("隐私模式"),
    "guideRecordHealthBody": MessageLookupByLibrary.simpleMessage(
      "是什么：开始保存测速结果的开关。默认：关，不记录任何东西。开启后从那一刻起记录手动、整组、全局和切换触发的测速，之前的不会补。关闭只是停记，已有记录保留到你清除或满 7 天过期。关闭时同时删掉已记录的历史，关就是不留数据。",
    ),
    "guideRecordHealthTitle": MessageLookupByLibrary.simpleMessage("记录测速历史"),
    "guideRuleTargetsBody": MessageLookupByLibrary.simpleMessage(
      "从连接加规则时各指向的后果：直连不经代理直接连接，国内、内网、组网目标默认直连；未判定为国内的目标选直连必须先确认警告，因为直连会暴露你的真实网络地址。拒绝是直接拦截这个目标。指向策略组是把流量交给该组、按组内当前选择走。默认选中永不为 GLOBAL：国内目标默认直连，其余默认该连接当前命中的策略组，没有则默认「默认代理」。",
    ),
    "guideTimeoutBody": MessageLookupByLibrary.simpleMessage(
      "是什么：节点在这个时间内没回应就算测速失败。默认：5 秒。网络好想测得快就调短；慢但能用的节点总显示超时就调长。",
    ),
    "guideTimeoutTitle": MessageLookupByLibrary.simpleMessage("超时时间"),
    "guideToleranceBody": MessageLookupByLibrary.simpleMessage(
      "是什么：别的节点要比当前节点快出超过这个数，自动组才切换。默认：各组自己的设置（生成的组是 200 毫秒，防来回跳）。调小更追最快、切换更勤；调大更稳住不动。链式入口/出口自动组始终保留 200 毫秒防抖下限。",
    ),
    "guideToleranceTitle": MessageLookupByLibrary.simpleMessage("延迟容差"),
    "guideWeakNetworkBody": MessageLookupByLibrary.simpleMessage(
      "本意：在物理弱网里保持流畅——地铁、隧道、地下室、高铁上信号衰减，WiFi 与蜂窝之间切换、基站之间切换、5G/4G 降级回升、IP 变化、间歇断续、高延迟抖动丢包时，尽量不断流、卡顿短、出隧道或切换后秒恢复，不用手动重连。默认开，好网时不做任何调整。\n\n信号切换时怎么做：短时间断续又回到同一网络（进出隧道、信号短暂消失）不杀连接、不清 DNS 缓存，连接靠重传自己接上，只提前预热当前节点；真切换（WiFi 切蜂窝、断得太久）立即关掉旧连接、清 DNS、预热新路，几秒内恢复；切换太频繁（信号边缘来回跳）不再反复断开，稳住等它安定。\n\n弱网期间还会：保活更勤，防运营商把闲置连接掐掉；测速判定放宽，抖动不误杀好节点、不来回换节点；DNS 给足时间，丢包时也能解析成功，缓存保留抗断续；若 UDP 节点全失败而 TCP 节点正常，判定网络限制 UDP，自动组优先 TCP 类节点。判断来自信号切换/断续事件和多节点同时变差的迹象，单个节点坏不触发。\n\n你手动设的检查间隔、容差、超时和手动选的节点都不动。不想自动调整可以关，关后恢复原来的切换处理。",
    ),
    "guideWeakNetworkTitle": MessageLookupByLibrary.simpleMessage("弱网自适应"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("字体修复"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage("使用内置字体解决显示异常问题"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否缓存修改"),
    "health": MessageLookupByLibrary.simpleMessage("健康度"),
    "healthAvailability": MessageLookupByLibrary.simpleMessage("可用率"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("超时时间"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "节点健康检查超时时间",
    ),
    "healthDeductionLine": m41,
    "healthDeductions": MessageLookupByLibrary.simpleMessage("扣分明细"),
    "healthExcellent": MessageLookupByLibrary.simpleMessage("优秀"),
    "healthFair": MessageLookupByLibrary.simpleMessage("一般"),
    "healthGrade": m42,
    "healthInsufficient": MessageLookupByLibrary.simpleMessage("数据还不够"),
    "healthLatencyDim": MessageLookupByLibrary.simpleMessage("典型延迟"),
    "healthMedian": MessageLookupByLibrary.simpleMessage("中位延迟"),
    "healthPoor": MessageLookupByLibrary.simpleMessage("较差"),
    "healthReachability": MessageLookupByLibrary.simpleMessage("当前出口可达性"),
    "healthReachabilityLine": m43,
    "healthReachabilityNone": MessageLookupByLibrary.simpleMessage(
      "当前出口还没有解锁检测结论。这里说的是检测那一刻的出口，不是某个节点。",
    ),
    "healthSamples": m44,
    "healthScore": MessageLookupByLibrary.simpleMessage("健康分"),
    "healthScored": m45,
    "healthSettings": MessageLookupByLibrary.simpleMessage("健康度设置"),
    "healthSort": MessageLookupByLibrary.simpleMessage("按健康度排序"),
    "healthStability": MessageLookupByLibrary.simpleMessage("稳定性"),
    "healthThroughputNote": MessageLookupByLibrary.simpleMessage(
      "吞吐只在你手动测速时才测，绝不自动偷跑。自动切换只发生在已有的自动组里，绝不覆盖你的手动选择。",
    ),
    "heapObjects": MessageLookupByLibrary.simpleMessage("堆对象"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("隐藏失效节点"),
    "highPriority": MessageLookupByLibrary.simpleMessage("高优先级"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage("提升主程序和内核进程的优先级"),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage("高刷新率"),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage("启用设备最高刷新率支持"),
    "historyEntries": MessageLookupByLibrary.simpleMessage("日志/请求历史"),
    "historyHealth": MessageLookupByLibrary.simpleMessage("历史健康度"),
    "hitCount": m46,
    "homeBandOpacity": MessageLookupByLibrary.simpleMessage("版面透明度"),
    "homeClear": MessageLookupByLibrary.simpleMessage("清除"),
    "homeCustomBackground": MessageLookupByLibrary.simpleMessage("自定义背景"),
    "homeDownloadLabel": MessageLookupByLibrary.simpleMessage("下行速率"),
    "homeDurationLabel": MessageLookupByLibrary.simpleMessage("连接时长"),
    "homeFollowDefault": MessageLookupByLibrary.simpleMessage("跟随默认"),
    "homeFontScale": MessageLookupByLibrary.simpleMessage("字号大小"),
    "homeGroupLabel": MessageLookupByLibrary.simpleMessage("节点选择"),
    "homeIntranetFootnote": MessageLookupByLibrary.simpleMessage("半隐显示"),
    "homeLabelColor": MessageLookupByLibrary.simpleMessage("字体颜色"),
    "homeLayoutSettings": MessageLookupByLibrary.simpleMessage("版面设置"),
    "homeMemoryFootnote": MessageLookupByLibrary.simpleMessage("核心占用"),
    "homeModeLabel": MessageLookupByLibrary.simpleMessage("运行模式"),
    "homeModuleSpacing": MessageLookupByLibrary.simpleMessage("模块间距"),
    "homePickImage": MessageLookupByLibrary.simpleMessage("选择图片"),
    "homePowerHint": MessageLookupByLibrary.simpleMessage("长按重启核心"),
    "homeResetItem": MessageLookupByLibrary.simpleMessage("恢复默认"),
    "homeSloganHint": MessageLookupByLibrary.simpleMessage(
      "和 Angela Mihomo 一起玩得开心",
    ),
    "homeStatusLabel": MessageLookupByLibrary.simpleMessage("连接状态"),
    "homeSubscriptionLabel": MessageLookupByLibrary.simpleMessage("当前订阅"),
    "homeSwitchOff": MessageLookupByLibrary.simpleMessage("关"),
    "homeSwitchOn": MessageLookupByLibrary.simpleMessage("开"),
    "homeTrackWidth": MessageLookupByLibrary.simpleMessage("轨道宽度"),
    "homeUploadLabel": MessageLookupByLibrary.simpleMessage("上行速率"),
    "homeZodiacLabel": MessageLookupByLibrary.simpleMessage("主题"),
    "host": MessageLookupByLibrary.simpleMessage("主机"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("追加当前配置 Hosts"),
    "hotReload": MessageLookupByLibrary.simpleMessage("热重载"),
    "hotReloadDesc": MessageLookupByLibrary.simpleMessage("保持内核运行，订阅切换更加快速"),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("快捷键冲突"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("快捷键管理"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage("使用键盘控制应用程序"),
    "hourGlass": MessageLookupByLibrary.simpleMessage("沙漏翻转"),
    "hours": m47,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTP 端口嗅探"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP转发"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将支持 ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("图标"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("图标设置"),
    "iconConfigurationDesc": MessageLookupByLibrary.simpleMessage(
      "自定义代理组 ICON 图标",
    ),
    "iconCount": m48,
    "iconSets": MessageLookupByLibrary.simpleMessage("图标集"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("图标样式"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("图标 URL"),
    "import": MessageLookupByLibrary.simpleMessage("导入"),
    "importFailed": MessageLookupByLibrary.simpleMessage(
      "导入失败。请检查内容是否完整、格式是否受支持，然后重试。",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("通过文件导入"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("通过代码导入"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("从 URL 导入"),
    "importUrl": MessageLookupByLibrary.simpleMessage("通过 URL 导入"),
    "inUse": MessageLookupByLibrary.simpleMessage("当前使用"),
    "inbound": MessageLookupByLibrary.simpleMessage("入站"),
    "inboundWithUser": m49,
    "independentNodes": MessageLookupByLibrary.simpleMessage("独立节点"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("长期有效"),
    "init": MessageLookupByLibrary.simpleMessage("初始化"),
    "injectNode": MessageLookupByLibrary.simpleMessage("注入到此配置"),
    "injectNodeDesc": MessageLookupByLibrary.simpleMessage("非托管模式下仅对当前配置生效"),
    "injectNodeEmpty": MessageLookupByLibrary.simpleMessage("当前配置加载后可选择代理组"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage("请输入正确的快捷键"),
    "installTime": MessageLookupByLibrary.simpleMessage("安装时间"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("智能选择"),
    "internalTraffic": MessageLookupByLibrary.simpleMessage("内部流量"),
    "internet": MessageLookupByLibrary.simpleMessage("互联网"),
    "interval": MessageLookupByLibrary.simpleMessage("间隔"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("内网与网关"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("内网 IP"),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("不是有效的图标集"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "IP 或 CIDR 格式不正确。请输入如 192.168.1.1 的地址，或如 192.168.1.0/24 的网段。",
    ),
    "invalidUrl": MessageLookupByLibrary.simpleMessage(
      "地址无效，请输入完整的 http:// 或 https:// 地址。",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 地址"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("显示切换"),
    "ipLookup": MessageLookupByLibrary.simpleMessage("IP 全能查"),
    "ipLookupDesc": MessageLookupByLibrary.simpleMessage(
      "看你现在的出口 IP 在哪个城市、哪家运营商，也能查任意 IP 或域名",
    ),
    "ipLookupDescShort": MessageLookupByLibrary.simpleMessage("查出口 IP 的城市与运营商"),
    "ipLookupDomesticExit": MessageLookupByLibrary.simpleMessage("国内本地 IP"),
    "ipLookupHint": MessageLookupByLibrary.simpleMessage("输入 IP 或域名"),
    "ipLookupInvalid": MessageLookupByLibrary.simpleMessage("请输入有效的 IP 或域名"),
    "ipLookupLocal": MessageLookupByLibrary.simpleMessage("本机网络"),
    "ipLookupMine": MessageLookupByLibrary.simpleMessage("我的 IP"),
    "ipLookupProxyExit": MessageLookupByLibrary.simpleMessage("默认节点 IP"),
    "ipLookupResolveFailed": MessageLookupByLibrary.simpleMessage("无法解析该域名"),
    "ipLookupResult": MessageLookupByLibrary.simpleMessage("查询结果"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("隐藏 IP 显示"),
    "ipQueryFailed": MessageLookupByLibrary.simpleMessage("查询失败。请检查网络后重试。"),
    "ipRiskAlert": MessageLookupByLibrary.simpleMessage("IP 风险提示"),
    "ipRiskAmountHigh": MessageLookupByLibrary.simpleMessage("较多"),
    "ipRiskAmountLow": MessageLookupByLibrary.simpleMessage("较少"),
    "ipRiskAmountMedium": MessageLookupByLibrary.simpleMessage("中等"),
    "ipRiskAnonymousVpn": MessageLookupByLibrary.simpleMessage("匿名 VPN"),
    "ipRiskBlacklist": MessageLookupByLibrary.simpleMessage("黑名单标记"),
    "ipRiskCheck": MessageLookupByLibrary.simpleMessage("纯净度检测"),
    "ipRiskCommercialServer": MessageLookupByLibrary.simpleMessage("商业服务器"),
    "ipRiskDatacenter": MessageLookupByLibrary.simpleMessage("数据中心"),
    "ipRiskDisclosure": MessageLookupByLibrary.simpleMessage(
      "开启后，应用会把当前出口 IP 发送给第三方服务 Scamalytics 查询风险评分；关闭时不会发送。",
    ),
    "ipRiskHigh": MessageLookupByLibrary.simpleMessage("高风险"),
    "ipRiskHint": MessageLookupByLibrary.simpleMessage("输入要查询的 IP"),
    "ipRiskHomeBroadband": MessageLookupByLibrary.simpleMessage("优质原生 IP"),
    "ipRiskHostingOrProxy": MessageLookupByLibrary.simpleMessage("机房或代理"),
    "ipRiskHostname": MessageLookupByLibrary.simpleMessage("主机名"),
    "ipRiskInvalid": MessageLookupByLibrary.simpleMessage("请输入有效的公网 IP"),
    "ipRiskLow": MessageLookupByLibrary.simpleMessage("低风险"),
    "ipRiskMedium": MessageLookupByLibrary.simpleMessage("中风险"),
    "ipRiskNoteAmount": MessageLookupByLibrary.simpleMessage("观测流量"),
    "ipRiskNoteAmountIsp": MessageLookupByLibrary.simpleMessage("运营商流量"),
    "ipRiskNoteConnection": MessageLookupByLibrary.simpleMessage("连接类型"),
    "ipRiskNoteDirect": m50,
    "ipRiskNoteFootnote": MessageLookupByLibrary.simpleMessage(
      "以上评估仅针对网页流量，其他类型流量的风险可能不同。",
    ),
    "ipRiskNoteGeneric": MessageLookupByLibrary.simpleMessage(
      "欺诈值代表 Scamalytics 认为来自该 IP 的网页流量中疑似欺诈流量所占的比例，范围为 0–100。",
    ),
    "ipRiskNoteIndirect": m51,
    "ipRiskNoteOwner": MessageLookupByLibrary.simpleMessage("所有者"),
    "ipRiskNoteProxying": MessageLookupByLibrary.simpleMessage(
      "可能在代理来自其他地区的流量，实际用户可能位于任何地方",
    ),
    "ipRiskNoteShare": MessageLookupByLibrary.simpleMessage("疑似欺诈"),
    "ipRiskNoteTitle": MessageLookupByLibrary.simpleMessage("欺诈值说明"),
    "ipRiskNoteWarningHigh": MessageLookupByLibrary.simpleMessage(
      "如果看到来自该 IP 的网页流量，很可能是欺诈分子在活动。",
    ),
    "ipRiskNoteWarningVeryHigh": MessageLookupByLibrary.simpleMessage(
      "如果看到来自该 IP 的网页流量，极有可能是欺诈分子在活动。",
    ),
    "ipRiskParseFailed": MessageLookupByLibrary.simpleMessage(
      "风险结果读取失败。请稍后重试。",
    ),
    "ipRiskProxyType": MessageLookupByLibrary.simpleMessage("代理类型"),
    "ipRiskPublicProxy": MessageLookupByLibrary.simpleMessage("公共代理"),
    "ipRiskResidentialProxy": MessageLookupByLibrary.simpleMessage("住宅代理"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("欺诈值"),
    "ipRiskSearchRobot": MessageLookupByLibrary.simpleMessage("搜索引擎爬虫"),
    "ipRiskServer": MessageLookupByLibrary.simpleMessage("服务器"),
    "ipRiskShareAlmostAll": MessageLookupByLibrary.simpleMessage("几乎全部"),
    "ipRiskShareLittle": MessageLookupByLibrary.simpleMessage("极少"),
    "ipRiskShareSome": MessageLookupByLibrary.simpleMessage("部分"),
    "ipRiskSource": MessageLookupByLibrary.simpleMessage("数据来源"),
    "ipRiskTorExit": MessageLookupByLibrary.simpleMessage("Tor 出口节点"),
    "ipRiskVeryHigh": MessageLookupByLibrary.simpleMessage("极高风险"),
    "ipRiskWebProxy": MessageLookupByLibrary.simpleMessage("Web 代理"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / 掩码"),
    "iperfAddressHint": MessageLookupByLibrary.simpleMessage(
      "服务器地址，例如 192.168.1.5",
    ),
    "iperfAddressRequired": MessageLookupByLibrary.simpleMessage("请输入服务器地址"),
    "iperfAddresses": MessageLookupByLibrary.simpleMessage("本机地址"),
    "iperfBandwidth": MessageLookupByLibrary.simpleMessage("发送速率"),
    "iperfBidir": MessageLookupByLibrary.simpleMessage("双向"),
    "iperfClient": MessageLookupByLibrary.simpleMessage("客户端"),
    "iperfCommands": MessageLookupByLibrary.simpleMessage("官方 iperf3 命令"),
    "iperfConnecting": MessageLookupByLibrary.simpleMessage("正在连接…"),
    "iperfDirection": MessageLookupByLibrary.simpleMessage("方向"),
    "iperfDone": MessageLookupByLibrary.simpleMessage("测试完成"),
    "iperfDuration": MessageLookupByLibrary.simpleMessage("时长"),
    "iperfErrorBusy": MessageLookupByLibrary.simpleMessage(
      "服务器正忙，正在进行其他测试，请稍后重试",
    ),
    "iperfErrorInterrupted": MessageLookupByLibrary.simpleMessage("测试被中断"),
    "iperfErrorListen": MessageLookupByLibrary.simpleMessage(
      "服务器启动失败。请确认没有其他应用占用这个端口，或换一个端口，然后重试。",
    ),
    "iperfErrorPortInUse": m52,
    "iperfErrorProtocol": MessageLookupByLibrary.simpleMessage(
      "通信异常，对方可能不是 iPerf3 服务端",
    ),
    "iperfErrorRefused": MessageLookupByLibrary.simpleMessage(
      "连接被拒绝，请确认对方已启动 iPerf3 服务端",
    ),
    "iperfErrorServer": m53,
    "iperfErrorTimeout": MessageLookupByLibrary.simpleMessage("连接超时，请检查地址和网络"),
    "iperfErrorUdp": MessageLookupByLibrary.simpleMessage("UDP 握手失败，可能被防火墙拦截"),
    "iperfErrorUnreachable": MessageLookupByLibrary.simpleMessage("无法连接到服务器"),
    "iperfFirewallTip": MessageLookupByLibrary.simpleMessage(
      "如果其他设备连接不上，请在系统防火墙中允许 AngelaMihomo 内核的传入连接。",
    ),
    "iperfLostPackets": m54,
    "iperfNoAddress": MessageLookupByLibrary.simpleMessage(
      "未检测到局域网地址，请确认已连接 Wi-Fi 或有线网络",
    ),
    "iperfParallel": MessageLookupByLibrary.simpleMessage("并行"),
    "iperfPeer": MessageLookupByLibrary.simpleMessage("对端"),
    "iperfPort": MessageLookupByLibrary.simpleMessage("端口"),
    "iperfPortInvalid": MessageLookupByLibrary.simpleMessage(
      "请输入 1–65535 之间的端口",
    ),
    "iperfProtocol": MessageLookupByLibrary.simpleMessage("协议"),
    "iperfReady": MessageLookupByLibrary.simpleMessage("输入服务器地址或扫码后开始测试"),
    "iperfReceive": MessageLookupByLibrary.simpleMessage("接收"),
    "iperfResult": MessageLookupByLibrary.simpleMessage("测试结果"),
    "iperfRetest": MessageLookupByLibrary.simpleMessage("重新测试"),
    "iperfRetransmits": MessageLookupByLibrary.simpleMessage("重传"),
    "iperfRtt": MessageLookupByLibrary.simpleMessage("往返延迟"),
    "iperfRunning": MessageLookupByLibrary.simpleMessage("测试中"),
    "iperfScan": MessageLookupByLibrary.simpleMessage("扫码连接"),
    "iperfScanHint": MessageLookupByLibrary.simpleMessage(
      "在另一台设备的 Angela Mihomo 中扫码，即可一键连接",
    ),
    "iperfScanInvalid": MessageLookupByLibrary.simpleMessage(
      "这不是 iPerf3 连接二维码",
    ),
    "iperfScanned": m55,
    "iperfSeconds": m56,
    "iperfSend": MessageLookupByLibrary.simpleMessage("发送"),
    "iperfServer": MessageLookupByLibrary.simpleMessage("服务端"),
    "iperfServerListening": m57,
    "iperfServerOff": MessageLookupByLibrary.simpleMessage("服务端未启动"),
    "iperfServerOffHint": MessageLookupByLibrary.simpleMessage(
      "启动后，其他设备扫码或输入本机地址即可连接",
    ),
    "iperfServerStart": MessageLookupByLibrary.simpleMessage("启动服务端"),
    "iperfServerStop": MessageLookupByLibrary.simpleMessage("停止服务端"),
    "iperfServerTip": MessageLookupByLibrary.simpleMessage(
      "服务端只在本页面打开时运行，离开页面后会自动停止；运行期间屏幕保持常亮。",
    ),
    "iperfStart": MessageLookupByLibrary.simpleMessage("开始测试"),
    "iperfStopFailed": MessageLookupByLibrary.simpleMessage(
      "iperf 服务端未能停止，端口可能仍被占用",
    ),
    "iperfStreams": m58,
    "iperfTest": MessageLookupByLibrary.simpleMessage("iPerf3 工具"),
    "iperfTestDesc": MessageLookupByLibrary.simpleMessage(
      "测两台设备之间实际能跑多快，比如手机和电脑在局域网里的速度（兼容 iperf3）",
    ),
    "iperfTestDescShort": MessageLookupByLibrary.simpleMessage("测两台设备间实际速度"),
    "iperfThroughput": MessageLookupByLibrary.simpleMessage("吞吐"),
    "iperfTransferred": MessageLookupByLibrary.simpleMessage("传输量"),
    "iperfUdpUnavailable": MessageLookupByLibrary.simpleMessage(
      "UDP 端口被占用，只能进行 TCP 测试。",
    ),
    "iperfWaiting": MessageLookupByLibrary.simpleMessage("等待客户端连接"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("开启后将可以接收 IPv6 流量"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("允许 IPv6 入站"),
    "isp": MessageLookupByLibrary.simpleMessage("运营商"),
    "itemsCount": m59,
    "joinGroups": MessageLookupByLibrary.simpleMessage("加入代理组"),
    "just": MessageLookupByLibrary.simpleMessage("刚刚"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage("TCP 保持活动间隔"),
    "keepDockIcon": MessageLookupByLibrary.simpleMessage("常驻DOCK"),
    "keepDockIconDesc": MessageLookupByLibrary.simpleMessage("在 Dock 栏保留应用图标"),
    "key": MessageLookupByLibrary.simpleMessage("键"),
    "lanSharing": MessageLookupByLibrary.simpleMessage("局域网共享"),
    "landingNode": MessageLookupByLibrary.simpleMessage("落地节点"),
    "landingNodeDesc": MessageLookupByLibrary.simpleMessage(
      "经由所选前置代理连接，并加入所选代理组",
    ),
    "language": MessageLookupByLibrary.simpleMessage("语言"),
    "largeRuleSetTip": MessageLookupByLibrary.simpleMessage("规则集较大，会占用更多内存"),
    "lastEdit": MessageLookupByLibrary.simpleMessage("上次编辑"),
    "lastGenerated": MessageLookupByLibrary.simpleMessage("上次生成"),
    "layout": MessageLookupByLibrary.simpleMessage("布局"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("左键点击"),
    "legacyBackupCredentialsWarning": MessageLookupByLibrary.simpleMessage(
      "这份备份来自旧版本：其中的 WebDAV 凭据只是简单混淆、并未真正加密，任何能读到该备份文件的人都能还原它们。请把旧备份文件当作明文口令保管或删除；若旧备份可能曾被分享，请更换 WebDAV 口令。",
    ),
    "light": MessageLookupByLibrary.simpleMessage("浅色"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("仅自制"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("自动换行"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("链接打不开，可复制后到浏览器打开。"),
    "listEmptyDesc": MessageLookupByLibrary.simpleMessage("列表为空，点右下角 + 添加一条。"),
    "listen": MessageLookupByLibrary.simpleMessage("监听"),
    "liveConnections": MessageLookupByLibrary.simpleMessage("活跃连接"),
    "liveHeap": MessageLookupByLibrary.simpleMessage("活集堆"),
    "loadingFailed": MessageLookupByLibrary.simpleMessage("加载失败，请重试。"),
    "loadingTimedOut": MessageLookupByLibrary.simpleMessage("加载超时，请检查连接后重试。"),
    "local": MessageLookupByLibrary.simpleMessage("本地"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("备份数据到本地"),
    "localFile": MessageLookupByLibrary.simpleMessage("本地文件"),
    "localPing": MessageLookupByLibrary.simpleMessage("本地 Ping"),
    "localPingAverage": MessageLookupByLibrary.simpleMessage("平均延迟"),
    "localPingBytes": m60,
    "localPingClosed": MessageLookupByLibrary.simpleMessage("端口关闭"),
    "localPingCount": MessageLookupByLibrary.simpleMessage("次数"),
    "localPingDesc": MessageLookupByLibrary.simpleMessage(
      "不经过代理，直接测某个地址通不通、延迟多高、丢不丢包",
    ),
    "localPingDescShort": MessageLookupByLibrary.simpleMessage("直连测延迟与丢包"),
    "localPingDone": MessageLookupByLibrary.simpleMessage("Ping 完成"),
    "localPingErrorDenied": MessageLookupByLibrary.simpleMessage(
      "系统不允许发送 ICMP，请改用 TCP 或 UDP Ping",
    ),
    "localPingErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "无法发送 Ping 数据包",
    ),
    "localPingErrorResolve": MessageLookupByLibrary.simpleMessage("无法解析该域名"),
    "localPingFailed": MessageLookupByLibrary.simpleMessage(
      "Ping 发送失败。请检查网络连接，然后重试。",
    ),
    "localPingFrom": m61,
    "localPingGateway": MessageLookupByLibrary.simpleMessage("网关"),
    "localPingListLimit": m62,
    "localPingMax": MessageLookupByLibrary.simpleMessage("最长"),
    "localPingMin": MessageLookupByLibrary.simpleMessage("最短"),
    "localPingReady": MessageLookupByLibrary.simpleMessage("选择目标后开始 Ping"),
    "localPingReceived": MessageLookupByLibrary.simpleMessage("已接收"),
    "localPingResolving": MessageLookupByLibrary.simpleMessage("正在解析"),
    "localPingResult": MessageLookupByLibrary.simpleMessage("Ping 结果"),
    "localPingRttSummary": m63,
    "localPingRunning": MessageLookupByLibrary.simpleMessage("正在 Ping"),
    "localPingSent": MessageLookupByLibrary.simpleMessage("已发送"),
    "localPingSize": MessageLookupByLibrary.simpleMessage("包大小"),
    "localPingStart": MessageLookupByLibrary.simpleMessage("开始 Ping"),
    "localPingStats": m64,
    "localPingSummary": m65,
    "localPingTargetHint": MessageLookupByLibrary.simpleMessage("域名或 IP 地址"),
    "localPingTcpTip": MessageLookupByLibrary.simpleMessage(
      "TCP Ping 测量建立连接的耗时；端口关闭时对方会立即拒绝，同样说明主机可达",
    ),
    "localPingTimeout": MessageLookupByLibrary.simpleMessage("请求超时"),
    "localPingUdpTip": MessageLookupByLibrary.simpleMessage(
      "端口 53 会发送 DNS 查询并等待应答；其他端口大多不会回应，超时不代表不通",
    ),
    "localPingUnreachable": MessageLookupByLibrary.simpleMessage("目标不可达"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("通过文件恢复数据"),
    "locate": MessageLookupByLibrary.simpleMessage("定位"),
    "lockProxy": MessageLookupByLibrary.simpleMessage("锁定节点"),
    "log": MessageLookupByLibrary.simpleMessage("日志"),
    "logClearFailed": MessageLookupByLibrary.simpleMessage(
      "日志未能完全清除，重启后可能恢复显示",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("日志等级"),
    "logLevelDebugDesc": MessageLookupByLibrary.simpleMessage(
      "最详细，含调试输出，排查问题时用。",
    ),
    "logLevelDebugHint": m66,
    "logLevelErrorDesc": MessageLookupByLibrary.simpleMessage("只记录错误。"),
    "logLevelInfoDesc": MessageLookupByLibrary.simpleMessage("常规运行记录及更严重的级别。"),
    "logLevelSilentDesc": MessageLookupByLibrary.simpleMessage("不记录任何内核日志。"),
    "logLevelWarningDesc": MessageLookupByLibrary.simpleMessage("只记录警告与错误。"),
    "logcat": MessageLookupByLibrary.simpleMessage("日志捕获"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("开启后将会显示日志入口"),
    "logs": MessageLookupByLibrary.simpleMessage("日志"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("查看日志捕获记录"),
    "logsTest": MessageLookupByLibrary.simpleMessage("日志测试"),
    "loopback": MessageLookupByLibrary.simpleMessage("回环解锁工具"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("用于 UWP 回环解锁"),
    "loopbackLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "回环解锁工具未能启动，请以管理员身份运行后重试",
    ),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage("回环保护"),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "阻断网络错误引起的回环流量",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("宽松"),
    "managedBundled": m67,
    "managedMode": MessageLookupByLibrary.simpleMessage("托管模式"),
    "managedModeDesc": MessageLookupByLibrary.simpleMessage(
      "使用内置脚本生成代理组与规则；未开启时按订阅原文分流",
    ),
    "managedNodeTip": MessageLookupByLibrary.simpleMessage("地区组不存在时按普通节点使用"),
    "managedOptions": MessageLookupByLibrary.simpleMessage("默认选项"),
    "managedOptionsDesc": m68,
    "managedRestoreTip": MessageLookupByLibrary.simpleMessage(
      "恢复内置版本，并重新生成所有合并订阅",
    ),
    "managedVersion": MessageLookupByLibrary.simpleMessage("版本信息"),
    "manualInput": MessageLookupByLibrary.simpleMessage("手动输入"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("重新获取 IP"),
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "mediaBatchAll": MessageLookupByLibrary.simpleMessage("全部节点"),
    "mediaBatchAllDesc": MessageLookupByLibrary.simpleMessage(
      "检测所有节点，不含 DIRECT",
    ),
    "mediaBatchGroup": MessageLookupByLibrary.simpleMessage("检测"),
    "mediaBatchNoNodes": MessageLookupByLibrary.simpleMessage("没有可检测的节点"),
    "mediaBatchScope": MessageLookupByLibrary.simpleMessage("选择检测范围"),
    "mediaBatchSummary": m69,
    "mediaBatchTest": MessageLookupByLibrary.simpleMessage("节点批量检测"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("解锁检测"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "默认显示彩色 ICON 图标",
    ),
    "mediaUnlockColorfulIconsDesc": MessageLookupByLibrary.simpleMessage(
      "平台图标使用品牌彩色样式，关闭则为单色。",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("显示设置"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "返回更多 IP 详细信息",
    ),
    "mediaUnlockExtraDetailsDesc": MessageLookupByLibrary.simpleMessage(
      "在结果中显示每个平台的额外详情，如地区、IP 类型等。",
    ),
    "mediaUnlockFailed": MessageLookupByLibrary.simpleMessage("检测失败"),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("杂项设置"),
    "mediaUnlockMoreStreamingPlatforms": MessageLookupByLibrary.simpleMessage(
      "更多流媒体解锁项目",
    ),
    "mediaUnlockMoreStreamingPlatformsDesc":
        MessageLookupByLibrary.simpleMessage("在常用平台之外，一并检测更多流媒体平台。"),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "可选 3 个在小部件常驻展示的项目",
    ),
    "mediaUnlockProxyFailed": MessageLookupByLibrary.simpleMessage(
      "检测通道未能启动，本轮未检测",
    ),
    "mediaUnlockRefreshByCategory": MessageLookupByLibrary.simpleMessage(
      "根据当前分组状态局部刷新",
    ),
    "mediaUnlockRefreshByCategoryDesc": MessageLookupByLibrary.simpleMessage(
      "刷新时按分类逐组检测，而不是全部平台一起刷新。",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "节点变化时自动刷新检测",
    ),
    "mediaUnlockRefreshOnNodeChangeDesc": MessageLookupByLibrary.simpleMessage(
      "切换所选节点后自动重新检测解锁状态。",
    ),
    "mediaUnlockRunAll": MessageLookupByLibrary.simpleMessage("全部测试"),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "最多只能选择 3 个项目",
    ),
    "mediaUnlockTitle": MessageLookupByLibrary.simpleMessage("解锁检测"),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("已解锁"),
    "memoryAlreadyOptimal": MessageLookupByLibrary.simpleMessage("内存已处于最佳状态"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("内存与运行时"),
    "memoryFreed": m70,
    "memoryGcUnknown": MessageLookupByLibrary.simpleMessage("内存清理已执行，但结果未能确认"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("内存信息"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "当前内存信息数值显示为内核运行时的动态堆栈内存占用，非完整 App 内存统计，仅供参考。",
    ),
    "mergeProfile": MessageLookupByLibrary.simpleMessage("订阅合并"),
    "mergeProfileDesc": MessageLookupByLibrary.simpleMessage(
      "将多个订阅合并，统一管理分流配置",
    ),
    "mergeProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "至少需要两个配置才能合并",
    ),
    "merged": MessageLookupByLibrary.simpleMessage("已合并"),
    "mergedSubscriptionName": m71,
    "messageTest": MessageLookupByLibrary.simpleMessage("消息测试"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("这是一条消息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("退出最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage("修改系统默认退出事件"),
    "minutes": m72,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "mode": MessageLookupByLibrary.simpleMessage("模式"),
    "modeDirectDesc": MessageLookupByLibrary.simpleMessage("全部流量直连，不走代理。"),
    "modeExplicitApplyUncertain": m73,
    "modeExplicitNotApplied": MessageLookupByLibrary.simpleMessage(
      "模式和系统显式设置未应用：没有当前配置或 TUN 准备失败。",
    ),
    "modeGlobalDesc": MessageLookupByLibrary.simpleMessage("全部流量都走所选代理组。"),
    "modeRuleDesc": MessageLookupByLibrary.simpleMessage(
      "按规则分流，命中规则决定走代理还是直连。",
    ),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("单色"),
    "months": m74,
    "more": MessageLookupByLibrary.simpleMessage("查看"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("更多 IP 信息"),
    "mrsCopyRawLink": MessageLookupByLibrary.simpleMessage("复制为 GitHub Raw 链接"),
    "mrsCopyUrl": MessageLookupByLibrary.simpleMessage("复制链接 URL"),
    "mrsLookup": MessageLookupByLibrary.simpleMessage("MRS 速查"),
    "mrsLookupDesc": MessageLookupByLibrary.simpleMessage(
      "输入域名或 IP，查它被哪些分流规则收录——用来确认某个网站为什么走代理或直连",
    ),
    "mrsLookupDescShort": MessageLookupByLibrary.simpleMessage("查域名被哪些规则收录"),
    "mrsLookupHint": MessageLookupByLibrary.simpleMessage("输入域名或 IP"),
    "mrsMissing": MessageLookupByLibrary.simpleMessage("未找到内置的 BundleMRS"),
    "mrsNoMatch": MessageLookupByLibrary.simpleMessage("未匹配到任何规则集"),
    "mrsPrepareFailed": MessageLookupByLibrary.simpleMessage(
      "内置规则集加载失败。请重启应用后重试。",
    ),
    "mrsReferenced": MessageLookupByLibrary.simpleMessage("使用中"),
    "mrsResolveDns": MessageLookupByLibrary.simpleMessage("使用 DNS 规则解析域名"),
    "mrsResolveDnsDesc": MessageLookupByLibrary.simpleMessage(
      "开启后，针对域名按当前 DNS 配置解析出 IP 并进行匹配",
    ),
    "mrsRules": m75,
    "mrsTapAction": MessageLookupByLibrary.simpleMessage("自定义点击行为"),
    "mrsVia": m76,
    "mrsViewRules": MessageLookupByLibrary.simpleMessage("查看规则列表"),
    "mtuCustomDesc": MessageLookupByLibrary.simpleMessage("手动输入 MTU 数值。"),
    "mtuJumboDesc": MessageLookupByLibrary.simpleMessage(
      "巨型帧，包数量更少，需全链路支持 9000。",
    ),
    "mtuMediumDesc": MessageLookupByLibrary.simpleMessage("较大的 MTU，兼顾开销与兼容性。"),
    "name": MessageLookupByLibrary.simpleMessage("名称"),
    "nameSort": MessageLookupByLibrary.simpleMessage("按名称排序"),
    "nameserver": MessageLookupByLibrary.simpleMessage("域名服务器"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析域名"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("域名服务器策略"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage("指定对应域名服务器策略"),
    "natCopyResult": MessageLookupByLibrary.simpleMessage("复制结果"),
    "natDescBlocked": MessageLookupByLibrary.simpleMessage(
      "没有收到 STUN 响应：UDP 可能被防火墙、运营商或出站节点阻断。",
    ),
    "natDescCone": MessageLookupByLibrary.simpleMessage(
      "大部分 P2P 和联机都能正常使用。当前服务器无法细分是 NAT1–3 中的哪一种，换个服务器可以测得更准。",
    ),
    "natDescFullCone": MessageLookupByLibrary.simpleMessage(
      "NAT1：任何外部主机都可以连入，P2P、联机游戏与语音通话最友好。",
    ),
    "natDescOpen": MessageLookupByLibrary.simpleMessage(
      "没有 NAT，外部可直接访问本机，P2P 与联机体验最佳。",
    ),
    "natDescPortRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT3：仅限你联系过的地址和端口回连，部分 P2P 与联机可能需要中继。",
    ),
    "natDescRestricted": MessageLookupByLibrary.simpleMessage(
      "NAT2：只有你主动联系过的地址才能回连，大多数 P2P 与游戏可正常使用。",
    ),
    "natDescSymmetric": MessageLookupByLibrary.simpleMessage(
      "NAT4：每个目标使用不同的映射端口，P2P 直连很难成功，通常需要中继。",
    ),
    "natDescUnknown": MessageLookupByLibrary.simpleMessage("无法判断 NAT 类型。"),
    "natErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "无法连接 STUN 服务器",
    ),
    "natErrorUnsupported": MessageLookupByLibrary.simpleMessage("当前出站不支持 UDP"),
    "natExternalIp": MessageLookupByLibrary.simpleMessage("外部 IP"),
    "natExternalPort": MessageLookupByLibrary.simpleMessage("外部端口"),
    "natFiltering": MessageLookupByLibrary.simpleMessage("过滤行为"),
    "natLocalIp": MessageLookupByLibrary.simpleMessage("本地 IP"),
    "natMapping": MessageLookupByLibrary.simpleMessage("映射行为"),
    "natMappingAddress": MessageLookupByLibrary.simpleMessage("地址相关"),
    "natMappingAddressPort": MessageLookupByLibrary.simpleMessage("地址和端口相关"),
    "natMappingDependent": MessageLookupByLibrary.simpleMessage("目标相关"),
    "natMappingIndependent": MessageLookupByLibrary.simpleMessage("端点无关"),
    "natPhaseBinding": MessageLookupByLibrary.simpleMessage("绑定"),
    "natPhaseFiltering": MessageLookupByLibrary.simpleMessage("过滤"),
    "natPhaseMapping": MessageLookupByLibrary.simpleMessage("映射"),
    "natPortPreserve": MessageLookupByLibrary.simpleMessage("端口保持"),
    "natPreserved": MessageLookupByLibrary.simpleMessage("保持"),
    "natProxyTip": MessageLookupByLibrary.simpleMessage(
      "经代理检测时，结果反映的是出站节点一侧的 NAT，而不是本机网络。",
    ),
    "natRandomized": MessageLookupByLibrary.simpleMessage("随机"),
    "natReady": MessageLookupByLibrary.simpleMessage("点击下方按钮开始检测"),
    "natResult": MessageLookupByLibrary.simpleMessage("检测结果"),
    "natRetest": MessageLookupByLibrary.simpleMessage("重新检测"),
    "natServer": MessageLookupByLibrary.simpleMessage("STUN 服务器"),
    "natServerCustom": MessageLookupByLibrary.simpleMessage("自定义服务器"),
    "natServerHint": MessageLookupByLibrary.simpleMessage(
      "主机:端口，例如 stun.example.com:3478",
    ),
    "natServerInvalid": MessageLookupByLibrary.simpleMessage("请输入有效的 主机:端口"),
    "natStart": MessageLookupByLibrary.simpleMessage("开始检测"),
    "natTest": MessageLookupByLibrary.simpleMessage("NAT 检测"),
    "natTestDesc": MessageLookupByLibrary.simpleMessage(
      "测你的网络是哪种 NAT 类型——决定游戏联机、P2P 能不能直接连上对方",
    ),
    "natTestDescShort": MessageLookupByLibrary.simpleMessage(
      "测 NAT 类型与 UDP 连通性",
    ),
    "natType": MessageLookupByLibrary.simpleMessage("NAT 类型"),
    "natTypeBlocked": MessageLookupByLibrary.simpleMessage("UDP 被阻断"),
    "natTypeCone": MessageLookupByLibrary.simpleMessage("圆锥型 NAT"),
    "natTypeFullCone": MessageLookupByLibrary.simpleMessage("完全圆锥型 NAT"),
    "natTypeOpen": MessageLookupByLibrary.simpleMessage("公网直连"),
    "natTypePortRestricted": MessageLookupByLibrary.simpleMessage(
      "端口受限圆锥型 NAT",
    ),
    "natTypeRestricted": MessageLookupByLibrary.simpleMessage("受限圆锥型 NAT"),
    "natTypeSymmetric": MessageLookupByLibrary.simpleMessage("对称型 NAT"),
    "natTypeUnknown": MessageLookupByLibrary.simpleMessage("未知"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage("动效反馈"),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "底部导航栏动画触感反馈",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("轨迹"),
    "navHome": MessageLookupByLibrary.simpleMessage("首页"),
    "navPalace": MessageLookupByLibrary.simpleMessage("星宫"),
    "navTools": MessageLookupByLibrary.simpleMessage("设置"),
    "network": MessageLookupByLibrary.simpleMessage("网络"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("修改网络相关设置"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("网络检测"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "网络异常，请稍后再试",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("网络修复"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage("修复系统网络检测地球图标问题"),
    "networkFixFailed": MessageLookupByLibrary.simpleMessage(
      "网络修复设置失败。展开下方原始信息可查看或复制。",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("网卡选择"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("网络匹配"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "输入 IP、CIDR 或 Gateway:IP/CIDR",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("网络速度"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("网速通知"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "在通知栏显示网速和订阅信息",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("网络类型"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "newLogsCount": m77,
    "noAnimation": MessageLookupByLibrary.simpleMessage("默认"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage("未找到备份文件"),
    "noData": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("暂无快捷键"),
    "noIcon": MessageLookupByLibrary.simpleMessage("无图标"),
    "noImportableFiles": MessageLookupByLibrary.simpleMessage(
      "没有可导入的配置文件。支持非空的 .yaml、.yml、.json、.txt 文件。",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("暂无信息"),
    "noMatchedLogs": MessageLookupByLibrary.simpleMessage("没有符合条件的日志"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("暂无更多信息"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("无网络"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("无网络应用"),
    "noNodePrefix": MessageLookupByLibrary.simpleMessage("不加前缀"),
    "noProxy": MessageLookupByLibrary.simpleMessage("暂无代理"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage("请创建配置或者添加有效配置文件"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析 IP"),
    "noSettingsAvailable": MessageLookupByLibrary.simpleMessage("暂无可用设置"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("未获取到状态"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("无用量统计"),
    "node": MessageLookupByLibrary.simpleMessage("节点"),
    "nodeAdd": MessageLookupByLibrary.simpleMessage("添加节点"),
    "nodeClipboardDesc": MessageLookupByLibrary.simpleMessage(
      "支持分享链接、Base64 与 YAML 片段",
    ),
    "nodeCopied": MessageLookupByLibrary.simpleMessage("已复制"),
    "nodeDefinition": MessageLookupByLibrary.simpleMessage("节点定义（YAML）"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("节点排除"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage("排除所有匹配到的节点"),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|香港|🇭🇰",
    ),
    "nodeExportAll": MessageLookupByLibrary.simpleMessage("全部导出为 YAML"),
    "nodeFileDesc": MessageLookupByLibrary.simpleMessage("读取文件中的节点"),
    "nodeFrontProxy": MessageLookupByLibrary.simpleMessage("前置代理"),
    "nodeFrontProxyHint": MessageLookupByLibrary.simpleMessage(
      "落地节点经此代理或分组出去，留空为直连",
    ),
    "nodeImport": MessageLookupByLibrary.simpleMessage("导入节点"),
    "nodeImportClipboard": MessageLookupByLibrary.simpleMessage("从剪贴板"),
    "nodeImportEmpty": MessageLookupByLibrary.simpleMessage("未找到有效节点"),
    "nodeImportFile": MessageLookupByLibrary.simpleMessage("从文件导入"),
    "nodeImportImage": MessageLookupByLibrary.simpleMessage("从图片识别"),
    "nodeImportNothing": MessageLookupByLibrary.simpleMessage("没有找到可导入的节点"),
    "nodeImportPaste": MessageLookupByLibrary.simpleMessage("手动粘贴"),
    "nodeImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "一行一条链接，或 Base64、YAML",
    ),
    "nodeImportResultDesc": m78,
    "nodeImportResultTitle": MessageLookupByLibrary.simpleMessage("导入结果"),
    "nodeImportScan": MessageLookupByLibrary.simpleMessage("扫码导入"),
    "nodeImportSkipped": m79,
    "nodeInvalidDefinition": MessageLookupByLibrary.simpleMessage(
      "不是完整的节点：名称、类型、服务器与端口必填",
    ),
    "nodeLibrary": MessageLookupByLibrary.simpleMessage("节点库"),
    "nodeLibraryEmpty": MessageLookupByLibrary.simpleMessage(
      "暂无节点，从右上角 + 导入第一个",
    ),
    "nodeLibraryMountDesc": MessageLookupByLibrary.simpleMessage(
      "保存的单节点、前置代理与分享",
    ),
    "nodeManualDesc": MessageLookupByLibrary.simpleMessage(
      "支持分享链接、Base64 与 YAML",
    ),
    "nodeName": MessageLookupByLibrary.simpleMessage("节点名称"),
    "nodePrefix": MessageLookupByLibrary.simpleMessage("节点前缀"),
    "nodePrefixValue": m80,
    "nodeQrcodeDesc": MessageLookupByLibrary.simpleMessage("扫描节点分享二维码"),
    "nodeRole": MessageLookupByLibrary.simpleMessage("节点用途"),
    "nodeShareUri": MessageLookupByLibrary.simpleMessage("复制节点链接"),
    "nodeShareYaml": MessageLookupByLibrary.simpleMessage("复制 YAML"),
    "nodeShareYamlOnly": MessageLookupByLibrary.simpleMessage(
      "这种节点没有链接形式，未复制；请改用 YAML",
    ),
    "nodeSwitchFailedRestored": MessageLookupByLibrary.simpleMessage(
      "节点切换失败，已恢复原来的节点。怎么办：先更新订阅再切换；仍失败，请把这条提示截图发给我们排查。",
    ),
    "nodeTestFailed": MessageLookupByLibrary.simpleMessage("不可用"),
    "nodesSort": MessageLookupByLibrary.simpleMessage("节点排序"),
    "none": MessageLookupByLibrary.simpleMessage("无"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("不推荐"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("当前代理组无法选中"),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("未解锁"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("高优先级"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "调整当前通知栏为前台高优先级",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "高优先级通知在有些定制系统上可以缓解后台核心保活的问题，如果你的 VPN 服务当前运行正常，这个选项建议继续保持关闭，确定要开启吗",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("使用 NTP 时间服务"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("更新时间"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("端口"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("服务器"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("状态"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("开启 NTP 时间服务"),
    "nullNodeDesc": MessageLookupByLibrary.simpleMessage("没有节点，请先添加节点"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("没有配置文件,请先添加配置文件"),
    "nullTip": m81,
    "nullUdpConnections": MessageLookupByLibrary.simpleMessage("暂无 UDP 连接"),
    "numberRangeInvalid": m82,
    "numberTip": m83,
    "officialChannel": MessageLookupByLibrary.simpleMessage("官方频道"),
    "officialWebsite": MessageLookupByLibrary.simpleMessage("官方网站"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("一列"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("在线面板"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("仅图标"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("仅第三方应用"),
    "onlyShow": m84,
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("代理流量统计"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将只统计代理流量",
    ),
    "openDashboard": MessageLookupByLibrary.simpleMessage("打开 Zashboard"),
    "openRouterAdmin": MessageLookupByLibrary.simpleMessage("打开后台网关"),
    "openSettings": MessageLookupByLibrary.simpleMessage("打开设置"),
    "operationFailedDetail": MessageLookupByLibrary.simpleMessage(
      "操作失败，原因未能识别。展开下方原始信息可查看或复制。",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("归属 / ASN"),
    "options": MessageLookupByLibrary.simpleMessage("选项"),
    "organizationDomain": MessageLookupByLibrary.simpleMessage("组织 / 域名"),
    "other": MessageLookupByLibrary.simpleMessage("其他"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("增强工具"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("修改增强工具设置"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("出站模式"),
    "override": MessageLookupByLibrary.simpleMessage("覆写"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("覆写代理相关配置"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("覆盖目标地址"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "以识别出的真实域名选线路",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("覆写 DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的 DNS 选项",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "覆写Experimental",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的实验性配置",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("覆写 NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的 NTP 选项",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage("覆盖原始规则"),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("覆写 Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的 Sniffer 选项",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("覆盖配置"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("覆写 Tunnel"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的 Tunnel 选项",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "权限被拒绝。没有权限无法访问应用列表。",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "此功能需要访问已安装应用列表的权限。是否授予此权限？",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("调色板"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("解析纯 IP 连接"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("只有 IP 时也识别目标"),
    "password": MessageLookupByLibrary.simpleMessage("密码"),
    "paste": MessageLookupByLibrary.simpleMessage("粘贴"),
    "pianoWave": MessageLookupByLibrary.simpleMessage("琴键律动"),
    "pin": MessageLookupByLibrary.simpleMessage("置顶"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("请绑定 WebDAV"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "请先关闭系统代理",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage("请先关闭虚拟网卡"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("请输入脚本名称"),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "请输入管理员密码",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("请上传文件"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "请上传有效的二维码",
    ),
    "port": MessageLookupByLibrary.simpleMessage("端口"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("请输入不同的端口"),
    "portTip": m85,
    "pouringHourGlass": MessageLookupByLibrary.simpleMessage("流沙倾注"),
    "pouringHourGlassRefined": MessageLookupByLibrary.simpleMessage("玉漏凝光"),
    "powerSwitch": MessageLookupByLibrary.simpleMessage("启动开关"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("优先使用 DoH 的 HTTP/3"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("请按下按键"),
    "preview": MessageLookupByLibrary.simpleMessage("预览"),
    "privacyCopyMasked": MessageLookupByLibrary.simpleMessage(
      "隐私模式已开——已复制遮罩值，不是原文。",
    ),
    "privacyMode": MessageLookupByLibrary.simpleMessage("隐私模式"),
    "privacyModeAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "隐私模式已开启——点顶部横幅关闭。",
    ),
    "privacyModeDesc": MessageLookupByLibrary.simpleMessage("遮罩敏感信息，方便截图分享"),
    "privacyModeOnBanner": MessageLookupByLibrary.simpleMessage(
      "隐私模式已开——名称与地址已遮罩，点此关闭。",
    ),
    "privacyModeTitleHint": MessageLookupByLibrary.simpleMessage("长按或右键进入隐私模式"),
    "privacyPermInstallBody": MessageLookupByLibrary.simpleMessage(
      "本应用声明 Android 的 REQUEST_INSTALL_PACKAGES 权限，只为在你选择应用内更新时，把已下载并校验通过的更新包交给系统安装器。它绝不静默安装任何东西：Android 会弹出自己的确认，你可以拒绝。此权限不会用来安装其他任何软件包。",
    ),
    "privacyPermInstallTitle": MessageLookupByLibrary.simpleMessage(
      "安装更新（Android）",
    ),
    "privacyPermLocalNetworkBody": MessageLookupByLibrary.simpleMessage(
      "本应用声明 Android 的 ACCESS_LOCAL_NETWORK 权限，是为了让核心能到达你自己本地网络里的设备——例如家里的路由器、NAS、打印机，或你 tailnet 里的另一台设备——当你的规则让这类流量直连、或经内置 Tailscale 入口时。它不用于扫描或盘点你的网络，你本地设备的信息也不会被上传，或写进备份与日志。",
    ),
    "privacyPermLocalNetworkTitle": MessageLookupByLibrary.simpleMessage(
      "本地网络访问（Android）",
    ),
    "privacyPermissionsTitle": MessageLookupByLibrary.simpleMessage("权限说明"),
    "privateIp": MessageLookupByLibrary.simpleMessage("私有 / 局域网 IP 地址"),
    "process": MessageLookupByLibrary.simpleMessage("进程"),
    "processPath": MessageLookupByLibrary.simpleMessage("进程路径"),
    "processPriorityFailed": MessageLookupByLibrary.simpleMessage(
      "设置进程优先级失败。展开下方原始信息可查看或复制。",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("配置文件规则"),
    "profileAutoUpdateFailed": m86,
    "profileAutoUpdateFailedMore": m87,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入有效间隔时间格式"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入自动更新间隔时间"),
    "profileCurrent": MessageLookupByLibrary.simpleMessage("当前"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "配置文件已经修改，是否关闭自动更新？",
    ),
    "profileImportFailed": m88,
    "profileManage": MessageLookupByLibrary.simpleMessage("配置管理"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置名称",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "配置解析失败。内容可能已损坏或格式不受支持；请重新导入，或向服务商索取一份新的配置。",
    ),
    "profileSwitchFailedReason": m89,
    "profileSwitchFailedRollbackReason": m90,
    "profileSwitchMode": MessageLookupByLibrary.simpleMessage("网络配置切换"),
    "profileSyncSummary": m91,
    "profileSyncSummaryWithFailures": m92,
    "profileUpdateFailed": m93,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入以 http:// 或 https:// 开头的完整链接。",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置 URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "progress": MessageLookupByLibrary.simpleMessage("进程"),
    "project": MessageLookupByLibrary.simpleMessage("项目"),
    "projectLinks": MessageLookupByLibrary.simpleMessage("项目入口"),
    "providerSideLoadEmpty": MessageLookupByLibrary.simpleMessage(
      "所选文件为空，未载入任何内容",
    ),
    "providerSideLoadSeeded": m94,
    "providerSideLoaded": m95,
    "providerUpdated": m96,
    "providerVerifiedLatest": m97,
    "providers": MessageLookupByLibrary.simpleMessage("提供者"),
    "providersCount": m98,
    "providersNoneToUpdate": MessageLookupByLibrary.simpleMessage("没有可更新的提供者"),
    "providersNoneToUpdateProxy": MessageLookupByLibrary.simpleMessage(
      "没有可更新的代理集",
    ),
    "providersNoneToUpdateRule": MessageLookupByLibrary.simpleMessage(
      "没有可更新的规则集",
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
    "proxiesCount": MessageLookupByLibrary.simpleMessage("代理节点"),
    "proxiesGuideTitle": MessageLookupByLibrary.simpleMessage("代理页指引"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("代理设置"),
    "proxy": MessageLookupByLibrary.simpleMessage("代理"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("代理链"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("代理组"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("代理组"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("代理域名服务器"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析代理节点的域名"),
    "proxyPort": MessageLookupByLibrary.simpleMessage("代理端口"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("设置 Clash 监听端口"),
    "proxyProviderNodes": MessageLookupByLibrary.simpleMessage("代理集节点"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("代理提供者"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("代理集"),
    "proxyTraffic": MessageLookupByLibrary.simpleMessage("代理流量"),
    "pulse": MessageLookupByLibrary.simpleMessage("脉冲律动"),
    "pulsingGrid": MessageLookupByLibrary.simpleMessage("矩阵脉动"),
    "pumpingHeart": MessageLookupByLibrary.simpleMessage("怦然心动"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("纯黑模式"),
    "pureBlackModeDesc": MessageLookupByLibrary.simpleMessage("深色模式下页面背景使用纯黑"),
    "qrcode": MessageLookupByLibrary.simpleMessage("二维码"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("扫描二维码导入配置文件"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("禁用 QUIC 显式拥塞通知"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC 不用拥塞通知标记",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("禁用 QUIC 通用分段卸载"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC 不用分段卸载加速",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUIC 端口嗅探"),
    "quickResponse": MessageLookupByLibrary.simpleMessage("快速响应"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "网络变化或切换节点时主动断开连接",
    ),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("彩虹"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("实时速度"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("可回收"),
    "recordDelayHistory": MessageLookupByLibrary.simpleMessage("记录测速历史"),
    "recordDelayHistoryDesc": MessageLookupByLibrary.simpleMessage(
      "只在本机保留最近 7 天测速结果",
    ),
    "recovery": MessageLookupByLibrary.simpleMessage("恢复"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("恢复所有数据"),
    "recoveryDecryptedTip": MessageLookupByLibrary.simpleMessage("已使用当前密码解密恢复"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("仅恢复配置文件"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("恢复策略"),
    "recoveryStrategyCompatibleDesc": MessageLookupByLibrary.simpleMessage(
      "把备份合并进现有数据，尽量保留现有内容。",
    ),
    "recoveryStrategyDesc_compatible": MessageLookupByLibrary.simpleMessage(
      "保留本机已有的配置和脚本，按 ID 合并备份中的内容",
    ),
    "recoveryStrategyDesc_override": MessageLookupByLibrary.simpleMessage(
      "清空本机的配置和脚本，完全替换为备份中的内容",
    ),
    "recoveryStrategyOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "用备份完全覆盖现有数据。",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("兼容"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("覆盖"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("恢复成功"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir端口"),
    "redo": MessageLookupByLibrary.simpleMessage("重做"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("刷新应用列表"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage("是否刷新应用列表？"),
    "regExp": MessageLookupByLibrary.simpleMessage("正则"),
    "regenerate": MessageLookupByLibrary.simpleMessage("重新生成"),
    "regexInvalid": MessageLookupByLibrary.simpleMessage("正则表达式格式错误"),
    "regionGroups": MessageLookupByLibrary.simpleMessage("地区分组"),
    "regionGroupsTip": MessageLookupByLibrary.simpleMessage(
      "没有匹配节点的地区不会生成策略组，未匹配任何地区的节点归入「其他节点」",
    ),
    "regionName": MessageLookupByLibrary.simpleMessage("国家名称"),
    "regionRegex": MessageLookupByLibrary.simpleMessage("匹配正则"),
    "registerWarp": MessageLookupByLibrary.simpleMessage("注册 Cloudflare WARP"),
    "registerWarpDesc": MessageLookupByLibrary.simpleMessage(
      "生成 WireGuard 落地节点",
    ),
    "registerWarpFailed": MessageLookupByLibrary.simpleMessage("WARP 注册失败"),
    "registerWarpTip": m108,
    "regularNode": MessageLookupByLibrary.simpleMessage("常规节点"),
    "regularNodeDesc": MessageLookupByLibrary.simpleMessage("直接连接，加入所选代理组即可"),
    "reject": MessageLookupByLibrary.simpleMessage("拦截"),
    "relatedSettings": MessageLookupByLibrary.simpleMessage("相关设置"),
    "remainingTraffic": MessageLookupByLibrary.simpleMessage("剩余流量"),
    "remote": MessageLookupByLibrary.simpleMessage("远程"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("备份数据到 WebDAV"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("远程目标"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "通过 WebDAV 恢复数据",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("移除"),
    "rename": MessageLookupByLibrary.simpleMessage("重命名"),
    "replace": MessageLookupByLibrary.simpleMessage("替换"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("全部替换"),
    "request": MessageLookupByLibrary.simpleMessage("请求"),
    "reset": MessageLookupByLibrary.simpleMessage("重置"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("重置图标缓存"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "是否重置本地图标缓存？这个操作是安全的，因为应用会再次从远程链接自动获取。",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("确定要重置吗?"),
    "resizeTile": MessageLookupByLibrary.simpleMessage("调整模块大小"),
    "resourceBundled": MessageLookupByLibrary.simpleMessage("内置"),
    "resourceChannel": MessageLookupByLibrary.simpleMessage("频道"),
    "resources": MessageLookupByLibrary.simpleMessage("外部资源"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("查看外部资源或规则集合"),
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守规则"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage("DNS 也按分流规则选服务器"),
    "restart": MessageLookupByLibrary.simpleMessage("重启"),
    "restartApp": MessageLookupByLibrary.simpleMessage("重启软件"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage("是否手动重启内核？"),
    "restartCoreFailedSolution": MessageLookupByLibrary.simpleMessage(
      "怎么办：等几秒再试一次；反复失败请完全退出应用后重新打开；仍不行，请把本提示截图发给我们排查。",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("重启内核"),
    "restartTip": MessageLookupByLibrary.simpleMessage("重启 TUN 后生效"),
    "restore": MessageLookupByLibrary.simpleMessage("还原"),
    "restoreBundled": MessageLookupByLibrary.simpleMessage("恢复内置版本"),
    "restoreDefaults": MessageLookupByLibrary.simpleMessage("恢复默认"),
    "restoreInProgress": MessageLookupByLibrary.simpleMessage(
      "已有恢复正在进行，请等它完成后再试。",
    ),
    "restoreStageApplying": MessageLookupByLibrary.simpleMessage(
      "正在应用备份，请保持应用打开…",
    ),
    "restoreStageDecrypting": MessageLookupByLibrary.simpleMessage(
      "正在解密并读取备份…",
    ),
    "restoreStageDownloading": m109,
    "restoreStageListing": MessageLookupByLibrary.simpleMessage(
      "正在从服务器拉取备份列表…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("重试"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("右键点击"),
    "ring": MessageLookupByLibrary.simpleMessage("光环流转"),
    "ripple": MessageLookupByLibrary.simpleMessage("水波荡漾"),
    "rootDaemonWatch": MessageLookupByLibrary.simpleMessage("规则守护"),
    "rootDaemonWatchDesc": MessageLookupByLibrary.simpleMessage(
      "Root 模式运行期间，本机地址或热点共享接口变化时自动刷新规则，异常退出后清扫残留规则。",
    ),
    "rootEbpfHelp": MessageLookupByLibrary.simpleMessage(
      "当前内核没有开放 eBPF，BPF2SOCKS 无法运行。请选择其它 Root 模式，或换用开启 eBPF 的内核。",
    ),
    "rootGuide": MessageLookupByLibrary.simpleMessage("操作说明"),
    "rootGuideNotes": MessageLookupByLibrary.simpleMessage("注意事项"),
    "rootGuidePrereq": MessageLookupByLibrary.simpleMessage("前置条件"),
    "rootGuideScenes": MessageLookupByLibrary.simpleMessage("适用场景与选型"),
    "rootGuideSteps": MessageLookupByLibrary.simpleMessage("开启与切换步骤"),
    "rootGuideTroubles": MessageLookupByLibrary.simpleMessage("常见问题"),
    "rootNoRootHelp": MessageLookupByLibrary.simpleMessage(
      "没有 Root 权限：请在你的 Root 管理器（Magisk、KernelSU 或 APatch）里给本应用授权超级用户，然后重试。",
    ),
    "rootStatusEbpfNo": MessageLookupByLibrary.simpleMessage("eBPF：不支持"),
    "rootStatusEbpfOk": MessageLookupByLibrary.simpleMessage("eBPF：支持"),
    "rootStatusNoRoot": MessageLookupByLibrary.simpleMessage("Root 权限：不可用"),
    "rootStatusRooted": MessageLookupByLibrary.simpleMessage("Root 权限：已获得"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("单圆自转"),
    "rotatingPlain": MessageLookupByLibrary.simpleMessage("灵板翻转"),
    "routeAddCount": m110,
    "routeCategoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "routeCategoryDeveloper": MessageLookupByLibrary.simpleMessage("开发工具"),
    "routeCategoryFinance": MessageLookupByLibrary.simpleMessage("金融支付"),
    "routeCategoryGaming": MessageLookupByLibrary.simpleMessage("游戏"),
    "routeCategorySocial": MessageLookupByLibrary.simpleMessage("社交通讯"),
    "routeCategoryStreaming": MessageLookupByLibrary.simpleMessage("流媒体"),
    "routeCategoryTech": MessageLookupByLibrary.simpleMessage("科技平台"),
    "routeNameInvalid": MessageLookupByLibrary.simpleMessage("名称不能包含逗号或换行"),
    "routeRemoveCount": m111,
    "routeTarget": MessageLookupByLibrary.simpleMessage("默认出口"),
    "routeTrace": MessageLookupByLibrary.simpleMessage("路由追踪"),
    "routeTraceChain": MessageLookupByLibrary.simpleMessage("代理链"),
    "routeTraceCheckedRules": MessageLookupByLibrary.simpleMessage("已检查的规则"),
    "routeTraceDesc": MessageLookupByLibrary.simpleMessage(
      "跟踪一个域名在 App 里的全过程：怎么解析、命中哪条规则、最后走代理还是直连",
    ),
    "routeTraceDescShort": MessageLookupByLibrary.simpleMessage("追踪域名解析与分流过程"),
    "routeTraceDns": MessageLookupByLibrary.simpleMessage("DNS 解析"),
    "routeTraceDnsBy": m112,
    "routeTraceDnsIp": MessageLookupByLibrary.simpleMessage("目标本身是 IP，无需解析"),
    "routeTraceDnsSkipped": MessageLookupByLibrary.simpleMessage(
      "匹配过程中无需解析 IP",
    ),
    "routeTraceFinal": MessageLookupByLibrary.simpleMessage("最终出站"),
    "routeTraceHint": MessageLookupByLibrary.simpleMessage("输入域名、IP 或网址"),
    "routeTraceHostsHit": m113,
    "routeTraceInput": MessageLookupByLibrary.simpleMessage("目标"),
    "routeTraceModeDirect": MessageLookupByLibrary.simpleMessage("直连模式：所有流量直连"),
    "routeTraceModeGlobal": MessageLookupByLibrary.simpleMessage(
      "全局模式：所有流量走 GLOBAL",
    ),
    "routeTraceNoMatch": MessageLookupByLibrary.simpleMessage("没有规则命中，按直连处理"),
    "routeTraceRules": MessageLookupByLibrary.simpleMessage("规则匹配"),
    "routeTraceRulesSummary": m114,
    "routeTraceRulesTotal": m115,
    "routeTraceSkipMissing": MessageLookupByLibrary.simpleMessage("目标不存在，跳过"),
    "routeTraceSkipPass": MessageLookupByLibrary.simpleMessage("PASS 跳过"),
    "routeTraceSkipUdp": MessageLookupByLibrary.simpleMessage("不支持 UDP，跳过"),
    "routeTraceStopped": MessageLookupByLibrary.simpleMessage("代理未启动，无法模拟内核路由"),
    "routeTraceTrigger": MessageLookupByLibrary.simpleMessage("触发解析"),
    "routeTraceTruncated": MessageLookupByLibrary.simpleMessage("仅显示前 3000 条"),
    "routeTraceUdpUnsupported": MessageLookupByLibrary.simpleMessage(
      "该出站不支持 UDP",
    ),
    "routeTraceViewRules": MessageLookupByLibrary.simpleMessage("查看已检查的规则"),
    "rule": MessageLookupByLibrary.simpleMessage("规则"),
    "ruleAdded": MessageLookupByLibrary.simpleMessage("规则已添加并生效"),
    "ruleAlreadyExists": MessageLookupByLibrary.simpleMessage("这条规则已存在"),
    "ruleCount": m116,
    "ruleCountIncluded": m117,
    "ruleDescAnd": MessageLookupByLibrary.simpleMessage("所有子条件同时满足：((A),(B))。"),
    "ruleDescDomain": MessageLookupByLibrary.simpleMessage("只匹配这个完整域名。"),
    "ruleDescDomainKeyword": MessageLookupByLibrary.simpleMessage(
      "匹配包含这段文字的域名。",
    ),
    "ruleDescDomainRegex": MessageLookupByLibrary.simpleMessage("用正则表达式匹配域名。"),
    "ruleDescDomainSuffix": MessageLookupByLibrary.simpleMessage(
      "匹配这个域名及其所有子域名。",
    ),
    "ruleDescDscp": MessageLookupByLibrary.simpleMessage("匹配 DSCP 值。"),
    "ruleDescDstPort": MessageLookupByLibrary.simpleMessage("匹配目标端口。"),
    "ruleDescGeoip": MessageLookupByLibrary.simpleMessage("匹配目标 IP 的国家/地区代码。"),
    "ruleDescGeosite": MessageLookupByLibrary.simpleMessage(
      "匹配 GeoSite 分类，如 cn、google。",
    ),
    "ruleDescInName": MessageLookupByLibrary.simpleMessage("匹配入站名称。"),
    "ruleDescInPort": MessageLookupByLibrary.simpleMessage("匹配入站（监听）端口。"),
    "ruleDescInType": MessageLookupByLibrary.simpleMessage(
      "匹配入站类型，如 SOCKS、TUN。",
    ),
    "ruleDescInUser": MessageLookupByLibrary.simpleMessage("匹配入站用户名。"),
    "ruleDescIpAsn": MessageLookupByLibrary.simpleMessage(
      "匹配目标 IP 所属的 ASN 编号。",
    ),
    "ruleDescIpCidr": MessageLookupByLibrary.simpleMessage(
      "匹配 IPv4 网段，如 203.0.113.0/24。",
    ),
    "ruleDescIpCidr6": MessageLookupByLibrary.simpleMessage(
      "匹配 IPv6 网段，如 2001:db8::/32。",
    ),
    "ruleDescIpSuffix": MessageLookupByLibrary.simpleMessage("匹配以这段结尾的 IP。"),
    "ruleDescMatch": MessageLookupByLibrary.simpleMessage("匹配其余全部流量（最后兜底）。"),
    "ruleDescNetwork": MessageLookupByLibrary.simpleMessage(
      "匹配网络类型：tcp 或 udp。",
    ),
    "ruleDescNot": MessageLookupByLibrary.simpleMessage("子条件不满足时命中：((A))。"),
    "ruleDescOr": MessageLookupByLibrary.simpleMessage("任一子条件满足即可：((A),(B))。"),
    "ruleDescProcessName": MessageLookupByLibrary.simpleMessage("匹配进程（应用）名称。"),
    "ruleDescProcessNameRegex": MessageLookupByLibrary.simpleMessage(
      "用正则表达式匹配进程名称。",
    ),
    "ruleDescProcessPath": MessageLookupByLibrary.simpleMessage("匹配进程的完整路径。"),
    "ruleDescProcessPathRegex": MessageLookupByLibrary.simpleMessage(
      "用正则表达式匹配进程路径。",
    ),
    "ruleDescRuleSet": MessageLookupByLibrary.simpleMessage(
      "匹配一个规则集（rule-provider）。",
    ),
    "ruleDescSrcGeoip": MessageLookupByLibrary.simpleMessage(
      "匹配来源 IP 的国家/地区代码。",
    ),
    "ruleDescSrcIpAsn": MessageLookupByLibrary.simpleMessage(
      "匹配来源 IP 所属的 ASN 编号。",
    ),
    "ruleDescSrcIpCidr": MessageLookupByLibrary.simpleMessage("匹配来源 IP 网段。"),
    "ruleDescSrcIpSuffix": MessageLookupByLibrary.simpleMessage(
      "匹配以这段结尾的来源 IP。",
    ),
    "ruleDescSrcPort": MessageLookupByLibrary.simpleMessage("匹配来源端口。"),
    "ruleDescSubRule": MessageLookupByLibrary.simpleMessage("把命中的流量交给一个子规则集。"),
    "ruleDescUid": MessageLookupByLibrary.simpleMessage("匹配应用的用户 ID（UID）。"),
    "ruleDirectConfirmAction": MessageLookupByLibrary.simpleMessage("仍要直连"),
    "ruleDirectConsequence": MessageLookupByLibrary.simpleMessage(
      "直连：不经代理，直接连接。这个目标判定为国内、内网或组网，直连符合分流规则。",
    ),
    "ruleDirectForeignWarning": MessageLookupByLibrary.simpleMessage(
      "警告：这个目标未判定为国内。直连会绕过代理，你的真实网络地址会直接暴露给目标，这条规则也会改掉「非中国流量必须走代理」的分流。确定要直连吗？",
    ),
    "ruleDirectWarningTitle": MessageLookupByLibrary.simpleMessage("绕过代理直连？"),
    "ruleGroupConsequence": MessageLookupByLibrary.simpleMessage(
      "指向策略组：这个目标的流量交给所选策略组，按组内当前选择走。",
    ),
    "ruleHits": MessageLookupByLibrary.simpleMessage("规则命中"),
    "ruleName": MessageLookupByLibrary.simpleMessage("规则名称"),
    "rulePreviewBody": m118,
    "rulePreviewTitle": MessageLookupByLibrary.simpleMessage("预览规则"),
    "ruleProviderEntries": MessageLookupByLibrary.simpleMessage("规则条目"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("规则提供者"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("规则集"),
    "ruleRejectConsequence": MessageLookupByLibrary.simpleMessage(
      "拒绝：拦截这个目标，连接会被直接断开，应用将无法访问它。",
    ),
    "ruleSendTo": MessageLookupByLibrary.simpleMessage("指向"),
    "ruleSetFileMismatch": MessageLookupByLibrary.simpleMessage(
      "该规则集下发的文件与配置声明的类型不一致，多半是订阅或转换服务生成的文件有误。解决办法：向来源方反馈，或改用其他来源后重新同步。",
    ),
    "ruleSetMissing": m119,
    "ruleSets": MessageLookupByLibrary.simpleMessage("规则集"),
    "ruleSort": MessageLookupByLibrary.simpleMessage("规则排序"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("规则目标"),
    "ruleTargetDirect": MessageLookupByLibrary.simpleMessage("直连"),
    "ruleTargetReject": MessageLookupByLibrary.simpleMessage("拒绝"),
    "ruleTypeAnd": MessageLookupByLibrary.simpleMessage("与"),
    "ruleTypeDomain": MessageLookupByLibrary.simpleMessage("域名"),
    "ruleTypeDomainKeyword": MessageLookupByLibrary.simpleMessage("域名关键词"),
    "ruleTypeDomainRegex": MessageLookupByLibrary.simpleMessage("域名正则"),
    "ruleTypeDomainSuffix": MessageLookupByLibrary.simpleMessage("域名后缀"),
    "ruleTypeDscp": MessageLookupByLibrary.simpleMessage("DSCP"),
    "ruleTypeDstPort": MessageLookupByLibrary.simpleMessage("目标端口"),
    "ruleTypeGeoip": MessageLookupByLibrary.simpleMessage("GeoIP"),
    "ruleTypeGeosite": MessageLookupByLibrary.simpleMessage("GeoSite"),
    "ruleTypeInName": MessageLookupByLibrary.simpleMessage("入站名"),
    "ruleTypeInPort": MessageLookupByLibrary.simpleMessage("入站端口"),
    "ruleTypeInType": MessageLookupByLibrary.simpleMessage("入站类型"),
    "ruleTypeInUser": MessageLookupByLibrary.simpleMessage("入站用户"),
    "ruleTypeIpAsn": MessageLookupByLibrary.simpleMessage("IP ASN"),
    "ruleTypeIpCidr": MessageLookupByLibrary.simpleMessage("IP 段"),
    "ruleTypeIpCidr6": MessageLookupByLibrary.simpleMessage("IPv6 段"),
    "ruleTypeIpSuffix": MessageLookupByLibrary.simpleMessage("IP 后缀"),
    "ruleTypeMatch": MessageLookupByLibrary.simpleMessage("兜底"),
    "ruleTypeNetwork": MessageLookupByLibrary.simpleMessage("网络"),
    "ruleTypeNot": MessageLookupByLibrary.simpleMessage("非"),
    "ruleTypeOr": MessageLookupByLibrary.simpleMessage("或"),
    "ruleTypeProcessName": MessageLookupByLibrary.simpleMessage("进程名"),
    "ruleTypeProcessNameRegex": MessageLookupByLibrary.simpleMessage("进程名正则"),
    "ruleTypeProcessPath": MessageLookupByLibrary.simpleMessage("进程路径"),
    "ruleTypeProcessPathRegex": MessageLookupByLibrary.simpleMessage("进程路径正则"),
    "ruleTypeRuleSet": MessageLookupByLibrary.simpleMessage("规则集"),
    "ruleTypeSrcGeoip": MessageLookupByLibrary.simpleMessage("源 GeoIP"),
    "ruleTypeSrcIpAsn": MessageLookupByLibrary.simpleMessage("源 IP ASN"),
    "ruleTypeSrcIpCidr": MessageLookupByLibrary.simpleMessage("源 IP 段"),
    "ruleTypeSrcIpSuffix": MessageLookupByLibrary.simpleMessage("源 IP 后缀"),
    "ruleTypeSrcPort": MessageLookupByLibrary.simpleMessage("源端口"),
    "ruleTypeSubRule": MessageLookupByLibrary.simpleMessage("子规则"),
    "ruleTypeUid": MessageLookupByLibrary.simpleMessage("UID"),
    "rulesCheckedCount": m120,
    "rulesCount": MessageLookupByLibrary.simpleMessage("路由规则"),
    "rulesRemovedCount": m121,
    "rulesetCheckFailed": MessageLookupByLibrary.simpleMessage("规则集校验失败"),
    "runMode": MessageLookupByLibrary.simpleMessage("运行模式"),
    "runModeBpf2socks": MessageLookupByLibrary.simpleMessage("BPF2SOCKS（Root）"),
    "runModeBpf2socksDesc": MessageLookupByLibrary.simpleMessage(
      "eBPF 抓取流量送入核心 SOCKS5 端口，开销低，需要内核支持 eBPF。",
    ),
    "runModeDesc": MessageLookupByLibrary.simpleMessage(
      "代理在安卓上的运行方式。VPN 模式无需 Root；其余模式让核心以 Root 运行，须手动选择。",
    ),
    "runModeTproxy": MessageLookupByLibrary.simpleMessage("TPROXY（Root）"),
    "runModeTproxyDesc": MessageLookupByLibrary.simpleMessage(
      "核心以 Root 运行，iptables 把流量透明转发给它，不占用 VPN 名额。",
    ),
    "runModeTun2socks": MessageLookupByLibrary.simpleMessage("TUN2SOCKS（Root）"),
    "runModeTun2socksDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 设备把流量送进核心的 SOCKS5 端口，TUN 模式异常时的备选。",
    ),
    "runModeTunRoot": MessageLookupByLibrary.simpleMessage("TUN（Root）"),
    "runModeTunRootDesc": MessageLookupByLibrary.simpleMessage(
      "核心以 Root 运行，自建 TUN 设备并管理路由。",
    ),
    "runModeVpn": MessageLookupByLibrary.simpleMessage("VPN 模式"),
    "runModeVpnDesc": MessageLookupByLibrary.simpleMessage(
      "通过安卓 VPN 服务运行，无需 Root，默认模式。",
    ),
    "runTime": MessageLookupByLibrary.simpleMessage("启动时间"),
    "runningMode": MessageLookupByLibrary.simpleMessage("运行模式"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("运行时配置"),
    "rustEngineGuideBody": MessageLookupByLibrary.simpleMessage(
      "是什么：决定每条连接走哪个节点的规则匹配，默认由更快的 Rust 引擎做；Go 引擎始终在旁校验。\n默认：开启，不用动。每次配置加载后先做探针校验：Rust 与 Go 的判定逐条一致（零不一致）才由 Rust 决定；有任何不一致或引擎不可用，整套自动回退 Go，日志会写明原因。\n怎么操作：1. 在增强工具页找到「Rust 规则引擎」开关。2. 关掉它即回纯 Go；再打开即恢复默认替代。3. 切换后核心自动重载，数秒内生效，不用重启应用。\n动了会怎样：关掉后分流结果不变，只是匹配回到 Go 的速度；打开后同样先探针校验、通过才生效。已建立的连接不受影响，新连接按新状态判定。\n常见问题：日志出现 Rust 回退警告时，先看警告里的原因；想彻底不用 Rust 就关掉本开关。开关状态保存在本机，备份恢复不会替你打开它。",
    ),
    "rustEngineGuideTitle": MessageLookupByLibrary.simpleMessage("Rust 规则引擎说明"),
    "rustEngineSwitch": MessageLookupByLibrary.simpleMessage("Rust 规则引擎"),
    "rustEngineSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "规则匹配由 Rust 引擎决定",
    ),
    "rustEngineSwitchFailed": MessageLookupByLibrary.simpleMessage(
      "Rust 引擎开关未能保存，状态未改变。",
    ),
    "rustEngineSwitchOffToast": MessageLookupByLibrary.simpleMessage(
      "已关闭：核心重载后全部由纯 Go 决定。",
    ),
    "rustEngineSwitchOnToast": MessageLookupByLibrary.simpleMessage(
      "已开启：核心重载后先探针校验，零不一致才由 Rust 决定；校验不过自动回退 Go。",
    ),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("是否保存更改？"),
    "saveTip": MessageLookupByLibrary.simpleMessage("确定要保存吗？"),
    "script": MessageLookupByLibrary.simpleMessage("覆写脚本"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage("配置 JavaScript 覆写脚本"),
    "scriptFileEmpty": MessageLookupByLibrary.simpleMessage(
      "所选脚本文件为空，未导入任何内容。",
    ),
    "scriptOptAcademic": MessageLookupByLibrary.simpleMessage("学术科研"),
    "scriptOptAddAllNodes": MessageLookupByLibrary.simpleMessage("分流组添加所有节点"),
    "scriptOptAllowDirectQuic": MessageLookupByLibrary.simpleMessage(
      "放行直连QUIC",
    ),
    "scriptOptAutoSelect": MessageLookupByLibrary.simpleMessage("自动选择"),
    "scriptOptBlockForeignQuic": MessageLookupByLibrary.simpleMessage(
      "屏蔽国外QUIC",
    ),
    "scriptOptBlockWebRtc": MessageLookupByLibrary.simpleMessage("屏蔽WebRTC"),
    "scriptOptFailover": MessageLookupByLibrary.simpleMessage("故障转移"),
    "scriptOptFilterHighMultiplier": MessageLookupByLibrary.simpleMessage(
      "过滤高倍率节点",
    ),
    "scriptOptFilterLowMultiplier": MessageLookupByLibrary.simpleMessage(
      "过滤低倍率节点",
    ),
    "scriptOptFilterNonRegion": MessageLookupByLibrary.simpleMessage("过滤非地区节点"),
    "scriptOptForceTun": MessageLookupByLibrary.simpleMessage("强制TUN"),
    "scriptOptHideRegionManualGroups": MessageLookupByLibrary.simpleMessage(
      "隐藏地区手动选择组",
    ),
    "scriptOptHighLowMultiplierGroups": MessageLookupByLibrary.simpleMessage(
      "生成高低倍率组",
    ),
    "scriptOptLoadBalance": MessageLookupByLibrary.simpleMessage("负载均衡"),
    "scriptOptManualSelect": MessageLookupByLibrary.simpleMessage("手动选择"),
    "scriptOptMinimalCnGlobal": MessageLookupByLibrary.simpleMessage(
      "极简国内外分流模式",
    ),
    "scriptOptMinimalMode": MessageLookupByLibrary.simpleMessage("极简模式"),
    "scriptOptMultiplierGroups": MessageLookupByLibrary.simpleMessage("生成倍率组"),
    "scriptOptPreferCnDns": MessageLookupByLibrary.simpleMessage("优先国内DNS加速"),
    "scriptOptPreferIpv6Nodes": MessageLookupByLibrary.simpleMessage(
      "优先连接IPv6节点",
    ),
    "scriptOptProxyIpv4First": MessageLookupByLibrary.simpleMessage("代理IPV4优先"),
    "scriptOptProxyIpv6First": MessageLookupByLibrary.simpleMessage("代理IPV6优先"),
    "scriptOptRegionAutoGroups": MessageLookupByLibrary.simpleMessage(
      "生成地区自动选择组",
    ),
    "scriptOptRemoteTools": MessageLookupByLibrary.simpleMessage("远控工具"),
    "scriptOptResidentialGroups": MessageLookupByLibrary.simpleMessage(
      "生成家宽节点组",
    ),
    "scriptOtherOptions": MessageLookupByLibrary.simpleMessage("其他设置"),
    "scriptPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "脚本只对你为其指定的配置运行（默认不指定）。它能读取并改写该配置的全部内容，包括节点凭据，但不能联网或访问文件。只指定你信任的脚本。",
    ),
    "search": MessageLookupByLibrary.simpleMessage("搜索"),
    "searchIcons": MessageLookupByLibrary.simpleMessage("搜索图标"),
    "searchRuleSets": MessageLookupByLibrary.simpleMessage("搜索规则集"),
    "searchServices": MessageLookupByLibrary.simpleMessage("搜索服务名称"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secretCopied": MessageLookupByLibrary.simpleMessage("密码已复制到剪贴板"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage("选择备份版本"),
    "selectIcon": MessageLookupByLibrary.simpleMessage("选择图标"),
    "selected": MessageLookupByLibrary.simpleMessage("已选择"),
    "selectedCountTitle": m122,
    "serviceReady": MessageLookupByLibrary.simpleMessage("服务已就绪"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("服务正在运行中"),
    "serviceStartStopFailed": m123,
    "setcapFailedFallback": MessageLookupByLibrary.simpleMessage(
      "无法授予文件能力，已回退到 setuid",
    ),
    "setcapNotInstalledFallback": MessageLookupByLibrary.simpleMessage(
      "未安装 setcap，已回退到 setuid",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("设置"),
    "sharedAddress": MessageLookupByLibrary.simpleMessage("共享地址"),
    "show": MessageLookupByLibrary.simpleMessage("显示"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("显示隐藏策略"),
    "showMenu": MessageLookupByLibrary.simpleMessage("打开菜单"),
    "showPanel": MessageLookupByLibrary.simpleMessage("显示窗口"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("联动开关"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage("首页显示独立的开关按钮"),
    "shrink": MessageLookupByLibrary.simpleMessage("紧凑"),
    "sidebarFlyout": MessageLookupByLibrary.simpleMessage("悬浮面板"),
    "sidebarFlyoutDelay": MessageLookupByLibrary.simpleMessage("触发延迟"),
    "sidebarFlyoutDelayDesc": MessageLookupByLibrary.simpleMessage(
      "指针在导航上悬停多久后弹出浮层菜单。",
    ),
    "sidebarFlyoutDesc": MessageLookupByLibrary.simpleMessage("显示导航悬浮卡片设置"),
    "sidebarFlyoutEntries": MessageLookupByLibrary.simpleMessage("显示入口"),
    "sidebarFlyoutOutsideTools": MessageLookupByLibrary.simpleMessage(
      "仅在非「更多」页面展示",
    ),
    "sidebarToggle": MessageLookupByLibrary.simpleMessage("展开或收起侧边栏"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("静默启动"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage("不打开软件直接在后台启动"),
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("跳过域名"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage("名单里的域名不做流量识别，直接放行"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("跳过目标 IP"),
    "skipDstAddressDesc": MessageLookupByLibrary.simpleMessage(
      "发往这些 IP 的连接不做流量识别",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("跳过本机验证"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage("允许本机免密访问代理"),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("跳过来源 IP"),
    "skipSrcAddressDesc": MessageLookupByLibrary.simpleMessage(
      "来自这些 IP 的连接不做流量识别",
    ),
    "slow": MessageLookupByLibrary.simpleMessage("慢"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("智能启停"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage("连接指定网络后停止代理服务"),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "智能启停服务运行中",
    ),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("智能延迟"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "仅在网络成功连接以后启动",
    ),
    "smartNetwork": MessageLookupByLibrary.simpleMessage("按网络分开记录"),
    "smartNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "家里 Wi-Fi 和移动数据各记各的健康度",
    ),
    "smartSensitivity": MessageLookupByLibrary.simpleMessage("切换灵敏度"),
    "smartSensitivityActive": MessageLookupByLibrary.simpleMessage("灵敏"),
    "smartSensitivityActiveDesc": MessageLookupByLibrary.simpleMessage(
      "有更好节点就尽快换",
    ),
    "smartSensitivityBalanced": MessageLookupByLibrary.simpleMessage("均衡"),
    "smartSensitivityBalancedDesc": MessageLookupByLibrary.simpleMessage(
      "适合大多数网络，推荐",
    ),
    "smartSensitivityLazy": MessageLookupByLibrary.simpleMessage("迟钝"),
    "smartSensitivityLazyDesc": MessageLookupByLibrary.simpleMessage(
      "很少换，只有明显更好才换",
    ),
    "smartTakeover": MessageLookupByLibrary.simpleMessage("智能接管"),
    "smartTakeoverDesc": MessageLookupByLibrary.simpleMessage(
      "自动优选按 7 天健康度选节点，不只看单次最快",
    ),
    "sniffHost": MessageLookupByLibrary.simpleMessage("嗅探域名"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("每行一个地址"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("修改域名嗅探配置"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("每行一个域名"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("端口"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "例如: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("状态"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage("开启嗅探服务设置"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks端口"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("来源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("源 IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊代理"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊规则"),
    "speedTest": MessageLookupByLibrary.simpleMessage("网速测试"),
    "speedTestAgain": MessageLookupByLibrary.simpleMessage("重新测速"),
    "speedTestChangeOutbound": MessageLookupByLibrary.simpleMessage("更换出站"),
    "speedTestClearHistoryTip": MessageLookupByLibrary.simpleMessage(
      "确定清空全部测速记录？",
    ),
    "speedTestConnecting": MessageLookupByLibrary.simpleMessage("连接中"),
    "speedTestConnections": MessageLookupByLibrary.simpleMessage("连接方式"),
    "speedTestConnectionsDesc": m124,
    "speedTestCoreStopped": MessageLookupByLibrary.simpleMessage("未启动 · 直连测速"),
    "speedTestCredit": MessageLookupByLibrary.simpleMessage(
      "测速服务器由网络上公开的第三方提供，特别感谢 Apple、Cloudflare 以及 Speedtest by Ookla。",
    ),
    "speedTestDataUsed": MessageLookupByLibrary.simpleMessage("已用流量"),
    "speedTestDuration": MessageLookupByLibrary.simpleMessage("测试时长"),
    "speedTestErrorBlocked": MessageLookupByLibrary.simpleMessage("测速服务不可用"),
    "speedTestErrorBlockedDesc": m125,
    "speedTestErrorNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "请检查出站是否可用后重试",
    ),
    "speedTestErrorRejected": MessageLookupByLibrary.simpleMessage("测速请求被规则拦截"),
    "speedTestErrorRejectedDesc": MessageLookupByLibrary.simpleMessage(
      "当前规则将测速域名指向了 REJECT，可更换出站后重试",
    ),
    "speedTestErrorTimeout": MessageLookupByLibrary.simpleMessage("连接测速服务超时"),
    "speedTestErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "无法连接测速服务",
    ),
    "speedTestExitNode": MessageLookupByLibrary.simpleMessage("出站节点"),
    "speedTestFollowRules": MessageLookupByLibrary.simpleMessage("跟随规则"),
    "speedTestHistory": MessageLookupByLibrary.simpleMessage("测速记录"),
    "speedTestHistoryEmpty": MessageLookupByLibrary.simpleMessage("暂无测速记录"),
    "speedTestHistoryRetention": MessageLookupByLibrary.simpleMessage(
      "保留 14 天",
    ),
    "speedTestJitter": MessageLookupByLibrary.simpleMessage("抖动"),
    "speedTestLoadedLatency": MessageLookupByLibrary.simpleMessage("负载延迟"),
    "speedTestManual": MessageLookupByLibrary.simpleMessage("手动指定"),
    "speedTestMobileDataTip": MessageLookupByLibrary.simpleMessage(
      "当前正在使用移动数据，一次测速可能消耗数百 MB 流量，是否继续？",
    ),
    "speedTestMultiThread": MessageLookupByLibrary.simpleMessage("多线程"),
    "speedTestOutbound": MessageLookupByLibrary.simpleMessage("出站"),
    "speedTestPacketLoss": MessageLookupByLibrary.simpleMessage("丢包"),
    "speedTestProbing": MessageLookupByLibrary.simpleMessage("正在探测出站…"),
    "speedTestProtocol": MessageLookupByLibrary.simpleMessage("协议"),
    "speedTestProtocolDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP/3 基于 QUIC (UDP)，不可用时依次回退到 HTTP/2、（HTTP/2 不可用时）HTTP/1.1",
    ),
    "speedTestProtocolFallback": m126,
    "speedTestQuality": MessageLookupByLibrary.simpleMessage("网络质量"),
    "speedTestReady": MessageLookupByLibrary.simpleMessage("准备就绪"),
    "speedTestRealtime": MessageLookupByLibrary.simpleMessage("实时速率"),
    "speedTestResponsiveness": MessageLookupByLibrary.simpleMessage("响应性"),
    "speedTestRoute": MessageLookupByLibrary.simpleMessage("路由规则"),
    "speedTestServer": MessageLookupByLibrary.simpleMessage("测速服务器"),
    "speedTestServerAutoDesc": MessageLookupByLibrary.simpleMessage(
      "自动选择 Speedtest 服务器",
    ),
    "speedTestSettings": MessageLookupByLibrary.simpleMessage("测速设置"),
    "speedTestSingleThread": MessageLookupByLibrary.simpleMessage("单线程"),
    "speedTestStart": MessageLookupByLibrary.simpleMessage("开始测速"),
    "speedTestStreams": m127,
    "speedTestSwitchProvider": m128,
    "speedTestUseSystemDns": MessageLookupByLibrary.simpleMessage(
      "使用系统 DNS 解析",
    ),
    "speedTestUseSystemDnsDesc": MessageLookupByLibrary.simpleMessage(
      "开启后，强制使用系统 DNS 来解析选中的测速服务器，这在某些情况下会很有用",
    ),
    "spinningCircle": MessageLookupByLibrary.simpleMessage("圆盘翻转"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("流光旋绕"),
    "squareCircle": MessageLookupByLibrary.simpleMessage("方圆化境"),
    "stackMode": MessageLookupByLibrary.simpleMessage("栈模式"),
    "stageAttention": MessageLookupByLibrary.simpleMessage("留意"),
    "stageDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "stageExit": MessageLookupByLibrary.simpleMessage("出口 / 目标"),
    "stageFailed": MessageLookupByLibrary.simpleMessage("断在这里"),
    "stageGroup": MessageLookupByLibrary.simpleMessage("策略组"),
    "stageNode": MessageLookupByLibrary.simpleMessage("节点 / 真链式"),
    "stageOk": MessageLookupByLibrary.simpleMessage("正常"),
    "stageProcess": MessageLookupByLibrary.simpleMessage("进程 / 应用"),
    "stageRule": MessageLookupByLibrary.simpleMessage("规则"),
    "stageUnknown": MessageLookupByLibrary.simpleMessage("无证据"),
    "standard": MessageLookupByLibrary.simpleMessage("标准"),
    "start": MessageLookupByLibrary.simpleMessage("启动"),
    "startSwitchOffLabel": MessageLookupByLibrary.simpleMessage("关闭时文字"),
    "startSwitchOnLabel": MessageLookupByLibrary.simpleMessage("开启时文字"),
    "startSwitchOutlined": MessageLookupByLibrary.simpleMessage("描边"),
    "startSwitchPersonalized": MessageLookupByLibrary.simpleMessage("个性化显示"),
    "startSwitchStyle": MessageLookupByLibrary.simpleMessage("样式"),
    "startSwitchTonal": MessageLookupByLibrary.simpleMessage("淡色"),
    "startTest": MessageLookupByLibrary.simpleMessage("延迟测试"),
    "startVpn": MessageLookupByLibrary.simpleMessage("正在启动"),
    "status": MessageLookupByLibrary.simpleMessage("状态"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("关闭后将使用系统 DNS"),
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止"),
    "storageAuditFailed": MessageLookupByLibrary.simpleMessage("统计失败，请重试"),
    "storageAuditing": MessageLookupByLibrary.simpleMessage("正在统计存储构成…"),
    "storageCatGeo": MessageLookupByLibrary.simpleMessage("Geo 数据"),
    "storageCatIconCache": MessageLookupByLibrary.simpleMessage("图标缓存"),
    "storageCatLogs": MessageLookupByLibrary.simpleMessage("日志"),
    "storageCatOther": MessageLookupByLibrary.simpleMessage("其他数据"),
    "storageCatProfiles": MessageLookupByLibrary.simpleMessage("订阅档案"),
    "storageCatProviders": MessageLookupByLibrary.simpleMessage("订阅资源文件"),
    "storageCatScripts": MessageLookupByLibrary.simpleMessage("脚本"),
    "storageCatSnapshots": MessageLookupByLibrary.simpleMessage("恢复快照遗留"),
    "storageCatTemp": MessageLookupByLibrary.simpleMessage("临时文件"),
    "storageCleared": m129,
    "storageClearing": MessageLookupByLibrary.simpleMessage("清理中…"),
    "storageEmpty": MessageLookupByLibrary.simpleMessage("暂无可统计的存储占用"),
    "storageTotal": MessageLookupByLibrary.simpleMessage("合计"),
    "storageUsage": MessageLookupByLibrary.simpleMessage("存储构成"),
    "storageUsageDesc": MessageLookupByLibrary.simpleMessage("逐项体积，缓存可清"),
    "storeFix": MessageLookupByLibrary.simpleMessage("商店修复"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "修复 Google Play 商店下载异常",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("严格路由"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage("使用 TUN 严格路由模式"),
    "subRule": MessageLookupByLibrary.simpleMessage("子规则"),
    "subdomains": MessageLookupByLibrary.simpleMessage("子域名"),
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "subscriptionRemaining": MessageLookupByLibrary.simpleMessage("订阅剩余"),
    "success": MessageLookupByLibrary.simpleMessage("成功"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("开关"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage("获取国内 IP"),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "syncAll": MessageLookupByLibrary.simpleMessage("全部同步"),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage("同步动画到其他页面"),
    "syncFailed": MessageLookupByLibrary.simpleMessage(
      "同步失败。请检查网络，以及 WebDAV 地址、账号和密码是否正确，然后重试。",
    ),
    "system": MessageLookupByLibrary.simpleMessage("系统"),
    "systemApp": MessageLookupByLibrary.simpleMessage("系统应用"),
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
    "systemExplicitRecommend": MessageLookupByLibrary.simpleMessage("推荐组合"),
    "systemExplicitRecommendAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "推荐组合已全部开启",
    ),
    "systemExplicitRecommendDesc": MessageLookupByLibrary.simpleMessage(
      "一键开启推荐组合：防隐私、阻断常见 WebRTC 泄漏、广告拦截；其余开关的现有状态保持不变。自动设置系统 DNS 位于「设置 → 网络」，仅在桌面端生效。",
    ),
    "systemExplicitRecommendEnabled": MessageLookupByLibrary.simpleMessage(
      "推荐组合已开启",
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
    "systemExplicitTitle": MessageLookupByLibrary.simpleMessage("中国自适应性"),
    "systemExplicitTurnOnRecommended": MessageLookupByLibrary.simpleMessage(
      "开启推荐组合",
    ),
    "systemFont": MessageLookupByLibrary.simpleMessage("系统字体"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("与虚拟网卡双开为默认分工"),
    "systemProxyRecovered": MessageLookupByLibrary.simpleMessage(
      "已清除异常退出残留的系统代理",
    ),
    "tailscale": MessageLookupByLibrary.simpleMessage("Tailscale"),
    "tailscaleAcceptRoutes": MessageLookupByLibrary.simpleMessage("接受子网路由"),
    "tailscaleAcceptRoutesConflictNote": MessageLookupByLibrary.simpleMessage(
      "已开启「接受子网路由」，同时「绕过私有网络」也开着：私有子网路由可能被绕过而无法访问。",
    ),
    "tailscaleAcceptRoutesDesc": MessageLookupByLibrary.simpleMessage(
      "访问设备背后的局域网，默认关。",
    ),
    "tailscaleAdvanced": MessageLookupByLibrary.simpleMessage("高级"),
    "tailscaleApplyFailed": m131,
    "tailscaleAuthKey": MessageLookupByLibrary.simpleMessage("Auth Key"),
    "tailscaleAuthKeyDesc": MessageLookupByLibrary.simpleMessage("备选登录，一般不用。"),
    "tailscaleAuthKeyEmpty": MessageLookupByLibrary.simpleMessage(
      "先粘贴 auth key，再打开开关。点 ⓘ 指引看在哪里创建。",
    ),
    "tailscaleAuthKeyFormatWarn": MessageLookupByLibrary.simpleMessage(
      "这看起来不像 Tailscale auth key（tskey-auth-...）。已按原样保存；若连接失败，请核对密钥。",
    ),
    "tailscaleAuthKeyHint": MessageLookupByLibrary.simpleMessage(
      "粘贴 auth key（tskey-auth-...）",
    ),
    "tailscaleAuthKeyRetired": MessageLookupByLibrary.simpleMessage(
      "保存的 Auth Key 已退役（已登录、已失效或已退出后自动停用），不会再被发送。用浏览器登录即可；要再用密钥，重新保存一次。",
    ),
    "tailscaleCanExitNode": MessageLookupByLibrary.simpleMessage("可作出口"),
    "tailscaleChangeReconnect": MessageLookupByLibrary.simpleMessage(
      "修改此设置将重新连接 Tailscale。",
    ),
    "tailscaleChangeReconnectTitle": MessageLookupByLibrary.simpleMessage(
      "重新连接？",
    ),
    "tailscaleChangeRelogin": MessageLookupByLibrary.simpleMessage(
      "修改此设置将重新连接 Tailscale，并需要重新登录。",
    ),
    "tailscaleConnectingHint": MessageLookupByLibrary.simpleMessage(
      "正在连接你的 tailnet…",
    ),
    "tailscaleControlCustom": MessageLookupByLibrary.simpleMessage(
      "自定义（在下面填地址）",
    ),
    "tailscaleControlOfficial": MessageLookupByLibrary.simpleMessage(
      "官方（Tailscale）",
    ),
    "tailscaleControlOfflineHint": MessageLookupByLibrary.simpleMessage(
      "还没连上 Tailscale 控制面，本机其实未真正连接，出口也未生效；上网流量先经代理回落。若长时间不恢复，请重新登录。",
    ),
    "tailscaleControlServer": MessageLookupByLibrary.simpleMessage("控制服务器"),
    "tailscaleControlUrl": MessageLookupByLibrary.simpleMessage("控制服务器地址"),
    "tailscaleControlUrlDesc": MessageLookupByLibrary.simpleMessage(
      "登录服务器，默认官方不用动。",
    ),
    "tailscaleCurrentExitNode": MessageLookupByLibrary.simpleMessage("当前出口"),
    "tailscaleDesc": MessageLookupByLibrary.simpleMessage("加入你的 tailnet"),
    "tailscaleDisableConfirm": MessageLookupByLibrary.simpleMessage(
      "本机将断开与 tailnet 的连接；设置与登录状态会保留，下次打开直接恢复。",
    ),
    "tailscaleDisableConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "关闭 Tailscale？",
    ),
    "tailscaleEnable": MessageLookupByLibrary.simpleMessage("连接 Tailscale"),
    "tailscaleEnableDesc": MessageLookupByLibrary.simpleMessage(
      "加入你的设备网络，默认关。",
    ),
    "tailscaleEphemeral": MessageLookupByLibrary.simpleMessage("临时设备"),
    "tailscaleEphemeralDesc": MessageLookupByLibrary.simpleMessage(
      "默认关，保留设备，不用动。",
    ),
    "tailscaleExitActiveDesc": m132,
    "tailscaleExitDialFailingDesc": MessageLookupByLibrary.simpleMessage(
      "出口未生效：经出口的连接连续失败，请检查前置代理与网络，或选「无」恢复代理分流。",
    ),
    "tailscaleExitGrantGuideAction": MessageLookupByLibrary.simpleMessage(
      "去复制授权（已填本设备名）",
    ),
    "tailscaleExitNode": MessageLookupByLibrary.simpleMessage("出口节点"),
    "tailscaleExitNodeAllowLan": MessageLookupByLibrary.simpleMessage(
      "出口节点：允许局域网访问",
    ),
    "tailscaleExitNodeAllowLanDesc": MessageLookupByLibrary.simpleMessage(
      "用出口时仍通本地局域网，默认开。",
    ),
    "tailscaleExitNodeClear": MessageLookupByLibrary.simpleMessage(
      "清除已保存的出口节点",
    ),
    "tailscaleExitNodeDesc": MessageLookupByLibrary.simpleMessage(
      "可选。让上网流量经你 tailnet 里的一台设备出去，而不是走代理",
    ),
    "tailscaleExitNodeManual": MessageLookupByLibrary.simpleMessage("手动输入"),
    "tailscaleExitNodeManualHint": MessageLookupByLibrary.simpleMessage(
      "设备名称或 tailnet 地址",
    ),
    "tailscaleExitNodeMismatch": MessageLookupByLibrary.simpleMessage(
      "已保存的出口节点与当前实际使用的不一致。",
    ),
    "tailscaleExitNodeNoDevice": MessageLookupByLibrary.simpleMessage("无可用设备"),
    "tailscaleExitNodeNone": MessageLookupByLibrary.simpleMessage(
      "无（仅访问 tailnet）",
    ),
    "tailscaleExitNodeNoneReason": MessageLookupByLibrary.simpleMessage(
      "还没有在线且已批准的出口设备。在 Tailscale 管理后台批准一台（Machines -> Edit route settings -> Use as exit node）后回来再看。",
    ),
    "tailscaleExitNodeNotConnected": MessageLookupByLibrary.simpleMessage(
      "先连接上才能看到出口设备",
    ),
    "tailscaleExitNodeSwitching": MessageLookupByLibrary.simpleMessage("切换中…"),
    "tailscaleExitNotGrantedDesc": MessageLookupByLibrary.simpleMessage(
      "出口未生效：tailnet 策略还没授予本设备经出口上网（缺 autogroup:internet），出口路由到不了本机。请在 Tailscale 管理后台确认出口设备已开启 Use as exit node，并在 Access controls 加一条目的地为 autogroup:internet 的 grant。授予后会自动生效；期间走代理分流。",
    ),
    "tailscaleExitPausedDesc": MessageLookupByLibrary.simpleMessage(
      "出口已选但 Tailscale 未连接：上网流量先走代理分流，连上后自动经出口出去。",
    ),
    "tailscaleExitRelayUnreachableDesc": MessageLookupByLibrary.simpleMessage(
      "中继不可达，出口未生效：请检查前置代理与网络（换一个前置节点或网络后再看），中继恢复后会自动经出口出去。",
    ),
    "tailscaleExitUnverifiedDesc": m133,
    "tailscaleFrontProxy": MessageLookupByLibrary.simpleMessage("前置代理"),
    "tailscaleFrontProxyAuto": MessageLookupByLibrary.simpleMessage(
      "自动（只走代理，默认代理组）",
    ),
    "tailscaleFrontProxyDesc": MessageLookupByLibrary.simpleMessage(
      "连服务器走哪条路，默认不用动。",
    ),
    "tailscaleFrontProxyDirect": MessageLookupByLibrary.simpleMessage(
      "直连（无前置代理）",
    ),
    "tailscaleFrontProxyDirectFirst": MessageLookupByLibrary.simpleMessage(
      "直连优先，代理兜底（默认）",
    ),
    "tailscaleGroupLogin": MessageLookupByLibrary.simpleMessage("登录"),
    "tailscaleGroupRouting": MessageLookupByLibrary.simpleMessage("路由"),
    "tailscaleGroupSelf": MessageLookupByLibrary.simpleMessage("本机"),
    "tailscaleGuideAcceptRoutesBody": MessageLookupByLibrary.simpleMessage(
      "是什么：能不能访问别的设备共享出来的整个局域网，比如经家里电脑访问家里所有设备。\n默认：关。只有你在别的设备上设置了子网共享才开。\n怎么操作：1. 在共享的那台设备上公布子网路由。2. 后台 Machines 里批准这条路由。3. 回这里打开开关。\n动了会怎样：共享子网里的地址从这台设备就能访问了。连接中改动会重连 Tailscale。\n常见问题：共享网络还是不通，先查路由批没批、共享设备在不在线。若同时开了「绕过私有路由」，私有子网可能被绕过而始终不通，页面会提示这个组合。",
    ),
    "tailscaleGuideAcceptRoutesTitle": MessageLookupByLibrary.simpleMessage(
      "接受子网路由",
    ),
    "tailscaleGuideControlServerBody": MessageLookupByLibrary.simpleMessage(
      "是什么：由哪台服务器协调你的设备网络——Tailscale 官方的，或你自建的（如 Headscale）。\n默认：官方（Tailscale）。绝大多数人不用动。\n怎么操作：点这一行选「官方」；或选「自定义」，按你的服务器给的地址原样填 https 地址。\n动了会怎样：换服务器会重连并要在新服务器重新登录；另一台服务器上的设备看不到。\n常见问题：地址填错会卡在登录之前，改回「官方」即可。自定义服务器只用自己建的或信得过的，它协调你的整个设备网络。",
    ),
    "tailscaleGuideControlServerTitle": MessageLookupByLibrary.simpleMessage(
      "控制服务器",
    ),
    "tailscaleGuideCreateKeyBody": MessageLookupByLibrary.simpleMessage(
      "是什么：不用浏览器、改用密钥登录的备选方式，一般人用不上。\n默认：留空，正常走浏览器登录。\n怎么操作：1. 打开 login.tailscale.com 登录。2. 进 Settings → Keys → Generate auth key。3. Reusable 开、Ephemeral 关，生成后复制（只显示一次）。4. 回本应用点 Auth Key，粘贴并确认。\n动了会怎样：保存密钥会重连并用它登录；登录成功后密钥即退役、不会再发送，想再用要重新粘贴保存。\n常见问题：密钥过期、被撤销或已用过，状态会停在「需要登录」——改用浏览器登录，或重新生成一把。密钥只加密存本机。",
    ),
    "tailscaleGuideCreateKeyTitle": MessageLookupByLibrary.simpleMessage(
      "备选：用密钥登录（一般不用）",
    ),
    "tailscaleGuideEphemeralBody": MessageLookupByLibrary.simpleMessage(
      "是什么：这台设备在设备列表里是不是临时的。\n默认：关，保留设备。自己的手机电脑就该关，不用动。\n怎么操作：只有用完即弃、不想事后清理的设备才开；点开关并确认重连。\n动了会怎样：开着时设备离线就从列表消失，每次重连都是新设备、可能要重新批准。开关切换都会重连并需要重新登录。\n常见问题：这台设备老是变成新设备、反复要批准，多半是这个开关开着——关掉再登录一次。",
    ),
    "tailscaleGuideEphemeralTitle": MessageLookupByLibrary.simpleMessage(
      "临时设备",
    ),
    "tailscaleGuideExitNodeAllowLanBody": MessageLookupByLibrary.simpleMessage(
      "是什么：用出口节点上网时，这台设备还能不能直达本地局域网（路由器页面、打印机、NAS）。\n默认：开，不用动。\n怎么操作：只在状态详情页选了出口节点时才起作用。只有想让本地地址也全走出口节点时才关。\n动了会怎样：关掉后，出口节点生效期间本地设备可能打不开。连接中改动会重连 Tailscale。\n常见问题：选了出口节点后路由器页面打不开，把这个打开。没选出口节点时它不起任何作用。",
    ),
    "tailscaleGuideExitNodeAllowLanTitle": MessageLookupByLibrary.simpleMessage(
      "出口节点：允许局域网访问",
    ),
    "tailscaleGuideExitNodeBody": MessageLookupByLibrary.simpleMessage(
      "想让上网流量经自己一台设备（比如家里电脑）出去：1. 那台设备开启「作为出口节点」。2. 后台 Machines 里批准它的 Use as exit node。3. 回这里在「出口节点」选它；选「无」恢复代理分流。\n若选了却提示未授权（你改过访问策略时才会）：后台 Access controls 里照抄加一条，只授权本设备：{\"src\": [\"本设备名\"], \"dst\": [\"autogroup:internet\"], \"ip\": [\"*\"]}，把「本设备名」换成本页显示的设备名，保存即可，不用改其他规则。\n数据流向：选了出口后，应用会定期经出口向公共 anycast 解析地址（如 1.1.1.1、8.8.8.8）发无载荷的 TCP 连接探活，确认出口真的能通；对方只看到出口设备的地址，不带你的流量内容和域名。不选出口就不探。",
    ),
    "tailscaleGuideExitNodeTitle": MessageLookupByLibrary.simpleMessage(
      "可选：出口节点",
    ),
    "tailscaleGuideFrontProxyBody": MessageLookupByLibrary.simpleMessage(
      "是什么：Tailscale 自己连服务器（登录和中继）走哪条路。不影响你平时上网流量走哪。\n默认：「直连优先，代理兜底」。先试直连；约一秒内连不上，自动改走默认代理组。哪条先通就用哪条，所以登录不会因为直连不通而卡住。\n怎么操作：保持默认即可。确有需要才改：「自动（只走代理）」永远走默认代理组；「直连」永远不用代理；选某个分组或节点就永远走它。点这一行选择；连接中改动会重连 Tailscale。\n动了会怎样：状态详情页会显示实际在走的路（直连，或代理名），不只是设置值。直连通时登录更快，Tailscale 自己的连接也不占代理。\n常见问题：改完卡在「需要登录」或「连接中」，说明选的路到不了服务器，改回「直连优先」。服务器直连不通的网络里选「直连」必然失败，兜底就是为这种情况准备的。",
    ),
    "tailscaleGuideFrontProxyTitle": MessageLookupByLibrary.simpleMessage(
      "前置代理：Tailscale 自己怎么连服务器",
    ),
    "tailscaleGuideHostnameBody": MessageLookupByLibrary.simpleMessage(
      "是什么：这台设备在设备列表里显示的名字，也是其他设备找它用的名字。\n默认：自动，按平台生成（如 angelamihomo-android）。想好认才改。\n怎么操作：点这一行，输入名字（字母、数字、连字符，不能以连字符开头或结尾），确认。清空即恢复自动。\n动了会怎样：改名会重连并需要重新登录，后台里可能多出一条新设备记录，旧的可在后台删掉。\n常见问题：名字和别的设备重了，服务器会自动加后缀。改完其他设备按名字找不到它时，去状态详情页核对新名字。",
    ),
    "tailscaleGuideHostnameTitle": MessageLookupByLibrary.simpleMessage("设备名"),
    "tailscaleGuideLogoutBody": MessageLookupByLibrary.simpleMessage(
      "是什么：让这台设备退出你的设备网络。只在已连接时出现这一行。\n默认：不用设置，重启也保持登录。\n怎么操作：点「退出登录」并确认。想回来时打开开关，重新用浏览器登录。\n动了会怎样：本设备断开，其他设备再也找不到它；这里的设置保留。已保存的密钥在退出时退役，不会悄悄把设备又登回去。\n常见问题：只是临时断开不用退出登录，用主开关即可，还保留登录。换账号或把设备给别人时才用退出登录。",
    ),
    "tailscaleGuideLogoutTitle": MessageLookupByLibrary.simpleMessage("退出登录"),
    "tailscaleGuideMagicDnsBody": MessageLookupByLibrary.simpleMessage(
      "连上后可用设备名字（如 my-pc.xxx.ts.net）访问，不用记地址。解析不了时检查后台 MagicDNS 是否开启、对方是否在线。",
    ),
    "tailscaleGuideMagicDnsTitle": MessageLookupByLibrary.simpleMessage(
      "用名字访问设备",
    ),
    "tailscaleGuideOverviewSubtitle": MessageLookupByLibrary.simpleMessage(
      "三步连上 · 其余照旧走代理 · 默认不用动",
    ),
    "tailscaleGuideOverviewTitle": MessageLookupByLibrary.simpleMessage(
      "连上自己的设备，不用另装应用",
    ),
    "tailscaleGuidePasteBody": MessageLookupByLibrary.simpleMessage(
      "1. 打开「连接 Tailscale」开关。2. 点「在浏览器打开并登录」，用你的 Tailscale 账号登录并确认。3. 回到本应用，等状态变成「已连接」。就这么简单：设备名、分流全自动，不用写规则。访问自己设备走 Tailscale，其余照旧走代理。",
    ),
    "tailscaleGuidePasteTitle": MessageLookupByLibrary.simpleMessage(
      "三步连上（推荐）",
    ),
    "tailscaleGuideSelfHostBody": MessageLookupByLibrary.simpleMessage(
      "是什么：连接总走中继且延迟高时，可自建 DERP 中继；不想用官方账号时，可自建 Headscale 控制服务器。\n默认：都不用建，官方中继与官方服务器开箱可用。\n怎么操作：DERP 按官方 derper 文档部署一台带域名与证书的服务器，再在管理后台的 DERP map 里加入它；Headscale 按其文档部署后，在本页「控制服务器」选自定义、填它的 https 地址，再用浏览器或 auth key 登录。\n动了会怎样：自建 DERP 只改变中继路径，不改变设备身份；换控制服务器等于换一个设备网络，要在新服务器重新登录，原网络的设备看不到。\n常见问题：自建服务器只用自己建的或信得过的，它协调整个设备网络。备份不含本设备密钥与登录状态，登出即清净；换设备或重装后需重新登录，设备名相同则地址通常不变。",
    ),
    "tailscaleGuideSelfHostTitle": MessageLookupByLibrary.simpleMessage(
      "自建 DERP / Headscale",
    ),
    "tailscaleGuideStatusBody": MessageLookupByLibrary.simpleMessage(
      "是什么：这台设备现在到底有没有真正连上你的设备网络。\n默认：不用设置，每几秒自动刷新。\n怎么操作：点状态行进详情页，看账号、流量、本设备、出口节点和全部设备。在浏览器登录完回来盯着这一行，它会自己变成「已连接」。\n动了会怎样：「已连接」表示真的联系上了服务器、设备也同步到了；「连接中」是还在连；「需要登录」是没登录或登录被拒；「等待批准」要管理员在后台 Machines 里批准这台设备。\n常见问题：一直「连接中」，先确认代理本身是通的，再重进本页。这里说已连接、后台却显示离线时，以后台为准，去详情页重新登录。",
    ),
    "tailscaleGuideStatusTitle": MessageLookupByLibrary.simpleMessage(
      "状态：每个词是什么意思",
    ),
    "tailscaleGuideTitle": MessageLookupByLibrary.simpleMessage("Tailscale 指引"),
    "tailscaleGuideTroubleBody": MessageLookupByLibrary.simpleMessage(
      "登录没反应：重新获取登录链接再打开。\n等待批准：后台 Machines 里批准这台设备。\n超时：先让代理连通，再点「立即检查」。\n某台设备没回应：确认它在线。\n关开关即断开；下次开不用重新登录。",
    ),
    "tailscaleGuideTroubleTitle": MessageLookupByLibrary.simpleMessage(
      "连不上时怎么办",
    ),
    "tailscaleGuideUsesBody": MessageLookupByLibrary.simpleMessage(
      "先分清两件事：访问自己的电脑不用选出口节点，连上后按设备名或地址直接访问即可；选出口节点是让全部上网流量经那台设备出去。设备名和地址在状态详情页点开那台设备就能看到，名字打不开时换地址试。\n1. 用电脑上的本地大模型：电脑先启动 Ollama、LM Studio 等服务，并在服务设置里允许其他设备访问（只监听本机 127.0.0.1 时手机连不上），防火墙弹出时允许。手机浏览器或聊天应用里填 http://电脑名:11434（Ollama）；要用 OpenAI 兼容接口填 http://电脑名:11434/v1。LM Studio 常用端口 1234，以它界面显示的为准。模型在电脑上跑，手机只发问题、收回答，不用把数据发给云端。\n2. 传文件、看电脑文件：电脑把文件夹设为共享（Windows：文件夹右键 → 属性 → 共享；Mac：系统设置 → 通用 → 共享 → 文件共享），手机文件管理器选 SMB/网络存储，地址填 smb://电脑名/共享名，输入电脑账号密码。NAS 同理，填 NAS 的设备名即可。\n3. 远程桌面：Windows 专业版在设置里开启远程桌面，手机装远程桌面应用，地址填电脑名，登录电脑账号；Mac 开启屏幕共享后用 VNC 应用连电脑名。电脑要保持开机、不休眠。\n4. 访问家里局域网设备：路由器、打印机、摄像头、NAS 在电脑背后时，让电脑共享子网路由，再回本应用打开「接受子网路由」（步骤见该章节），之后按它们原来的局域网地址访问。\n5. 出口节点首选近设备：选出口时优先选离你近、在线稳定、最好有线联网的设备，如身边的电脑；哪怕最终出口 IP 和远方服务器一样，第一段路近，整体也更快、更不卡。远方服务器只作备用。日常上网想最快，选「无」恢复代理分流。\n6. 其他常用：预览电脑上正在开发的网页填 http://电脑名:端口；SSH 登录电脑、连家里游戏服务器、备份照片到 NAS，都是把地址换成设备名，其余照旧。\n安全：只连自己的设备；共享和远程桌面设强密码，不用的共享关掉；不要为这些服务在路由器上做端口转发到公网，经 Tailscale 访问已经够了。\n打不开时按序查：两台设备都在线 → 服务已启动且允许其他设备访问 → 防火墙放行 → 端口填对 → 名字换地址再试。",
    ),
    "tailscaleGuideUsesTitle": MessageLookupByLibrary.simpleMessage(
      "常用玩法：大模型、文件、远程桌面、局域网",
    ),
    "tailscaleGuideWhatBody": MessageLookupByLibrary.simpleMessage(
      "是什么：不用另装 Tailscale 应用，这台设备就能加入你自己的设备网络，访问家里的电脑等设备。\n默认：关闭。不开，什么都不发。\n怎么操作：1. 打开「连接 Tailscale」开关。2. 点状态行，打开浏览器登录链接并登录。3. 回到本应用，等状态变成「已连接」。\n动了会怎样：关开关即断开；设置和登录都保留，下次开不用重新登录。连接中改设置会先问你，因为 Tailscale 要重连。\n常见问题：这台设备已装 Tailscale 应用的，二选一，不要同时开。登录凭据只加密存在本机，不进备份、日志打码。",
    ),
    "tailscaleGuideWhatTitle": MessageLookupByLibrary.simpleMessage("这是做什么的"),
    "tailscaleHealthWarning": MessageLookupByLibrary.simpleMessage("健康警告"),
    "tailscaleHostname": MessageLookupByLibrary.simpleMessage("设备名"),
    "tailscaleHostnameAuto": MessageLookupByLibrary.simpleMessage("自动"),
    "tailscaleHostnameDesc": m134,
    "tailscaleIdleHint": MessageLookupByLibrary.simpleMessage(
      "已启用，但代理尚未启动；启动代理后本页会自动连接。",
    ),
    "tailscaleInvalidControlUrl": MessageLookupByLibrary.simpleMessage(
      "请输入完整的 http(s) 地址，或留空使用 Tailscale 官方。",
    ),
    "tailscaleInvalidHostname": MessageLookupByLibrary.simpleMessage(
      "设备名只能用字母、数字和连字符，且不能以连字符开头或结尾。",
    ),
    "tailscaleKeyExpiryExpired": MessageLookupByLibrary.simpleMessage(
      "本设备密钥已到期，请重新登录，或在管理后台关闭密钥到期。",
    ),
    "tailscaleKeyExpirySoon": m135,
    "tailscaleLastDialFailure": m136,
    "tailscaleLogin": MessageLookupByLibrary.simpleMessage("登录"),
    "tailscaleLoginFailed": MessageLookupByLibrary.simpleMessage(
      "没拿到登录链接，请检查网络后重试；也可以复制链接到浏览器打开。",
    ),
    "tailscaleLoginFrontPath": m137,
    "tailscaleLoginHint": MessageLookupByLibrary.simpleMessage(
      "在浏览器完成登录后，本页自动连上，无需填写密钥。",
    ),
    "tailscaleLoginKeyHint": MessageLookupByLibrary.simpleMessage(
      "已保存 Auth Key，正在用它登录。若长时间停在需要登录，密钥可能已过期或被撤销——请用浏览器登录，或换一个新密钥。",
    ),
    "tailscaleLoginLink": MessageLookupByLibrary.simpleMessage("浏览器登录链接"),
    "tailscaleLoginLinkCopied": MessageLookupByLibrary.simpleMessage("登录链接已复制"),
    "tailscaleLoginLinkCopy": MessageLookupByLibrary.simpleMessage("复制登录链接"),
    "tailscaleLoginLinkDesc": MessageLookupByLibrary.simpleMessage(
      "点刷新获取登录链接，再打开登录",
    ),
    "tailscaleLoginLinkExpiredHint": MessageLookupByLibrary.simpleMessage(
      "链接失效时点「获取新链接」重新获取。",
    ),
    "tailscaleLoginLinkGet": MessageLookupByLibrary.simpleMessage(
      "获取 / 重新获取登录链接",
    ),
    "tailscaleLoginLinkNotReady": MessageLookupByLibrary.simpleMessage(
      "还没拿到登录链接。先点「登录」等链接出来，再复制。",
    ),
    "tailscaleLoginLinkOpen": MessageLookupByLibrary.simpleMessage("在浏览器打开并登录"),
    "tailscaleLoginLinkReady": MessageLookupByLibrary.simpleMessage(
      "登录链接已就绪——可复制，或点「登录」直接打开。",
    ),
    "tailscaleLoginNewLink": MessageLookupByLibrary.simpleMessage("获取新链接"),
    "tailscaleLogout": MessageLookupByLibrary.simpleMessage("退出登录"),
    "tailscaleLogoutConfirm": MessageLookupByLibrary.simpleMessage(
      "退出后本机将离开 tailnet，需要重新登录才能连上。",
    ),
    "tailscaleLogoutFailed": m138,
    "tailscaleLogoutKeyWarn": MessageLookupByLibrary.simpleMessage(
      "你是用认证密钥登录的非临时设备：退出登录后该密钥将失效。",
    ),
    "tailscaleMagicDnsSuffix": m139,
    "tailscaleOffHint": MessageLookupByLibrary.simpleMessage(
      "Tailscale 未开启，在设置里打开开关即可加入你的 tailnet。",
    ),
    "tailscaleOfflineCount": m140,
    "tailscaleOnlineCount": m141,
    "tailscalePeerAddresses": MessageLookupByLibrary.simpleMessage("地址"),
    "tailscalePeerDnsName": MessageLookupByLibrary.simpleMessage("域名"),
    "tailscalePeerKeyExpiry": MessageLookupByLibrary.simpleMessage("密钥到期"),
    "tailscalePeerLastSeen": MessageLookupByLibrary.simpleMessage("最后在线"),
    "tailscalePeerNotExit": MessageLookupByLibrary.simpleMessage("不能作出口"),
    "tailscalePeerOffline": MessageLookupByLibrary.simpleMessage("离线"),
    "tailscalePeerOnline": MessageLookupByLibrary.simpleMessage("在线"),
    "tailscalePeerOs": MessageLookupByLibrary.simpleMessage("系统"),
    "tailscalePeerPathDirect": MessageLookupByLibrary.simpleMessage("直连"),
    "tailscalePeerPathPeerRelay": MessageLookupByLibrary.simpleMessage(
      "经 peer 中继",
    ),
    "tailscalePeerPathRelay": MessageLookupByLibrary.simpleMessage("经 DERP 中继"),
    "tailscalePeerPathUnknown": MessageLookupByLibrary.simpleMessage("路径未建立"),
    "tailscalePeerSubnetRoutes": MessageLookupByLibrary.simpleMessage("子网路由"),
    "tailscalePhaseFailed": MessageLookupByLibrary.simpleMessage("连接失败"),
    "tailscalePhaseIdle": MessageLookupByLibrary.simpleMessage("未启动"),
    "tailscalePhaseNeedsApproval": MessageLookupByLibrary.simpleMessage("等待批准"),
    "tailscalePhaseNeedsLogin": MessageLookupByLibrary.simpleMessage("需要登录"),
    "tailscalePingDerp": m142,
    "tailscalePingDirect": m143,
    "tailscalePingFailed": MessageLookupByLibrary.simpleMessage("Ping 失败"),
    "tailscalePingPeerRelay": m144,
    "tailscalePinging": MessageLookupByLibrary.simpleMessage("正在 Ping…"),
    "tailscaleReceived": MessageLookupByLibrary.simpleMessage("接收"),
    "tailscaleRelogin": MessageLookupByLibrary.simpleMessage("重新登录"),
    "tailscaleReloginConfirm": MessageLookupByLibrary.simpleMessage(
      "将退出当前登录并重新走浏览器登录。保存的登录已失效（例如密钥被撤销）时用它。",
    ),
    "tailscaleSelfIp": m145,
    "tailscaleSent": MessageLookupByLibrary.simpleMessage("发送"),
    "tailscaleStatus": MessageLookupByLibrary.simpleMessage("状态"),
    "tailscaleStatusCheck": MessageLookupByLibrary.simpleMessage("立即检查"),
    "tailscaleStatusConnected": MessageLookupByLibrary.simpleMessage("已连接"),
    "tailscaleStatusConnecting": MessageLookupByLibrary.simpleMessage("连接中…"),
    "tailscaleStatusNeedsApproval": MessageLookupByLibrary.simpleMessage(
      "等待批准：需要在 Tailscale 管理后台批准这台设备。",
    ),
    "tailscaleStatusNeedsLogin": MessageLookupByLibrary.simpleMessage(
      "需要登录：打开下面的登录链接完成登录，登录后本页自动连上。",
    ),
    "tailscaleStatusNotRunning": MessageLookupByLibrary.simpleMessage(
      "尚未运行：先启动代理，再查一次。",
    ),
    "tailscaleStatusOff": MessageLookupByLibrary.simpleMessage("未开启"),
    "tailscaleStatusUnreachable": MessageLookupByLibrary.simpleMessage(
      "未能确认连接（超时）。请检查网络与 auth key 后再查一次。",
    ),
    "tailscaleSubnetRoutesCount": m146,
    "tailscaleTunOffNote": MessageLookupByLibrary.simpleMessage(
      "TUN 未开启：开启 TUN 前，其他应用可能无法访问 tailnet 地址。",
    ),
    "tailscaleUseBrowserLogin": MessageLookupByLibrary.simpleMessage("使用浏览器登录"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP并发"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("开启后允许 TCP 并发连接"),
    "testInterval": MessageLookupByLibrary.simpleMessage("测速间隔"),
    "testIntervalDesc": MessageLookupByLibrary.simpleMessage("自动组多久重新测一轮节点"),
    "testTolerance": MessageLookupByLibrary.simpleMessage("延迟容差"),
    "testToleranceDesc": MessageLookupByLibrary.simpleMessage("别的节点快出这么多才切换"),
    "testUrl": MessageLookupByLibrary.simpleMessage("测试链接"),
    "testing": MessageLookupByLibrary.simpleMessage("检测中"),
    "textScale": MessageLookupByLibrary.simpleMessage("文本缩放"),
    "textScaleDesc": MessageLookupByLibrary.simpleMessage(
      "缩放应用内文字大小，100% 为设计尺寸。",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("主题"),
    "themeColor": MessageLookupByLibrary.simpleMessage("主题色彩"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("设置主题色彩相关"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主题模式"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("本月"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("本周"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("灵珠跃动"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("三列"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("三星舒合"),
    "tight": MessageLookupByLibrary.simpleMessage("紧凑"),
    "time": MessageLookupByLibrary.simpleMessage("时间"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("超时"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("太长了，最多支持 20 个字符"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS 端口嗅探"),
    "toastHideDetail": MessageLookupByLibrary.simpleMessage("收起原始信息"),
    "toastViewDetail": MessageLookupByLibrary.simpleMessage("查看原始信息"),
    "today": MessageLookupByLibrary.simpleMessage("今日"),
    "todayTraffic": MessageLookupByLibrary.simpleMessage("今日流量"),
    "toggle": MessageLookupByLibrary.simpleMessage("切换"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("调性点缀"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("最多允许 5 个规则"),
    "toolAddRuleDesc": MessageLookupByLibrary.simpleMessage(
      "给当前订阅加一条自己的分流规则，一页填完",
    ),
    "toolAddRuleDescShort": MessageLookupByLibrary.simpleMessage("给当前订阅加分流规则"),
    "toolHistoryClear": MessageLookupByLibrary.simpleMessage("清空历史"),
    "toolRuleMatchDesc": MessageLookupByLibrary.simpleMessage(
      "查一个域名或 IP 会命中哪条规则、走哪个出口",
    ),
    "toolRuleMatchDescShort": MessageLookupByLibrary.simpleMessage(
      "查域名命中的规则与出口",
    ),
    "toolSpeedTestDesc": MessageLookupByLibrary.simpleMessage("测量下载、上传速度与网络延迟"),
    "toolSpeedTestDescShort": MessageLookupByLibrary.simpleMessage("测下载、上传与延迟"),
    "toolbox": MessageLookupByLibrary.simpleMessage("工具箱"),
    "toolboxDesc": MessageLookupByLibrary.simpleMessage("网络诊断调试与实用工具"),
    "toolboxEditTip": MessageLookupByLibrary.simpleMessage("拖动卡片右侧的手柄调整位置"),
    "toolboxEditTipDesktop": MessageLookupByLibrary.simpleMessage("拖动手柄调整位置"),
    "toolboxEditTipTv": MessageLookupByLibrary.simpleMessage("拖动调整位置"),
    "tools": MessageLookupByLibrary.simpleMessage("更多"),
    "toolsSectionApp": MessageLookupByLibrary.simpleMessage("应用"),
    "toolsSectionAppearance": MessageLookupByLibrary.simpleMessage("外观主题"),
    "toolsSectionDataPrivacy": MessageLookupByLibrary.simpleMessage("数据与隐私"),
    "toolsSectionMesh": MessageLookupByLibrary.simpleMessage("组网"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("传输总量"),
    "tproxyGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TPROXY 与 VPN 模式不会同时运行，切换模式必须先完整停止。停止代理时，本模式加的 ANGELA 链、规则与路由会被全部清掉，不留残留。局域网与私有地址永远不被接管。",
    ),
    "tproxyGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的设备（Magisk、KernelSU 或 APatch），并已给本应用超级用户授权；内核需带 iptables 的 TPROXY 目标（现代内核基本都有）。不需要额外模块。",
    ),
    "tproxyGuideScenes": MessageLookupByLibrary.simpleMessage(
      "当另一个应用已经占着 VPN 名额，或你想通过热点共享代理时选它。它不用 TUN 设备，就能接管本机与热点转发的流量。",
    ),
    "tproxyGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在设置里把运行模式选为 TPROXY（Root）。\n2. 回到首页照常启动代理；弹出超级用户授权时允许。\n3. 要换模式，先停止代理，再选其它模式重新启动。",
    ),
    "tproxyGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "启动时报 Root 错误：超级用户授权缺失或被拒，去 Root 管理器里重新授权。\n已连接但没流量：个别内核或其它防火墙应用会改写 mangle 表，停掉其它代理/防火墙工具后重试。\n少数应用会识别透明代理路径并拒绝连接：在规则里排除它们，或改用 TUN（Root）。",
    ),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy端口"),
    "trafficRanking": MessageLookupByLibrary.simpleMessage("排行"),
    "trafficStatsClearTip": MessageLookupByLibrary.simpleMessage(
      "确定清除全部流量统计数据吗？",
    ),
    "trafficStatsDesc": MessageLookupByLibrary.simpleMessage(
      "按日、周、月看流量都用在了哪些网站、应用和节点上",
    ),
    "trafficStatsDescShort": MessageLookupByLibrary.simpleMessage(
      "按日、周、月看流量去向",
    ),
    "trafficStatsDetail": MessageLookupByLibrary.simpleMessage("记录明细"),
    "trafficStatsDetailDesc": MessageLookupByLibrary.simpleMessage(
      "记录域名、进程、节点和规则的去向，关闭后只记录总量",
    ),
    "trafficStatsDisabledTip": MessageLookupByLibrary.simpleMessage(
      "默认关闭。关闭时只记总量，开启后记录各网站、应用和节点的明细，数据只保存在本机",
    ),
    "trafficStatsEnable": MessageLookupByLibrary.simpleMessage("启用流量统计"),
    "trafficStatsEnableDesc": MessageLookupByLibrary.simpleMessage(
      "开启后记录流量用在了哪些网站、应用和节点；关闭后只记总量",
    ),
    "trafficStatsRetention": MessageLookupByLibrary.simpleMessage("数据保留"),
    "trafficStatsSiteIcon": MessageLookupByLibrary.simpleMessage("显示网站图标"),
    "trafficStatsSiteIconDesc": MessageLookupByLibrary.simpleMessage(
      "从网站自身获取图标，并缓存到本地",
    ),
    "trafficTrend": MessageLookupByLibrary.simpleMessage("趋势"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量统计"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("托盘点击行为"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("托盘增强"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "在系统托盘区菜单中控制代理组",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("托盘反转"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "针对当前托盘图标颜色取反设置",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage("请尝试手动刷新"),
    "tun": MessageLookupByLibrary.simpleMessage("虚拟网卡"),
    "tun2socksGuideNotes": MessageLookupByLibrary.simpleMessage(
      "接管只用核心的 SOCKS5 端口，核心其余配置不变。停止代理时会停掉助手并移除它的 TUN 设备。本模式与 VPN 模式不会同时运行。",
    ),
    "tun2socksGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的设备，并已给本应用超级用户授权。内置的 hev-socks5-tunnel 助手（MIT 许可证）负责创建 TUN 设备，无需另装任何东西。",
    ),
    "tun2socksGuideScenes": MessageLookupByLibrary.simpleMessage(
      "兼容性备选：TUN 设备由 hev-socks5-tunnel 提供，流量从核心的 SOCKS5 端口进入。当 TUN（Root）在你的内核上表现异常，或你想让接管与核心解耦时选它。",
    ),
    "tun2socksGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在设置里把运行模式选为 TUN2SOCKS（Root）。\n2. 回到首页照常启动代理；弹出超级用户授权时允许。\n3. 要换模式，先停止代理，再选其它模式重新启动。",
    ),
    "tun2socksGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "助手在启动时退出：看应用日志里 hev-socks5-tunnel 的消息；多半是上次异常退出留下的 TUN 设备，规则守护清掉后重新启动即可。\nUDP 为主的应用（游戏、通话）觉得卡：这条路径多一跳，TUN（Root）或 TPROXY 更精简。\n启动时报 Root 错误：重新授权超级用户。",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage("与系统代理双开为默认分工"),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "启用 TUN 虚拟网卡功能需要管理员或 Root 权限",
    ),
    "tunRootGuideNotes": MessageLookupByLibrary.simpleMessage(
      "TUN（Root）与 VPN 模式不会同时运行。核心以 Root 运行时，安卓的 VPN 图标与按应用 VPN 控制不适用。停止代理时核心会拆掉自己的设备与路由；异常退出后由规则守护清扫残留。",
    ),
    "tunRootGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的设备，并已给本应用超级用户授权。核心会自己创建 TUN 设备，不涉及 VPN 授权弹窗。",
    ),
    "tunRootGuideScenes": MessageLookupByLibrary.simpleMessage(
      "它是最接近 VPN 模式的 Root 形态：全机接管，路由由核心自己管理（auto-route 与 auto-redirect）。当 VPN 模式与其它 VPN 应用冲突，或你想让核心而非安卓来掌管路由时选它。",
    ),
    "tunRootGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在设置里把运行模式选为 TUN（Root）。\n2. 回到首页照常启动代理；弹出超级用户授权时允许。\n3. 要换模式，先停止代理，再选其它模式重新启动。",
    ),
    "tunRootGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "启动时报 Root 错误：去 Root 管理器里重新授权超级用户。\n部分流量没走代理：检查是否有其它工具占了冲突路由；在 TUN 设置里开启严格路由可收紧。\nIPv6 泄漏：在设置里开启 IPv6，或在 TUN 设置中排除 IPv6 路由。",
    ),
    "tunStackGvisorDesc": MessageLookupByLibrary.simpleMessage(
      "gVisor 用户态网络栈，功能完整、隔离性好。",
    ),
    "tunStackMipsDesc": MessageLookupByLibrary.simpleMessage(
      "轻量用户态网络栈，占用低（当前默认）。",
    ),
    "tunStackMixedDesc": MessageLookupByLibrary.simpleMessage(
      "TCP 走系统栈、UDP 走 gVisor 的混合栈。",
    ),
    "tunStackSystemDesc": MessageLookupByLibrary.simpleMessage("使用操作系统内置的网络栈。"),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "TUN 启动失败：虚拟网卡未能创建，当前流量不受 TUN 代理保护。请检查管理员权限与 TUN 设置后重试；展开下方原始信息可查看或复制。",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage("TUN 虚拟网卡地址"),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("监听地址"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "例如: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("使用流量转发隧道"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("转发列表"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("网络协议"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("例如: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("代理名称"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("例如: proxy (可选)"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("目标地址"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "例如: 114.114.114.114:53",
    ),
    "tvScanImport": MessageLookupByLibrary.simpleMessage("扫码 / 局域网导入"),
    "tvScanImportDesc": MessageLookupByLibrary.simpleMessage("手机扫码或局域网推送配置至电视"),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage("手机浏览器也可直接访问："),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "未检测到可用的局域网，请检查 Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "确保手机与 TV 连接在同一 Wi-Fi 局域网",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage("使用支持的相机或浏览器以扫描二维码"),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage("在网页中粘贴订阅链接或上传配置并推送"),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage("配置推送成功，正在导入..."),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage("等待手机推送配置中..."),
    "twoColumns": MessageLookupByLibrary.simpleMessage("两列"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "无法更新当前配置。请检查网络、确认订阅链接未过期，然后再点一次更新。",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("未授权"),
    "undo": MessageLookupByLibrary.simpleMessage("撤销"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("统一延迟"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage("去除握手解析等额外延迟"),
    "unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "unlockProxy": MessageLookupByLibrary.simpleMessage("解除锁定"),
    "unlocked": MessageLookupByLibrary.simpleMessage("已完成"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "unpin": MessageLookupByLibrary.simpleMessage("取消置顶"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateDownloadFailedReason": m147,
    "updateDownloading": MessageLookupByLibrary.simpleMessage("正在下载更新"),
    "updateInstallLaunchFailed": m148,
    "updatePartialSummary": m149,
    "updatePartialSummaryDetailed": m150,
    "updatePaused": MessageLookupByLibrary.simpleMessage("已暂停"),
    "updateTime": MessageLookupByLibrary.simpleMessage("更新时间"),
    "updateUnverifiedDownloadAnyway": MessageLookupByLibrary.simpleMessage(
      "仍用浏览器下载",
    ),
    "updateUnverifiedDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "无法验签的下载",
    ),
    "updateUnverifiedDownloadUnavailable": MessageLookupByLibrary.simpleMessage(
      "无法显示未验签下载警告，因此没有打开下载页，以免在无提示的情况下下载未验签文件。请稍后重新检查更新；若一直失败，请自行前往 GitHub 发布页获取安装包，安装前核对来源。",
    ),
    "updateUnverifiedDownloadWarning": MessageLookupByLibrary.simpleMessage(
      "应用无法验证此版本：应用内验签所需的签名校验清单或安装包摘要缺失，因此不能像应用内更新那样核对文件完整性。改用浏览器下载时，文件是否可信只能依赖 GitHub 网站与网络连接（TLS）本身，应用无法保证下载到的文件未被篡改。若你不完全信任当前网络或来源，请取消，稍后重新检查更新；确认继续后将打开浏览器下载页，安装前请自行核对来源。",
    ),
    "updateVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "下载文件校验未通过，已删除。请重新下载；若一直失败，改从 GitHub 发布页获取安装包。",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage("正在校验下载文件"),
    "upload": MessageLookupByLibrary.simpleMessage("上传"),
    "uploadSpeed": MessageLookupByLibrary.simpleMessage("上行速度"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("通过 URL 获取配置文件"),
    "urlTip": m151,
    "usageExpiryLabel": MessageLookupByLibrary.simpleMessage("到期"),
    "usageRemainingLabel": MessageLookupByLibrary.simpleMessage("剩余"),
    "usageStyle": MessageLookupByLibrary.simpleMessage("用量样式"),
    "usageStyleBar": MessageLookupByLibrary.simpleMessage("条形"),
    "usageStyleBarDesc": MessageLookupByLibrary.simpleMessage("以进度条显示订阅用量。"),
    "usageStyleConcentric": MessageLookupByLibrary.simpleMessage("同心环"),
    "usageStyleConcentricDesc": MessageLookupByLibrary.simpleMessage(
      "以同心多环显示订阅用量。",
    ),
    "usageStyleRing": MessageLookupByLibrary.simpleMessage("圆环"),
    "usageStyleRingDesc": MessageLookupByLibrary.simpleMessage("以单圆环显示订阅用量。"),
    "usageTotalLabel": MessageLookupByLibrary.simpleMessage("总量"),
    "usageUsedLabel": MessageLookupByLibrary.simpleMessage("已用"),
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage("按配置指定脚本"),
    "useHosts": MessageLookupByLibrary.simpleMessage("使用Hosts"),
    "useHostsDesc": MessageLookupByLibrary.simpleMessage("先查 hosts 文件的对应关系"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("使用系统 Hosts"),
    "useSystemHostsDesc": MessageLookupByLibrary.simpleMessage(
      "系统自带的 hosts 文件也一起生效",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage("用户验证"),
    "userAuthEmpty": MessageLookupByLibrary.simpleMessage("未配置验证用户，局域网连接无需凭据"),
    "username": MessageLookupByLibrary.simpleMessage("用户名"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "用户名不能包含冒号",
    ),
    "value": MessageLookupByLibrary.simpleMessage("值"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("活力"),
    "view": MessageLookupByLibrary.simpleMessage("查看"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("查看详细 IP 数据"),
    "vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("修改VPN相关设置"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "通过 VpnService 自动路由系统流量",
    ),
    "vpnStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN 启动失败。请稍后再试；若反复出现，请重启应用。",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage("与 VPN 双开为默认用法"),
    "vpnSystemProxyGuideBody": MessageLookupByLibrary.simpleMessage(
      "手机上 VPN 与系统代理同时开启是正常默认用法，两者不是二选一。\n\nVPN 把应用流量路由进核心；系统代理再给 VPN 附加一个 HTTP 代理（本机混合端口），读取系统 HTTP 代理的应用会经它把请求交给核心，应用也可以忽略它，忽略的应用仍走 VPN。关掉它不会关 VPN，流量仍按 VPN 与分流规则走。\n\n安卓 10 及以上。VPN 关闭、只开系统代理时，会建立无路由的 VPN 服务只下发代理地址、不接管流量（状态栏仍会出现 VPN 图标）：认代理的应用走核心，不认的直连。运行中改动需重启才生效。",
    ),
    "vpnSystemProxyGuideTitle": MessageLookupByLibrary.simpleMessage(
      "安卓上的系统代理",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("重启 VPN 后生效"),
    "wakelock": MessageLookupByLibrary.simpleMessage("亮屏锁"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "本功能不需要任何特殊权限，因为它仅启用屏幕唤醒锁，而不是任何 CPU 唤醒锁，应用会在后台保持必要的活跃，且屏幕不会自动熄灭，这在一些场景下会很有用",
    ),
    "wakelockToggleFailed": MessageLookupByLibrary.simpleMessage(
      "亮屏锁切换失败，状态未改变",
    ),
    "wanderingCubes": MessageLookupByLibrary.simpleMessage("双角巡游"),
    "wave": MessageLookupByLibrary.simpleMessage("波浪起伏"),
    "waveSpinner": MessageLookupByLibrary.simpleMessage("波澜叠转"),
    "weakNetwork": MessageLookupByLibrary.simpleMessage("弱网自适应"),
    "weakNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "地铁隧道、信号切换时自动调整，尽量不断流、秒恢复",
    ),
    "weakNetworkTierNormal": MessageLookupByLibrary.simpleMessage("当前：网络正常"),
    "weakNetworkTierWeak": MessageLookupByLibrary.simpleMessage(
      "当前：信号弱/切换中——已自动调整，优先不断流",
    ),
    "weakNetworkUdpRestricted": MessageLookupByLibrary.simpleMessage(
      "当前网络疑似限制 UDP：自动组已降低 UDP 节点优先级，TCP 类节点更稳",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV 配置"),
    "whitelist": MessageLookupByLibrary.simpleMessage("白名单"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("白名单模式"),
    "windowMaximize": MessageLookupByLibrary.simpleMessage("最大化窗口"),
    "windowMinimize": MessageLookupByLibrary.simpleMessage("最小化窗口"),
    "windowPin": MessageLookupByLibrary.simpleMessage("窗口置顶"),
    "windowRestore": MessageLookupByLibrary.simpleMessage("还原窗口"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("写入系统"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("需要管理员权限"),
    "xattrUnsupportedFallback": MessageLookupByLibrary.simpleMessage(
      "文件系统不支持文件能力（xattr），已回退到 setuid",
    ),
    "years": m152,
    "zygiskEnhance": MessageLookupByLibrary.simpleMessage("Zygisk DNS 增强"),
    "zygiskEnhanceDesc": MessageLookupByLibrary.simpleMessage(
      "按应用分流系统 DNS 并隔离解析缓存。需要 Root 与 Zygisk Next（或 Magisk 自带 Zygisk），并装好增强模块。",
    ),
    "zygiskGuideNotes": MessageLookupByLibrary.simpleMessage(
      "增强在本应用之外（Zygisk 模块）：卸载本应用不会移除它，移除它也不影响本应用。开关变化在下一次启动代理时生效。",
    ),
    "zygiskGuidePrereq": MessageLookupByLibrary.simpleMessage(
      "已 Root 的设备，装好 Zygisk Next（或在 Magisk 里开启 Zygisk），增强模块已安装并启用，然后重启一次。本应用负责检测状态；模块本身在你的 Root 管理器里安装。",
    ),
    "zygiskGuideScenes": MessageLookupByLibrary.simpleMessage(
      "当系统 DNS 泄漏、或应用绕过代理 DNS 时用它：增强会按应用分流系统解析器，并隔离各应用的解析缓存，让域名解析与流量走同一套分流。",
    ),
    "zygiskGuideSteps": MessageLookupByLibrary.simpleMessage(
      "1. 在 Root 管理器里安装 Zygisk Next 与增强模块，都启用后重启。\n2. 回到这里，在设置里打开 Zygisk DNS 增强；状态行应显示已检测到 Zygisk。\n3. 选一个 Root 运行模式（TPROXY、TUN2SOCKS 或 BPF2SOCKS）并启动代理。",
    ),
    "zygiskGuideTroubles": MessageLookupByLibrary.simpleMessage(
      "状态显示未检测到：模块没装/没启用，或装后没重启——重启后再看。\n增强开了但 DNS 没变化：它只对第 3 步列的 Root 模式生效；VPN 模式与 TUN（Root）自己管理 DNS。\n某个应用开了增强后断网：在模块的应用列表里对该应用关闭，或整体关掉增强。",
    ),
    "zygiskStatusMissing": MessageLookupByLibrary.simpleMessage("未检测到 Zygisk"),
    "zygiskStatusOk": MessageLookupByLibrary.simpleMessage("已检测到 Zygisk"),
  };
}
