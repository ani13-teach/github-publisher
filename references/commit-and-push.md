# 线 B：日常提交与推送

## 1. 提交前的三道检查

1. **看清改动**：`git status --short --branch`，必要时 `git diff --stat` 和 `git diff -- <文件>`。
2. **分清归属**：只提交和本次任务有关的文件。用户工作区里别的未提交改动保持原样，不暂存、不还原、不贮藏（stash），除非用户要求。
3. **暂存区先清空**：`git diff --cached --name-only` 有内容时，先问清这些已暂存的改动是不是本次要一起提交的。

## 2. 按路径添加

```bash
git add -- src/foo.ts README.md
git diff --cached --stat        # 确认暂存的就是想提交的
```

只有当前所有改动都属于这次提交时才用 `git add -A`。

## 3. 提交说明怎么写

格式（Conventional Commits，约定式提交）：

```
类型(范围): 一句话说明改了什么

可选正文：为什么改、怎么改、影响谁。

可选尾注：Closes #123 / BREAKING CHANGE: ...
```

| 类型 | 用在 | 进更新日志的哪一节 |
|---|---|---|
| `feat` | 新功能 | Added |
| `fix` | 修复问题 | Fixed |
| `perf` | 性能改进 | Changed 或 Fixed |
| `refactor` | 不改行为的重构 | 一般不写 |
| `docs` | 只改文档 | 一般不写 |
| `test` | 只改测试 | 不写 |
| `build` | 构建、依赖 | 影响使用者时写 Changed / Security |
| `ci` | 持续集成配置 | 不写 |
| `chore` | 杂项、发版 | 不写 |
| `revert` | 撤销之前的提交 | 视内容 |

破坏性改动在类型后加 `!`（如 `feat(api)!: 移除 v1 接口`），或在正文尾注写 `BREAKING CHANGE: 说明和迁移方法`。

写法规则：

- 主题行一句话，说结果，50～72 字符内，结尾不加句号。
- 语言跟仓库历史走。RikkaHub 用英文类型加中文描述：`feat(chat): 手动压缩上下文改为在对话中后台进行`；CLI-Anything 全英文并带合并请求编号：`fix(inkscape): render stars as standard SVG paths (#442)`。
- 一次提交只做一件事。改了三件不相关的事就拆三次提交。
- 正文写“为什么”，代码差异已经说明了“改了什么”。

反例（都来自真实仓库历史，攒到发版时无法据此写更新日志）：`fix`、`Update`、`qq`、`Update README.md`。

## 4. 顺手更新日志

满足全部条件时，在同一次提交里给 `CHANGELOG.md` 的 `[Unreleased]` 段加一条：

- 改动影响使用者（新功能、行为变化、修复、安全）
- 仓库有 `CHANGELOG.md` 且使用 `[Unreleased]` 段
- 仓库规则没有禁止（Pi 就规定贡献者不改，由维护者统一写）

条目写法见 `changelog.md`。

## 5. 推送

```bash
git fetch
git status -sb                  # 看是否 behind
```

- 落后远端：按仓库习惯处理。历史线性的仓库用 `git pull --rebase`，否则 `git pull`。有冲突就停下，把冲突文件列给用户。
- 第一次推新分支：`git push -u origin <分支名>`。
- 默认分支受保护、或仓库规定走合并请求：开分支 `git switch -c <类型>/<简短说明>`，推送后提合并请求。
- 被拒绝时把报错原文给用户，不反复重试，不加 `--force`。确实需要覆盖自己分支上的提交时，只用 `--force-with-lease`，且只用于非默认分支，并先说明。

## 6. 合并请求

正文写进文件再提交：

```bash
gh pr create --base main --head <分支> --title "<和提交主题同风格>" --body-file pr.md
```

`pr.md` 结构：

```markdown
## 改了什么
- 一到三条，从使用者角度写

## 为什么
关联 Issue：Closes #123

## 怎么验证
- 运行了哪些命令、结果如何

## 影响
- 是否有破坏性改动、是否需要迁移
```

仓库有 `.github/PULL_REQUEST_TEMPLATE.md` 时按模板填，勾选项如实勾。

## 7. 什么时候不走本线

- 仓库有专门的发版命令或脚本（如 Pi 的 `npm run release:patch`）：发版走仓库自己的流程。
- 用户要的是改写历史（合并提交、改作者、删敏感文件）：单独说明风险，确认后再做。
