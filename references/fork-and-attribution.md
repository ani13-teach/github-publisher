# 线 E：fork 和引用他人代码的声明

## 目录

1. 先分清属于哪一种
2. 先查上游许可证
3. 大改的 fork 怎么声明（八步）
4. 措辞要和实际用法对得上
5. 模板
6. 不要做的事

## 1. 先分清属于哪一种

声明写在哪、写多少，取决于你从别人那里拿了什么。Kelivo（Chevey339/kelivo）一个仓库里就用到了下面五种写法：

| 情况 | 你拿了什么 | 声明写在哪 | Kelivo 里的例子 |
|---|---|---|---|
| ① 借鉴设计 | 只参考界面、交互、思路，没拿代码 | README 致谢段一句话 | 致谢 RikkaHub：“whose beautiful and practical design inspired Kelivo's interface” |
| ② 整个仓库 fork 后大改 | 整套代码和历史 | README 顶部 fork 声明 + 保留原许可证 + 改名 + 差异说明 | 作者的 `Chevey339/ish-arm64`：README 开头一整块 “ARM64 Fork Notice” |
| ③ 把别人的库拷进来改 | 某个库的源码，改了若干处 | 子目录保留原 `LICENSE` + `SOURCE.md` 写来源、版本、改了什么；依赖配置旁注释原因 | `dependencies/re_editor/SOURCE.md`、`pubspec.yaml` 里每个本地覆盖依赖上方的一行注释 |
| ④ 打包别人的二进制或资源 | 编译好的库、系统镜像、数据文件 | `NOTICE` 文件写来源、固定版本、许可证、源码在哪 | `ios/sandbox/NOTICE`、`android/app/src/main/jniLibs/NOTICE`、`dependencies/termux/README.md` |
| ⑤ 正常安装的依赖包 | 通过包管理器引用 | README 致谢一句，指向依赖清单 | “Every open-source package Kelivo depends on, listed in pubspec.yaml” |

Kelivo 本身在 GitHub 上标记为非 fork（`fork: false`），是独立的 Flutter 项目；RikkaHub 是 Kotlin 写的 Android 应用。两者之间只有设计借鉴，所以只用了第 ① 种写法。

一个项目可以同时属于好几种，逐条处理。

## 2. 先查上游许可证

许可证决定你**必须**做什么，其他都是加分项。

```bash
gh repo view <上游>/<仓库> --json licenseInfo --jq .licenseInfo
```

| 上游许可证 | 必须做的 | 能不能换成别的许可证 |
|---|---|---|
| MIT、BSD、ISC | 原版权声明和许可证全文随代码保留 | 你新写的部分可以另选许可证，原有部分仍按原许可证 |
| Apache-2.0 | 保留许可证、原版权和 `NOTICE`；**改过的文件要有醒目的修改说明**；不能用上游的商标 | 同上 |
| GPL-3.0 | 整个项目沿用 GPL；**改过的作品要醒目注明修改和日期**；分发时提供源码 | 不能换成宽松许可证 |
| AGPL-3.0 | 同 GPL，另外拿去做网络服务也要向使用者提供源码 | 不能换 |
| 没有许可证 | 默认保留所有权利。GitHub 服务条款只允许在 GitHub 上查看和 fork，改了再发布、拿去用都没有授权 | 先停下，建议用户联系原作者拿授权 |
| 自定义许可证（如 OpenPrice） | 逐条读，常见限制是禁止商用、禁止做竞品、禁止用名字 | 按原文 |

上游是 GPL 或 AGPL 时，把“整个项目必须沿用同一许可证”这件事明确告诉用户，因为这会影响他以后商用。

## 3. 大改的 fork 怎么声明（八步）

### 第 1 步：保留原许可证和版权

- 原 `LICENSE` 原样保留，不删、不改原作者的版权行。
- 上游有 `NOTICE`（常见于 Apache-2.0 项目）原样保留。
- 源码文件头里原有的版权注释保留。
- 宽松许可证（如 MIT）可以在原版权行下面追加你自己的一行：

```text
MIT License

Copyright (c) 2024 原作者
Copyright (c) 2026 你的名字
```

- GPL / AGPL 的 `LICENSE` 是许可证原文，不往里面加版权行；你的版权写在 README、`NOTICE` 或改过的文件头里。

### 第 2 步：改名，换图标

大改之后继续用上游的名字，用户会分不清哪个是官方版，出了问题会跑去上游提 issue。RikkaHub 的 README 专门放了警告：“分支版本很多，使用分支版本出现的问题与本项目无关”。

- 起一个新名字，或者至少加区分后缀（如 `xxx-arm64`、`xxx-plus`）。
- 换掉上游的 Logo 和应用包名或应用 ID。
- Apache-2.0 第 6 条明确不授予商标使用权，其他许可证一般也不包含。

### 第 3 步：README 顶部放 fork 声明

放在第一屏，用提示框或引用块包起来，让人一眼看到。内容按这个顺序：

1. **来源**：fork 自哪个仓库（带链接），最好写明基于上游哪个版本或提交。
2. **关系**：是独立维护、定期同步上游，还是已经不再同步。
3. **主要不同点**：3～6 条，说清楚你加了什么、改了什么。
4. **问题反馈去哪**：本 fork 的问题在这里提，不要去上游提。
5. **许可证**：沿用上游的哪个许可证。
6. **致谢上游作者**。

`ish-arm64` 的写法：开头一句加粗的 “This repository is a fork of [ish-app/ish]...”，接着一段说清 fork 的贡献是什么，再列 “Key enhancements over upstream”，最后给性能对比数字。下面保留上游原来的 README 内容。

模板见第 5 节 A。

### 第 4 步：写清和上游的差异

差异多时单独建 `UPSTREAM.md`（或像 Kelivo 那样叫 `SOURCE.md`），写：

- 上游仓库、基于的版本或提交、上游许可证
- 为什么要 fork（上游不再维护、方向不同、需要上游不接受的改动）
- 改了什么，按模块列；Kelivo 的 `re_editor/SOURCE.md` 精确到改了哪个函数、修了什么现象、哪些行为保持原样
- 最近一次同步上游的提交或日期

Apache-2.0 和 GPL 要求注明修改，这份文件加上保留完整的 git 历史就能满足大部分情况。改动集中在少数文件时，再在这些文件头加一行：`Modified by <你> on <日期>: <改了什么>`。

### 第 5 步：保留 git 历史

不要把上游历史压成一个提交再重新开始。完整历史是最直接的来源证明，也方便以后合并上游更新。

### 第 6 步：处理 GitHub 上的 fork 关系

- 用 Fork 按钮建的仓库，名字下面会自动显示 “forked from 上游”。还要同步上游时保留这个关系。
- 方向已经完全分开、想变成独立仓库时，可以在 Settings → General → Danger Zone → **Leave fork network** 脱离。条件：公开仓库、小于 1GB、没有被别人 fork。官方文档写明这一步**永久、不能恢复**，且新仓库不保留原来的 issue、合并请求、wiki、星标、关注者和子 fork，只保留 git 历史。条件不满足时只能联系 GitHub 支持。执行前必须和用户确认。
- 脱离后，或者一开始就是复制代码新建的仓库，GitHub 不会再显示来源，README 里的声明就是唯一的来源说明，必须写。

### 第 7 步：仓库描述和标签

- 描述里点一句来源：`A fork of <上游> with <主要不同点>`，或中文“基于 <上游> 的 <方向> 分支”。
- 主题标签可以加上游项目名，方便找到。

### 第 8 步：更新日志和更新说明

- 第一个版本写“首个独立版本，基于 <上游> <版本>”，列出和上游的主要不同点，不回溯上游历史。
- 之后合并上游更新时，在更新说明里单独写一条：“合并上游 vX.Y.Z（链接）”。
- 版本号可以独立编号，也可以跟随上游加后缀（如 `1.4.2-fork.1`），在 README 里说明规则。

同步上游的命令：

```bash
git remote add upstream https://github.com/<上游>/<仓库>.git
git fetch upstream
git merge upstream/<默认分支>        # 有冲突就停下列给用户
```

## 4. 措辞要和实际用法对得上

Kelivo 的致谢段每个动词都对应真实的使用方式，照这个分寸写：

| 实际情况 | Kelivo 的原话 | 中文写法 |
|---|---|---|
| 只借鉴了界面设计 | design inspired Kelivo's interface | 界面设计受 XX 启发 |
| 直接用了它的代码或编译产物 | is built on its iSH-ARM64 port | 基于 XX 构建 |
| 借鉴了功能设计 | draws on its design | 参考了 XX 的设计 |
| 间接的上游 | the upstream ... behind the iOS sandbox | XX 是其上游 |
| 运行时组件 | which power the Android Linux sandbox | 由 XX 提供支持 |
| 提供某项能力的库 | which provides offline speech recognition | XX 提供了离线语音识别 |
| 改编了别人的代码 | is adapted from: Cuplivo (a Kelivo fork) — AGPL-3.0 | 改编自 XX（许可证） |

拿了代码却只写“受启发”，会让人以为没有许可证义务；只借鉴设计却写“基于”，又会让人以为用了对方代码。两种都不对。

## 5. 模板

### A. README 顶部 fork 声明

中文：

```markdown
> [!NOTE]
> **本项目 fork 自 [<上游名>](https://github.com/<上游>/<仓库>)**（基于 <版本或提交>），已独立维护并做了大量修改。
>
> 与上游的主要不同：
> - <不同点 1>
> - <不同点 2>
> - <不同点 3>
>
> 本项目的问题请在 [这里](https://github.com/<你>/<仓库>/issues) 反馈，不要提交到上游。
> 本项目沿用上游的 [<许可证>](LICENSE)。感谢 <上游作者> 和所有上游贡献者。
```

英文：

```markdown
> [!NOTE]
> **This project is a fork of [<Upstream>](https://github.com/<upstream>/<repo>)** (based on <version or commit>), maintained independently with substantial changes.
>
> Key differences from upstream:
> - <difference 1>
> - <difference 2>
> - <difference 3>
>
> Please report issues for this fork [here](https://github.com/<you>/<repo>/issues), not upstream.
> Licensed under the same [<License>](LICENSE) as upstream. Thanks to <upstream author> and all upstream contributors.
```

### B. README 致谢段

```markdown
## 🙏 Acknowledgements

- [<项目 A>](<链接>), whose design inspired <哪部分>.
- [<项目 B>](<链接>): <哪个功能> is built on its <组件>.
- [<项目 C>](<链接>), which provides <能力>.
- Every open-source package this project depends on, listed in [`<依赖清单文件>`](<依赖清单文件>).

Full third-party notices are in [`NOTICE`](NOTICE).
```

### C. `UPSTREAM.md` / `SOURCE.md`

```markdown
Source: [<上游>/<仓库>](https://github.com/<上游>/<仓库>), <版本或提交>, <许可证>.

Forked because <原因：上游停止维护 / 需要上游不接受的改动 / 方向不同>.

## Changes

- `<模块或文件>`: <改了什么，修复了什么现象>.
- `<模块或文件>`: <改了什么>. <哪些行为保持原样>.

## Sync

Last synced with upstream at <提交或日期>.
```

库被拷进子目录时（第 ③ 种），这个文件放在那个子目录里，原 `LICENSE` 也留在那里；依赖配置里本地覆盖的那一行上方写一句为什么，例如 Kelivo 的 `# Prevent the location from being accessed continuously on Windows`。

### D. `NOTICE`（打包第三方组件）

```text
<项目名> third-party components
================================

1. <组件名> (<文件或目录>)
--------------------------
Source: <链接>, pinned at <版本或提交>.
License: <许可证>. <额外条款，如有>.
<本项目的许可证与之兼容的说明>.
Corresponding source is available from <链接>.
<是否原样拷贝，改了什么>.

2. <组件名> ...
```

体积大的二进制同时记录校验值，Kelivo 用 `tool/proot_checksums.txt` 记录每个文件的校验值，构建时先核对再安装。

## 6. 不要做的事

- 删除或改写原作者的版权行、原 `LICENSE`、原 `NOTICE`
- 继续用上游的项目名、Logo、应用 ID 当自己的
- 把 GPL / AGPL 代码改成 MIT 等宽松许可证
- 把上游历史压成一个提交抹掉来源
- 上游没有许可证就直接改了发布
- 声明里贬低上游
- 未经用户确认就执行 Leave fork network
