#!/usr/bin/env bash
# 印出 apk/ 裡最新 APK 的版本與大小。
# 改網站上任何數字之前先跑這支——版本與大小的唯一真相來源是 APK 本身，不是文件。
set -euo pipefail
SITE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SDK="${ANDROID_HOME:-$HOME/Android/sdk}"
AAPT2="$(ls -1 "$SDK"/build-tools/*/aapt2 2>/dev/null | sort -V | tail -1 || true)"
APK="$(ls -t "$SITE"/apk/*.apk | head -1)"

bytes=$(stat -f %z "$APK")
kb=$(awk -v b="$bytes" 'BEGIN{printf "%.0f", b/1024}')

echo "檔案  $(basename "$APK")"
echo "大小  ${kb} KB（${bytes} bytes）"
if [ -n "$AAPT2" ] && [ -x "$AAPT2" ]; then
  "$AAPT2" dump badging "$APK" 2>/dev/null | head -1 \
    | sed -E "s/.*versionCode='([0-9]+)' versionName='([^']+)'.*/版本  v\2（versionCode \1）/"
else
  echo "版本  （找不到 aapt2，跳過）"
fi
