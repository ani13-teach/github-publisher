# github-publisher

给编程助手使用的 GitHub 发布技能：检查仓库，整理 README 和来源声明，提交推送，再按实际变更准备版本与 Release。

## 安装

需要支持读取 `SKILL.md` 和执行本地命令的助手，以及 Git、GitHub CLI、Bash。Windows 使用 Git Bash。Pi 中的确认操作使用 `grill_clarify`，其他助手需映射到对应的确认工具。

```bash
git clone https://github.com/ani13-teach/github-publisher.git ~/.agents/skills/github-publisher
```

Windows PowerShell：

```powershell
git clone https://github.com/ani13-teach/github-publisher.git "$HOME/.agents/skills/github-publisher"
```

在 Pi 中运行 `/reload`，或重新启动会话。创建仓库、推送和发布需要先运行 `gh auth login`，登录有对应权限的账号。

## 使用

在目标项目目录中启动助手，说明要做的事：

```text
/skill:github-publisher 检查当前项目的发布文件，核对 README、许可证和上游来源，整理后提交推送。
```

| 任务 | 处理内容 |
| --- | --- |
| 首次发布 | 检查项目、补齐首发文件、创建仓库与仓库资料 |
| 日常提交 | 选择本次文件、写提交说明、核对远端并推送 |
| README | 按实际用户和源码整理安装、用法与开发说明 |
| 发版 | 判断版本、整理 CHANGELOG、tag、Release 和附件 |
| 上游声明 | 核对 fork、代码改编、资源引用及许可证义务 |

技能沿用仓库已有规则，保留无关的未提交改动；不会自动强推默认分支、改写已发布标签或替用户选择许可证。

## 发布前检查

在目标项目根目录运行，把 `<技能目录>` 替换为实际安装路径：

```bash
bash "<技能目录>/scripts/preflight.sh"
```

检查工具与登录、Git 状态、发布文件、版本、疑似凭据和大文件。输出为 `OK`、`INFO`、`WARN`、`BLOCK`；命中项需核实，真实凭据不得随提交发布。

准备版本资料和提取更新日志：

```bash
bash "<技能目录>/scripts/release-context.sh"
bash "<技能目录>/scripts/changelog-section.sh" 1.2.0 CHANGELOG.md
```

`release-context.sh` 会获取远端标签，并查询关联的合并请求和 Issue。脚本不会替代对实际代码差异和发布结果的核对。

## 文档与模板

- [SKILL.md](SKILL.md)：工作入口和通用规则。
- [首次发布](references/first-publish.md)、[提交推送](references/commit-and-push.md)。
- [README](references/readme.md)、[更新日志](references/changelog.md)、[Release 说明](references/release-notes.md)。
- [上游与第三方声明](references/fork-and-attribution.md)。
- [参考项目及来源链接](references/reference-repos.md)、[Git／gh 命令](references/gh-cheatsheet.md)。
- [assets/](assets/)：README、CHANGELOG、Issue 和合并请求模板。

## 反馈与许可证

问题与建议请提交到[本仓库 Issues](https://github.com/ani13-teach/github-publisher/issues)，修改可通过 Pull Request 提交。

本项目采用 [MIT](LICENSE)。参考项目的名称、文档及代码继续遵守各自授权；流程示例的来源在对应参考文档中列出。
