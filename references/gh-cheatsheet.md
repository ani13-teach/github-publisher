# gh / git 命令速查

按 gh 2.97 核对过参数。版本差异大时用 `gh <命令> --help` 再确认。

## 登录与环境

```bash
gh --version
gh auth status                        # 是否登录、令牌权限
gh auth login                         # 用户自己在浏览器完成
gh auth refresh -s repo,workflow      # 补权限（改工作流文件需要 workflow）
gh auth setup-git                     # 让 git 推送使用 gh 的登录
gh repo set-default OWNER/REPO        # 多个远端时指定默认仓库
```

环境变量：`GH_TOKEN`（令牌，CI 里用）、`GH_REPO`（默认仓库）、`GH_PROMPT_DISABLED=1`（禁止交互提问，自动化时用）。

## 仓库

```bash
gh repo create NAME --private --source . --remote origin --push --description "..." --homepage URL
gh repo create NAME --public --clone --gitignore Python --license mit     # 从零建空仓库并克隆
gh repo view [OWNER/REPO] --json url,visibility,description,homepageUrl,repositoryTopics,licenseInfo,latestRelease
gh repo view --web
gh repo edit --description "..." --homepage URL --add-topic a,b,c --remove-topic x
gh repo edit --enable-issues --enable-discussions --enable-wiki=false
gh repo edit --visibility public --accept-visibility-change-consequences
gh repo edit --default-branch main
gh repo rename NEW_NAME
gh repo clone OWNER/REPO
gh repo fork OWNER/REPO --clone
gh repo sync                          # 同步 fork
git remote add upstream https://github.com/UPSTREAM/REPO.git   # 大改的 fork 用 git 合并上游
git fetch upstream && git merge upstream/main
# 有名为 upstream 的远端时，gh 默认操作 upstream 仓库；先 gh repo set-default OWNER/REPO 指向自己的仓库
gh repo delete OWNER/REPO --yes       # 不可恢复，必须用户明确要求
gh api licenses/mit --jq .body        # 取许可证正文
gh api gitignore/templates/Node --jq .source
```

## 提交与推送

```bash
git status --short --branch
git diff --stat
git add -- PATH...
git diff --cached --stat
git commit -m "type(scope): subject"
git fetch && git status -sb
git pull --rebase
git push -u origin BRANCH
git log --oneline -20
git log --oneline v1.2.0..HEAD --no-merges
git config core.quotepath false       # 中文路径正常显示
```

## 合并请求

```bash
gh pr create --base main --head BRANCH --title "..." --body-file pr.md [--draft]
gh pr list --state open
gh pr view NUMBER --json title,state,mergeable,statusCheckRollup
gh pr checks NUMBER --watch
gh pr merge NUMBER --squash --delete-branch      # 合并前确认仓库允许的合并方式
gh pr list --state merged --search "merged:>=2026-11-01" --json number,title,author,url
```

## Issue

```bash
gh issue create --title "..." --body-file issue.md --label bug
gh issue list --state open --label bug
gh issue close NUMBER --comment "Fixed in v1.2.0"
```

## tag

```bash
git fetch --tags
git tag --sort=-version:refname | head -5          # 按版本号排序，1.10.0 排在 1.9.0 前面
git describe --tags --abbrev=0                     # 当前分支上最近的 tag
git ls-remote --tags origin                        # 远端有哪些 tag
git tag -a vX.Y.Z -m "vX.Y.Z"
git push origin vX.Y.Z
```

## Release

```bash
gh release list --limit 10
gh release view TAG --json url,tagName,name,isDraft,isPrerelease,isImmutable,publishedAt,assets
gh release create TAG --verify-tag --title TAG --notes-file notes.md [--draft] [--prerelease] [FILES...]
gh release create TAG --generate-notes --notes-start-tag PREV_TAG
gh release edit TAG --notes-file notes.md
gh release edit TAG --draft=false                  # 发布草稿
gh release edit TAG --title "..." --prerelease=false --latest
gh release upload TAG FILES... [--clobber]
gh release download TAG --pattern '*.zip' --dir out
gh release delete TAG [--cleanup-tag] --yes        # 先确认
gh api repos/OWNER/REPO/releases/generate-notes -f tag_name=TAG -f previous_tag_name=PREV --jq .body
```

## Actions

```bash
gh workflow list
gh run list --workflow release.yml --limit 5
gh run watch RUN_ID
gh run view RUN_ID --log-failed
gh run rerun RUN_ID --failed
gh secret set NAME < value.txt                     # 值从文件读，别写在命令里
```

## Windows 注意

- 多行正文写进 UTF-8 文件再用 `--notes-file` / `--body-file`。
- PowerShell 5 的 `Out-File -Encoding utf8` 带 BOM，用 `[IO.File]::WriteAllText(path, text, (New-Object Text.UTF8Encoding $false))`。
- 控制台中文乱码时先 `chcp 65001`，或在 Git Bash 里运行。
- PowerShell 里 `@{upstream}` 这类带花括号的参数要加引号：`git rev-parse '@{upstream}'`。
