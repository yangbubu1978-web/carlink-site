#!/usr/bin/env bash
# 本機預覽：建置後在 http://localhost:8080 起靜態伺服器
set -euo pipefail
SITE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PORT="${1:-8080}"

bash "$SITE/scripts/build.sh" >/dev/null

echo "預覽：http://localhost:$PORT"
echo "要看的四個寬度：390 / 768 / 1024 / 1440"
echo "（Ctrl-C 結束）"
exec python3 -m http.server "$PORT" --directory "$SITE/dist"
