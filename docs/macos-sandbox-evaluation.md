# macOS App Sandbox 评估（T602 / 审计 F-15）

> 背景：`macos/Runner/Release.entitlements` 目前是空 dict——未启用 App Sandbox、无任何
> entitlement；`DebugProfile.entitlements` 只有 `com.apple.security.cs.allow-jit`。
> 本文针对本应用的实际运行时行为评估启用 App Sandbox 的可行性、代价与前置条件。
> 结论先行：**现阶段不启用 App Sandbox**。核心的特权模型（setuid root 的 Go 核心
> 进程）与沙箱根本冲突，强行启用会直接打断 TUN 模式与核心拉起。文末给出启用前
> 必须先完成的前置改造清单。

## 1. 本应用在 macOS 上的实际运行时需求（代码实证）

| 需求 | 代码位置 | 说明 |
|---|---|---|
| 拉起独立核心进程 | `lib/clash/service.dart` `_startCoreDirectly()`：`Process.start(appPath.corePath, …)` | 核心是 App 包内与主程序同目录的独立可执行文件 `AngelaMihomoCore`（`lib/common/path.dart` `bundledCorePath`/`corePath`），由主进程 fork/exec 拉起，并通过本地 socket 通讯（`service.dart` 中 `ServerSocket.bind` 回环/Unix socket，`lib/common/external_control.dart` 同类）。 |
| 核心提权（TUN 前提） | `lib/common/system.dart` `authorizeCore()` 的 macOS 分支 | 用 `osascript -e 'do shell script "chown root:admin <core> && chmod u+s <core>" with administrator privileges'` 把核心二进制改成 **root 所有 + setuid**，再以 root 身份运行以便创建 utun 设备（核心配置 `tun.device: utun…`，见 `core/patch_test.go`）；同函数还用 `/usr/bin/xattr` 清除核心文件上的 `com.apple.quarantine` 属性。 |
| 数据目录 | `lib/common/path.dart` `AppPath` | 非便携模式下数据目录 = `getApplicationSupportDirectory()` 的返回值（path_provider）；配置、订阅 profile YAML、日志、控制 socket/port 文件（`dataDir` 下 `*.control.sock` 等）都落在这里。 |
| 网络服务端 socket | `lib/views/profiles/tv_qr_import_dialog.dart`：`HttpServer.bind(InternetAddress.anyIPv4, 9870)` | TV 二维码导入会在局域网地址上开 HTTP 服务；其余 socket 均为回环/Unix 域。核心本身还要监听 mixed-port 等代理端口（核心配置决定，含局域网档位）。 |
| 文件选择器 | `lib/common/picker.dart` | 打开/保存文件对话框（导入配置、导出备份等），访问用户在对话框中选定的任意路径。 |
| URL scheme | `macos/Runner/Info.plist` `CFBundleURLTypes` | 注册 `clash`/`clashmeta`/`flclash`/`angelamihomo` 四个 scheme 的 `install-config` 深链。 |
| 分发形态 | `macos/packaging/dmg/make_config.yaml`、`distribute_options.yaml` | DMG 直接分发（拖入 /Applications），非 Mac App Store。 |

## 2. 启用 App Sandbox 后逐项影响

需要申请的 entitlement 本身大多可得：`com.apple.security.network.client`、
`com.apple.security.network.server`（覆盖代理监听与 TV 导入的 9870 服务）、
`com.apple.security.files.user-selected.read-write`（覆盖文件选择器）、
app-scope security-scoped bookmarks（若要持久化用户选定路径）。URL scheme 注册
不受沙箱影响。数据目录在沙箱下会被 path_provider 重定向到容器内
（`~/Library/Containers/<bundle-id>/Data/Library/Application Support/…`），
需要做一次数据迁移与老路径兼容。

**真正的阻断项不在上面这些常规项，而在特权模型：**

1. **setuid 被沙箱明文禁止。** App Sandbox 下不允许进程以 setuid 方式提权，
   也不允许沙箱内应用把包内二进制 `chown root` + `chmod u+s` 后再执行。
   `authorizeCore()` 的整条 macOS 提权路径（osascript 管理员脚本 + setuid 核心）
   在沙箱内不可用，TUN 模式随之失效。
2. **子进程执行受限。** 沙箱应用拉起的辅助可执行文件必须同签名并继承沙箱，
   且无法获得沙箱外的文件/设备访问；核心需要创建 utun 设备、读写系统路由/DNS，
   这些都不在普通沙箱 entitlement 的覆盖范围内——utun 的正规做法是
   Network Extension（`NETransparentProxyProvider` / packet tunnel provider，
   需 `com.apple.developer.networking.networkextension` entitlement 与单独的
   system extension / app extension 架构），不是给现有核心加几个 entitlement
   能解决的。
3. **quarantine 属性清除、`Process.run('/usr/bin/xattr'…)`、调用 `osascript`
   执行管理员 shell 脚本** 等现有运维动作在沙箱内均被拒绝。
4. 核心与主进程之间的 Unix socket / 控制文件目前落在数据目录下，沙箱容器内
   尚可自洽，但若将来核心改为独立特权 helper（见下），跨进程文件共享还要再加
   app group 容器改造。

## 3. 签名与公证影响

- 当前为 DMG 直接分发：启用沙箱不改变公证（notarization）的必要性，但沙箱
  entitlement 必须与 hardened runtime 一起正确签名；包内核心二进制、framework
  都要纳入签名清单，任一嵌套代码签名/entitlement 不一致都会在公证或 Gatekeeper
  阶段被拒。
- 若走 Network Extension 路线，还需向 Apple 申请受限 entitlement
  （network extension / system extension），审批周期与账号资质都是额外变量，
  且 system extension 的安装/授权流程会改变现有「下载 DMG 拖入即用」的开箱体验。

## 4. 「只加惰性 entitlement」是否值得先行

评估过只往 `Release.entitlements` 预填 `network.client`/`network.server` 等
在未启用沙箱时无实际效果的 entitlement：技术上惰性、无运行时风险，但它会让
审计者误读为「已有部分沙箱姿态」，与 F-12 刚清理掉的「声明无实效权限只增加
审计噪音」是同一类问题。**结论：不加。** entitlements 文件维持现状，等真正
启用沙箱时一次性按需配置。

## 5. 结论与前置改造清单（建议立项跟踪）

**结论：F-15 定性为「已知且接受的现状，暂缓」**——macOS 版无沙箱隔离，数据
目录保护依赖 macOS 文件权限与应用自身的数据加密（config.json 敏感字段
AES-256-GCM，见 DATA-FLOW §1）。在下列前置改造完成前，启用 App Sandbox
会破坏 TUN 与核心拉起两项核心功能，不可强行开启：

1. **核心特权模型重构**：把「setuid 核心二进制」改为签名特权 helper
   （SMAppService / 特权守护进程）或 Network Extension（packet tunnel
   provider），核心的 utun/路由/DNS 操作收进该组件，主进程与核心改走
   XPC/本地 IPC。这是工作量与风险最大的一项，也是其余各项的前提。
2. **数据目录容器化迁移**：数据目录迁入沙箱容器（或 app group 容器，
   若 helper 需共享），含老版本数据的一次性迁移与回退策略。
3. **持久化文件访问改 bookmarks**：文件选择器路径改用 security-scoped
   bookmarks 持久化（若有此需求），临时访问保留 user-selected entitlement。
4. **签名/公证流水线更新**：嵌套代码（核心/helper/extension）逐一签名、
   entitlement 对齐，公证回归全流程验证。
5. 完成 1–4 后再启用 `com.apple.security.app-sandbox` 并按 §2 清单配置
   network.client / network.server / user-selected 等 entitlement，做全功能
   回归（TUN、系统代理、TV 导入、深链、文件导入导出、自动更新）。

在前置改造立项前，本文档即为 F-15 的处置记录；后续若 macOS 分发渠道变化
（如上架 Mac App Store，沙箱为强制要求），按上表顺序推进。
