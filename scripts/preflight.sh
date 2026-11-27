#!/usr/bin/env bash
# Read-only status check before publishing, committing, or releasing.
# Usage: bash preflight.sh [project-dir]
# Output lines are prefixed with OK / INFO / WARN / BLOCK.

cd "${1:-.}" || { echo "BLOCK cannot enter directory: ${1:-.}"; exit 1; }

ok()    { printf 'OK    %s\n' "$*"; }
info()  { printf 'INFO  %s\n' "$*"; }
warn()  { printf 'WARN  %s\n' "$*"; }
block() { printf 'BLOCK %s\n' "$*"; }
section() { printf '\n== %s ==\n' "$*"; }

EXCLUDE_DIRS="node_modules .venv venv __pycache__ dist build target .gradle .idea .next out coverage vendor"

section "Tools"
if command -v git >/dev/null 2>&1; then ok "$(git --version)"; else block "git not found"; fi
if command -v gh >/dev/null 2>&1; then
  ok "$(gh --version | head -n 1)"
  if gh auth status >/dev/null 2>&1; then
    ok "gh logged in: $(gh api user --jq .login 2>/dev/null)"
  else
    block "gh not logged in; user must run: gh auth login"
  fi
else
  warn "gh not found; repo creation and releases need GitHub CLI (https://cli.github.com)"
fi

IN_REPO=false
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then IN_REPO=true; fi

section "Repository"
info "directory: $(pwd)"
if [ "$IN_REPO" = true ]; then
  ROOT=$(git rev-parse --show-toplevel)
  if [ "$(cd "$ROOT" && pwd)" != "$(pwd)" ]; then info "repo root: $ROOT"; fi
  BRANCH=$(git symbolic-ref --quiet --short HEAD 2>/dev/null || echo "(detached HEAD)")
  info "branch: $BRANCH"
  if git rev-parse --verify --quiet HEAD >/dev/null; then
    info "commits: $(git rev-list --count HEAD)"
  else
    info "commits: 0 (no commit yet)"
  fi
  REMOTES=$(git remote -v | awk '$3=="(push)"{print $1" "$2}')
  if [ -n "$REMOTES" ]; then
    printf '%s\n' "$REMOTES" | while read -r line; do info "remote: $line"; done
  else
    info "remote: none (first publish)"
  fi
  if git rev-parse --verify --quiet '@{upstream}' >/dev/null 2>&1; then
    COUNTS=$(git rev-list --left-right --count 'HEAD...@{upstream}' 2>/dev/null)
    AHEAD=$(echo "$COUNTS" | awk '{print $1}'); BEHIND=$(echo "$COUNTS" | awk '{print $2}')
    info "upstream: $(git rev-parse --abbrev-ref '@{upstream}') ahead=$AHEAD behind=$BEHIND (as of last fetch)"
    [ "${BEHIND:-0}" != "0" ] && warn "branch is behind upstream; pull before pushing"
  elif [ -n "$REMOTES" ]; then
    info "upstream: not set for this branch"
  fi
  STAGED=$(git diff --cached --name-only | wc -l | tr -d ' ')
  UNSTAGED=$(git diff --name-only | wc -l | tr -d ' ')
  UNTRACKED=$(git ls-files --others --exclude-standard | wc -l | tr -d ' ')
  info "changes: staged=$STAGED unstaged=$UNSTAGED untracked=$UNTRACKED"
  [ "$STAGED" != "0" ] && warn "index already has staged changes; confirm they belong to this commit"
  if [ "$((UNSTAGED + UNTRACKED))" -gt 0 ]; then
    git status --short | head -n 30 | sed 's/^/      /'
    [ "$((UNSTAGED + UNTRACKED))" -gt 30 ] && info "(showing first 30)"
  fi
  if command -v gh >/dev/null 2>&1 && [ -n "$REMOTES" ]; then
    # gh prefers a remote named "upstream" when choosing the repo; point it at origin explicitly.
    GH_TARGET=$(git remote get-url origin 2>/dev/null)
    GHINFO=$(gh repo view $GH_TARGET --json nameWithOwner,visibility,defaultBranchRef,url --jq '"\(.nameWithOwner) \(.visibility) default=\(.defaultBranchRef.name) \(.url)"' 2>/dev/null)
    [ -n "$GHINFO" ] && info "github: $GHINFO"
    PARENT=$(gh repo view $GH_TARGET --json isFork,parent --jq 'if .isFork then "\(.parent.owner.login)/\(.parent.name)" else "" end' 2>/dev/null)
    [ -n "$PARENT" ] && warn "this repository is a GitHub fork of $PARENT; check fork notice and license (see fork-and-attribution.md)"
  fi
  if git remote | grep -qx upstream; then
    warn "remote 'upstream' exists ($(git remote get-url upstream)); code likely derives from another project, check fork notice and license"
  fi
else
  info "not a git repository yet (first publish)"
fi

section "Tags and releases"
if [ "$IN_REPO" = true ]; then
  LAST_TAG=$(git tag --sort=-version:refname 2>/dev/null | grep -E '^v?[0-9]+\.[0-9]+\.[0-9]+' | head -n 1)
  if [ -n "$LAST_TAG" ]; then
    info "latest version tag: $LAST_TAG ($(git log -1 --format=%cs "$LAST_TAG" 2>/dev/null))"
    info "commits since $LAST_TAG: $(git rev-list --count "$LAST_TAG"..HEAD 2>/dev/null)"
    case "$LAST_TAG" in v*) info "tag style: with v prefix";; *) info "tag style: no v prefix";; esac
  else
    info "no version tags"
  fi
  OTHER_TAGS=$(git tag | grep -vE '^v?[0-9]+\.[0-9]+\.[0-9]+' | head -n 5 | tr '\n' ' ')
  [ -n "$OTHER_TAGS" ] && info "other tags: $OTHER_TAGS"
  if command -v gh >/dev/null 2>&1 && git remote | grep -q .; then
    REL=$(gh release list --limit 3 2>/dev/null | awk -F'\t' '{print $3" "$2}' | tr '\n' ';')
    [ -n "$REL" ] && info "recent releases: $REL"
  fi
fi

section "Project files"
for pattern in "readme" "license|licence|copying" "\.gitignore" "changelog|changes|history" "contributing" "security" "agents\.md" "claude\.md" "\.env\.example"; do
  found=$(ls -A 2>/dev/null | grep -iE "^($pattern)(\.[a-z]+)?$" | tr '\n' ' ')
  label=$(printf '%s' "$pattern" | sed 's/\\//g')
  if [ -n "$found" ]; then ok "$found"; else
    case "$pattern" in
      readme|license*|*gitignore) warn "missing $label" ;;
      *) info "missing $label" ;;
    esac
  fi
done
ls -A 2>/dev/null | grep -iE '^readme[._-].+\.md$' | sed 's/^/INFO  translated readme: /'
if [ -d .github ]; then
  [ -d .github/ISSUE_TEMPLATE ] && ok ".github/ISSUE_TEMPLATE"
  [ -f .github/PULL_REQUEST_TEMPLATE.md ] && ok ".github/PULL_REQUEST_TEMPLATE.md"
  [ -f .github/release.yml ] && ok ".github/release.yml (auto release notes categories)"
  for wf in .github/workflows/*.yml .github/workflows/*.yaml; do
    [ -f "$wf" ] || continue
    if grep -qE '^\s*tags:' "$wf"; then info "tag-triggered workflow: $wf"; fi
    if grep -qiE 'release|publish' "$wf"; then info "release-related workflow: $wf"; fi
  done
fi

section "Version files"
[ -f package.json ] && info "package.json version: $(grep -m1 '"version"' package.json | sed -E 's/.*"version" *: *"([^"]+)".*/\1/')"
[ -f pyproject.toml ] && info "pyproject.toml version: $(grep -m1 -E '^version *=' pyproject.toml | sed -E 's/.*= *"([^"]+)".*/\1/')"
[ -f setup.py ] && grep -m1 -E 'version *=' setup.py | sed 's/^/INFO  setup.py: /'
[ -f Cargo.toml ] && info "Cargo.toml version: $(grep -m1 -E '^version *=' Cargo.toml | sed -E 's/.*= *"([^"]+)".*/\1/')"
for g in app/build.gradle.kts app/build.gradle build.gradle.kts build.gradle; do
  [ -f "$g" ] && grep -m1 -E 'versionName' "$g" | sed "s|^ *|INFO  $g: |"
done
[ -f gradle.properties ] && grep -m1 -iE '^version' gradle.properties | sed 's/^/INFO  gradle.properties: /'
ls *.csproj 2>/dev/null | while read -r f; do grep -m1 -oE '<Version>[^<]+' "$f" | sed "s|<Version>|INFO  $f version: |"; done
[ -f VERSION ] && info "VERSION file: $(head -n 1 VERSION)"

section "Secrets check"
NAME_RE='(^|/)(\.env(\.[A-Za-z0-9_-]+)?|id_rsa[^/]*|id_ed25519[^/]*|[^/]*\.(pem|key|p12|pfx|jks|keystore|ppk)|credentials[^/]*\.json|service[-_]account[^/]*\.json|google-services\.json|GoogleService-Info\.plist|\.npmrc|\.pypirc|\.netrc)$'
list_files() {
  if [ "$IN_REPO" = true ]; then
    git ls-files --cached --others --exclude-standard
  else
    prune=""
    for d in $EXCLUDE_DIRS .git; do prune="$prune -name $d -o"; done
    # shellcheck disable=SC2086
    find . \( ${prune% -o} \) -prune -o -type f -print | sed 's|^\./||'
  fi
}
SUSPECT_FILES=$(list_files | grep -E "$NAME_RE" | grep -vE '\.example$|\.sample$|\.template$')
if [ -n "$SUSPECT_FILES" ]; then
  printf '%s\n' "$SUSPECT_FILES" | while read -r f; do
    if [ "$IN_REPO" = true ] && git ls-files --error-unmatch "$f" >/dev/null 2>&1; then
      block "sensitive-looking file is TRACKED: $f"
    else
      warn "sensitive-looking file would be added: $f (add to .gitignore)"
    fi
  done
else
  ok "no sensitive-looking file names"
fi

CONTENT_RE='(ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|gho_[A-Za-z0-9]{30,}|sk-[A-Za-z0-9_-]{20,}|sk-ant-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}|xox[abposr]-[A-Za-z0-9-]{10,}|_authToken=[A-Za-z0-9_-]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----)'
if [ "$IN_REPO" = true ]; then
  HITS=$(git grep -nIE --untracked "$CONTENT_RE" -- . ':(exclude)*.lock' ':(exclude)*-lock.json' ':(exclude)*.min.js' 2>/dev/null | cut -d: -f1,2 | head -n 50)
else
  ex=""
  for d in $EXCLUDE_DIRS .git; do ex="$ex --exclude-dir=$d"; done
  # shellcheck disable=SC2086
  HITS=$(grep -rnIE $ex --exclude='*.lock' --exclude='*-lock.json' --exclude='*.min.js' "$CONTENT_RE" . 2>/dev/null | cut -d: -f1,2 | sed 's|^\./||' | head -n 50)
fi
if [ -n "$HITS" ]; then
  printf '%s\n' "$HITS" | while read -r h; do block "possible secret at $h (value not shown)"; done
else
  ok "no secret-looking content"
fi
if [ "$IN_REPO" = true ] && git rev-parse --verify --quiet HEAD >/dev/null; then
  HIST=$(git log --all --format= --name-only 2>/dev/null | sort -u | grep -E "$NAME_RE" | grep -vE '\.example$|\.sample$|\.template$' | head -n 20)
  if [ -n "$HIST" ]; then
    printf '%s\n' "$HIST" | while read -r f; do warn "sensitive-looking file exists in git history: $f"; done
  fi
fi

section "Large files"
prune=""
for d in $EXCLUDE_DIRS .git; do prune="$prune -name $d -o"; done
# shellcheck disable=SC2086
BIG=$(find . \( ${prune% -o} \) -prune -o -type f -size +50M -print 2>/dev/null | sed 's|^\./||')
FOUND_BIG=false
if [ -n "$BIG" ]; then
  while read -r f; do
    if [ "$IN_REPO" = true ] && git check-ignore -q "$f" 2>/dev/null; then continue; fi
    size=$(wc -c < "$f" | tr -d ' ')
    mb=$((size / 1048576))
    FOUND_BIG=true
    if [ "$mb" -ge 100 ]; then block "$f is ${mb}MB (GitHub rejects files over 100MB)"; else warn "$f is ${mb}MB (GitHub warns over 50MB)"; fi
  done <<EOF
$BIG
EOF
fi
[ "$FOUND_BIG" = false ] && ok "no files over 50MB outside ignored folders"

printf '\nDone. Resolve every BLOCK before pushing; review each WARN.\n'
