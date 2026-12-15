#!/usr/bin/env bash
# 重建 dist/（零依賴，沒有打包器：複製檔而已）
set -euo pipefail
SITE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SITE"

rm -rf dist
mkdir -p dist
cp index.html favicon.svg .nojekyll dist/
cp -R public/. dist/

echo "── dist 內容（$(du -sh dist | cut -f1)）──"
find dist -type f | sort | sed 's/^/  /'
