<!--
  发布说明模板：每版必填，不许留空。本文件是发布说明的唯一正本
  模板（T593 定版标准，T606 并入本仓）：GitHub Release 正文按此
  起草，频道公告稿 release_highlights.txt 是其投递版。

  占位与强制：正文中的 TODO_FILL_ 占位符必须在打 tag 之前逐项
  换成本版文案；构建流水线会检查成稿与频道公告稿，残留任何
  TODO_FILL_ 直接失败（chain.28 发布说明带旧文的教训）。下载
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

本版调整首页布局与常用操作入口，内核升级至 Mihomo v1.19.35，并修复审计发现的分流、凭据存储与状态反馈问题。

### 新功能

- **代理组** 新增组测速按钮，可对一个代理组内的节点统一测速并逐个刷新延迟。

### 改进

- **内核** 内核升级至 Mihomo v1.19.35。
- **DNS** 本地转换与配置生成的 DNS 改为 IPv4/IPv6 双栈，并与 Mihomo v1.19.35 的配置口径对齐。
- **首页** 电源按钮加大并带状态动效；运行模式可直接点选规则、全局或直连，选中项随主题色显示。
- **首页** 手机与桌面端首页改为等大区块布局，并随平台与屏幕尺寸自适应排列。
- **订阅** 首页订阅卡片集中显示订阅状态，到期信息只显示日期。
- **设置** 设置弹窗改为近乎全屏，内容更易查看与操作。
- **同步** 同步过程显示动画反馈，动画与实际同步动作对应。
- **主题** 主题选择改为星座符号按钮呈现。
- **订阅与节点** 订阅名与节点名完整显示，不再以省略号截断。
- **界面文案** 模式与节点操作失败的提示补齐七种语言。
- **无障碍** 分段控件的无障碍标识、点按区域与长语言文本适配得到改进，系统开启减少动态效果时更多动画会随之减弱。
- **首页** 减少不必要的整块刷新。

### 修复

- **代理规则** 修复子规则集、嵌套复合规则与同名规则集引用等特定写法下，流量可能绕过既定直连与代理分流的问题。
- **节点库** 节点凭据不再以明文存入节点库与备份。
- **配置** 修复 snell 节点的 userkey 组合不合法时整份配置无法加载的问题。
- **IP 风险查询** 修复特定时序下查询请求可能直连的问题。
- **同步** 修复全部同步未实际执行时仍报告成功的问题；同步结果会明确反馈，不再静默。
- **代理组测速** 修复组测速在边缘情况下无结果也无提示的问题。
- **应用内更新** 修复 Android 应用内更新下载后无法调起安装的问题。

> 仍在 chain.25 或更早版本的用户请注意 chain.26 的一次性迁移：应用标识已改为 app.angelamihomo，升级前请先在旧版导出配置、装新版后导入。详见 chain.26 发布说明。

### 签名说明 / Signing

- Windows 安装包暂未签名，安装时 Windows SmartScreen 会提示，请点击"更多信息" → "仍要运行"。
  (Windows installer is currently unsigned. Click "More info" → "Run anyway" on SmartScreen.)
- 每个安装包都在本页附有 SHA-256 校验值，请核对后安装。

内核：Mihomo v1.19.35。完整资产见本页 Assets 列表。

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
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Android.svg" alt="Android" width="28"/> | Android 8.0+<br>*(Compatible with Android TV)* |<a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-android-arm64-v8a.apk"><img src="https://img.shields.io/badge/APK-ARMv8-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-android-x86_64.apk"><img src="https://img.shields.io/badge/APK-x64-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-android-armeabi-v7a.apk"><img src="https://img.shields.io/badge/APK-ARMv7-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-android-universal.apk"><img src="https://img.shields.io/badge/APK-Universal-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a> |
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Windows.svg" alt="Windows" width="28"/> | Windows 8.1+<br>*(Compatible for Older CPU)* | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-amd64-setup.exe"><img src="https://img.shields.io/badge/Setup-x64-0078D7?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-arm64-setup.exe"><img src="https://img.shields.io/badge/Setup-ARM64-0078D7?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-amd64-compatible-setup.exe"><img src="https://img.shields.io/badge/Setup-Compatible%20x64-555555?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-amd64-compatible-portable.zip"><img src="https://img.shields.io/badge/Portable-Compatible%20x64-555555?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> |
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Linux.svg" alt="Linux" width="28"/> | Linux Kernel 5.4+<br>*(Compatible for Older CPU)* | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64.AppImage"><img src="https://img.shields.io/badge/AppImage-x64-f84e29?logo=linux&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64.deb"><img src="https://img.shields.io/badge/DEB-x64-A81D33?logo=debian&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64.rpm"><img src="https://img.shields.io/badge/RPM-x64-A81D33?logo=redhat&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-arm64.deb"><img src="https://img.shields.io/badge/DEB-ARM64-A81D33?logo=debian&logoColor=white&style=flat-square&labelColor=222222"> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64-compatible.deb"><img src="https://img.shields.io/badge/DEB-Compatible%20x64-555555?logo=debian&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64-compatible.rpm"><img src="https://img.shields.io/badge/RPM-Compatible%20x64-555555?logo=redhat&logoColor=white&style=flat-square&labelColor=222222"></a> |
---
</div>

### 🐛 Feedback / 问题反馈

> **Note / 提示：**
> Detailed and well-structured issues will be prioritized(logs / reproduction steps)<br>
> 书写认真、信息完整（包含必要的复现步骤和日志）的 issues 会被优先处理和对待

**Bug Report / 提交故障**: [Click Here / 点击这里](https://github.com/dukangalex/AngelaMihomo/issues/new?template=bug_report.yml)
**Feature Request / 需求建议**: [Click Here / 点击这里](https://github.com/dukangalex/AngelaMihomo/issues/new?template=feature_request.yml)

<br>
