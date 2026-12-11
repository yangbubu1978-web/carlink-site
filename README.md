# 藍牙車聯助手 — 一頁式說明網站

App 的官方說明頁：`https://carlink-site.pages.dev`

## 這是什麼

`index.html` 單檔（CSS 內嵌、零外部依賴、零 CDN），配三張實機截圖與一張社群分享卡。
設計色彩沿用 App 本身的日系「和モダン」色票，不是套版。

## 檔案

```
index.html          整個網站（HTML + CSS），約 43 KB
favicon.svg         站台圖示（藍染底定位釘）
public/og.png       1200×630 社群分享卡（FB / X 用這張）
public/og.svg       分享卡的 SVG 母檔
public/shots/       三張實機截圖（720×1280，已遮掉真實停車座標）
deploy.sh           建 dist → 部署 Cloudflare Pages → 驗證線上
```

## 部署

```bash
bash deploy.sh
```

（`deploy.sh` 目前寫的是 Cloudflare Pages；實際這台機器連不到 Firebase／GitHub Pages 的成品網域，但**部署管道是通的**，所以正式站跑在 Firebase，Cloudflare 當備援。）

**Firebase（目前正式站）**

```bash
cd $HOME/hermes-git/carlink-site
rm -rf dist && mkdir -p dist
cp index.html favicon.svg .nojekyll dist/
cp public/og.png public/og.svg dist/
cp -R public/shots dist/
firebase deploy --only hosting:carlink-assistant --project travel-collection-34302
```

**Cloudflare Pages（備援，需重新登入）**

```bash
npx wrangler login    # 用 email + 密碼，Google SSO 會無限迴圈
npx wrangler pages deploy dist --project-name carlink-site --branch master
```

⚠️ wrangler 的 OAuth token **只活 1 小時**。拿到後要同一輪把部署做完。

## 驗證（不能只信 "Deploy complete"）

本機連不到 `*.web.app` 與 `*.github.io`（443 timeout，DNS 正常）。所以驗證只能走 Firebase REST API：

```bash
python3 $HOME/.hermes/cache/scratch/fb_verify.py
```

它會列出最新 release 的完整檔案清單與 hash。確認 `/index.html`、`/og.png`、`/shots/*.png` 都在，且 `releaseTime` 是剛剛。

**不要回報「我驗過網站開得起來」** —— 只能說「部署成功、API 顯示檔案已上，但我這台連不到，請你用另一個網路確認」。

## 改文案時的三條鐵則

1. **數字一律以程式碼為準，不是文件。**
   - 斷線確認 **7.5 秒**（`CarBluetoothReceiver.java:30` 的 `CONFIRM_MS`）
   - 定位暖機上限 **5.5 秒**（`CarBluetoothReceiver.java:222` 的 `LocationFix.get(app, 5_500L)`；拿到好點會提前返回）
   - 室內判定：定位年齡 > 60 秒 或 精度 > 150 m（`CarBluetoothReceiver.java:32,36`、`ParkingRecorder.java:51`）
   - 備援回顧窗口 **6 小時**（`:42`）
   - 歷史紀錄 **50 筆**（`ParkingStore.java:17`）
   - APK **595 KB**（609,492 bytes，v2.8；v2.3 是 588 KB）
   - Android 12 以上用 `LocationManager.FUSED_PROVIDER`（`LocationFix.java:162`），以下退回 GPS＋NETWORK
   - INTRO.md 寫的 547 KB / 10 秒 / OpenStreetMap 全部過時，不要引用
2. **圖資是內政部國土測繪中心（wmts.nlsc.gov.tw），不是 OpenStreetMap。**
   osmdroid 只是地圖元件，底圖是 NLSC。
3. **不要寫「完全離線／零連網」。** 停車資料不上傳，但地圖圖磚會連 NLSC。

## 截圖怎麼來的

Android 模擬器（AVD `carlink`，1080×1920）跑 v2.3，`adb screencap` 截圖後：
- 主畫面的真實停車座標用 PIL 塗掉並重繪「精度約 5 公尺」（隱私）
- 全部縮成 720 寬（2x for 360 CSS px）

要重截：`$HOME/Android/sdk/platform-tools/adb` + AVD `carlink`（JDK 17 在 `$HOME/jdk/jdk-17.0.21.1+2/Contents/Home`）。

## 驗證過的東西

- 390 / 768 / 1024 / 1440 四個寬度：無橫向溢出、標題無孤字
- 13 組文字／背景對比全數通過 WCAG AA
- 觸控目標 ≥ 40px、手機版權限表已改堆疊卡片
- sticky header 錨點跳轉有 `scroll-margin-top: 88px`
- `placeholder_scan.py`：0 個佔位字
