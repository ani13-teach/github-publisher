# github-publisher

面向 AI 编程助手的 GitHub 发布技能，覆盖首次建仓库、日常提交推送、README 编写、更新日志维护和版本发布。

## 功能

- **首次发布**：检查本地项目、排查敏感文件和大文件，补齐首发文件，创建仓库并核对结果。
- **提交与推送**：按任务选择文件、编写提交说明，检查远端进度，处理受保护分支。
- **README**：根据读者和项目类型组织安装、使用和贡献说明，核对命令及链接。
- **版本发布**：分析版本变化，维护 CHANGELOG，准备更新说明、tag 和 GitHub Release。
- **来源声明**：区分 fork、代码改编、设计借鉴和第三方资源，检查许可证及署名要求。

## 运行要求

- 能读取 `SKILL.md` 并执行本地命令的编程助手。技能包含 Pi 环境下的交互约定，其他助手需适配对应工具。
- [Git](https://git-scm.com/) 和 [GitHub CLI](https://cli.github.com/)。创建仓库、推送和发布前，先通过 `gh auth login` 登录有对应权限的账号。
- Bash 及常用命令行工具。Windows 使用 Git Bash；macOS、Linux 使用 Bash。

## 安装到 Pi

将整个仓库放进用户技能目录，保留 `SKILL.md`、`references/`、`scripts/` 和 `assets/` 的相对位置。

### macOS / Linux

```bash
mkdir -p ~/.agents/skills
git clone https://github.com/ani13-teach/github-publisher.git ~/.agents/skills/github-publisher
```

### Windows PowerShell

```powershell
New-Item -ItemType Directory -Force "$HOME/.agents/skills" | Out-Null
git clone https://github.com/ani13-teach/github-publisher.git "$HOME/.agents/skills/github-publisher"
```

在 Pi 中运行 `/reload`，或重新启动会话。

## 使用

在目标项目目录中启动 Pi，然后提出发布需求：

```text
/skill:github-publisher 把当前项目发布到 GitHub，创建公开仓库 my-project，使用 MIT 许可证
```

也可以直接说：

- “把这次改动提交并推送到 GitHub。”
- “检查 README 的安装说明，按实际项目更新。”
- “整理本次更新日志，建议版本号并准备 Release 草稿。”
- “这个项目基于别人的仓库，帮我检查来源声明和许可证。”

技能会先检查项目现状，沿用仓库已有规则，再执行对应流程。创建仓库、发布正式版本等操作会确认关键参数；已经在请求中明确的参数直接使用。

## 脚本

以下命令在目标项目根目录运行，`<技能目录>` 替换为本技能的实际路径。

```bash
# 检查工具、Git 状态、发布文件、疑似密钥和大文件
bash "<技能目录>/scripts/preflight.sh"

# 汇总上个版本至 HEAD 的提交、贡献者和发布资料
bash "<技能目录>/scripts/release-context.sh"

# 提取 CHANGELOG.md 中某一版本的正文
bash "<技能目录>/scripts/changelog-section.sh" 1.2.0 CHANGELOG.md
```

`preflight.sh` 输出 `OK`、`INFO`、`WARN` 和 `BLOCK` 检查结果；发布前需逐条处理警告和阻断项。`release-context.sh` 会获取远端标签，并在已登录 GitHub CLI 时查询关联的合并请求和 Issue。

## 文件入口

| 文件或目录 | 内容 |
|---|---|
| [SKILL.md](SKILL.md) | 任务识别、通用规则与五条工作流程 |
| [首次发布](references/first-publish.md) | 首发检查、仓库资料和许可证选择 |
| [提交推送](references/commit-and-push.md) | 提交范围、提交说明和推送流程 |
| [README 编写](references/readme.md) | 按项目类型组织说明并核对内容 |
| [更新日志](references/changelog.md) | 版本号判断和 CHANGELOG 格式 |
| [Release 说明](references/release-notes.md) | 更新说明、附件和发布核验 |
| [来源声明](references/fork-and-attribution.md) | fork、代码改编及第三方资源声明 |
| [参考仓库](references/reference-repos.md) | 真实项目的发布与文档做法 |
| [命令速查](references/gh-cheatsheet.md) | 常用 Git 和 GitHub CLI 命令 |
| [assets/](assets/) | README、CHANGELOG、Issue 和合并请求模板 |
| [scripts/](scripts/) | 检查、资料收集和日志提取脚本 |

## 反馈与贡献

欢迎通过 [Issue](https://github.com/ani13-teach/github-publisher/issues) 反馈问题或提出建议，也欢迎提交 Pull Request。

## 许可证

本项目使用 [MIT 许可证](LICENSE)。
