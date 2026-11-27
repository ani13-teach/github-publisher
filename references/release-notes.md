# 线 D（下）：更新说明与发布

## 目录

1. 更新说明和更新日志的区别
2. 选风格
3. 风格 A：普通用户口语版（RikkaHub）
4. 风格 B：完整分类版（Pi）
5. 风格 C：亮点 + 自动列表版（CLI-Anything）
6. 通用写作规则
7. 打 tag
8. 建 Release
9. 附件
10. 发布后核对与修改

## 1. 更新说明和更新日志的区别

| | 更新日志 CHANGELOG.md | 更新说明 Release notes |
|---|---|---|
| 放在哪 | 仓库文件，所有版本累积 | GitHub Releases 页面，一个版本一篇 |
| 给谁看 | 开发者、查历史的人 | 准备升级、下载的用户 |
| 写多少 | 完整，每个使用者可感知的改动都写 | 按读者取舍，可以只写重点 |
| 能不能改 | 已发布版本段不改 | 可以随时编辑 |

两者都有时：先写更新日志，再从中提取或改写成更新说明。Pi 直接把更新日志的版本段当更新说明，并把相对链接换成指向 tag 的完整链接；RikkaHub 的更新说明是单独写的用户版。

## 2. 选风格

| 问自己 | 选 |
|---|---|
| 用户主要是不看代码的普通人，下载安装包用 | A |
| 用户会因为接口、配置、命令变化而出错，需要知道细节和迁移方法 | B |
| 大部分改动来自社区合并请求，想展示贡献者和项目活跃度 | C |
| 持续部署、没有版本号 | 不发 Release，见 `changelog.md` 第 6 节 |

可以混用，比如 B 的结构加 C 的“新贡献者”段。

标题统一用版本号本身（`v1.6.1` 或 `3.3.1`），三个参考仓库都是这样。需要主题时写成 `v1.2.0 – 支持多账号`。

## 3. 风格 A：普通用户口语版（RikkaHub）

特点：

- 只有一层列表，没有分节标题。
- 每条一句话，用“新增 / 支持 / 优化 / 改为 / 不再”开头，说用户能感知到的结果。
- 新功能在前，体验改动居中，修复放最后合并成一条：“修复 A、B、C 等问题”。
- 用户群中英混合时，先中文段“更新内容:”，再英文段“Updates:”，两段条目一一对应。
- 小改动太多时最后加一条“其他细节改进”。

模板：

```markdown
更新内容:

- 新增 <功能>，<一句话说明用途>
- <已有功能> 支持 <新能力>
- <某功能> 默认开启 / 改为 <新行为>
- 优化 <方面>
- 修复 <现象 1>、<现象 2>、<现象 3> 等问题

Updates:

- Added <feature> to <purpose>
- <Existing feature> now supports <capability>
- <Feature> is now on by default / now <new behavior>
- Improved <aspect>
- Fixed <symptom 1>, <symptom 2>, and <symptom 3>
```

真实示例（RikkaHub 3.3.1 节选）：

```markdown
更新内容:

- 新增快速入门页，引导新用户配置模型
- 安全模式支持导出和导入备份
- 内置默认助手现在可以删除
- 修复开启 VPN 时无法下载更新、Android 9/10 导入 DeepSeek 记录崩溃、模型名称显示不全等问题
```

## 4. 风格 B：完整分类版（Pi）

特点：

- 先放 `New Features`：每条加粗功能名 + 冒号 + 一句话 + “See [文档](链接)”。
- 接着 `Breaking Changes`：写清旧用法、新用法、是否自动迁移、删除了哪些接口、用什么替代。
- 然后 `Added` / `Changed` / `Fixed`（可加 `Removed`、`Security`）。
- 每条带 issue 或合并请求链接；外部贡献写 `by [@用户](链接)`。
- 修复条目写清触发条件、原来的现象、现在的表现，必要时贴出原报错文字，方便用户搜索。
- 文档链接用指向 tag 的完整地址：`https://github.com/OWNER/REPO/blob/vX.Y.Z/docs/xxx.md#anchor`。

模板：

```markdown
### New Features

- **<功能名>**: <一句话说明>. See [<文档标题>](https://github.com/OWNER/REPO/blob/vX.Y.Z/docs/xxx.md).

### Breaking Changes

- <旧的设置/接口> is replaced by <新的>. <是否自动迁移>. `<旧 API>` is removed; use `<新 API>` instead.

### Added

- Added <能力> ([#123](https://github.com/OWNER/REPO/issues/123))

### Changed

- Changed <行为> from <旧> to <新>, because <原因>

### Fixed

- Fixed <在什么情况下> <出现什么现象> (`<报错原文>`); <现在怎样> ([#456](https://github.com/OWNER/REPO/pull/456) by [@user](https://github.com/user))
```

从更新日志提取版本段：

```bash
bash "<本 skill 目录>/scripts/changelog-section.sh" 1.6.1 CHANGELOG.md > notes.md
```

提取后把相对链接 `](docs/...)` 换成 `](https://github.com/OWNER/REPO/blob/vX.Y.Z/<包路径>/docs/...)`，否则在 Release 页面点不开。

## 5. 风格 C：亮点 + 自动列表版（CLI-Anything）

结构：

1. `## Highlights`：手写 3～6 条，每条加粗主题 + 数字 + 代表性例子。数字从实际数据里数。
2. `## What's Changed`：GitHub 自动生成的合并请求列表。
3. `## New Contributors`：自动生成。
4. `**Full Changelog**: <对比链接>`：自动生成。

CLI-Anything v0.4.0 的亮点写法：

```markdown
## Highlights
* **CLI-Matrix** — a new `cli-hub matrix` command family that ...
* **30 new CLIs** added across creative, productivity, dev, and data domains — including ArcGIS Pro, Calibre, Stata, ...
* **17 bug fixes** hardening existing harnesses — LibreOffice headless conversion (macOS), Zoom recording downloads, ...
* **4 security hardenings** — routing untrusted XML through `defusedxml`, ...
* **Docs & i18n** — new German README, expanded troubleshooting, ...
* **42 new contributors** joined this release. 🎉
```

生成自动部分，再把手写亮点拼在前面：

```bash
gh api repos/OWNER/REPO/releases/generate-notes \
  -f tag_name=v0.4.0 -f previous_tag_name=v0.3.0 --jq .body > auto.md
# 手写 highlights.md，然后：
cat highlights.md auto.md > notes.md
```

`release-context.sh` 输出的合并请求数量、首次贡献者名单可以直接用来数亮点里的数字。

自动列表只认合并请求标题，标题写得差列表就差。想按类别分组，在仓库加 `.github/release.yml`：

```yaml
changelog:
  exclude:
    labels: [ignore-for-release]
  categories:
    - title: 新功能
      labels: [feature, enhancement]
    - title: 修复
      labels: [bug, fix]
    - title: 其他
      labels: ["*"]
```

## 6. 通用写作规则

- 第一屏放最有价值的改动。
- 有破坏性改动时必须单独列出，并写迁移方法。
- 需要用户手动操作的（改配置、重新登录、清缓存、数据库迁移）单独列一节“升级须知”。
- 只写使用者可感知的改动，内部重构、测试、CI 不写。
- 数字、版本号、文件名都从实际数据取。
- 外部贡献者要署名。
- 语言跟仓库主要读者一致，中英混合用户写双语。
- 写完先给用户看草稿，确认后再发布。

## 7. 打 tag

```bash
git switch main && git pull                # 在要发布的提交上
git tag -a vX.Y.Z -m "vX.Y.Z"              # 带注释的 tag，记录打标签的人和时间
git push origin main                       # 先推提交
git push origin vX.Y.Z                     # 再推 tag
```

- tag 名跟仓库已有习惯（带不带 `v`）。
- 推之前确认版本号文件已经改好并提交，CI 可能会核对两者是否一致（RikkaHub 不一致时直接报错）。
- tag 推送后会触发对应 CI，不要删了重打。发错了就修好再发下一个修订号。

## 8. 建 Release

### 情况 1：仓库有 tag 触发的发布流程

查 `.github/workflows/` 里 `on: push: tags:` 的工作流。RikkaHub 推 tag 后 CI 自动构建、建草稿 Release 并上传附件，维护者再填更新说明并手动发布（3.3.1 的草稿在 13:52 建好，14:31 发布）。

```bash
gh run list --workflow <工作流文件名> --limit 3     # 看是否跑完
gh run watch <run-id>                              # 需要时等待
gh release view <tag>                              # 确认草稿已建
gh release edit <tag> --notes-file notes.md        # 填更新说明
gh release edit <tag> --draft=false                # 发布（先和用户确认）
```

### 情况 2：没有发布流程

```bash
gh release create vX.Y.Z --verify-tag --title "vX.Y.Z" --notes-file notes.md \
  dist/app-vX.Y.Z-windows-x64.zip dist/SHA256SUMS
```

常用参数：

| 参数 | 作用 |
|---|---|
| `--verify-tag` | 远端没有这个 tag 就中止，避免 gh 在默认分支最新提交上自动建 tag |
| `--draft` | 先存草稿，确认后再发布 |
| `--prerelease` | 标记为预发布 |
| `--latest=false` | 不标记为最新版（给旧版本线发补丁时用） |
| `--generate-notes` | 用 GitHub 自动生成的说明 |
| `--notes-start-tag <tag>` | 自动生成时指定起点 |
| `--fail-on-no-commits` | 上次发布以来没有新提交就失败 |
| `--discussion-category <名>` | 同时在讨论区开帖 |

用户没说直接发布时，推荐先用 `--draft` 建草稿，给用户看页面链接，确认后 `gh release edit vX.Y.Z --draft=false`。

仓库开启了“不可变 Release”（`gh release view --json isImmutable` 为 `true`）时，发布后附件和 tag 都不能再改，附件必须在草稿阶段传齐。

## 9. 附件

- 文件名带项目名、版本号、系统、架构：`pi-linux-x64.tar.gz`、`rikkahub-3.3.1-arm64-v8a.apk`。
- 提供多个二进制时附 `SHA256SUMS`（校验文件，用户可核对下载是否完整）：

```bash
cd dist && sha256sum * > SHA256SUMS
```

- 需要排查崩溃的配套文件一起上传（RikkaHub 附了 `mapping-3.3.1.zip`，用来还原混淆后的崩溃堆栈）。
- GitHub 会自动附源码压缩包，不用手动传。
- 补传或替换：`gh release upload vX.Y.Z <文件> --clobber`。

## 10. 发布后核对与修改

```bash
gh release view vX.Y.Z --json url,tagName,name,isDraft,isPrerelease,publishedAt,assets \
  --jq '{url,tagName,name,isDraft,isPrerelease,publishedAt,assets:[.assets[].name]}'
gh release list --limit 3                  # 确认 Latest 标记在正确版本上
```

- 打开 Release 页面看排版、链接、附件。
- 修改说明：`gh release edit vX.Y.Z --notes-file notes.md`。
- 改标题：`gh release edit vX.Y.Z --title "..."`。
- 发错了要删 Release：`gh release delete vX.Y.Z`（不删 tag）；连 tag 一起删加 `--cleanup-tag`。删除前和用户确认，已经有人下载或 CI 已发布到软件包仓库的版本不删，改发新版本。

汇报给用户：Release 链接、版本号、附件列表、是否草稿、还需要他做的事（如应用商店提交、社交平台公告）。
