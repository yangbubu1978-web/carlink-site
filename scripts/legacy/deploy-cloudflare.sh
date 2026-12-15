#!/usr/bin/env bash
# 藍牙車聯助手 — 一頁式說明網站：建置 + 部署到 Cloudflare Pages
set -euo pipefail

HOME_DIR="$HOME"
SITE="$HOME_DIR/hermes-git/carlink-site"
PROJECT="carlink-site"

cd "$SITE"

# 1. 組 dist（只放要上線的東西）
rm -rf dist
mkdir -p dist
cp index.html favicon.svg dist/
[ -f og.png ] && cp og.png dist/
[ -f og.svg ] && cp og.svg dist/
if [ -d public ]; then cp -R public/. dist/; fi

echo "── dist 內容 ──"
find dist -type f | sort | sed 's/^/  /'

# 2. 部署
npx --yes wrangler@latest pages deploy dist --project-name "$PROJECT" --branch master --commit-dirty=true

# 3. 驗證正式網域
URL="https://${PROJECT}.pages.dev"
echo "── 驗證 $URL ──"
for i in 1 2 3 4 5; do
  code=$(curl -s -o /dev/null -w "%{http_code}" -L "$URL" || true)
  [ "$code" = "200" ] && break
  echo "  等待傳播… (HTTP $code)"
  sleep 5
done
curl -s -o /dev/null -w "  首頁        %{http_code}\n" -L "$URL"
curl -s -L "$URL" | grep -oE "<title>[^<]*" | sed 's/^/  /'
curl -s -o /tmp/_shot.png -w "  主截圖      %{http_code} %{size_download}B %{content_type}\n" "$URL/shots/app-main.png"
file /tmp/_shot.png | sed 's/^/  /'
curl -s -o /dev/null -w "  favicon     %{http_code}\n" "$URL/favicon.svg"
curl -s -o /dev/null -w "  OG 圖       %{http_code}\n" "$URL/og.png"
