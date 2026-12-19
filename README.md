# 藍牙車聯助手 — 一頁式說明網站

正式站：**https://carlink-assistant.web.app**（Firebase Hosting）
程式碼：`yangbubu1978-web/carlink-site`　APK 原檔：GitHub Releases

## 這是什麼

`index.html` 單檔（CSS 內嵌、零外部依賴、零 CDN、零 JS 框架），配三張實機截圖與一張社群分享卡。
設計色彩沿用 App 本身的日系「和モダン」色票，不是套版。

## 檔案

```
index.html          整個網站（HTML + CSS），約 42 KB
favicon.svg         站台圖示（藍染底定位釘）
public/og.png       1200×630 社群分享卡（FB / X 用這張）
public/og.svg       分享卡的 SVG 母檔
public/shots/       三張實機截圖（720×1280，已遮掉真實停車座標）
apk/                歷代 APK 原檔（版本與大小的真相來源）
scripts/            build / preview / deploy / verify / apk-info
scripts/legacy/     舊的 Cloudflare Pages 部署腳本（備援已停用）
AGENTS.md           給 AI agent（Antigravity 等）的工作規矩
.firebaserc         釘住 project＝travel-collection-34302
```

## 日常流程

```bash
bash scripts/build.sh     # 重建 dist/
bash scripts/preview.sh   # http://localhost:8080 本機預覽
bash scripts/deploy.sh    # 部署正式站（要互動確認，-y 可略過）
bash scripts/verify.sh    # 線上 hash / 資產 / APK 連結 / 分享卡，全綠才算上線
bash scripts/apk-info.sh  # 印出 apk/ 裡最新那顆的版本與 KB（改文案前先跑）
```

`dist/` 是產物，不要手改。

## 驗證（不能只信 "Deploy complete"）

`scripts/verify.sh` 直接打線上，比對：

- 首頁 HTTP 200
- 線上 `index.html` 的 sha256 與本機一致（這是最硬的一條）
- `favicon.svg` / `og.png` / 三張截圖都 200
- 線上宣告的版本字串與檔案大小
- 下載按鈕指向的 GitHub Release APK 可下載
- `og:image` 可讀（分享卡；曾指向已停用的 pages.dev 而 522）

以前本機連不到 `*.web.app`（443 timeout），2026-12-15 實測**已可正常連線**，所以驗證不再需要繞 Firebase REST API。

## 改文案時的三條鐵則

1. **數字只能有一個真相來源：`apk/` 裡最新的那顆 APK。** 跑 `scripts/apk-info.sh` 量。
   ⚠️ App 原始碼（`$HOME/hermes-git/carlink-assistant`）：v2.4–v2.9 只有 Drive source zip；v3.0、v3.1 已於 2026-12-18 匯入 git（`b177b0b`、`d9755b6`）。原始碼 zip 本機副本放 `$HOME/Downloads/carlink/`。網站目前引用的數字是 v3.1 對應值：
   - 斷線確認 **7.5 秒**（`CONFIRM_MS` 在 v2.3 原始碼裡確實是 `7_500L`，可信）
   - 定位暖機上限 **5.5 秒**、室內判定 **60 秒 / 150 公尺**、備援回顧 **6 小時**：原始碼沒進 git，只有 APK，改動前先問雅布大人
   - 歷史紀錄 **50 筆**（`ParkingStore.java:17`，v2.3 原始碼可信）
   - 「鎖定時自動點亮螢幕」開關預設開啟、連上車機時短暫亮屏 **2.5 秒**、解鎖輪詢 **0.3 秒**（v3.0 原始碼可對帳：`UnlockLaunchWatcher.java`、`Prefs.java`）
   - APK **696 KB（712,897 bytes，v3.1 debug 簽章）**；v3.0 release 是 598 KB（612,688 bytes，簽章 `ee04bc45…`）→ v3.1 簽章不同，不能直接覆蓋，要卸載重裝
   - 舊的 `INTRO.md` 寫 547 KB / 10 秒 / OpenStreetMap，全部過時，不要引用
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
