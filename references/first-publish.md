# 线 A：首次发布新仓库

## 目录

1. 发布前检查
2. 首发文件清单
3. 和用户确认的参数
4. 建仓库并推送
5. 补齐仓库资料
6. 社区文件（可选）
7. 第一个版本（可选）
8. 核对与汇报
9. 常见问题

## 1. 发布前检查

```bash
bash "<本 skill 目录>/scripts/preflight.sh"
gh auth status
```

- `gh auth status` 没登录：让用户运行 `gh auth login`，登录要在用户自己的浏览器完成，agent 不代输密码或令牌。
- 令牌权限需要包含 `repo`；要建组织下的仓库还需要用户在该组织有建仓权限。
- 已经有 `origin` 远端：先 `git remote -v` 和 `gh repo view` 看它指向哪里，可能用户早就建过仓库，这时走线 B 推送即可。

### 密钥和敏感文件

`preflight.sh` 会列出疑似文件和疑似内容。常见需要排除的：

| 类型 | 例子 |
|---|---|
| 环境变量 | `.env`、`.env.local`、`.env.production` |
| 私钥证书 | `*.pem`、`*.key`、`id_rsa*`、`*.p12`、`*.pfx` |
| 签名文件 | `*.jks`、`*.keystore`、Android `app.key` |
| 服务账号 | `credentials*.json`、`service-account*.json`、`google-services.json` |
| 令牌内容 | `ghp_`、`github_pat_`、`sk-`、`AKIA`、`xoxb-`、`-----BEGIN ... PRIVATE KEY-----` |
| 本机数据 | 数据库文件、日志、浏览器 Cookie、个人配置 |

处理方式：

1. 写进 `.gitignore`。
2. 需要告诉别人有哪些配置项时，复制一份去掉真实值的 `.env.example` 并提交。
3. 代码里写死的密钥改成读环境变量，并提醒用户这个密钥已经暴露在本地文件里，公开前最好重新生成。

### 大文件

GitHub 单文件超过 100MB 会被拒收，超过 50MB 会警告。处理方式：

- 构建产物（`dist/`、`build/`、`*.apk`、`*.exe`、`*.zip`）不进仓库，发版时作为 Release 附件上传。
- 确实要版本管理的大素材，问用户是否启用 Git LFS（大文件存储，免费额度有限）。

## 2. 首发文件清单

| 文件 | 必要性 | 说明 |
|---|---|---|
| `README.md` | 必需 | 走线 C |
| `LICENSE` | 公开仓库必需 | 没有许可证时，别人在法律上不能使用你的代码 |
| `.gitignore` | 必需 | 可用 `gh repo create --gitignore <模板>` 或从 github/gitignore 取对应语言模板 |
| `.env.example` | 有配置项时 | 只写变量名和示例值 |
| `CHANGELOG.md` | 打算发版本时 | `assets/CHANGELOG.template.md` |
| `CONTRIBUTING.md` | 接受外部贡献时 | 写清开发环境、测试命令、提交规范、合并请求要求 |
| `SECURITY.md` | 有安全敏感功能时 | 写清漏洞报告渠道 |
| `.github/ISSUE_TEMPLATE/` | 公开且希望收到规范反馈时 | `assets/github/` |
| `.github/PULL_REQUEST_TEMPLATE.md` | 接受合并请求时 | `assets/github/` |

### 许可证怎么选

许可证由用户决定。用户没想好时给这几个选项：

| 许可证 | 一句话 | 参考仓库 |
|---|---|---|
| MIT | 随便用，保留版权声明即可，最省事 | Pi |
| Apache-2.0 | 和 MIT 一样宽松，多了专利授权条款，公司更放心 | CLI-Anything |
| GPL-3.0 | 别人改了再分发，必须同样开源 | — |
| AGPL-3.0 | 在 GPL 基础上，拿去做网络服务也必须开源 | RikkaHub |
| 自定义 / 保留所有权利 | 只允许看和自用，商用要授权；不算开源许可证 | OpenPrice |

生成文件：`gh repo create --license mit` 只对新建空仓库生效；本地已有代码时，用 `gh api licenses/mit --jq .body > LICENSE`，再把 `[year]`、`[fullname]` 替换成实际年份和作者名。

## 3. 和用户确认的参数

执行前一次性确认，用户已经说明的跳过：

- **仓库名**：小写字母、数字、连字符，和项目名一致。
- **归属**：个人账号还是组织（`组织名/仓库名`）。
- **公开或私有**：用户拿不准时推荐先建私有，检查页面没问题再改公开。
- **一句话描述**：显示在仓库名下方和搜索结果里，说清“是什么 + 给谁用 + 解决什么”，不超过 350 字符。参考：
  - Pi：`AI agent toolkit: unified LLM API, agent loop, TUI, coding agent CLI`
  - RikkaHub：`RikkaHub is an Android APP that supports for multiple LLM providers.`
  - OpenPrice：`开源的 AI 订阅价格聚合与比价平台，收录 ChatGPT、Claude……帮助用户快速查询并比较不同购买渠道。`
- **主题标签（topics）**：5～10 个，小写、用连字符，写技术栈和用途，方便被搜到。RikkaHub 用了 `android`、`jetpack-compose`、`llm-ui`、`mcp` 等 10 个。
- **主页链接**：有官网、文档站或在线演示就填。
- **许可证**：见上表。

## 4. 建仓库并推送

本地还不是 git 仓库：

```bash
git init -b main
git add -- README.md LICENSE .gitignore src/ ...   # 按路径列出，确认没有密钥文件
git status --short                                  # 再看一遍要提交的内容
git commit -m "chore: initial commit"
```

已经是 git 仓库但没有远端：确认工作区干净后直接建仓库。

建仓库并推送：

```bash
gh repo create <owner>/<name> --private --source . --remote origin --push \
  --description "<一句话描述>" --homepage "<主页>"
```

- 公开仓库把 `--private` 换成 `--public`。
- 不填 `<owner>/` 时建在当前登录账号下。
- `--push` 会推送当前分支并设好上游。

## 5. 补齐仓库资料

```bash
gh repo edit <owner>/<name> --add-topic ai,cli,typescript
gh repo edit <owner>/<name> --enable-issues --enable-discussions   # 需要时
```

私有改公开（先和用户确认）：

```bash
gh repo edit <owner>/<name> --visibility public --accept-visibility-change-consequences
```

社交预览图（分享链接时显示的大图）只能在网页上设置：仓库 Settings → General → Social preview。告诉用户这一步要手动做，建议尺寸 1280×640。

## 6. 社区文件（可选）

`assets/github/` 里有：

- `ISSUE_TEMPLATE/bug_report.yml`：问题反馈表单，必填版本号、系统、复现步骤、期望结果。
- `ISSUE_TEMPLATE/feature_request.yml`：功能建议表单。
- `ISSUE_TEMPLATE/config.yml`：关闭空白 Issue，引导到讨论区或文档。
- `PULL_REQUEST_TEMPLATE.md`：改动说明、类型、自测清单。

复制到项目 `.github/` 下，把占位文字换成项目实际内容。参考做法：

- RikkaHub 在 README 写明“本项目不接受合并请求”，只开 Issue 表单。
- Pi 的新贡献者提交的 Issue 和合并请求默认自动关闭，维护者每日审阅后放行。
- CLI-Anything 的合并请求模板按“新增 CLI / 修改已有 CLI / 通用”分组列检查项。

项目规模小时不用全加，README 里写一句“欢迎提 Issue”就够。

## 7. 第一个版本（可选）

项目已经能用、希望别人下载固定版本时发第一个版本，走线 D。

- 起始版本号：能用但接口还会变，用 `v0.1.0`；已经稳定，用 `v1.0.0`。
- 第一个版本的更新说明写“首次发布”加功能概览，不用列历史提交。

## 8. 核对与汇报

```bash
gh repo view <owner>/<name> --json url,visibility,description,homepageUrl,repositoryTopics,licenseInfo
```

再打开网页确认 README 图片、徽章、相对链接正常显示。汇报内容：

- 仓库链接、公开或私有
- 推送了哪些内容、排除了哪些敏感文件
- 需要用户手动完成的事（社交预览图、组织权限、启用 Pages 等）

## 9. 常见问题

| 现象 | 原因 | 处理 |
|---|---|---|
| `name already exists on this account` | 同名仓库已存在 | 问用户是改名还是推到已有仓库 |
| 推送被拒 `GH001: Large files detected` | 有超过 100MB 的文件进了提交 | 从提交里移除（需要改写本地提交，先确认），改用 Release 附件或 LFS |
| 推送被拒 `GH013` / push protection | GitHub 检测到密钥 | 按“密钥已进提交”处理：作废密钥，再从提交里移除 |
| `Permission denied` / 403 | 令牌权限不够或没有组织权限 | `gh auth refresh -s repo`，组织权限让用户找管理员 |
| 中文文件名显示成 `\346\226\207` | git 默认转义非 ASCII 路径 | `git config core.quotepath false`（只影响显示） |
