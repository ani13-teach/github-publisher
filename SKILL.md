---
name: github-publisher
description: 把本地项目发布成 GitHub 新仓库，并负责之后的日常提交推送、README 编写与更新、CHANGELOG 更新日志维护、版本号判断、打 tag 和 GitHub Release 更新说明。用户说“发到 GitHub”“建个仓库”“上传仓库”“开源这个项目”“push 一下”“提交更新”“写 README / 项目说明 / 项目介绍”“写更新日志 / CHANGELOG”“写更新说明 / Release notes”“发版 / 发布新版本 / 打 tag”时都要使用；fork 别人的仓库做了修改、二次开发、拷了别人的代码或库、要写来源声明 / 致谢 / NOTICE 时也用，即使没提 GitHub、gh 或 git。Also use for gh repo create, git commit and push, README writing, Keep a Changelog, SemVer bumps, gh release create/edit. 不用于：只读源码生成深度仓库导读文档（用 repo-docs）、GitHub Actions 报错排查、与 GitHub 无关的本地 git 操作。
---

# GitHub 发布与更新

目标有两个：

- 陌生人打开仓库，30 秒内知道这是什么、怎么装、怎么用。
- 老用户打开某个版本，一眼看懂这版改了什么、要不要升级、升级会不会坏。

本 skill 整合了 `gh-cli`（GitHub 命令行操作）、`git-pushing`（安全提交推送）、`crafting-effective-readmes`（README 写作），并补上 `github-release` 的版本号与更新日志流程，再用五个真实仓库（RikkaHub、Pi、CLI-Anything、OpenPrice、Kelivo）的做法做示范。

## 名词约定

| 叫法 | 指什么 | 给谁看 |
|---|---|---|
| 说明、README | 仓库首页的 `README.md` | 第一次来的人 |
| 更新日志、CHANGELOG | 仓库里的 `CHANGELOG.md`，按版本累积的完整记录 | 开发者、需要查历史的人 |
| 更新说明、Release notes | GitHub Releases 页面上某一个版本的公告正文 | 准备升级的用户 |
| 提交说明 | `git commit` 的 message | 维护者，也是写更新日志的原料 |

## 先判断走哪条线

| 用户要的 | 走哪条线 | 先读 |
|---|---|---|
| 把本地项目第一次发到 GitHub | 线 A | `references/first-publish.md` |
| 改完代码要提交、推送 | 线 B | `references/commit-and-push.md` |
| 写新 README、补章节、改过期内容、检查说明对不对 | 线 C | `references/readme.md` |
| 发新版本：判断版本号、写更新日志、写更新说明、打 tag、建 Release | 线 D | `references/changelog.md`、`references/release-notes.md` |
| 项目 fork 自别人或用了别人的代码、设计、二进制，要声明来源 | 线 E | `references/fork-and-attribution.md` |

连着做时按这个顺序：项目有上游时先走线 E 理清许可证和声明 → 线 C 写好 README → 线 A 首发 → 之后每次改动走线 B → 攒够一批改动走线 D。

需要具体命令时查 `references/gh-cheatsheet.md`；想看参考仓库怎么做的，查 `references/reference-repos.md`。

## 所有线通用的规矩

### 1. 先看现状再动手

在项目根目录运行：

```bash
bash "<本 skill 目录>/scripts/preflight.sh"
```

它只读不写，会列出：git 和 gh 是否可用并已登录、当前分支和远端、未提交改动、最近的 tag、README / LICENSE / .gitignore / CHANGELOG 等文件是否齐全、各类版本号文件里的当前版本、疑似密钥文件和密钥内容、超过 50MB 的大文件。把结果里的 `WARN` 和 `BLOCK` 逐条处理掉再往下走。

`.npmrc`、`.pypirc`、`.netrc` 按文件名一律会被标出来。打开看内容：含 `_auth`、`token`、`password` 等凭据的不提交；只有普通配置（如 `package-lock=false`）的可以照常提交，并在汇报里说明检查过。

`<本 skill 目录>` 是这个 `SKILL.md` 所在文件夹的绝对路径。Windows 上用 Git Bash 运行；没有 bash 时按脚本里的检查项手动执行同等命令。

### 2. 仓库已有规矩优先

动手前读这些文件，存在就照它们办，本 skill 的默认做法让位：

- `AGENTS.md`、`CONTRIBUTING.md`、`.github/PULL_REQUEST_TEMPLATE.md`
- 已有 `CHANGELOG.md` 的格式、语言、分节名称
- 已有 tag 的命名（带不带 `v`）、提交说明的风格和语言（看 `git log --oneline -30`）
- `.github/workflows/` 里由 tag 触发的发布流程

例子：Pi 的贡献指南写明“不要改 CHANGELOG.md，由维护者添加”；RikkaHub 的 tag 不带 `v`，发布流程会核对 tag 和 `versionName` 是否一致。照搬本 skill 的默认值会直接撞上这些规矩。

### 3. 对外可见、难撤回的动作先确认一次

以下动作执行前，用一段话把关键参数摆给用户确认：

- 创建仓库（仓库名、公开还是私有、归属账号或组织）
- 把私有仓库改成公开
- 推送 tag、发布正式 Release（版本号、标题、附件）
- 删除仓库、删除 tag 或 Release

用户在请求里已经写明这些参数（如“建一个公开仓库叫 xxx”“发 v1.2.0”）就直接执行。下面这些不管用户怎么说都不做，遇到就停下说明原因：强推（`--force`）到默认分支、绕过分支保护、改写已发布的 tag。

### 4. 不把密钥推上去

首发前和每次提交前都检查 `.env`、私钥、令牌、Cookie、证书、服务账号 JSON、签名文件。发现了就加进 `.gitignore`，需要示例时提交 `.env.example`。

如果密钥已经进过某次提交，删文件解决不了，历史里还在。这时停下告诉用户：先去对应平台作废并重新生成这个密钥，再决定是否清理历史。清理历史要改写提交，属于高风险操作，单独确认。

### 5. 写给读者的话说人话

README、更新日志、更新说明都从使用者角度写：他现在能做什么、哪里变了、要做什么。

- 好：“支持导入 DeepSeek 聊天记录”
- 差：“feat(import): add deepseek parser”

只影响内部的重构、测试、CI 改动，不进更新说明；更新日志里也只在影响使用者时写。数字（新增多少个、修了多少个）必须从实际数据数出来，不估。

### 6. 正文先写进文件，再交给 gh

README、更新说明、PR 描述这类多行内容，一律先写成 UTF-8 文件，再用 `--notes-file`、`--body-file` 传给 gh。直接把多行文字塞进命令参数，在 PowerShell 里换行会变成字面的 `\n`，中文还容易乱码。

Windows PowerShell 5 的 `Out-File -Encoding utf8` 会写入 BOM（文件开头的隐藏标记），优先用 agent 自带的写文件工具，或：

```powershell
[IO.File]::WriteAllText("$PWD\notes.md", $text, (New-Object Text.UTF8Encoding $false))
```

临时文件放仓库外或用完删掉，别提交进仓库。

### 7. 只认最终结果

命令返回成功不算完成。每条线结束都要实际查看：

- `gh repo view --web` 或 `gh repo view --json url,visibility,description,repositoryTopics`
- `gh release view <tag> --json url,tagName,isDraft,isPrerelease,assets`
- README 里的图片、相对链接、徽章在 GitHub 页面上能正常显示

最后给用户汇报：做了什么、链接、版本号、还有什么需要他手动处理（比如在网页上上传社交预览图）。

## 线 A：首次发布新仓库（摘要）

1. 跑 `preflight.sh`，处理密钥和大文件问题。结果显示是 fork、有 `upstream` 远端，或用户说过代码来自别人时，先走线 E。
2. 补齐首发文件：`README.md`（走线 C）、`LICENSE`、`.gitignore`；有配置项就给 `.env.example`；准备长期发版就建 `CHANGELOG.md`（模板在 `assets/CHANGELOG.template.md`）。
3. 和用户确认：仓库名、一句话描述、公开或私有、许可证、主题标签、主页链接。用户没想好许可证时给选项，不替他定。
4. 本地还不是 git 仓库时 `git init -b main`，按路径添加文件，第一次提交。
5. `gh repo create <名字> --private|--public --source . --remote origin --push --description "<一句话>"`
6. `gh repo edit --add-topic <a>,<b> --homepage <url>` 补齐主题和主页。
7. 要发第一个版本就接着走线 D。
8. 打开仓库页面核对，汇报链接。

完整步骤、许可证选择、社区文件（Issue 模板、贡献指南）见 `references/first-publish.md`。

## 线 B：日常提交与推送（摘要）

1. `git status --short --branch`，看清哪些改动属于这次要提交的。和本次无关的改动不碰。
2. 按路径添加：`git add -- <文件...>`。只有当前所有改动都属于这次提交时才用 `git add -A`。
3. 提交说明用 `类型(范围): 一句话`，语言跟仓库历史走。一次提交只做一件事。
4. 改动影响使用者、仓库有 `CHANGELOG.md` 的 `[Unreleased]` 段、且仓库没禁止贡献者改它时，同一次提交里补一条更新日志。
5. 推送前 `git fetch`，落后于远端就先按仓库习惯合并或变基；默认分支受保护就开新分支并用 `gh pr create --body-file` 提合并请求。
6. 推送被拒时报告原文，不反复重试，不加 `--force`。

提交类型表、好坏示例、合并请求写法见 `references/commit-and-push.md`。

## 线 C：写或更新 README（摘要）

1. 先认清读者和项目类型：终端用户 App、命令行工具或库、网站服务、个人或内部项目。类型决定章节。
2. 首屏放：名字、一句话说清是什么、真实可用的徽章、语言切换、一张截图或动图。
3. 主体按“装上 → 跑起来 → 了解更多”排：安装（分系统给可直接复制的命令）、最小可用示例、功能列表、文档链接、贡献方式、许可证。
4. 每条命令、每个脚本名、每个版本要求都去项目文件里核对（`package.json`、`pyproject.toml`、`Makefile` 等），对不上的不写。
5. 多语言版本（如 `README_ZH_CN.md`）顶部互相链接，改一份就同步改其他份。
6. 写完问用户一句：“还有什么想重点展示、我可能漏掉的？”

各类型章节清单、四个参考仓库的首屏写法、模板（`assets/readme-templates/`）、过期内容检查清单见 `references/readme.md`。

## 线 D：发新版本（摘要）

1. 跑 `bash "<本 skill 目录>/scripts/release-context.sh"`，拿到上个 tag 以来的提交、改动文件统计、合并请求、贡献者、首次贡献者和对比链接。
2. 判断版本号：有破坏性改动升主版本号，新增功能升次版本号，只有修复升修订号，取最高一级。`0.x` 阶段和仓库自定规则见 `references/changelog.md`。代码差异和提交说明冲突时以代码差异为准。把建议版本和理由给用户确认。
3. 写更新日志：把 `[Unreleased]` 改成 `[X.Y.Z] - YYYY-MM-DD`，上面补一个新的空 `[Unreleased]`，底部更新对比链接。已发布的版本段不改。
4. 写更新说明：按项目类型选风格（见下表），先给用户看草稿。
5. 改版本号文件（`package.json`、`pyproject.toml`、`build.gradle(.kts)` 的 `versionName` 等），提交，提交说明按仓库习惯（没有习惯就用 `chore(release): vX.Y.Z`）。
6. 打带注释的 tag 并推送：先推提交，再推 tag。
7. 建 Release：
   - 仓库有 tag 触发的发布流程：等流程跑完，再 `gh release edit <tag> --notes-file notes.md`，需要时去掉草稿状态。
   - 没有：`gh release create <tag> --verify-tag --title <tag> --notes-file notes.md [附件...]`。
8. 核对 Release 页面、附件能下载、“Latest” 标记正确，汇报链接。

| 项目类型 | 更新说明风格 | 参考 |
|---|---|---|
| 给普通用户用的 App、桌面工具 | 简短口语要点，修复合并成一条“修复……等问题”，用户群混合时中英双语 | RikkaHub |
| 别人当库、命令行工具、SDK 用，有配置和接口 | 重点功能 + 破坏性改动和迁移方法 + 完整分类条目，带 issue 链接和文档链接 | Pi |
| 社区贡献多、靠合并请求推进 | 手写亮点（带数字）+ 自动生成的合并请求列表 + 新贡献者 + 完整对比链接 | CLI-Anything |
| 持续部署的网站、没有版本号 | 不发 Release；在 README 动态区或站内公告记录 | OpenPrice |

各风格模板、附件命名、草稿流程、预发布版、修改已发布说明的方法见 `references/release-notes.md`。

## 线 E：fork 和引用他人代码的声明（摘要）

1. 分清拿了什么：只借鉴设计、整个仓库 fork 后大改、把别人的库拷进来改、打包别人的二进制、正常依赖。每种写法和位置不同。
2. 查上游许可证。它决定必须做什么：GPL / AGPL 整个项目必须沿用同一许可证；Apache-2.0 和 GPL 要求注明修改；没有许可证就先停下。
3. 大改的 fork：保留原 `LICENSE` 和版权 → 改名换图标 → README 第一屏写清来源、和上游的关系、主要不同点、问题去哪反馈、许可证、致谢 → 差异多时建 `UPSTREAM.md` → 保留 git 历史。
4. 致谢里的动词要和实际用法对得上：“受启发”只用于借鉴设计，用了代码写“基于”或“改编自”。
5. 想脱离 GitHub 的 fork 关系（Leave fork network）时先和用户确认：永久、不能恢复，并丢弃 issue、合并请求和星标。

五种情况的对照表、许可证义务表、声明和 `NOTICE` 模板见 `references/fork-and-attribution.md`，示范仓库是 Kelivo。

需要只提取更新日志里某个版本那一段做更新说明时：

```bash
bash "<本 skill 目录>/scripts/changelog-section.sh" 1.2.0 CHANGELOG.md > notes.md
```

## 文件索引

| 文件 | 什么时候读 |
|---|---|
| `references/first-publish.md` | 线 A 全流程、许可证、社区文件 |
| `references/commit-and-push.md` | 线 B 提交说明规范、推送安全、合并请求 |
| `references/readme.md` | 线 C 写作方法、章节清单、更新与检查 |
| `references/changelog.md` | 线 D 更新日志格式、版本号规则、提交分类 |
| `references/release-notes.md` | 线 D 更新说明风格与模板、gh 发布命令 |
| `references/fork-and-attribution.md` | 线 E fork 声明、致谢、第三方说明、许可证义务 |
| `references/reference-repos.md` | 参考仓库的实际做法和可借鉴点 |
| `references/gh-cheatsheet.md` | 常用 gh / git 命令速查 |
| `assets/readme-templates/*.md` | 四类 README 骨架 |
| `assets/CHANGELOG.template.md` | 新建更新日志 |
| `assets/github/` | Issue 模板、合并请求模板，首发时按需复制到 `.github/` |
| `scripts/preflight.sh` | 每条线开始前的现状检查 |
| `scripts/release-context.sh` | 发版前收集改动素材 |
| `scripts/changelog-section.sh` | 从更新日志提取单个版本段 |
