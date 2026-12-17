#!/usr/bin/env bash
set -euo pipefail

version="${1:?Использование: ./pipeline.sh <версия>}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
lab_dir="$(cd "$script_dir/.." && pwd)"
export MYAPP_SOURCE="${MYAPP_SOURCE:-$lab_dir/task06-build-app/myapp}"
export MYAPP_DEPLOY_DIR="${MYAPP_DEPLOY_DIR:-$lab_dir/pro03-deploy/deploy}"

printf 'Этап 1. Публикация %s\n' "$version"
if [[ ! -f "$MYAPP_SOURCE/VERSION" ]] || [[ "$(cat "$MYAPP_SOURCE/VERSION")" != "$version" ]]; then
  printf 'Исходники для версии %s не подготовлены. Проверьте файл VERSION.\n' "$version" >&2
  exit 1
fi
"$lab_dir/pro02-publish/publish.sh" "$version"

echo 'Этап 2. Деплой'
"$lab_dir/pro03-deploy/deploy.sh"

echo 'Этап 3. Проверка'
actual=$(cat "$MYAPP_DEPLOY_DIR/VERSION")
if [[ "$actual" != "$version" ]]; then
  printf 'Просили %s, развернулась %s\n' "$version" "$actual" >&2
  exit 1
fi
printf 'OK: в продуктиве версия %s\n' "$actual"
