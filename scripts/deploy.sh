#!/usr/bin/env bash
# 部署到正式站：Firebase Hosting（site carlink-assistant / project travel-collection-34302）
#
# ⚠️ 未經雅布大人明確同意，不要執行這支腳本。
#    加 -y 可略過互動確認（只給人用，不要讓 agent 自己加）。
#
# 舊的 Cloudflare Pages 備援已停用（pages.dev 2026-12-15 實測 522），腳本在 scripts/legacy/。
set -euo pipefail
SITE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="travel-collection-34302"
TARGET="carlink-assistant"

if [ "${1:-}" != "-y" ]; then
  echo "即將把 $SITE/dist 推上正式站 https://$TARGET.web.app"
  read -r -p "確定嗎？(yes/N) " ans
  [ "$ans" = "yes" ] || { echo "已取消。"; exit 1; }
fi

bash "$SITE/scripts/build.sh"
cd "$SITE"
firebase deploy --only "hosting:$TARGET" --project "$PROJECT" --non-interactive

echo
bash "$SITE/scripts/verify.sh"
