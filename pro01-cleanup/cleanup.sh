#!/usr/bin/env bash
set -euo pipefail

: "${ARTIFACTORY_PASSWORD:?Задайте ARTIFACTORY_PASSWORD}"
repo="${ARTIFACTORY_REPO:-myapp-retention-local}"
base="${ARTIFACTORY_URL:-http://localhost:28081/artifactory}"
keep=2

versions=$(curl -fsS -u "admin:$ARTIFACTORY_PASSWORD" "$base/api/storage/$repo/myapp/" \
  | jq -r '.children[] | select(.folder and (.uri | test("^/[0-9]+[.][0-9]+[.][0-9]+$"))) | .uri[1:]' | sort -V)
total=$(printf '%s\n' "$versions" | awk 'NF { n++ } END { print n+0 }')
printf 'Найдено версий: %s, оставляем до %s последних\n' "$total" "$keep"
(( total > keep )) || exit 0

to_delete=$(printf '%s\n' "$versions" | head -n "$((total - keep))")
while IFS= read -r version; do
  curl -fsS -u "admin:$ARTIFACTORY_PASSWORD" -X DELETE -o /dev/null "$base/$repo/myapp/$version/"
  printf 'Удалено: %s\n' "$version"
done <<< "$to_delete"
