#!/usr/bin/env bash
set -euo pipefail

: "${ARTIFACTORY_PASSWORD:?Задайте ARTIFACTORY_PASSWORD}"
FILE="myapp-1.0.1.tar.gz"
SUM="${1:-$(shasum -a 256 "$FILE" | cut -d' ' -f1)}"

curl -sS -u "admin:$ARTIFACTORY_PASSWORD" \
  -H "X-Checksum-Sha256: $SUM" \
  -T "$FILE" \
  -w '\nHTTP-код: %{http_code}\n' \
  http://localhost:28081/artifactory/myapp-local/myapp/1.0.1-checked/myapp-1.0.1.tar.gz
