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

需要 wrangler 已登入（`npx wrangler whoami`）。若 token 過期：

```bash
npx wrangler login     # 會開瀏覽器，要點 Allow
```

**不要前景跑 `wrangler login`** —— 它等 localhost:8976 callback，前景會被 timeout 砍掉。
用背景跑，再從 log 撈授權網址貼給人點（詳見 skill `cloudflare-pages-ops`）。

## 改文案時的三條鐵則

1. **數字一律以程式碼為準，不是文件。**
   - 斷線確認 **7.5 秒**（`CarBluetoothReceiver.java:28` 的 `CONFIRM_MS`）
   - 室內判定：定位年齡 > 45 秒 或 精度 > 100 m（`CarBluetoothReceiver.java:31,34`）
   - 備援回顧窗口 **6 小時**（`:40`）
   - 歷史紀錄 **50 筆**（`ParkingStore.java:17`）
   - APK **588 KB**（602,140 bytes，v2.3）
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
