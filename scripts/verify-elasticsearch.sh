#!/usr/bin/env bash
# 验活 Elasticsearch（compose profile es），并可选触发 API 重建索引
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ES_URL="${CODEPATH_ES_URL:-http://127.0.0.1:9200}"
API="${CODEPATH_API_BASE:-http://127.0.0.1:8080}"

cd "$ROOT/deploy/docker"
docker compose --profile es up -d elasticsearch
echo "Waiting for ES $ES_URL ..."
for i in $(seq 1 40); do
  if curl -sf "$ES_URL" >/dev/null; then
    echo "ELASTICSEARCH_OK"
    curl -sf "$ES_URL" | head -c 200 || true
    echo
    if [[ "${CODEPATH_ES_REINDEX:-}" == "1" ]]; then
      echo "Hint: 在已登录 Admin 下调用 POST $API/api/v1/admin/search/reindex"
    fi
    echo "API 默认 CODEPATH_SEARCH_BACKEND=auto 即可使用 hybrid"
    exit 0
  fi
  sleep 3
done
echo "elasticsearch not ready" >&2
exit 1
