<!--
  预览版发布说明模板：每版必填，不许留空。
  占位符必须在打预览 tag 之前逐项换成本版文案；构建流水线会
  检查成稿，残留占位符直接失败（chain.28 旧文随新版发出的
  教训）。下载链接中的版本号记号由流水线自动替换，不要改动。
  本注释块由流水线在成稿时剥除，不会出现在发布正文里。
  写作规矩与正式版模板相同（T593 定版，T606 并入）：固定分组
  （变更、新功能、改进、修复、性能）、用户视角一句一条、不写
  内部代号与实现细节、行为变更单独 ⚠️ 段置前、禁用营销词。
-->

# AngelaMihomo vVERSION 预发布版 / PRE

**移动端首页去掉主题卡，订阅卡做大（桌面端不变）：节点选择与当前节点各占两行，速率字号再放大——主题入口收进右上角九宫格菜单，功能不丢。**

本版为 v1.20.4-chain.36-pre2，PRE 预发布版，不计入正式版序列；当前正式版仍为 v1.20.3-chain.36。预发布版包含最新修复，也可能有未充分验证之处，遇到问题请提交 issue [[反馈]](https://github.com/dukangalex/AngelaMihomo/issues/new?template=bug_report.yml)。内核仍为 Mihomo v1.19.36（chain.36）。

<div align="left">

### 📣 发布频道

版本发布与更新通知见 Telegram 频道：https://t.me/AngelaNexus

---
</div>

### 改进

- **移动端首页去主题卡** 移动端首页不再常驻主题卡，整页更干净；腾出的高度全部给订阅卡。
- **主题入口** 收进右上角九宫格菜单，菜单项显示「主题 · 当前星座」，点开进十二星座选择，换主题照旧。
- **移动端订阅卡做大** 节点选择两行：标题行加当前组名与出口位置行；当前节点两行：标题加延迟、节点名行。行距拉开，长名字不再挤在一行里。
- **速率放大** 移动端订阅卡上下行速率字号再放大。
- **主题** 深色十二星座，无浅色变体，与正式版一致。

### 修复

- 含 pre1 全部修复：GeoIP 自愈根因、DNS 直连回退与 DNS v6 经 Tailscale 出口快速回落退避、Auto 空组、图标竞态、Rust 规则判定抖动；启动卡透明度与版面统一调节、核心内存占用写入日志。
- **隐私修正** Tailscale 指引里的设备名示例改通用占位名，不显示真实设备名。
- **转换全覆盖** 补齐 SSR、SOCKS5、Hysteria 分享链接和 sing-box 的 socks/http/shadowtls/hysteria/naive/ssh 出站解析；转换说明列出的每种输入与协议都经夹具实测。
- **无路由爆发修复** unreachable（无路由）时不再在单条连接内重试 10 次刷屏；日志标明死在哪一链跳、目标是 v4 还是 v6，同类警告 60 秒聚合计数，连接本身不改道。

### 签名说明 / Signing

- Windows 安装包暂未签名，安装时 Windows SmartScreen 会提示，请点击"更多信息" → "仍要运行"。
  (Windows installer is currently unsigned. Click "More info" → "Run anyway" on SmartScreen.)
- macOS 安装包未公证，首次打开如被拦截，请在系统设置中允许打开。
- 每个安装包都在本页附有 SHA-256 校验值，请核对后安装。
- 仅通过 GitHub 分发，未上架任何应用商店。

内核：Mihomo v1.19.36。完整资产共 20 件（18 个安装包，含 Android lite 精简版 1 件，另加 sha256sums.txt 校验清单与其签名），见本页 Assets 列表。

### ⬇️ Download / 下载链接

**Note: For desktop CPUs from 2012 or earlier, please download the Compatible version**
<br>**注意：桌面端2012年同期及之前的CPU，需要使用Compatible兼容版本**

**常用设备平台，android-arm64-v8a, windows-amd64, macos-arm64**

---

<div align="left">

| **OS/ 系统** | **Requirements / 版本要求** | **Direct Links / 点击直链下载** |
|:---:|:---|:---|
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Apple.svg" alt="macOS" width="28"/> | macOS 12.0+ | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-macos-arm64.dmg"><img src="https://img.shields.io/badge/DMG-Apple%20Silicon-000000?logo=apple&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-macos-amd64.dmg"><img src="https://img.shields.io/badge/DMG-Intel%20x64-00A9E0?logo=apple&logoColor=white&style=flat-square&labelColor=222222"></a> |
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Android.svg" alt="Android" width="28"/> | Android 8.0+<br>*(Compatible with Android TV)* |<a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-android-arm64-v8a.apk"><img src="https://img.shields.io/badge/APK-ARMv8-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-android-x86_64.apk"><img src="https://img.shields.io/badge/APK-x64-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-android-armeabi-v7a.apk"><img src="https://img.shields.io/badge/APK-ARMv7-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-android-universal.apk"><img src="https://img.shields.io/badge/APK-Universal-32AF6A?logo=android&logoColor=white&style=flat-square&labelColor=222222"></a> |
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Windows.svg" alt="Windows" width="28"/> | Windows 8.1+<br>*(Compatible for Older CPU)* | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-windows-amd64-setup.exe"><img src="https://img.shields.io/badge/Setup-x64-0078D7?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-windows-arm64-setup.exe"><img src="https://img.shields.io/badge/Setup-ARM64-0078D7?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-windows-amd64-compatible-setup.exe"><img src="https://img.shields.io/badge/Setup-Compatible%20x64-555555?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> |
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Linux.svg" alt="Linux" width="28"/> | Linux Kernel 5.4+<br>*(Compatible for Older CPU)* | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-linux-amd64.AppImage"><img src="https://img.shields.io/badge/AppImage-x64-f84e29?logo=linux&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-linux-amd64.deb"><img src="https://img.shields.io/badge/DEB-x64-A81D33?logo=debian&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-linux-arm64.deb"><img src="https://img.shields.io/badge/DEB-ARM64-A81D33?logo=debian&logoColor=white&style=flat-square&labelColor=222222"> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-BASE_VERSION-linux-amd64-compatible.deb"><img src="https://img.shields.io/badge/DEB-Compatible%20x64-555555?logo=debian&logoColor=white&style=flat-square&labelColor=222222"></a> |
---
</div>

### 🐛 Feedback / 问题反馈

> **Note / 提示：**
> Detailed and well-structured issues will be prioritized(logs / reproduction steps)<br>
> 书写认真、信息完整（包含必要的复现步骤和日志）的 issues 会被优先处理和对待

**Bug Report / 提交故障**: [Click Here / 点击这里](https://github.com/dukangalex/AngelaMihomo/issues/new?template=bug_report.yml)
**Feature Request / 需求建议**: [Click Here / 点击这里](https://github.com/dukangalex/AngelaMihomo/issues/new?template=feature_request.yml)

<br>
