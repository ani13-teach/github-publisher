#!/usr/bin/env bash
# Collect raw material for a changelog section and release notes. Read-only.
# Usage: bash release-context.sh [from-ref] [to-ref]
#   from-ref defaults to the latest version tag (or the first commit when none exists)
#   to-ref   defaults to HEAD

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not a git repository."; exit 1; }

git fetch --tags --quiet 2>/dev/null

TO=${2:-HEAD}
if [ -n "$1" ]; then
  FROM=$1
else
  FROM=$(git tag --sort=-version:refname | grep -E '^v?[0-9]+\.[0-9]+\.[0-9]+' | head -n 1)
fi

if [ -z "$FROM" ]; then
  FIRST=$(git rev-list --max-parents=0 HEAD | tail -n 1)
  RANGE="$TO"
  echo "== Range: entire history (no version tag found; first release) =="
  SINCE_DATE=$(git log -1 --format=%cI "$FIRST")
else
  if ! git rev-parse --verify --quiet "$FROM^{commit}" >/dev/null; then
    echo "Ref not found: $FROM"; exit 1
  fi
  RANGE="$FROM..$TO"
  echo "== Range: $RANGE =="
  SINCE_DATE=$(git log -1 --format=%cI "$FROM")
  if git remote | grep -q '^origin$'; then
    if ! git ls-remote --tags origin "refs/tags/$FROM" | grep -q .; then
      echo "WARN  tag $FROM exists locally but not on origin"
    fi
  fi
fi

COUNT=$(git rev-list --count --no-merges $RANGE)
echo "commits (no merges): $COUNT"
[ "$COUNT" = "0" ] && { echo "Nothing to release."; exit 0; }
echo "since: $SINCE_DATE"

echo
echo "== Commits by type =="
git log $RANGE --no-merges --format=%s | sed -nE 's/^([a-z]+)(\([^)]*\))?(!)?:.*/\1\3/p' | sort | uniq -c | sort -rn
NONCONV=$(git log $RANGE --no-merges --format=%s | grep -cvE '^[a-z]+(\([^)]*\))?!?: ')
echo "non-conventional: $NONCONV"

echo
echo "== Breaking change signals =="
git log $RANGE --no-merges --format='%h %s%n%b' | grep -E '^[0-9a-f]+ [a-z]+(\([^)]*\))?!:|BREAKING[ -]CHANGE' | head -n 30
echo "(empty means none found in messages; still check the diff)"

echo
echo "== Commits =="
git log $RANGE --no-merges --format='%h %s (%an)' | head -n 300
[ "$COUNT" -gt 300 ] && echo "... ($COUNT total, first 300 shown)"

echo
echo "== Diff stat =="
git diff --shortstat $RANGE 2>/dev/null
git diff --dirstat=files,5 $RANGE 2>/dev/null | head -n 20
echo "-- top changed files --"
git diff --numstat $RANGE 2>/dev/null | awk '{c=$1+$2; print c"\t"$3}' | sort -rn | head -n 25

echo
echo "== Files added / deleted / renamed =="
git diff --name-status --diff-filter=ADR $RANGE 2>/dev/null | grep -vE '(^|/)(tests?|spec|__tests__)/' | head -n 60

echo
echo "== Contributors =="
git log $RANGE --no-merges --format='%an <%ae>' | sort | uniq -c | sort -rn

if [ -n "$FROM" ]; then
  echo
  echo "== First-time contributors in this range =="
  git log $RANGE --no-merges --format='%ae' | sort -u | while read -r email; do
    if [ -z "$(git log "$FROM" --author="$email" --format=%h -n 1 2>/dev/null)" ]; then
      echo "$(git log $RANGE --author="$email" --format='%an' -n 1) <$email>"
    fi
  done
fi

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1 && git remote | grep -q .; then
  SLUG=$(gh repo view $(git remote get-url origin 2>/dev/null) --json nameWithOwner --jq .nameWithOwner 2>/dev/null)
  if [ -n "$SLUG" ]; then
    DAY=$(echo "$SINCE_DATE" | cut -c1-10)
    echo
    echo "== Merged pull requests since $DAY ($SLUG) =="
    gh pr list --repo "$SLUG" --state merged --search "merged:>=$DAY" --limit 200 \
      --json number,title,author,labels \
      --jq '.[] | "#\(.number) \(.title) (@\(.author.login))\(if (.labels|length)>0 then " [" + ([.labels[].name]|join(",")) + "]" else "" end)"' 2>/dev/null
    echo
    echo "== Issues closed since $DAY =="
    gh issue list --repo "$SLUG" --state closed --search "closed:>=$DAY" --limit 100 \
      --json number,title --jq '.[] | "#\(.number) \(.title)"' 2>/dev/null
    echo
    echo "== Links =="
    if [ -n "$FROM" ]; then
      echo "compare: https://github.com/$SLUG/compare/$FROM...$TO"
    fi
    echo "releases: https://github.com/$SLUG/releases"
  fi
fi

echo
echo "== Version files =="
[ -f package.json ] && grep -m1 '"version"' package.json | sed 's/^ */package.json: /'
[ -f pyproject.toml ] && grep -m1 -E '^version *=' pyproject.toml | sed 's/^/pyproject.toml: /'
[ -f Cargo.toml ] && grep -m1 -E '^version *=' Cargo.toml | sed 's/^/Cargo.toml: /'
for g in app/build.gradle.kts app/build.gradle build.gradle.kts build.gradle; do
  [ -f "$g" ] && grep -m1 -E 'versionName' "$g" | sed "s|^ *|$g: |"
done
if ls CHANGELOG* >/dev/null 2>&1 || ls packages/*/CHANGELOG.md >/dev/null 2>&1; then
  echo
  echo "== [Unreleased] sections =="
  for f in CHANGELOG.md packages/*/CHANGELOG.md; do
    [ -f "$f" ] || continue
    n=$(awk '/^## \[?Unreleased\]?/{f=1;next} /^## /{f=0} f && /^- /{c++} END{print c+0}' "$f")
    echo "$f: $n entries under Unreleased"
  done
fi
