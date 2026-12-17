#!/usr/bin/env bash
set -euo pipefail

: "${ARTIFACTORY_PASSWORD:?Задайте ARTIFACTORY_PASSWORD}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="${ARTIFACTORY_REPO:-myapp-local}"
base="${ARTIFACTORY_URL:-http://localhost:28081/artifactory}"
destination="${MYAPP_DEPLOY_DIR:-$script_dir/deploy}"

latest=$(curl -fsS -u "admin:$ARTIFACTORY_PASSWORD" "$base/api/storage/$repo/myapp/" \
  | jq -r '.children[] | select(.folder and (.uri | test("^/[0-9]+[.][0-9]+[.][0-9]+$"))) | .uri[1:]' \
  | sort -V | tail -n 1)
[[ -n "$latest" ]] || { echo "Версии myapp отсутствуют" >&2; exit 1; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
file="myapp-$latest.tar.gz"
curl -fsS -u "admin:$ARTIFACTORY_PASSWORD" -o "$work/$file" "$base/$repo/myapp/$latest/$file"
tar -xzf "$work/$file" -C "$work" ./VERSION ./main.py
actual=$(cat "$work/VERSION")
[[ "$actual" == "$latest" ]] || { echo "Архив содержит версию $actual вместо $latest" >&2; exit 1; }

mkdir -p "$destination"
cp "$work/VERSION" "$work/main.py" "$destination/"
printf 'Последняя версия: %s\nРазвёрнута версия: %s\n' "$latest" "$actual"
