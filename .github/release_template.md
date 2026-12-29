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

本版为 v1.20.2-chain.36：在 v1.20.1-chain.36 基础上换上十二星座水彩水印、修复桌面排版，并让每页模块透出水印、由版面透明度滑杆统一调节。内核仍为 Mihomo v1.19.36。

⚠️ **行为变更**：代理页取消标签样式、只留列表，手机与桌面统一，旧配置的标签样式自动迁移为列表；Tailscale 默认关、每次启动保持关，须手动开启才启用；主题只保留深色版，已选浅色自动迁到对应星座深色；「放行直连 QUIC」开关默认开，国外 QUIC 流量可直连，关掉后恢复拦截。

🔴 **不支持的链式组合**：Cloudflare 自建类前置 + WireGuard/IPv6 落地不支持——Cloudflare 自建类入口不转发 UDP，握手过不去，链式页以红字明示「不支持」并停止自动重试；请换机场/原生 UDP 入口作前置，或让 Cloudflare 前置配 TCP 落地。

### 变更

- **代理页** 取消标签样式，只留列表，手机与桌面统一；旧配置的标签样式自动迁移为列表，排序、布局、卡片大小与图标样式保留。
- **链式** Cloudflare 自建类前置 + WireGuard/IPv6 落地明示不支持，链式页红字提示并停止自动重试；换机场/原生 UDP 入口，或 Cloudflare 前置配 TCP 落地。
- **Tailscale** 默认关、每次启动强制关，配置与密钥保留，手动开启才启用。
- **主题** 只保留深色十二星座，不再有浅色变体，已选浅色自动迁对应星座深色。
- **QUIC** 新增「放行直连 QUIC」开关，默认开；局域网与私有地址的 QUIC 不拦截。

### 新功能

- **出口体检** 点按才跑：查 IPv6 泄漏、出口一致性与 DNS 泄漏，判定在本机完成；外发只连 Cloudflare 与 ip.sb 的 trace 端点，逐项明示。

- **Tailscale 组网** 不用另装应用，浏览器登录或粘贴 Auth Key 即可加入自己的设备网络、选出口节点；设备名与分流规则自动生成，密钥只存本机、不进订阅导出。
- **Tailscale 指引** 每项设置点 ⓘ 直达指引对应章节，出口授权写法可复制并自动填本设备名；出口是否真生效以授权、探针与流量实据判定，未生效明示并回落代理分流。
- **Rust 规则匹配** Android、Windows、macOS、Linux 与 lite 包一致，规则首命中判定默认由 Rust 引擎承担；每次应用配置先与原引擎差分探针，零不一致才启用，不一致整集回退并在日志明示原因。
- **首页** 启动卡三排一屏全显：首排左侧连接状态与时长（时间在状态下方），启动键放大位于状态文字右侧，未启用白色、启用本色、严重弱网闪烁，与托盘图标三态一致；出站模式、虚拟网卡与系统代理各就其位，多语言标签完整显示；六卡 3 列 2 行。
- **启动标与格子图标** 首页启动卡标志为无外圆框的四方块；顶栏快捷入口为 2×2 格子图标。
- **添加规则** 类别行、子类型、说明、内容、目标、标志与确认一页全显，一页内完成添加。
- **桌面** 手机式底栏、内容全宽，模块无边框悬浮、靠明度分层；各平台排版按屏幕自适应重排，文字不裁不藏。
- **健康度** 节点历史健康分、可用率与中位延迟只存本机，可按健康度排序。
- **本地转换** 单节点链接、订阅、YAML 片段、sing-box 节点数组、base64 包裹与 WireGuard `.conf` 文件同一入口转换，含 ss2022 节点；订阅里的信息节点只作信息展示，不进代理组。

### 改进

- **水彩水印** 深色十二星座水彩水印以右上大图呈现，每一页都有，包括子页与孙页，模块之下透出。
- **模块透明度** 每页模块面透出水印，版面透明度滑杆统一调节、真生效，默认档与最厚档肉眼可辨。
- **桌面排版** 修复桌面首页排版，内容按窗口自适应填满，不再错位留白。
- **模块观感** 模块面饱满厚实、色调均匀，每页不再漏光；卡面与背景去掉局部光斑，靠明度阶与镜面顶边悬浮，无阴影无边框。
- **首页边距** 一条内容线贯穿全页，卡间与内距节奏统一，一屏全显不变。
- **解锁检测** Bilibili 与其它服务同一计时口径（并行墙钟），延迟数字可比。

- **配置页排版** 非当前卡等高三行：标题与到期、用量条、流量与更新时间左对齐一列；当前卡保留用量环与同步/编辑快捷键并收瘦。一屏多看约两张，信息不减。
- **全 App 排版** Apple 式分类卡统一：增强工具分连接与流量、后台与保活、引擎与性能、系统与通知四类；圆角、边距、字阶与间距共享层统一，长名长语言全显不裁。
- **存储** 规则集改全档案共享仓，装机自动迁移存量副本并清理过期世代；图标、站点图标、事件日志与 provider 设上限自动清。能力不减，占用大幅下降。

- **GEO 数据** 每日同步，经自有数据仓签名分发，资源页显示世代与校验状态。
- **日志脱敏** 导出与复制日志时节点名、组名、订阅名与凭据一律遮蔽。
- **内存** 减少常驻占用：地理数据改为按需读取、规则集流式校验、空闲时回收；具体幅度以各设备实测为准，本说明不作量化宣称。
- **分组默认值** 地区组自动优选不带链式，策略组默认代理，配置链式时默认代理为链式落地；不覆盖手动选择。
- **轨迹** 连接、日志、链路三页签，链路页实时记录真实路径。

### 修复

- **存储构成** 点按立即打开、全量核计与系统口径对平；清理真删并报释放量，不再重叠闪烁、退不出去。
- **直连规则修正** 只改真会直连的国外流量，判据看内容来源不看策略名称；国外策略组里的直连选择权不改；计数止于首个终局 MATCH，提示改「已将 N 条直连规则改走代理，中国流量仍直连」。
- **空白紫屏** 修复根因：导航栈不变量守卫，首页被误弹自动恢复；返回操作三查防弹空；转场看护盲区补齐，手势冻结结算；界面错误落日志、出可见可恢复错误面。
- **规则与 GEO** Rust GEOIP 选源与原引擎对齐，不再整集回退；geo 数据原子写、失效自动重下。
- **Tailscale** 出口回落审查收紧，未生效明示回落代理分流；核心重启后状态恢复。
- **隐私** 取消中继明文缓存、清理旧明文键，备份临时文件改私有目录。

- **版面设置** 修复改版面设置后整页空白：布局值消毒、背景名与抽屉高度兜底、拖拽取消回稳。
- **直连规则修正** 每个档案保存、更新、导入时都一致计数并提示「已将 N 条直连规则改走代理，中国流量仍直连」，不再有的档案有提示、有的没有；规则本身运行时一致修正，非中国流量必须走代理。

- **首页** 今日流量随使用实时刷新，不再停留在打开应用那一刻的数值，跨午夜自动滚动。
- **订阅** 信息节点（流量、到期等公告行）不再混入代理组；导入失败提示改为一句话说明原因，详情可展开。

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
