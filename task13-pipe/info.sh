#!/usr/bin/env bash
set -euo pipefail

: "${ARTIFACTORY_PASSWORD:?Задайте ARTIFACTORY_PASSWORD}"

curl -fsS -u "admin:$ARTIFACTORY_PASSWORD" \
  http://localhost:28081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz \
  | grep '"sha256"' | cut -d'"' -f4 | sort -u
