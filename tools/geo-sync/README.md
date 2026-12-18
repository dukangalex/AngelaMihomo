# GEO 内置资源日更方案

目标：GEO 内置资源更新频率跟上官方。官方 MetaCubeX 每日构建
（域名类日更、IP 类内容周更），自有仓须在 24 小时内同步并签名
发布，App 每日解析最新 dated Release 并刷新全部 GEO 通道。

## 通道与世代

自有仓 `dukangalex/angelamihomo-geo` 按日发布成对世代：

| Release | 内容 |
|---|---|
| `geo-data-YYYY.MM.DD` | geoip.dat、geosite.dat、geoip.metadb、ASN.mmdb、managed.js 引用的 50 条 .mrs、managed.js |
| `core-bundle-YYYY.MM.DD` | BundleMRS.7z（官方原件）、zash.zip |

两包均带 `sha256sums.txt` + Ed25519 分离签名
`sha256sums.txt.sig`。App 以内置公钥验签后才信任清单摘要；
解析最新 Release 只发现 tag，签名校验不弱化、无例外
fail-closed（内核下载、托管脚本、完整性检查同纪律）。

旧月度世代（`geo-data-2026.12`、`core-bundle-2026.12`）保留
为 App 内置回落钉版：首次启动离线或解析失败时用钉版，
解析成功后一切运行时消费者切到最新世代。

## 仓侧同步（sync_geo_data.py）

- 官方源只认 MetaCubeX/meta-rules-dat `latest` 滚动 Release：
  BundleMRS.7z、geoip.dat、geosite.dat、geoip.metadb 逐一与
  官方 `.sha256sum` 旁车核对。
- 50 条 .mrs 从官方 BundleMRS.7z 按 managed.js 的
  `path-in-bundle` 清单提取（脚本解析 managed.js 生成清单，
  与脚本引用永不漂移；GitHub 资产名剥 `!` 的形态以
  managed.js URL 为准，如 `geosite-category-ai-.cn.mrs`）。
- ASN.mmdb 为 DB-IP ASN Lite（CC BY 4.0，月更）：有新版时
  `--asn-file/--asn-url` 传入，否则沿用上一世代字节并在
  发布说明中明示。
- managed.js 取 App 仓 main，项目 GEO URL 改写到新世代 tag
  后入包。
- zash.zip 沿用上一 core-bundle 世代（`--zash-url` 可换新版）。
- 签名前校验私钥公钥半与 App 内置公钥一致，不一致拒绝签名；
  `--publish` 无签名钥匙直接拒绝。
- 官方载荷与上一世代全同则不发布（不造空世代），`--force` 例外。
- 默认 dry-run：只落盘 staging 并打印发布命令，不碰任何账号。

## CI 落地（等电脑窗口，账号写操作）

以下动作须在用户本人已登录环境执行，本方案只备好文件：

1. 把 `sync_geo_data.py` 放入 geo 仓根目录。
2. 把 `geo-repo-workflow.yml` 放入 geo 仓
   `.github/workflows/geo-daily-sync.yml`（每日 03:17 UTC，
   官方构建窗口之后；`workflow_dispatch` 可手动触发）。
3. 在 geo 仓 Secrets 添加 `ANGELA_DATA_SIGNING_KEY_B64`
   （数据签名种子 base64）。私钥不进仓、不进聊天、不进日志。
4. 手动触发一次 workflow，核对两包世代、签名与资产数；
   App 资源页应显示新世代 tag 与上次检查时间。

在 CI 落地前，可在已登录 `gh` 的环境手动跑
`python3 sync_geo_data.py --publish` 完成当日同步。

## App 侧行为

- 每日任务（`dataAutoUpdate` 开关、失败退避不变）先解析
  最新 `geo-data-*` / `core-bundle-*` 世代，再依次刷新：
  城市库、托管脚本（新世代 base）、内核 GEO
  （GeoSite/MMDB/ASN，存储的项目默认 GeoXUrl 先改写到新
  tag 并重应用配置，自定义源永不改写）、签名规则包
  （BundleMRS 新世代则重应用配置使种子规则集即时生效）、
  完整性检查（规则文件按 bundle 世代清单核对，不拿新
  geo 世代误删种子字节）。
- 托管脚本有效内容中的项目 GEO URL 按已解析 tag 改写
  （50 条 .mrs + geox-url）；用户自定义脚本不改写。
- 间隔统一 24 小时：App 每日任务、`geo-update-interval`
  （managed.js、转换骨架、App 组装、内核缺省）全为 24，
  旧 168 全部消除。内核 ticker 仅独立二进制注册且幂等；
  嵌入式入口由 App 每日任务调度，不双重定时。
- 资源页年龄显示改数据版本 tag + 上次检查时间，不再用
  文件 mtime 冒充数据年龄。

## 全矩阵双包 checklist

发版前逐项核（双包 = Android 包 + 桌面包，同一世代口径）：

- [ ] 静态钉版全仓无 `geo-data-2026.11` 残留（测试夹具除外须注明）
- [ ] `geo-update-interval` 全仓只有 24（脚本/骨架/组装/内核/夹具）
- [ ] 每日任务五通道齐全：城市库、托管脚本、内核 GEO、
      规则包、完整性；失败进退避且结果有记录
- [ ] 自定义 GeoXUrl / 自定义脚本 / 自定义城市源不被改写，
      未签名标注仍在；项目 dated URL 不误标自定义
- [ ] 签名 fail-closed：无清单、无签名、坏签名、摘要不符
      四种情况均不安装（内核、脚本、城市库、规则包）
- [ ] 资源页五行显示版本 + 上次检查，无 mtime 年龄
- [ ] Android 包真机：导入订阅可用、每日任务首跑后资源页
      世代前进、规则集与 GeoSite/MMDB/ASN 同步结果真实
- [ ] 桌面包（Windows/Linux/macOS 至少一台实测）：同上，
      且 TUN/直连/链式回归不倒退
- [ ] 全矩阵构建产物名与版本逐个核对，试用包先行
- [ ] geo 仓当日世代已发布且签名可验（App 侧实拉一次）
