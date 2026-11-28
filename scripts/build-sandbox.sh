#!/usr/bin/env bash
# 构建 CodePath 判题沙箱镜像（需 Docker）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIR="$ROOT/deploy/docker/sandbox"
TAG="${CODEPATH_SANDBOX_IMAGE:-codepath/sandbox:0.1}"

# 保证 run.sh 为 LF
if command -v sed >/dev/null 2>&1; then
  sed -i 's/\r$//' "$DIR/run.sh" 2>/dev/null || true
fi

echo "Building $TAG from $DIR ..."
docker build -t "$TAG" "$DIR"
echo "SANDBOX_IMAGE_OK $TAG"
echo '默认 API 为 executor=auto，构建成功后会自动走 Docker 沙箱'
echo '强制: export CODEPATH_JUDGE_EXECUTOR=docker'
