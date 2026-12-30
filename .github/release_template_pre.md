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

**GeoIP 自愈修到根因：旧数据文件不再遮蔽新数据，启动也不再误删——这是本 PRE 版的头号修复。**

本版为 v1.20.4-chain.36-pre1，PRE 预发布版，不计入正式版序列；当前正式版仍为 v1.20.3-chain.36。预发布版包含最新修复，也可能有未充分验证之处，遇到问题请提交 issue [[反馈]](https://github.com/dukangalex/AngelaMihomo/issues/new?template=bug_report.yml)。内核仍为 Mihomo v1.19.36（chain.36）。

<div align="left">

### 📣 发布频道

版本发布与更新通知见 Telegram 频道：https://t.me/AngelaNexus

---
</div>

### 修复

- **GeoIP 自愈** 修复旧版 Country.mmdb 遮蔽新数据的根因，启动清理不再误删正在使用的 GeoIP 数据，地理判定恢复以最新数据为准。
- **DNS 直连回退** 直连解析失败时回退路径更稳，减少解析无结果导致的连接异常。
- **DNS v6 经出口** 名字服务器优先走 IPv4，IPv6 名字服务器经 Tailscale 出口不可达时快速回落并退避重试，不再每查必拨、日志刷屏；双栈不变，IPv6 名字服务器不移除。
- **Auto 空组** 自动选择组为空时不再产生异常选择，界面与连接状态保持一致。
- **图标竞态** 修复图标加载竞态，图标不再偶发错位或空白。
- **规则引擎抖动** 修复 Rust 规则判定抖动，判定结果更稳定。

### 改进

- **启动卡透明度** 首页启动卡透明度与版面透明度统一调节，每一页观感一致。
- **内存日志** 核心内存占用写入日志，排查占用问题有据可查。
- **主题** 深色十二星座，无浅色变体，与正式版一致。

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
