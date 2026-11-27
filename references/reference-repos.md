# 参考仓库的实际做法

资料于 2026-11-27 通过 GitHub API 读取。星数、版本号会变，引用时以仓库当前状态为准。前四个侧重发布和 README，Kelivo 侧重来源声明。

## RikkaHub（rikkahub/rikkahub）

Android 大模型聊天客户端，Kotlin，AGPL-3.0，约 9.2k 星，主页 rikka-ai.com，默认分支 `master`。

**README**

- 居中图标 + 名字 + 一句话 + Discord 入口 + 三语切换（`README.md` 英文、`README_ZH_CN.md`、`README_ZH_TW.md`），下面一张海报。
- 第一节就是下载：官网（推荐）、Google Play。紧跟 `[!WARNING]` 提醒分支版本的隐私风险。
- 之后：赞助商表格、功能列表（16 条，每条一个表情符号）、开发（`[!IMPORTANT]` 不接受合并请求、技术栈带官方链接、`[!TIP]` 构建需要 `google-services.json`）、捐赠、Star History、许可证。

**版本与发布**

- tag 纯数字不带 `v`（`3.3.1`），另有 `nightly` tag 给每日构建。
- 发布频率高：2026-09 到 2026-11 发了约 15 个版本。
- 流程：改 `versionName` 并提交 `chore: bump version to 3.3.1` → 推 tag → `release.yml` 核对 tag 和 `versionName` 一致 → 构建 → 建草稿 Release 并上传 `rikkahub-<版本>-arm64-v8a.apk` 和 `mapping-<版本>.zip` → 同时上传 Google Play 草稿 → 维护者填说明后手动发布。
- 更新说明：风格 A，中文“更新内容:”+ 英文“Updates:”，单层列表，修复合并成一条。
- 没有 `CHANGELOG.md`，Release 页面就是更新历史。

**提交说明**：英文类型 + 中文描述，如 `fix(floating): 修复悬浮球变形阴影缓存无限增长导致的 OOM`、`perf(mediagen): generate / watch 默认轮询间隔由 15 秒改为 5 秒`。

**可借鉴**：下载优先的 README；tag 与版本号自动核对；CI 建草稿、人写说明再发布；面向普通用户的双语更新说明。

## Pi（earendil-works/pi）

AI 智能体工具集（统一模型接口、智能体循环、终端界面、编程助手命令行），TypeScript 多包仓库，MIT，约 12.4 万星。

**README**

- Logo + Discord 和 npm 两个徽章 + 一条贡献规则提示（新贡献者的 Issue 和合并请求默认自动关闭）+ 一句话 + 三段定位说明，段内链到各项文档。
- Getting started：macOS/Linux 安装脚本、Windows PowerShell、npm 三种安装方式，写明 Node.js 最低版本，再说怎么启动和登录。
- Packages 表格列出每个包和一句话说明；Permissions & Containerization 单独说明安全边界；Development 列命令并逐条注释；还有二进制构建、供应链加固、许可证。

**版本与发布**

- tag 带 `v`（`v1.6.1`），所有包统一版本号；`patch` 放修复和新增，`minor` 放破坏性改动，不发主版本。
- 每个包一个 `CHANGELOG.md`，新条目只写进 `[Unreleased]`，已发布版本段不改；贡献者不改更新日志，维护者统一写。
- 条目署名：内部 `([#123](.../issues/123))`，外部 `([#456](.../pull/456) by [@user](...))`。
- 发版前先本地构建发布包并从仓库外做冒烟测试（Node 版和 Bun 版各跑帮助、版本、模型列表、一次真实对话）。
- 发版脚本：改所有包版本号 → 更新日志 → 检查 → 提交 `Release vX.Y.Z` → 打 tag → 新增空 `[Unreleased]` 并提交 → 推送。tag 触发 CI 发布 npm 包、构建多平台二进制、更新 Nix 稳定分支。tag 推送后不重跑发版脚本。
- 更新说明：风格 B，直接取更新日志版本段，相对链接改成指向 tag 的完整链接（`scripts/release-notes.mjs`）。附件含各平台二进制、源码包和 `SHA256SUMS`。

**提交说明**：约定式提交，带范围和工单号，如 `fix(p3): ... (ERNDL-1144)`。

**可借鉴**：`[Unreleased]` 机制；破坏性改动带迁移方法；修复条目写清触发条件和报错原文；文档链接固定到 tag；发版前冒烟测试；校验文件。

## CLI-Anything（HKUDS/CLI-Anything）

把任意软件包装成智能体可调用命令行的工具和社区生态，Python，Apache-2.0，约 6.6 万星，主页 clianything.cc。

**README**

- 首屏信息量大：标题 + 热度徽章 + 标语 + 三条行动入口（CLI-Hub、看演示、成为贡献者）+ 两排徽章 + 多语言链接（中、日、德）+ 打字动图 + 示意图。
- 紧接 News：最近动态逐条列出，格式“日期 + 表情 + 加粗主题 + 一句话 + (#PR)”，更早的按时间段用 `<details>` 折叠。
- Quick Start 先用“目标 → 从哪开始”表格分流，再按智能体平台分别给安装步骤（可折叠）。
- 后段有局限性、路线图（复选框）、文档表格、Star History、BibTeX 引用、许可证。

**版本与发布**

- tag 带 `v`，处于 0.x，发布间隔约一到两个月（v0.2.0 2026-03-30、v0.3.0 2026-04-24、v0.4.0 2026-06-25），日常改动靠 README News 展示。
- 更新说明：风格 C，手写 Highlights（带数量：30 个新 CLI、17 个修复、4 项安全加固、42 位新贡献者）+ 自动生成的 What's Changed、New Contributors、Full Changelog。
- 子包 `cli-anything-hub` 单独发布到 PyPI。

**社区文件**：`CONTRIBUTING.md` 按贡献类型分节并写明提交规范；合并请求模板按改动类型列检查项；多个 Issue 表单（问题、功能、CLI 心愿单、贡献者报名）；`CODEOWNERS`、`SECURITY.md`、`CITATION.cff`。

**提交说明**：约定式提交带合并请求编号，如 `fix(cli-hub): reconfigure stdout/stderr to UTF-8 on GBK consoles (Chinese Windows crash) (#419)`。

**可借鉴**：News 折叠区；分流表格；Highlights + 自动列表的发布说明；完整的社区贡献流程。

## OpenPrice（bytedoger/awesome-OpenPrice）

AI 订阅价格聚合与比价网站，Next.js + Supabase，部署在 Cloudflare / Vercel，自定义许可证，约 1.2k 星，主页 openprice.cc。

**README**（全中文）

- 标题直接写清定位：“OpenPrice - AI 订阅价格聚合与卡网渠道比价平台”，下面三段介绍：做什么、收录什么、不做什么（不销售、不参与交易）。
- 一张产品截图。
- 快速访问按读者分组：买家入口、渠道商必看、开发者及其他。
- 社区徽章（Telegram、QQ、V2EX、NodeSeek）。
- “项目初衷与解决的痛点”分买家和卖家两方讲，再列核心特性。
- 技术栈、快速开始（编号步骤：克隆安装 → 环境配置 → 数据库初始化 → 运行）、贡献、免责声明、许可证（分“允许 / 未经书面授权不允许”列清）。
- 小标题中英并列：`## 核心特性 (Features)`。

**版本与发布**：没有 tag、没有 Release、没有更新日志；推送到主分支后自动部署。

**提交说明**：大量 `fix`、`Update`、`qq` 这类无信息提交，偶有约定式提交。

**可借鉴**：README 的读者分流、痛点叙述、免责声明和许可证写法。提交说明不要学。

## Kelivo（Chevey339/kelivo）

Flutter 写的大模型聊天客户端，覆盖手机和桌面，AGPL-3.0，约 4.8k 星，主页 kelivo.psycheas.top。GitHub 上标记为非 fork，是独立项目。

**来源声明的五种写法**

- **借鉴设计**：README 致谢段写 RikkaHub “whose beautiful and practical design inspired Kelivo's interface”，中文版“界面设计深受其优美而实用的设计启发”。
- **用了别人的代码或编译产物**：致谢段分别用 built on、draws on its design、power、provides 区分用法，并指向两个 `NOTICE` 文件。
- **拷进来改的库**：`dependencies/` 下 17 个库，各自保留原 `LICENSE`；`re_editor/SOURCE.md` 第一行写清来源仓库、版本、许可证，后面逐条写改了哪个函数、修了什么、哪些行为保持原样；`pubspec.yaml` 里每个本地覆盖依赖上方一行注释说明原因；`flutter_math_fork` 的 README 顶部保留 “⚠ fork” 说明。
- **打包的第三方二进制**：`ios/sandbox/NOTICE` 逐个组件写来源、固定版本、许可证、与 AGPL-3.0 的兼容关系、源码去哪拿，以及哪些文件是原样拷贝；`dependencies/termux/README.md` 说明为什么把压缩包放进仓库，并用校验文件核对每个库。
- **正常依赖**：致谢段最后一句指向 `pubspec.yaml`。

**作者自己的真 fork**：`Chevey339/ish-arm64` fork 自 `OpenMinis/ish-arm64`（再上游是 `ish-app/ish`）。README 开头一整块 “ARM64 Fork Notice”：加粗写明 fork 自哪里，一段话说清 fork 的贡献，列出 “Key enhancements over upstream”，给出和上游的性能对比，下面保留上游原 README。

**README 其他做法**：居中图标 + 一句粗体定位 + 一句价值说明；发布、下载量、星标、许可证、技术栈五个徽章；一行快捷入口（官网、指南、下载、反馈）；中英双语 README。

**可借鉴**：按“拿了什么”分档声明；致谢动词和实际用法一一对应；改过的第三方库记录改动细节；`NOTICE` 写清许可证兼容和源码位置。
