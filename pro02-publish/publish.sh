#!/usr/bin/env bash
set -euo pipefail

version="${1:?Использование: ./publish.sh <версия>}"
PASSWORD="${ART_PASSWORD:-${ARTIFACTORY_PASSWORD:?Задайте ART_PASSWORD}}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Некорректная версия: $version" >&2; exit 1; }

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_dir="${MYAPP_SOURCE:-$script_dir/../task06-build-app/myapp}"
repo="${ARTIFACTORY_REPO:-myapp-local}"
base="${ARTIFACTORY_URL:-http://localhost:28081/artifactory}"
archive="myapp-$version.tar.gz"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir "$work/myapp"
cp "$source_dir/main.py" "$work/myapp/main.py"
printf '%s\n' "$version" > "$work/myapp/VERSION"
COPYFILE_DISABLE=1 tar -czf "$work/$archive" -C "$work/myapp" ./main.py ./VERSION

path="$repo/myapp/$version/$archive"
code=$(curl -sS -u "admin:$PASSWORD" -o /dev/null -w '%{http_code}' \
  -T "$work/$archive" "$base/$path")
if [[ "$code" != 201 ]]; then
  echo "Ошибка публикации: HTTP $code" >&2
  exit 1
fi
echo "Опубликовано: $path"
