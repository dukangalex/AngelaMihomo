# 依赖刷新评估（T606 / 审计 F5-2、F5-7）

> 背景：全量审计第 6 批要求对两组被点名的依赖做「刷新评估」——
> 只评估、不在本批动工升级：Dart 侧 `webdav_client`，以及 vendored
> 内核 `core/Clash.Meta/go.mod` 里继承自上游 mihomo v1.19.34 的
> `golang.org/x/*` 与 protobuf 钉版。评估日期 2026-12-09，基线
> origin/main `811bba08`。版本与漏洞数据来源在文末逐项标注。
>
> 结论先行：**`webdav_client` 无可升（已是最新且上游停更），保持；**
> **Go x/* 与 protobuf 全部「随内核更新再升」（upgrade-with-kernel-update），
> 本批不单独动 vendored go.mod。** 理由不是「风险低」，而是这组钉版是
> 上游为 Go 1.20 兼容性刻意封顶的（见 §3），在本仓单独抬版等于
> 与上游内核分叉，且当前钉版的已知漏洞经符号级核对后可达面很窄。

## 1. webdav_client（F5-2）

| 项 | 值 |
|---|---|
| pubspec 约束 | `webdav_client: ^1.2.2`（`pubspec.yaml:44`） |
| 锁定版本 | 1.2.2（`pubspec.lock:1624-1631`，sha256 与 pub.dev 官方归档一致） |
| pub.dev 最新 | **1.2.2**，发布于 2024-05-12——锁定版即最新版，无可升 |
| 上游活跃度 | 2024-05-12 后无新版，至今约 19 个月未发布；仓库 flymzero/webdav_client |

本仓用法面很窄：`lib/common/dav_client.dart`（260 行）只用
`newClient(...)`（:16）、`client.readDir(...)`（:68）、
`client.read(...)`（:183）三处 API，做 WebDAV 备份目录的列举与
读取。评估：

- **无升级动作可做**：`^1.2.2` 已解析到最新版；不存在「锁定落后于
  最新」的问题，F5-2 在当前 main 上以「已是最新」结案。
- **停更风险存在但可接受**：该库依赖 dio ^5.1.0 / xml ^6.2.2，
  与本仓其余依赖兼容；其攻击面是用户自填的 WebDAV 服务器
  （用户自己的备份通道），不处理第三方不可信输入的解析热路径。
- 若将来 dio 大版本（如 dio 6）与之冲突，或 pub.dev 出现继任库，
  迁移成本就是上述 3 个调用点，届时再评估替换（自写薄封装或换库），
  不需要现在预埋。
- **裁定：keep-with-reason**（已是最新；停更风险以窄用法面兜底）。

## 2. Go x/* 与 protobuf 钉版清单（F5-7，core/Clash.Meta/go.mod）

| 模块 | 本仓钉版 | 最新（2026-12-09，proxy.golang.org `@latest`） | 差距 |
|---|---|---|---|
| golang.org/x/crypto | v0.33.0 | v0.61.0（2026-12-09） | 落后 28 个小版本 |
| golang.org/x/net | v0.35.0 | v0.65.0（2026-12-09） | 落后 30 个小版本 |
| golang.org/x/sys | v0.30.0 | v0.51.0（2026-12-02） | 落后 21 个小版本 |
| golang.org/x/sync | v0.11.0 | v0.25.0（2026-10-15） | 落后 14 个小版本 |
| golang.org/x/text | v0.22.0（indirect） | v0.45.0（2026-12-09） | — |
| google.golang.org/protobuf | v1.34.2，且被 replace 到 `github.com/metacubex/protobuf-go v0.0.0-20260306035419-7ceee0674686` | v1.36.12（2026-08-10） | replace 为上游 fork，非官方版号可比 |

同一组钉版在 app 侧 `core/go.mod` 里以相同版本出现（x/crypto
v0.33.0、x/net v0.35.0、x/sys v0.30.0、protobuf v1.34.2），因为
app 核心模块依赖 vendored 内核模块，两处同源。

### 已知漏洞信号（公开源，2026-12-09 查）

- **x/crypto v0.33.0**：Go 漏洞库中影响 `< v0.45.0` 的条目存在，
  如 GO-2025-4135（`x/crypto/ssh/agent` 畸形消息 panic / 越界读，
  pkg.go.dev/vuln/GO-2025-4135）。但符号级核对：内核实际 import 的
  x/crypto 子包只有 argon2、blake2b、chacha20、chacha20poly1305、
  cryptobyte、hkdf、pbkdf2（`grep '"golang.org/x/crypto/' core/Clash.Meta`），
  **不含 ssh / ssh/agent / openpgp**——上述条目对本仓不可达。
  这正是 govulncheck 式「按符号可达性」判读与「按版本号」判读的
  区别：按版本号报警，按可达性基本清零。
- **x/net v0.35.0**：内核实际 import 的只有 `http2/hpack`、
  `publicsuffix`、`route` 三个子包。http2 线在 0.35 之后确有多批
  DoS 类修复（公开修复卡以 v0.60.0 为「最低安全版本」，含
  GO-2026-6603 等五项 HTTP/2 修复）；本仓 http2 的使用是
  hpack 编解码与代理协议的客户端/隧道侧，不是暴露在公网的
  HTTP/2 服务端，可达性显著低于公告场景，但**不为零**——这是
  本组钉版里唯一值得记名的残余风险，随内核更新消除（见 §3）。
- **x/sys、x/sync、x/text、protobuf**：未见与本仓用法相关的
  高危条目信号；protobuf 的 replace 到 metacubex fork 是上游为
  golang/protobuf#1704 做的处置，动它等于动上游补丁面。

### 「pre-2023 crypto 叶依赖」核对

审计点名的老叶依赖在当前 go.mod 中的实际形态是 metacubex 自有
fork：`github.com/metacubex/blake3 v0.1.0`、
`github.com/metacubex/chacha v0.1.5`、
`github.com/metacubex/hkdf v0.1.0`（indirect）、
`github.com/metacubex/edwards25519 v1.2.0`。它们版本号低是因为
fork 仓库自身的版本线（v0.1.x），不是 2023 年前的上游原版冻结；
其维护方与内核同为 MetaCubeX，上游每次发版都在重新审视这组
require。**裁定与 x/* 相同：随内核走，不单独换回上游原版**
（换回原版会与 sing 系列 fork 的 API 预期分叉）。

## 3. 关键约束：这组钉版是上游刻意封顶，不是疏忽

2026-12-09 直接查上游 `MetaCubeX/mihomo` Meta 分支 go.mod：

- 钉版与本仓**逐字相同**（x/crypto v0.33.0、x/net v0.35.0、
  x/sys v0.30.0、x/sync v0.11.0、protobuf v1.34.2 + 同一 replace）；
- 该 require 块上方有上游注释：`// lastest version compatible
  with golang1.20`，且模块 `go 1.20`——即 x/* 钉版是上游为
  保持 Go 1.20 工具链兼容刻意选的「最后兼容版」，上游主线至今
  （2026-12-09）仍未抬升。

由此得到本评估的核心权衡：

1. **在本仓单独抬 x/* = 内核分叉。** 新版 x/* 要求更高 go
   directive，连带抬 `go` 行、工具链与一批 indirect 依赖；
   此后每次吸收上游内核更新都要先解这组冲突，等于把「跟随
   上游」变成「维护一条依赖分叉线」。这与本仓 vendored 内核的
   既定纪律（内核只随上游版本整体更新、本仓补丁只走
   core/patch.go 等自有层）冲突。
2. **收益侧经可达性核对后很薄**（§2）：x/crypto 公告条目不可达；
   只有 x/net/http2 一项残余风险，且使用形态是客户端侧。
3. **正确的升级通道是整体内核更新**：等上游 mihomo 发新版
   （或上游抬 go directive）时随内核一并刷新，届时本表作为
   对照清单复核钉版是否已跟上。

## 4. 逐项裁定

| 依赖 | 裁定 | 理由（一句） |
|---|---|---|
| webdav_client 1.2.2 | **keep-with-reason** | 已是 pub.dev 最新；上游停更但用法面仅 3 个调用点，风险可接受 |
| golang.org/x/crypto v0.33.0 | **upgrade-with-kernel-update** | 公告漏洞子包（ssh/agent、openpgp）本仓未 import，不可达；单独抬版即分叉 |
| golang.org/x/net v0.35.0 | **upgrade-with-kernel-update** | http2 有残余风险（客户端形态），记名跟踪；随内核更新消除，不单独动 |
| golang.org/x/sys v0.30.0 | **upgrade-with-kernel-update** | 无相关高危信号；与 x/* 同组封顶 |
| golang.org/x/sync v0.11.0 | **upgrade-with-kernel-update** | 同上 |
| golang.org/x/text v0.22.0 | **upgrade-with-kernel-update** | indirect，随组走 |
| google.golang.org/protobuf v1.34.2（metacubex fork replace） | **upgrade-with-kernel-update** | replace 是上游补丁面的一部分，单独动等于动上游处置 |
| metacubex/blake3、chacha、hkdf、edwards25519 | **keep-with-reason** | fork 自身版本线，与内核同维护方；不换回上游原版 |

本批不执行任何升级。若后续要单独处理 x/net/http2 残余风险，
前置条件是先在内核更新评估里确认上游动向，并以 govulncheck
对实际构建产物跑一次符号级报告存档，再决定是否破例。

## 5. 数据来源（2026-12-09）

- pub.dev API `https://pub.dev/api/packages/webdav_client`
  （latest 1.2.2，published 2024-05-12；锁定 sha256 与归档一致）。
- Go module proxy `https://proxy.golang.org/<module>/@latest`
  （x/crypto v0.61.0、x/net v0.65.0、x/sys v0.51.0、x/sync
  v0.25.0、x/text v0.45.0、protobuf v1.36.12，均为 2026-12-09
  当日查询）。
- Go 漏洞库 pkg.go.dev/vuln/GO-2025-4135（x/crypto/ssh/agent，
  affected `< v0.45.0`）；x/net http2 修复卡（最低安全版本
  v0.60.0，GO-2026-6603 等）。
- 上游 go.mod：`https://raw.githubusercontent.com/MetaCubeX/mihomo/Meta/go.mod`
  （2026-12-09 抓取，钉版与「lastest version compatible with
  golang1.20」注释如 §3 所述）。
- 本仓代码：`pubspec.yaml:44`、`pubspec.lock:1624-1631`、
  `lib/common/dav_client.dart:16,68,183`、
  `core/Clash.Meta/go.mod`、`core/go.mod`（origin/main 811bba08）。
