<p align="center">
  <img src="../snapshots/banner.png" alt="Angela Mihomo" width="100%" />
</p>

<p align="center" dir="ltr">
  <sub><a href="../README.md">简体中文</a> · <a href="README_en.md">English</a> · <a href="README_ru.md">Русский</a> · <a href="README_fa.md">فارسی</a> · <a href="README_ja.md">日本語</a> · <a href="README_ko.md">한국어</a></sub>
</p>

<h1 align="center">♐ Angela Mihomo（羲和）</h1>

<p align="center">
  基于 Mihomo 内核的跨平台代理客户端，覆盖 Android、Windows、macOS、Linux，导入订阅即可使用。<br/>
  中文别名「羲和」（《山海经》日神，为太阳运行定轨，与代理分流相合），设计语言为「星辰大海」主题家族，默认主题：射手座 · 靛夜飞箭。
</p>

<p align="center">
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/v/release/dukangalex/AngelaMihomo?style=flat-square" alt="Release" /></a>
  <!-- Mihomo core badge: keep in sync with core/CORE_VERSION -->
  <a href="https://github.com/MetaCubeX/mihomo/releases/tag/v1.19.36"><img src="https://img.shields.io/badge/Mihomo%20%E5%86%85%E6%A0%B8-v1.19.36-blueviolet?style=flat-square" alt="Mihomo 内核 v1.19.36" /></a>
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/downloads/dukangalex/AngelaMihomo/total?style=flat-square" alt="Downloads" /></a>
  <a href="../LICENSE"><img src="https://img.shields.io/github/license/dukangalex/AngelaMihomo?style=flat-square" alt="License" /></a>
  <a href="https://t.me/AngelaNexus"><img src="https://img.shields.io/badge/Telegram-发布频道-blue?style=flat-square&logo=telegram" alt="Telegram 频道" /></a>
  <a href="https://t.me/AngelaMihomoGroup"><img src="https://img.shields.io/badge/Telegram-交流群组-blue?style=flat-square&logo=telegram" alt="Telegram 群组" /></a>
</p>

<p align="center">
  <a href="https://angeleai.loc.cc">落地页</a> · <a href="#下载">下载</a> · <a href="https://github.com/dukangalex/AngelaMihomo/releases">Release 通告</a> · <a href="https://aiangela.kdns.fr">Angela Lab</a> · <a href="../DEVELOPMENT.md">开发文档</a>
</p>

## 特性

- **四平台同版**：Android、Windows、macOS、Linux 同一版本、一套功能、同步发布；内核基线与 Mihomo 官方版本对齐。
- **链式代理**：入口跳点可选用策略组；生成的链式落地组列出全部落点，可手动选择并带自动优选；入口失效时整条链断开，不绕开入口直连。
- **尊重原订阅，托管才改分流**：未开启托管模式的配置按订阅原文分流，应用不改写其规则；开启托管模式后，规则模式下中国流量直连、非中国流量走代理，由托管分流保证。WebRTC 拦截、中国公共 DNS 直连、广告拦截等用户显式规则与链式代理统一联动，开箱即生效。
- **本地订阅转换**：工具箱内置订阅转换在设备本地完成，订阅原文不离开设备；转换前预览节点数与代理组，确认后才生成配置。
- **托管模式**：为配置开启托管模式后，内置脚本自动生成代理组与规则；默认不开启，按配置自愿启用，脚本内容可自定义。
- **十二星座主题**：星辰大海主题家族现保留十二星座一个系列，十二套主题共用一套设计语言，只保留深色版，无浅色变体；默认射手座 · 靛夜飞箭；首页数值与 VPN、系统代理开关的颜色随当前主题变化。
- **数据自有化**：运行时数据全部由本项目自有数据仓 [angelamihomo-geo](https://github.com/dukangalex/angelamihomo-geo) 分发，源头只取官方发布，每份带 SHA-256 清单与 Ed25519 签名，App 每日自动更新。
- **工具箱**：16 个工具（网速测试、路由追踪、IP 全能查、MRS 速查、DNS 查询、添加规则、规则匹配、NAT 检测、本地 Ping、iPerf3 工具、Age 加解密、流量统计、INFO、FCM、在线面板、订阅转换）收进一屏两列网格，可拖拽排序。
- **独立包名**：Android 包名为 `app.angelamihomo`，可与其他同类客户端并存安装，互不影响。

- **v1.20.3-chain.36 正式版**（内核 Mihomo v1.19.36；尊重原订阅、托管才改分流（配置卡开关、自主分流专页取消、分应用系统入口保留）、首页启动卡整合 Tailscale、GEO 加载与 Android 网络读取修复）：Tailscale 组网（官方 1.106.7 自有化、默认关、直连优先、每项指引）、Rust 规则匹配全平台默认替代（探针零不一致才热决策、回退日志明示）、十二星座深色主题、温暖毛玻璃无边框无阴影、桌面手机式底栏与自适应全显、启动卡三排（启动键放大新排版：状态与时间左列、启动键在文字右侧）、四方块启动标与顶栏 2×2 格子图标、添加规则一页全显（类别、子类型、说明、内容、目标、标志与确认同页显示）、健康度/进阶设置/健康排序、GEO 每日同步、本地转换全形式单节点与 WireGuard `.conf`、信息节点不落组、隐私扫描干净。下载以 Releases 页面置顶版本为准。
- **代理页只留列表（行为变更）**：取消标签样式，手机与桌面统一列表；旧配置的标签样式自动迁移为列表，其余设置保留。
- 🔴 **不支持：Cloudflare 自建类前置 + WireGuard/IPv6 落地**。Cloudflare 自建类入口不转发 UDP，握手过不去，链式页以红字明示「不支持」并停止自动重试；请换机场/原生 UDP 入口，或让 Cloudflare 前置配 TCP 落地。

完整特性与项目原则见 [主 README](../README.md)。

## 下载

四平台同版；最新版本以本仓库 [Releases](https://github.com/dukangalex/AngelaMihomo/releases) 页面置顶的正式版为准（本页不写死版本号，以免过期）。全部安装包只通过该页面分发。

| 平台 | 安装包 | 说明 |
| --- | --- | --- |
| Android | arm64-v8a / universal / armv7 / x86_64 APK | Android 8.0 及以上；多数手机选 arm64-v8a；Android TV 可选 armv7 |
| Windows | amd64 / amd64-compatible / arm64 均有 setup 安装版；portable 免安装版仅 amd64-compatible 提供 | Windows 8.1 及以上；安装包未做商业代码签名 |
| macOS | arm64 / amd64 dmg | macOS 12.0 及以上；未经 Apple 公证，首次打开请在访达中右键点击图标选择「打开」 |
| Linux | amd64 / amd64-compatible 的 AppImage、deb、rpm；arm64 deb | Linux 内核 5.4 及以上 |

**从其他版本迁移（Android）**：自 v1.19.8-chain.26 起本应用使用独立包名，可与其他版本并存安装；迁移数据时先在原应用导出备份，再在本应用导入恢复。

## 使用

- **导入订阅**：在配置页粘贴订阅链接导入；也支持深链一键导入，格式为 `angelamihomo://install-config?url=<订阅链接>`。
- **本地订阅转换**：工具箱的「订阅转换」把订阅原文在设备本地转换为带链式结构的配置，转换前先预览，确认后才生成配置。
- **独立节点**：不隶属于任何订阅的节点在配置页的「独立节点」中单独维护，每个节点可单独设置前置代理与用途。

## 从源码构建

工具链与仓库工作流一致：Flutter 3.47.7、Go 1.27.x，另需 Rust（规则匹配引擎与 Code Forge 编辑器组件）。命令与各平台说明见 [DEVELOPMENT.md](../DEVELOPMENT.md)。

## 支持

- **落地页** [angeleai.loc.cc](https://angeleai.loc.cc)：下载指引与常见问题。
- **Angela Lab** [aiangela.kdns.fr](https://aiangela.kdns.fr)：本项目各组成部分的全貌，应用内「关于」页也有入口。
- **Telegram 频道** [AngelaNexus](https://t.me/AngelaNexus)：版本发布与更新通知。
- **Telegram 群组** [AngelaMihomoGroup](https://t.me/AngelaMihomoGroup)：使用交流与问题反馈。
- **GitHub Issues**：Bug 与功能请求请提交 Issue，并附 Debug 日志。

## 致谢

- **[Bettbox](https://github.com/appshubcc/Bettbox)**：本项目代码谱系的源头，感谢 appshubcc 与所有贡献者。
- **[FlClash](https://github.com/chen08209/FlClash)**：谱系起源。
- **[Mihomo](https://github.com/MetaCubeX/mihomo)**：核心引擎。
- **[DB-IP](https://db-ip.com)**：城市级 IP 地理与 ASN 数据来源（City Lite / ASN Lite，IP Geolocation by DB-IP，按 CC BY 4.0 使用），经本项目自有数据仓分发，App 拉取后全本地查询。

完整致谢名单见 [主 README](../README.md)。

## 许可

GPL-3.0 — 见 [LICENSE](../LICENSE)。完整源码即本仓库，独立开发与发布。
