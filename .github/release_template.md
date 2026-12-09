<!--
  发布说明模板：每版必填，不许留空。
  模板里的占位符必须在打 tag 之前逐项换成本版文案；
  构建流水线会检查成稿与频道公告稿，残留任何占位符都会直接失败，
  防止旧版文案再次随新版发出（chain.28 发布说明带旧文的教训）。
  下载链接中的版本号记号由流水线自动替换，不要改动。
  本注释块由流水线在成稿时剥除，不会出现在发布正文里。
  图片资产规矩：截图等图片入库前一律剥除 EXIF（设备型号、拍摄
  时间、定位等一概不随仓公开），发布前复核 snapshots/ 全量为零
  EXIF（T244）。
  数据流门槛：DATA-FLOW.md 必须已按本版的行为变更同步更新并逐项
  核对与代码实情一致，未更新不得发布（T245）；隐私声明文案与实现
  不符按缺陷处理（见 PRIVACY-GUIDELINES.md 发版门槛）。

  写作规矩（T548 定版，学同行成例 Mihomo / FlClash / Clash Verge
  Rev）：标题就是版本号，不喊口号；正文固定分组——⚠️ 行为变更、
  ✨ 新变化、🐞 修复、📦 其他，模板不变、空组整组删掉；条目从
  用户视角写，一句一个变化（在哪、变了什么、对你有什么不同），
  不写实现细节、内部代号、任务号与内部数字；每组精选不超过
  7 条，次要变化合并进「其他」一句带过；会打断用户的变更
  （取消功能、改默认值、升最低系统版本、数据迁移）必须单独写
  ⚠️ 段放在最前，不许埋进条目里；emoji 只许出现在分组标题，
  条目内不撒。频道公告稿 release_highlights.txt 是投递版：
  看点最多 5 条＋行为变更一行，全文以本页为准，频道不贴长文。
-->

# AngelaMihomo vVERSION

⚠️ **一处行为变更**：订阅转换移除了托管版云端转换（一键部署、令牌接入与内置云端转换程序），转换只在设备本地完成，订阅原文不离开设备。此前已部署到自己 Cloudflare 账号的实例不受影响，仍归本人管理，App 不再连接它。

> 仍在 chain.25 或更早版本的用户请注意 chain.26 的一次性迁移：应用标识已改为 app.angelamihomo，升级前请先在旧版导出配置、装新版后导入。详见 chain.26 发布说明。

### ✨ 新变化

- 首页、代理、配置、轨迹、设置五个主页，与配置的「独立节点」、轨迹的「日志」连成一条横向页面链，左右滑动逐站到达，点按导航仍可直达任意页；链外页面点按进入、横划返回上一页
- 订阅转换在生成配置前先预览节点数与代理组名单，确认后才生成；转换失败会按原因给出具体提示（链接失效、内容无法识别等），不再只显示「转换失败」
- 订阅转换可直接粘贴 YAML 片段、sing-box 节点数组与 base64 包裹的内容进行转换
- 十二套星座主题的配色区分加大、饱和度收敛为沉稳色调；首页数值与 VPN、系统代理开关的颜色随当前主题变化
- 配置页的「节点」更名为「独立节点」，与配置主页的节点区区分开
- 横划切页加了方向与行程判定，竖向滚动时带侧漂、短距离拖动不再误翻页

### 🐞 修复

- 双鱼座深色主题下主色与文字对比度不足，看不清，已修正

### 📦 其他

- 订阅转换提速：3000 节点整篇转换耗时由约 1796 ms 降至约 1123 ms（同机实测中位数）
- 内核 Mihomo 1.19.34，Android、Windows、macOS、Linux 四平台同版

### 签名说明 / Signing

- Windows 安装包暂未签名，安装时 Windows SmartScreen 会提示，请点击"更多信息" → "仍要运行"。
  (Windows installer is currently unsigned. Click "More info" → "Run anyway" on SmartScreen.)
- 每个安装包都在本页附有 SHA-256 校验值，请核对后安装。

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
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Windows.svg" alt="Windows" width="28"/> | Windows 8.1+<br>*(Compatible for Older CPU)* | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-amd64-setup.exe"><img src="https://img.shields.io/badge/Setup-x64-0078D7?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-arm64-setup.exe"><img src="https://img.shields.io/badge/Setup-ARM64-0078D7?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-windows-amd64-compatible-setup.exe"><img src="https://img.shields.io/badge/Setup-Compatible%20x64-555555?logo=windows&logoColor=white&style=flat-square&labelColor=222222"></a> |
| <img src="https://cdn.jsdelivr.net/gh/dukangalex/AngelaMihomo@main/assets/route_svg/Linux.svg" alt="Linux" width="28"/> | Linux Kernel 5.4+<br>*(Compatible for Older CPU)* | <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64.AppImage"><img src="https://img.shields.io/badge/AppImage-x64-f84e29?logo=linux&logoColor=white&style=flat-square&labelColor=222222"></a> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64.deb"><img src="https://img.shields.io/badge/DEB-x64-A81D33?logo=debian&logoColor=white&style=flat-square&labelColor=222222"></a><br><a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-arm64.deb"><img src="https://img.shields.io/badge/DEB-ARM64-A81D33?logo=debian&logoColor=white&style=flat-square&labelColor=222222"> <a href="https://github.com/dukangalex/AngelaMihomo/releases/download/vVERSION/AngelaMihomo-VERSION-linux-amd64-compatible.deb"><img src="https://img.shields.io/badge/DEB-Compatible%20x64-555555?logo=debian&logoColor=white&style=flat-square&labelColor=222222"></a> |
---
</div>

### 🐛 Feedback / 问题反馈

> **Note / 提示：**
> Detailed and well-structured issues will be prioritized(logs / reproduction steps)<br>
> 书写认真、信息完整（包含必要的复现步骤和日志）的 issues 会被优先处理和对待

**Bug Report / 提交故障**: [Click Here / 点击这里](https://github.com/dukangalex/AngelaMihomo/issues/new?template=bug_report.yml)
**Feature Request / 需求建议**: [Click Here / 点击这里](https://github.com/dukangalex/AngelaMihomo/issues/new?template=feature_request.yml)

<br>
