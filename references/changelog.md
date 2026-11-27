# 线 D（上）：更新日志与版本号

## 目录

1. 更新日志的格式
2. 条目怎么写
3. 发版时怎么改更新日志
4. 版本号怎么定
5. 从提交和代码差异分类改动
6. 没有更新日志的仓库

## 1. 更新日志的格式

默认用 Keep a Changelog 1.1.0（https://keepachangelog.com/zh-CN/1.1.0/）。仓库已有格式时沿用已有的。

```markdown
# Changelog

## [Unreleased]

### Added
- 尚未发布的新功能

## [1.2.0] - 2026-11-27

### Breaking Changes
- 破坏性改动和迁移方法

### Added
- 新功能

### Changed
- 已有功能的行为变化

### Deprecated
- 即将移除的功能

### Removed
- 已移除的功能

### Fixed
- 修复的问题

### Security
- 安全相关修复

[Unreleased]: https://github.com/OWNER/REPO/compare/v1.2.0...HEAD
[1.2.0]: https://github.com/OWNER/REPO/compare/v1.1.0...v1.2.0
```

规则：

- 新版本在上，旧版本在下。
- 日期用 `YYYY-MM-DD`。
- 没有条目的分节不写空标题。
- `Breaking Changes` 不是 Keep a Changelog 标准分节，Pi 等项目把它放在最前；没有这一节的仓库，就在 `Changed` / `Removed` 的条目开头标 `**Breaking:**`。
- 中文仓库可以用中文分节名：新增 / 变更 / 弃用 / 移除 / 修复 / 安全 / 破坏性改动。整份文件统一一种。
- 已发布的版本段不再修改。写错了就在下一个版本里更正。
- 单仓库多个包时，每个包一个 `CHANGELOG.md`（Pi 在 `packages/*/CHANGELOG.md`）。

新建时复制 `assets/CHANGELOG.template.md`。

## 2. 条目怎么写

每条一句话，从使用者角度说结果，用动词开头。

| 差 | 好 |
|---|---|
| feat: add timeout cfg param | Added a `timeout` option to the HTTP client constructor |
| 修复 bug | 修复开启 VPN 时无法下载更新的问题 |
| 重构消息模块 | 不写（使用者感知不到） |
| 更新依赖 | `Updated undici to 8.12.4 for security advisory GHSA-xxxx`（有安全影响时才写） |

写法要求：

- **写清楚触发场景和现象**。Pi 的修复条目通常写“在什么情况下、出现什么现象、现在怎样”：`Fixed sessions with very many entries after the last compaction (about 120k or more) failing to load with RangeError ...`
- **带链接**：内部问题 `([#123](https://github.com/OWNER/REPO/issues/123))`；外部贡献 `([#456](https://github.com/OWNER/REPO/pull/456) by [@user](https://github.com/user))`。
- **破坏性改动必须写迁移方法**：旧的是什么、新的是什么、用户要改哪里、是否自动迁移。Pi 示例：`Replaced the showCacheMissNotices setting with ... An existing showCacheMissNotices value is migrated to all four. getShowCacheMissNotices() ... are removed; use getNotices() and setNotice() instead`
- **文档链接指向该版本的 tag**，避免后续文档改动后链接失效：`https://github.com/OWNER/REPO/blob/v1.6.1/docs/xxx.md`
- 内部重构、测试、CI、格式调整不写，除非影响使用者。
- 一个改动只写一次，放在最贴切的分节。

### 可选：重点功能节

版本里有特别值得宣传的功能时，在分节最前加 `### New Features`（或“重点更新”），每条加粗功能名、一句话说明、附文档链接。Pi 的写法：

```markdown
### New Features

- **Decision models in codemode**: GitHub Copilot's `gpt-6-luna-decisions` and Radius decision models can be called from codemode `models.classify()`. See [Classify](docs/codemode.md#classify).
```

重点功能在下面的 `Added` 里照常再列一次细节。

## 3. 发版时怎么改更新日志

1. 读完整的 `[Unreleased]` 段。有遗漏就用 `release-context.sh` 的输出补齐，补的时候追加到已有分节，不重复建分节。
2. 把 `## [Unreleased]` 改成 `## [X.Y.Z] - YYYY-MM-DD`。
3. 在它上面加一个新的空 `## [Unreleased]`。
4. 更新底部对比链接：`[Unreleased]` 指向 `vX.Y.Z...HEAD`，新增 `[X.Y.Z]: .../compare/v上一版...vX.Y.Z`。tag 不带 `v` 的仓库去掉 `v`。
5. 把新版本段给用户看。代码差异和提交说明对不上的地方单独列出来请用户确认。
6. 用户确认后写入文件。

第一次发版、之前没有更新日志：新建文件，第一个版本段写“首次发布”和主要功能列表，不回溯所有历史提交。

## 4. 版本号怎么定

### 默认规则：语义化版本（SemVer）

`主版本.次版本.修订号`，取这次改动里最高的一级：

| 改动 | 升级 | 例子 |
|---|---|---|
| 删除或重命名公开接口、命令、参数、配置项；改变已有行为导致老用法出错；提高最低运行要求 | 主版本 | 1.4.2 → 2.0.0 |
| 新增功能、新增可选参数、新增命令，老用法不受影响；标记某功能弃用 | 次版本 | 1.4.2 → 1.5.0 |
| 修复、性能改进、安全修复、文档 | 修订号 | 1.4.2 → 1.4.3 |

升级时低位清零：1.4.2 升次版本是 1.5.0。

### 0.x 阶段

主版本为 0 表示接口还不稳定。常见约定：破坏性改动升次版本（0.3.0 → 0.4.0），其他升修订号。CLI-Anything 目前就在 0.x，每个版本升次版本号。

### 仓库自定规则优先

先看仓库文档和发版脚本。例子：

- Pi：所有包统一版本号；`patch` 放修复和新增，`minor` 放破坏性改动，不发主版本。
- RikkaHub：tag 不带 `v`（`3.3.1`），tag 必须和 `build.gradle.kts` 里的 `versionName` 一致；另有一个 `nightly` tag 给每日构建用。

### 预发布

正式版前要给部分人试用时用预发布版本：`1.5.0-beta.1`、`1.5.0-rc.1`，建 Release 时加 `--prerelease`。

### 给用户确认

提出版本号时附上依据，引用具体代码发现：

> 建议 v2.1.0。代码差异显示 `src/client.ts` 新增了两个导出函数 `createClient` 和 `withTimeout`，没有删除或修改已有导出；提交说明也都是 `feat`。

## 5. 从提交和代码差异分类改动

两种信号一起看，冲突时以代码差异为准。

### 代码差异（主要依据）

```bash
git diff <上个tag>..HEAD --stat
git diff <上个tag>..HEAD -- src/ ':(exclude)tests/' ':(exclude)*.lock'
```

改动很多时先看 `--stat`，重点读改动最多的文件和定义公开接口的文件（`index.*`、`api.*`、`exports.*`、`__init__.py`、`mod.rs`、命令行参数定义、配置结构）。

| 代码里看到 | 分类 |
|---|---|
| 公开函数、类、命令、参数、配置项被删除 | 破坏性 → 主版本 |
| 公开函数参数、返回值、默认行为改变 | 破坏性 → 主版本 |
| 新增公开函数、命令、参数、配置项 | 新增 → 次版本 |
| 只动内部实现 | 修订号或不写 |
| 修正明显错误的逻辑 | 修复 → 修订号 |

### 提交说明（辅助依据）

```bash
git log <上个tag>..HEAD --oneline --no-merges
```

| 提交说明里的信号 | 分类 |
|---|---|
| `feat!:`、`BREAKING CHANGE:`、remove、drop、rename | 破坏性 |
| `feat:`、add、support、introduce | 新增 |
| `fix:`、bug、crash、修复 | 修复 |
| security、CVE、GHSA、漏洞 | 安全 |
| deprecate、弃用 | 弃用 |
| `perf:` | 变更或修复 |
| `docs:`、`test:`、`ci:`、`chore:`、`style:`、`refactor:` | 一般不写 |

冲突例子：

- 提交写 `fix: typo`，差异里删了一个公开方法 → 按破坏性处理。
- 提交写 `feat: new API`，差异只改内部私有函数 → 按修订号处理。
- 提交写 `chore: refactor`，差异新增了导出函数 → 按新增处理。

提交说明写得很差（`fix`、`update`）时完全依赖代码差异，必要时问用户这些提交做了什么。

## 6. 没有更新日志的仓库

- 用户想开始记：新建 `CHANGELOG.md`，从这次版本开始写，之前的历史用一句“更早的版本见 GitHub Releases”带过。
- 项目是持续部署的网站、没有版本号（如 OpenPrice）：不强行引入版本号。需要记录时可以用 README 动态区，或按日期分段的更新日志（`## 2026-11-27`）。
