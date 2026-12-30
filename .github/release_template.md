<!--
  发布说明模板：每版必填，不许留空。本文件是发布说明的唯一正本
  模板（T593 定版标准，T606 并入本仓）：GitHub Release 正文按此
  起草，频道公告稿 release_highlights.txt 是其投递版。

  占位与强制：正文中的 TODO_FILL_ 占位符必须在打 tag 之前逐项
  换成本版文案；构建流水线会检查成稿与频道公告稿，残留任何
  TODO_FILL_ 直接失败（chain.28 发布说明带旧文的教训）。正文与频道公告稿必须写明本版 chain 号（如 chain.36），
  流水线断言两者都含 tag 的 chain 号，旧版文案直接失败。下载
  链接中的 VERSION 记号由流水线自动替换，不要改动。本注释块
  由流水线在成稿时剥除，不会出现在发布正文里。

  写作规矩（T593 定版）：标题就是版本号，不喊口号；正文固定
  分组、顺序不变——变更、新功能、改进、修复、性能，空组整组
  删掉；条目从用户视角写，一条一个事实、一句话说完，模块名
  加粗放句首（模块＝用户能认出的功能区），不写实现细节、内部
  代号、任务号与内部数字；会打断用户的变更（取消功能、改默
  认值、升最低系统版本、数据迁移）写进「变更」组并在摘要下
  另置 ⚠️ 段置前，不许埋进条目里；禁用营销词（重磅、震撼、
  全新升级、极致、丝滑、焕新登场、敬请期待）与感叹号堆叠；
  数字（版本号、内核版本、性能数字、文件大小）写前与产物逐
  项核对；性能组只写有实测数字的条目并注明测试条件，没有实
  测就不设此组；不写任何私人信息（个人实例地址、私人域名、
  邮箱、令牌）。迁移警告块与双语签名说明为常驻段，每版保留。
  频道公告稿 release_highlights.txt：看点最多 5 条＋行为变更
  一行，全文以本页为准，频道不贴长文。

  图片资产规矩：截图等图片入库前一律剥除 EXIF（设备型号、拍摄
  时间、定位等一概不随仓公开），发布前复核 snapshots/ 全量为零
  EXIF（T244）。
  数据流门槛：DATA-FLOW.md 必须已按本版的行为变更同步更新并逐项
  核对与代码实情一致，未更新不得发布（T245）；隐私声明文案与实现
  不符按缺陷处理（见 PRIVACY-GUIDELINES.md 发版门槛）。
  发布流程与发布后回读核对见 DEVELOPMENT.md「发布检查清单」。
-->

# AngelaMihomo vVERSION

本版为 v1.20.3-chain.36：在 v1.20.2-chain.36 基础上把分流决定权交还用户——尊重原订阅、托管才改分流，并整合首页与更多页排版，修复 GEO 加载与 Android 网络读取。内核仍为 Mihomo v1.19.36。

⚠️ **行为变更**：自主分流专页取消；未开启托管模式的配置完全按订阅原文分流，应用不再改写其规则、也不给提示，自定义规则走已有的覆写规则入口。分应用的系统入口保留不变。Tailscale 默认关、每次启动保持关，须手动开启；主题只保留深色版；「放行直连 QUIC」开关默认开。

🔴 **不支持的链式组合**：Cloudflare 自建类前置 + WireGuard/IPv6 落地不支持——Cloudflare 自建类入口不转发 UDP，握手过不去，链式页以红字明示「不支持」并停止自动重试；请换机场/原生 UDP 入口作前置，或让 Cloudflare 前置配 TCP 落地。

### 变更

- **分流** 自主分流专页取消；未开托管的配置按订阅原文运行、不改任何分流也不给提示；自定义规则走覆写规则入口，订阅原文永不被改写。分应用系统入口保留不变。
- **托管模式** 开关移到配置卡上；开启后中国流量直连、非中国流量走代理，卡片只提示「当前规则为托管模式」，不再展示改了多少条。
- **链式** Cloudflare 自建类前置 + WireGuard/IPv6 落地明示不支持，链式页红字提示并停止自动重试。
- **Tailscale** 默认关、每次启动强制关，配置与密钥保留，手动开启才启用。
- **主题** 只保留深色十二星座，不再有浅色变体，已选浅色自动迁对应星座深色。
- **QUIC** 「放行直连 QUIC」开关默认开；局域网与私有地址的 QUIC 不拦截。

### 改进

- **首页** 启动卡整合 Tailscale 入口，六格卡合并，显式项按类归组；一屏全显不变。
- **更多页** 模块等高对齐，排版节奏统一。
- **入场动效** 更克制，尊重系统减动效设置。
- **直连规则修正** 只在托管模式内生效，只改真会直连的国外流量，判据看内容来源不看策略名称；国外策略组里的直连选择权不改。
- **Android 签名** 启用 v3 签名方案。
- **水彩水印** 深色十二星座水彩水印右上大图，每一页都有，包括子页与孙页；每页模块透出水印，版面透明度滑杆统一调节。
- **GEO 数据** 每日同步，经自有数据仓签名分发，资源页显示世代与校验状态。
- **日志脱敏** 导出与复制日志时节点名、组名、订阅名与凭据一律遮蔽。
- **分组默认值** 地区组自动优选不带链式，策略组默认代理，配置链式时默认代理为链式落地；不覆盖手动选择。

### 修复

- **GEO 加载** 修复数据文件名污染导致 GeoIP 加载异常，MMDB 回落更稳。
- **Android 网络读取** 原生传输优先、全网扫描 Wi-Fi，网络类型判定更准。
- **空白紫屏** 导航栈不变量守卫、返回三查与转场看护继续有效，界面错误落日志、出可见可恢复错误面。

> 仍在 chain.25 或更早版本的用户请注意 chain.26 的一次性迁移：应用标识已改为 app.angelamihomo，升级前请先在旧版导出配置、装新版后导入。详见 chain.26 发布说明。

### 签名说明 / Signing

- Windows 安装包暂未签名，安装时 Windows SmartScreen 会提示，请点击"更多信息" → "仍要运行"。
  (Windows installer is currently unsigned. Click "More info" → "Run anyway" on SmartScreen.)
- 每个安装包都在本页附有 SHA-256 校验值，请核对后安装。

内核：Mihomo v1.19.36。完整资产共 20 件（18 个安装包，含 Android lite 精简版 1 件，另加 sha256sums.txt 校验清单与其签名），见本页 Assets 列表。

---
### ⬇️ Download / 下载链接

**Note: For desktop CPUs from 2012 or earlier, please download the Compatible version**
<br>**注意：桌面端2012年同期及之前的CPU，需要使用Compatible兼容版本**

**常用设备平台，android-arm64-v8a, windows-amd64, macos-arm64**

---

<div align="left">

| **OS/ 系统** | **Requirements / 版本要求** | **Direct Links / 点击直链下载** |
|:---:|:---|:---|
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Apple.svg" alt="macOS" width="28"/> | macOS 12.0+ | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-macos-arm64.dmg"><img src="https://img.shields.io/badge/DMG-Apple%20Silicon-000000?logo=apple&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-macos-amd64.dmg"><img src="https://img.shields.io/badge/DMG-Intel%20x64-00A9E0?logo=apple&logoColor=white&style=flat-square&labelColor=222222"></a> |
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Android.svg" alt="Android" width="28"/> | Android 8.0+<br>*(Compatible with Android TV)* |<a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-android-arm64-v8a.apk"><img src="https://img.shields.io/badge/APK-ARMv8-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-android-x86_64.apk"><img src="https://img.shields.io/badge/APK-x64-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-android-armeabi-v7a.apk"><img src="https://img.shields.io/badge/APK-ARMv7-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-android-universal.apk"><img src="https://img.shields.io/badge/APK-Universal-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-android-lite-arm64-v8a.apk"><img src="https://img.shields.io/badge/APK-Lite%20ARMv8-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a> |
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Windows.svg" alt="Windows" width="28"/> | Windows 8.1+<br>*(Compatible for Older CPU)* | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-amd64-setup.exe"><img src="https://img.shields.io/badge/Setup-x64-0078D7?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-arm64-setup.exe"><img src="https://img.shields.io/badge/Setup-ARM64-0078D7?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-amd64-compatible-setup.exe"><img src="https://img.shields.io/badge/Setup-Compatible%20x64-555555?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-amd64-compatible-portable.zip"><img src="https://img.shields.io/badge/Portable-Compatible%20x64-555555?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> |
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Linux.svg" alt="Linux" width="28"/> | Linux Kernel 5.4+<br>*(Compatible for Older CPU)* | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64.AppImage"><img src="https://img.shields.io/badge/AppImage-x64-f84e29?logo=linux&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64.deb"><img src="https://img.shields.io/badge/DEB-x64-A81D33?logo=debian&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64.rpm"><img src="https://img.shields.io/badge/RPM-x64-A81D33?logo=redhat&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-arm64.deb"><img src="https://img.shields.io/badge/DEB-ARM64-A81D33?logo=debian&logoColor=white&style=flat-square&labelColor=222222"> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64-compatible.AppImage"><img src="https://img.shields.io/badge/AppImage-Compatible%20x64-555555?logo=linux&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64-compatible.deb"><img src="https://img.shields.io/badge/DEB-Compatible%20x64-555555?logo=debian&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64-compatible.rpm"><img src="https://img.shields.io/badge/RPM-Compatible%20x64-555555?logo=redhat&logoColor=white&style=flat-square&labelColor=222222"></a> |
---
</div>

### 🐛 Feedback / 问题反馈

> **Note / 提示：**
> Detailed and well-structured issues will be prioritized(logs / reproduction steps)<br>
> 书写认真、信息完整（包含必要的复现步骤和日志）的 issues 会被优先处理和对待

**Bug Report / 提交故障**: [Click Here / 点击这里](https://github.com/dukangalex/AngelaMihomo/issues/new?template=bug_report.yml)
**Feature Request / 需求建议**: [Click Here / 点击这里](https://github.com/dukangalex/AngelaMihomo/issues/new?template=feature_request.yml)

<br>
