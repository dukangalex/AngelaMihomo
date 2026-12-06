<!--
  发布说明模板：每版必填，不许留空。
  模板里的占位符必须在打 tag 之前逐项换成本版文案；
  构建流水线会检查成稿与频道公告稿，残留任何占位符都会直接失败，
  防止旧版文案再次随新版发出（chain.28 发布说明带旧文的教训）。
  下载链接中的版本号记号由流水线自动替换，不要改动。
  图片资产规矩：截图等图片入库前一律剥除 EXIF（设备型号、拍摄
  时间、定位等一概不随仓公开），发布前复核 snapshots/ 全量为零
  EXIF（T244）。
  数据流门槛：DATA-FLOW.md 必须已按本版的行为变更同步更新并逐项
  核对与代码实情一致，未更新不得发布（T245）；隐私声明文案与实现
  不符按缺陷处理（见 PRIVACY-GUIDELINES.md 发版门槛）。
-->

# AngelaMihomo 正式版本发布

### 方块拼块首页定版：全 App 半透明，设计逻辑统一

chain.32 正式版把首页换成方块拼块版面：模块以拼块咬合排布，全 App 表面统一半透明瓷面；颜色、状态色与强调色收归单一主题来源，开关与动态数值全部跟随当前星座主题。工具箱 13 个工具改成小模块网格一屏装下；每个页面在任何位置起手都能横划切页或返回；点首页当前节点行直接打开当前出口的 IP 详情。内核仍为 Mihomo 1.19.34，Android、Windows、macOS 与 Linux 四平台同版发布。

> 仍在 chain.25 或更早版本的用户请注意 chain.26 的一次性迁移：应用标识已改为 app.angelamihomo，升级前请先在旧版导出配置、装新版后导入。详见 chain.26 发布说明。

### 本版亮点

- **方块拼块首页**：首页版面定版为方块拼块风，模块间距、透明度、字号、字体颜色与自定义背景均可在「版面设置」里调整，即时生效并保存，每项可恢复默认。
- **全 App 半透明**：不止首页，各页卡片、分组、列表与浮层统一走同一套半透明表面；弹窗式次页另设更高不透明度的专档，底边停在底栏预留线之上，背景文字不再透字干扰。
- **设计逻辑统一**：全 App 的颜色、状态色、强调色只有一个来源；开关、动态数值、选中态与徽标全部由主题令牌派生，切换星座主题时全 App 联动变色。
- **工具箱网格**：13 个工具（网速测试、路由追踪、IP 全能查、MRS 速查、DNS 查询、NAT 检测、本地 Ping、iPerf3 工具、Age 加解密、流量统计、INFO、FCM、在线面板）改成两列小卡网格，一屏装下不滚动，仍可拖拽排序。
- **全页滑动**：每个页面、任何位置起手都能横划切页；次级页面同样支持整页宽滑返回（带未保存确认的编辑页除外，仍按其确认流程退出）。
- **当前节点点开 IP 详情**：点首页当前节点行主体打开「更多 IP 信息」，对象就是当前出口 IP（欺诈值、机房或住宅、黑名单、代理类型、国家/地区、省市、归属/ASN、运营商），与工具箱 IP 全能查同源同形态；右侧圆钮仍是测速，测速中有旋转动效。
- **自定义背景修复**：此前首次选图后无法再换图的问题已修复，现在每次选图即时生效，清除后恢复默认。
- **水印定版**：左下角水印改为图上字下，守护者线稿墨迹放大到屏宽四分之一，且不再带底影。
- **四语补译齐全**：日语、韩语、俄语、波斯语共补译 757 条长文案，七种语言不再有英文回落与缺译漏出。
- **包体整理**：随 Root 模式取消，libcoreexec 核心执行文件资产及其构建、打包链一并退役（内核 libmeta 不受影响），Android 安装包随之变小。
- **表面可读性重定标**：全 App 半透明表面的内容档与弹窗档按台架像素采样实测一次重定标，弹窗不再透出底下内容、页面卡片按钮与文字对比度达标（正文对比度不低于 4.5）。
- **桌面端首页排版优化**：订阅卡在无流量信息时不再大面积空白撑高，桌面宽窗下各模块排布均衡。
- **Apple 式收口**：三级墨只用于占位与未激活信息，要读的信息一律走次级墨；当前订阅卡升厚档；系统高对比等无障碍设置联动生效。
- **Windows 安装器修复**：覆盖安装与卸载时先退出主程序、再可靠停掉 Helper 服务并等其进程退出，旧版服务文件被锁导致安装失败（错误 5）的问题已修。
- **内核**：Mihomo 1.19.34。

### 关于 Root 运行模式

Root 运行模式因条件不成熟，本版起取消。默认 VPN 模式不受影响，照常使用。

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
