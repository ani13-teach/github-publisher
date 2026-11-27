#!/usr/bin/env bash
# Print one version section of a changelog (without its "## [x.y.z]" heading).
# Usage: bash changelog-section.sh <version|Unreleased> [CHANGELOG.md]
# Matches headings such as "## [1.2.0] - 2026-11-27", "## 1.2.0", "## v1.2.0 (2026-11-27)".

VERSION=${1:?usage: changelog-section.sh <version|Unreleased> [CHANGELOG.md]}
FILE=${2:-CHANGELOG.md}
[ -f "$FILE" ] || { echo "File not found: $FILE" >&2; exit 1; }

V=${VERSION#v}
V_RE=$(printf '%s' "$V" | sed 's/[.[\*^$]/\\&/g')

RE="^##[[:space:]]+\[?v?${V_RE}\]?([[:space:]]|$)"
OUT=$(RE="$RE" awk '
  BEGIN { re = ENVIRON["RE"] }
  $0 ~ re { found=1; next }
  found && /^##[[:space:]]/ { exit }
  found && /^\[[^]]+\]:[[:space:]]*http/ { next }
  found { print }
' "$FILE")

if [ -z "$(printf '%s' "$OUT" | tr -d '[:space:]')" ]; then
  echo "Section for $VERSION not found or empty in $FILE" >&2
  exit 1
fi

# Trim leading and trailing blank lines.
printf '%s\n' "$OUT" | awk 'NF{p=1} p' | awk '{a[NR]=$0} END{n=NR; while(n>0 && a[n] ~ /^[[:space:]]*$/) n--; for(i=1;i<=n;i++) print a[i]}'
