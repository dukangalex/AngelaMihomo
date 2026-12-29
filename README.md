<p align="center">
  <img src="snapshots/hero.png" alt="Angela Mihomo · 手机与桌面首页（示例数据）" width="100%" />
</p>

<p align="center" dir="ltr">
  <sub><strong>简体中文</strong> · <a href="readme/README_en.md">English</a> · <a href="readme/README_ru.md">Русский</a> · <a href="readme/README_fa.md">فارسی</a> · <a href="readme/README_ja.md">日本語</a> · <a href="readme/README_ko.md">한국어</a></sub>
</p>

<h1 align="center">♐ Angela Mihomo（羲和）</h1>

<p align="center">
  基于 Mihomo 内核的跨平台代理客户端，覆盖 Android、Windows、macOS、Linux，导入订阅即可使用。<br/>
  中文别名「羲和」，设计语言为「星辰大海」主题家族，默认主题：射手座 · 靛夜飞箭。
</p>

<p align="center">
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/v/release/dukangalex/AngelaMihomo?style=flat-square" alt="Release" /></a>
  <!-- Mihomo core badge: keep in sync with core/CORE_VERSION -->
  <a href="https://github.com/MetaCubeX/mihomo/releases/tag/v1.19.36"><img src="https://img.shields.io/badge/Mihomo%20%E5%86%85%E6%A0%B8-v1.19.36-blueviolet?style=flat-square" alt="Mihomo 内核 v1.19.36" /></a>
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/downloads/dukangalex/AngelaMihomo/total?style=flat-square" alt="Downloads" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/dukangalex/AngelaMihomo?style=flat-square" alt="License" /></a>
  <a href="https://t.me/AngelaNexus"><img src="https://img.shields.io/badge/Telegram-发布频道-blue?style=flat-square&logo=telegram" alt="Telegram 频道" /></a>
  <a href="https://t.me/AngelaMihomoGroup"><img src="https://img.shields.io/badge/Telegram-交流群组-blue?style=flat-square&logo=telegram" alt="Telegram 群组" /></a>
</p>

<p align="center">
  <a href="https://angeleai.loc.cc">落地页</a> · <a href="#下载">下载</a> · <a href="https://github.com/dukangalex/AngelaMihomo/releases">Release 通告</a> · <a href="https://aiangela.kdns.fr">Angela Lab</a> · <a href="#从源码构建">从源码构建</a> · <a href="DEVELOPMENT.md">开发文档</a>
</p>

## 特性

- **四平台同版**：Android、Windows、macOS、Linux 同一版本、一套功能、同步发布；内核基线与 Mihomo 官方版本对齐。
- **链式代理**：入口跳点可选用策略组；生成的链式落地组列出全部落点，可手动选择并带自动优选；入口失效时整条链断开，不绕开入口直连。
- **尊重原订阅，托管才改分流**：未开启托管模式的配置按订阅原文分流，应用不改写其规则；开启托管模式后，规则模式下中国流量直连、非中国流量走代理，由托管分流保证。WebRTC 拦截、中国公共 DNS 直连、广告拦截等用户显式规则在规则、全局、直连三种模式下都生效。
- **DNS 仲裁**：覆写开启时应用的 DNS 设置全局生效，关闭时订阅配置自带的 DNS 生效，任一时刻只有一套规则生效。
- **本地订阅转换**：工具箱内置订阅转换在设备本地完成，订阅原文不离开设备；输入可为单节点链接、订阅内容、YAML 片段、sing-box 节点数组、base64 包裹内容或 WireGuard `.conf` 文件，转换前预览节点数与代理组，确认后才生成配置；订阅中的信息节点只作信息展示，不落入任何代理组。
- **托管模式**：为配置开启托管模式后，内置脚本自动生成代理组与规则；默认不开启，按配置自愿启用，脚本内容可自定义。
- **自主分流**：分流决定权在用户。默认原样使用、完全按订阅原文运行且不给任何提示；只有用户主动选择托管（中国直连、国外代理，启用前先预览三类影响）或自定义（用户规则优先，垫在原样或托管之上）才改变分流。全局默认与单配置两层，单配置可跟随全局；测一测、导入导出、变更记录撤销、一键恢复原样都在本机完成，订阅原文永不被改写。
- **十二星座主题**：星辰大海主题家族现保留十二星座一个系列，十二套主题共用一套设计语言，只保留深色版，无浅色变体；默认射手座 · 靛夜飞箭；首页数值与 VPN、系统代理开关的颜色随当前主题变化。
- **数据自有化**：GEO 规则、城市库、ASN、图标、规则包、内置脚本与面板资源全部由本项目自有仓库分发，源头只取官方发布，每份带 SHA-256 清单与 Ed25519 签名，App 安装前验签，GEO 数据每日同步、其余每日自动检查更新，与 App 发版脱钩。
- **隐私本地优先**：出口 IP 的国家、地区、ASN 与运营商全部由本地数据库查询得出，零外发；无广告、无统计收集；更新检查只指向本项目仓库。
- **工具箱**：16 个工具（网速测试、路由追踪、IP 全能查、MRS 速查、DNS 查询、添加规则、规则匹配、NAT 检测、本地 Ping、iPerf3 工具、Age 加解密、流量统计、INFO、FCM、在线面板、订阅转换）收进一屏两列网格，可拖拽排序。
- **页面导航**：每个页面、任何位置起手都能横划切页；次级页面支持整页宽滑返回（带未保存确认的编辑页除外，仍按其确认流程退出）。
- **测速与延迟**：开启服务后自动执行一次全局测速，只测不选，不改动节点选择；打开代理页或从其他应用切回时自动刷新延迟，页面停留期间每分钟续刷。
- **失败明示**：操作失败时提示写明具体原因与解决办法，例如链式引用失效会指明是哪一端失效、该去哪里重新选择。
- **独立包名**：Android 包名为 `app.angelamihomo`，可与其他同类客户端并存安装，互不影响。

项目原则为六条地基，六条同级，任何取舍不以牺牲其中一条为代价：隐私、数据安全、高效节能、运行平稳、能力显式、开箱即用。隐私细则见 [PRIVACY-GUIDELINES.md](PRIVACY-GUIDELINES.md)。

### 本地优先，无后端

| | 云中转类客户端 | 本项目 |
| --- | --- | --- |
| 订阅转换 | 订阅原文发到服务器转换 | 设备本地转换，原文不离开设备 |
| 账号与遥测 | 注册账号、行为统计回流 | 无账号、无广告、无统计收集 |
| 凭据存放 | 可能随云备份迁移 | 只存本机；备份不含组网密钥与登录状态，登出即清净 |
| 地理查询 | 在线接口查询出口归属 | 本地数据库查询，零外发 |
| 数据更新 | 依赖第三方 CDN | 自有仓库签名分发，安装前验签 |

截图与演示图均为示例数据，不代表真实订阅或真实出口。

### v1.20.2-chain.36 要点

v1.20.2-chain.36 已正式发布（内核 Mihomo v1.19.36），四平台同版、正式版资产 20 件；下载以 Releases 页面置顶版本为准。本版换上深色十二星座水彩水印（右上大图、每页含子页孙页）、每页模块透出水印并由版面透明度滑杆统一调节、修复桌面排版；此前 v1.20.1-chain.36 修复空白紫屏根因（导航栈不变量守卫、safePop 三查、转场看护盲区），并同批修复全量审计发现：Rust GEOIP 选源对齐、geo 原子写与失效、Tailscale 出口回落审查、重启恢复、隐私渲染明文缓存清理。版本规则：chain 后缀跟随内核型号（chain.36 对应内核 Mihomo v1.19.36）；内核不变时小升级只改前面产品版（如 v1.20.2-chain.36），内核变更时改 chain 后缀；产品版小升级在 v1.20.1 至 v1.20.9 递增，随内核升级产品版进位（如 v1.21.1-chain.37）。chain.38 现行口径继续有效：

### chain.38 正式版要点

chain.38 已正式发布（内核 Mihomo v1.19.36），四平台同版、正式版资产 20 件；下载以 Releases 页面置顶版本为准。本版在 chain.37 基础上：模块饱满厚实、色调均匀、每页不漏光；首页边距一条内容线统一；新增出口体检（点按才跑、逐项明示外发）；存储构成全量核计对平、清理真删报释放量；直连修正只改真直连国外流量、不看策略名称、计数文案如实；空白紫屏加守卫。chain.37 现行口径继续有效：

- **Tailscale 组网**：内置组网入口（基于官方 Tailscale 1.106.7 自有化维护），不用另装 Tailscale 应用即可加入自己的设备网络。默认关、每次启动保持关，手动开启才启用；连接直连优先，直连约 800ms 未落地自动经代理竞速回落。操作就是开关加粘贴 auth key 或浏览器登录，规则与设备名自动生成；每一项设置都有指引，点 ⓘ 直达对应章节，出口授权写法可直接复制。密钥只存本机，不进订阅导出，日志脱敏。
- **Rust 规则匹配全平台默认替代**：Android、Windows、macOS、Linux 与 lite 包一致，规则首命中判定默认由 Rust 引擎承担。每次配置应用后先与 Go 引擎做差分探针，探针零不一致才启用 Rust 热决策；任一守卫触发或探针不一致，整集回退 Go 引擎并在日志明示原因，绝不部分或近似判定。细则见 [docs/rust-rule-shadow.md](docs/rust-rule-shadow.md)。
- **十二星座深色主题**：只保留深色版，不再有浅色变体（已选浅色的自动迁到对应星座深色）；温暖毛玻璃质感，模块无边框、无阴影，靠明度分层。
- **桌面手机式底栏与自适应全显**：桌面端导航与手机一致为底部栏，内容全宽；各平台排版按屏幕自适应重排，首页一屏全显，文字不裁不藏、长名弹性收缩换行全显。
- **启动卡三排**：首页启动卡三排布局一屏全显，首排左侧连接状态与时长（时间在状态下方），启动键放大位于状态文字右侧，多语言标签完整显示。
- **四方块启动标与格子图标**：首页启动卡标志为无外圆框的四方块（蓝、绿、红、橙；未启用为白色、启用为本色、严重弱网时闪烁，与托盘图标三态一致）；顶栏快捷入口为 2×2 格子图标。
- **代理页只留列表（行为变更）**：代理页取消标签样式，手机与桌面统一为列表样式；旧配置中的标签样式设置自动迁移为列表，排序、布局、卡片大小与图标样式等其余设置保留。
- **添加规则一页全显**：添加规则时类别行、子类型、说明、内容、目标、标志与确认在同一页全部显示，一页内完成，不必分步查找。
- 🔴 **不支持：Cloudflare 自建类前置 + WireGuard/IPv6 落地**。Cloudflare 自建类入口（Workers/Pages 类）不转发 UDP，WireGuard/IPv6 落地的握手过不去，流量翻译层也补不了；链式页会以红字明示「不支持」并停止自动重试，这不是已解决的组合。请换机场/原生 UDP 入口作前置，或让 Cloudflare 前置配 TCP 落地；机场 ws 入口不在此列，仍自动走 WARP 中转。
- **健康度与进阶设置**：节点历史健康度（健康分、可用率、中位延迟，只存本机）、按健康度排序，以及进阶设置集中收纳，每项带说明。健康度记录默认关，在健康页开启记录后才开始积累数据。
- **小字下限的例外**：正文字号下限 12.5；为保证长名与日期全显不截断，首页收缩文字（星座日期、订阅到期、组名/节点名）可继续缩小到约 7.5–8 设计单位并换行——全显优先于下限，这是明示例外，不是截断。
- **GEO 每日同步**：GEO 数据跟上官方每日节奏，经自有数据仓签名分发，App 内资源页显示世代与校验状态。
- **本地转换全形式**：单节点链接、订阅、YAML 片段、sing-box 节点数组、base64 包裹与 WireGuard `.conf` 文件导入都走同一本地转换；订阅里的信息节点（流量、到期等公告行）只作信息展示，不落入任何代理组。
- **QUIC 开关**：「放行直连 QUIC」开关默认开，国外 QUIC 流量可直连；关掉后恢复拦截。局域网与私有地址的 QUIC 不拦截。
- **日志脱敏**：导出与复制日志时，节点名、组名、订阅名与凭据一律遮蔽后再离开设备。
- **隐私扫描**：发布产物经全树隐私扫描，私人账号、令牌、订阅原文与私人域名不进公开包。

## 下载

**下载前先知道（分发短板明示）**：全部安装包只通过 GitHub Releases 分发，未上架任何应用商店；Windows 安装包未做商业代码签名，macOS 未经 Apple 公证，首次打开需按系统提示放行；Android lite 精简版不含 Tailscale 组网入口。介意这些的，请勿下载。

四平台同版，正式版资产共 20 件（18 个安装包，含 Android lite 精简版 1 件，另加 `sha256sums.txt` 校验清单与其签名文件）；最新版本以本仓库 [Releases](https://github.com/dukangalex/AngelaMihomo/releases) 页面置顶的正式版为准（本页不写死版本号，以免过期）。

### 组件版本

| 组件 | 版本口径 |
| --- | --- |
| 应用 | 见 Releases 置顶正式版 |
| Mihomo 内核 | v1.19.36（与 `core/CORE_VERSION` 同步） |
| Tailscale 组网 | 官方 1.106.7 自有化维护 |
| GEO 数据 | 自有仓每日世代，App 内资源页显示当前世代与校验状态 |

每版发布说明按此表列明三组件版本，变更逐项写清。

| 平台 | 安装包 | 说明 |
| --- | --- | --- |
| Android | arm64-v8a / universal / armv7 / x86_64 APK，另有 lite 精简版 arm64-v8a APK（文件名含 `lite`） | Android 8.0 及以上；多数手机选 arm64-v8a，universal 为全架构包，Android TV 可选 armv7；lite 精简版不含 Tailscale 组网入口、虚拟网卡栈固定为 mips，其余代理功能与正式版一致 |
| Windows | amd64 / amd64-compatible / arm64 均有 setup 安装版；portable 免安装版仅 amd64-compatible 提供 | Windows 8.1 及以上；旧 CPU 选 compatible；安装包未做商业代码签名 |
| macOS | arm64 / amd64 dmg | macOS 12.0 及以上；未经 Apple 公证，首次打开请在访达中右键点击图标选择「打开」 |
| Linux | amd64 / amd64-compatible 的 AppImage、deb、rpm；arm64 deb | Linux 内核 5.4 及以上 |

**从其他版本迁移（Android）**：自 v1.19.8-chain.26 起本应用使用独立包名 `app.angelamihomo`，可与其他版本并存安装；迁移数据时先在原应用导出备份，再在本应用导入恢复。此后版本可直接覆盖升级。

**运行模式**：默认 VPN 模式；Root 运行模式自 v1.19.8-chain.32 起取消。

## 使用

- **导入订阅**：在配置页粘贴订阅链接导入；也支持深链一键导入，格式为 `angelamihomo://install-config?url=<订阅链接>`。
- **本地订阅转换**：工具箱的「订阅转换」把订阅原文在设备本地转换为带链式结构的配置，转换前先预览节点数与代理组名单，确认后才生成配置。
- **独立节点**：不隶属于任何订阅的节点在配置页的「独立节点」中单独维护，每个节点可单独设置前置代理与用途，并挂入代理组。
- **当前节点 IP 详情**：点击首页「当前节点」行主体，打开当前出口 IP 的完整信息（欺诈值、机房或住宅、黑名单、代理类型、国家/地区、省市、归属/ASN、运营商），与工具箱的 IP 全能查同源。

### 覆写脚本声明

外置覆写脚本在首行添加声明即可联动内置可视化开关，本项目声明与 Mihomo 系通用声明均受支持，另兼容既有同类声明格式：

```js
const Compatible_With_AngelaMihomo = { ruleOptionsEnable: true };
```

脚本开关中的策略组开关名称可通过 `policyGroupOptions` 声明，未声明的开关自动归入「其他设置」二级菜单：

```js
const Compatible_With_AngelaMihomo = {
  ruleOptionsEnable: true,
  // 声明属于策略组的开关名称，需与 ruleOptionsEnable 的键完全一致
  policyGroupOptions: ['🚀 节点选择', '🛑 广告拦截'],
};
```

## 从源码构建

工具链与仓库工作流一致：Flutter 3.47.7、Go 1.27.x，另需 Rust（规则匹配引擎与 Code Forge 编辑器组件）。

```bash
flutter pub get
dart setup.dart windows --arch amd64 --out app
```

平台与架构按需替换（可选 `--compatible` 构建兼容版本），产物位于 `dist/` 目录。各平台依赖、回归测试与 Linux 构建说明见 [DEVELOPMENT.md](DEVELOPMENT.md)。

## 支持

- **落地页** [angeleai.loc.cc](https://angeleai.loc.cc)：下载指引与常见问题。
- **Angela Lab** [aiangela.kdns.fr](https://aiangela.kdns.fr)：本项目各组成部分的全貌，应用内「关于」页也有入口。
- **Telegram 频道** [AngelaNexus](https://t.me/AngelaNexus)：版本发布与更新通知。
- **Telegram 群组** [AngelaMihomoGroup](https://t.me/AngelaMihomoGroup)：使用交流与问题反馈。
- **GitHub Issues**：Bug 与功能请求请提交 Issue，并附 Debug 日志。

## 致谢

- **[Bettbox](https://github.com/appshubcc/Bettbox)**：本项目代码谱系的源头，感谢 appshubcc 与所有上游贡献者。
- **[FlClash](https://github.com/chen08209/FlClash)**：谱系起源。
- **[Mihomo](https://github.com/MetaCubeX/mihomo)**：核心引擎。
- **[HiClash](https://github.com/dukangalex/HiClash)**：内置托管脚本的来源；脚本正本现随本仓库 `assets/scripts/managed.js` 维护，设备端经数据通道更新。
- **[Qure 图标集](https://github.com/Koolson/Qure)**：托管模式的路由与服务图标来源，图标已全量收进本仓库 `assets/route_svg/` 随包分发。地区旗帜为 **[flag-icons](https://github.com/lipis/flag-icons)**（MIT，Panayiotis Lipiridis）的真实旗帜图样，本地打包、零联网，许可证见 `assets/route_svg/FLAG_ICONS_LICENSE.txt`。
- **[MetaCubeX/meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat)**：GEO 规则数据（GeoSite、MMDB 等）的官方源头，数据经本项目自有数据仓校验签名后分发。
- **[DB-IP](https://db-ip.com)**：城市级 IP 地理与 ASN 数据来源（City Lite / ASN Lite，IP Geolocation by DB-IP，按 CC BY 4.0 使用），经本项目自有数据仓 [angelamihomo-geo](https://github.com/dukangalex/angelamihomo-geo) 分发，App 拉取后全本地查询。
- **[Scamalytics](https://scamalytics.com)**：IP 风险检测功能的数据参考来源，该功能默认关闭，用户手动开启后按需查询。
- **hev-socks5-tunnel**：内置 TUN 助手（MIT 许可证）。
- **随包字体**：[JetBrains Mono](https://github.com/JetBrains/JetBrainsMono)（SIL OFL 1.1）、[Noto Sans SC](https://github.com/googlefonts/noto-cjk)（Google/Adobe，SIL OFL 1.1，随包为子集版）、[Twemoji](https://github.com/twitter/twemoji)（图形 © Twitter, Inc 与贡献者，CC BY 4.0；随包 COLR 字体为 Mozilla [twemoji-colr](https://github.com/mozilla/twemoji-colr) 构建，其代码 Apache-2.0）、Icons 图标字体（由 [IcoMoon](https://icomoon.io) 生成，© Keyamoon，CC BY 4.0）。许可全文与署名文件随包附于 `assets/fonts/licenses/`。链式入口/落地金色双排链图标几何源自 Twemoji ⛓️（U+26D3，CC BY 4.0），重染金色、无背景。

启发与使用参考：[Zashboard](https://github.com/Zephyruso/zashboard)、[CMFA](https://github.com/MetaCubeX/ClashMetaForAndroid)、[Sparkle](https://github.com/xishang0128/sparkle)、[SFA](https://github.com/SagerNet/sing-box-for-android)、[HUSI](https://github.com/xchacha20-poly1305/husi)、[V2rayN](https://github.com/2dust/v2rayN)、Xrose、[Roamtty](https://roamtty.com/) 与 [mosh](https://mosh.org/)（弱网机制与产品表达启发，机制自研、未使用其代码）；[tsubasa / yamabiko](https://github.com/AFK-in-RL/tsubasa)（弱网单边机制启发：路径账本记分、丢包性质判据、判死统计、先建后断排空、载体试探判据、尺寸窗口诊断，机制自研重实现、未使用其代码）。

## 许可

GPL-3.0 — 见 [LICENSE](LICENSE)。完整源码即本仓库，独立开发与发布。
