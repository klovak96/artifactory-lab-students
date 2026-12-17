#!/usr/bin/env bash
set -euo pipefail

: "${ARTIFACTORY_PASSWORD:?Задайте ARTIFACTORY_PASSWORD}"
VERSION="1.0.0"

curl -fsS -u "admin:$ARTIFACTORY_PASSWORD" -T "myapp-$VERSION.tar.gz" \
  "http://localhost:28081/artifactory/myapp-local/myapp/$VERSION/myapp-$VERSION.tar.gz"
