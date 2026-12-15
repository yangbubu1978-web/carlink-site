#!/usr/bin/env bash
# 驗證正式站：線上 index.html 與本機一致、關鍵資產都在、APK 連結可用、社群分享卡可讀。
# 「Deploy complete」不等於上線成功，以這支的結果為準。
set -uo pipefail
SITE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
URL="https://carlink-assistant.web.app"
fail=0

echo "── 驗證 $URL ──"

code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 15 "$URL/") || code=000
printf "  %-30s %s\n" "首頁" "$code"
[ "$code" = "200" ] || fail=1

live_hash=$(curl -s --max-time 25 "$URL/" | shasum -a 256 | cut -d' ' -f1)
local_hash=$(shasum -a 256 "$SITE/index.html" | cut -d' ' -f1)
if [ "$live_hash" = "$local_hash" ]; then
  echo "  index.html 與本機一致 ✓"
else
  echo "  ✗ index.html 與本機不同（線上 ${live_hash:0:12}… / 本機 ${local_hash:0:12}…）"
  fail=1
fi

for p in /favicon.svg /og.png /shots/app-main.png /shots/app-autolaunch.png /shots/app-permissions.png; do
  c=$(curl -s -o /dev/null -w "%{http_code}" --max-time 15 "$URL$p")
  printf "  %-30s %s\n" "$p" "$c"
  [ "$c" = "200" ] || fail=1
done

html=$(curl -s --max-time 25 "$URL/")

printf "  %-30s %s\n" "線上版本字串" "$(echo "$html" | grep -oE 'v[0-9]+\.[0-9]+ · [0-9]{4}-[0-9]{2}-[0-9]{2}' | sort -u | tr '\n' ' ')"
printf "  %-30s %s\n" "線上檔案大小字串" "$(echo "$html" | grep -oE '[0-9]{3} KB' | sort -u | tr '\n' ' ')"

apk=$(echo "$html" | grep -oE 'https://github\.com/[^"]+\.apk' | head -1)
if [ -n "$apk" ]; then
  ac=$(curl -sIL -o /dev/null -w "%{http_code}" --max-time 25 "$apk")
  printf "  %-30s %s  %s\n" "APK 下載連結" "$ac" "${apk##*/}"
  [ "$ac" = "200" ] || fail=1
fi

og=$(echo "$html" | grep -oE '<meta property="og:image" content="[^"]+"' | sed 's/.*content="//;s/"$//')
if [ -n "$og" ]; then
  oc=$(curl -s -o /dev/null -w "%{http_code}" --max-time 20 "$og")
  printf "  %-30s %s  %s\n" "og:image（分享卡）" "$oc" "$og"
  [ "$oc" = "200" ] || fail=1
fi

canon=$(echo "$html" | grep -oE '<link rel="canonical" href="[^"]+"' | sed 's/.*href="//;s/"$//')
printf "  %-30s %s\n" "canonical" "${canon:-（未設定）}"

if [ "$fail" = 0 ]; then
  echo "── 全部通過 ──"
else
  echo "── 有項目失敗，不要回報「已上線」──"
  exit 1
fi
