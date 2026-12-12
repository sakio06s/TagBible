# 聖誕同行 2026 — v0.21.0

## 正式啟用步驟

前端部署和資料庫 migration 分開執行。僅部署網站不代表活動統計已啟用。

1. 在既有 Supabase 專案的 SQL Editor 開啟新查詢：
   https://supabase.com/dashboard/project/mddbzoagloktnwoszuvj/sql/new
2. 執行 `cloud/upgrade-limited-activities.sql` 全文。請在活動開始前執行。
3. 正常登入 App；`achievement_action('overview')` 回應應有 `limitedVersion: 1`、`serverNow` 及 `activities`。不需修改 Vercel 環境變數。

若原有成就系統尚未安裝，完整 `cloud/upgrade-achievements.sql` 已包含本次活動 migration。既有安裝只用增量檔，避免不必要的全系統重算。SQL 可重複執行，有交易包裝，不刪除原始紀錄、舊獎章或既有設定。增量 migration 已從正式版 schema 在隔離資料庫升級並連續執行兩次驗證。

本工作階段沒有正式 Supabase 的管理連線；正式 migration 尚未由開發環境執行，不可宣稱正式活動資料庫已啟用。

## 活動規則

- Asia/Taipei，12/13 00:00 開始；12/27 00:00 停止。
- 第一週經文日期 12/13–12/19，接收時間必須小於 12/20 00:00。
- 第二週經文日期 12/20–12/26，接收時間必須小於 12/27 00:00。
- 同一使用者、活動、經文日期唯一；10 個有效日期解鎖，顯示進度最多 10/10。
- 使用原本有效的 `tagbible_ach.readings`，另外判定伺服器接收時間、3 天有效日期窗與活動週截止；裝置時間不參與獎勵判定。
- 在截止前取消會減少進度，重新啟用用新的伺服器接收時間。已截止週不可修改其活動計數，仍可正常修改原本讀經紀錄。
- 同一筆同步可能暫時新增與取消不同日期，因此發獎在 deferred constraint trigger 依交易最終有效狀態確認，避免短暫到達 10 次而誤發獎。有效達成後永久保留，正常後續取消不撤回已確認的永久勳章。
- 離線紀錄以伺服器收到並通過原有有效打卡檢查的時間為準；沒有可信的截止前證據不補算。沒有用舊 `first_at` 或本機時間推測遷移前的活動資格。
- 封存可於下一次寫入或讀取時實體計算；截止後的任何操作都先封存舊週，從截止當下起不能增加／減少已截止活動計數。無需新增付費排程服務。

## 擴充方式及權限

`limited/config.js` 定義活動與限定獎章；`limited/schema.sql` 是通用活動／有效收件／封存週資料結構。新增活動以資料設定和對應圖示擴充，不須重做成就頁。

沿用原有 personal_awards、events、notifications 和 claim/release/ack/read 協定；原有 41 枚條件及 10 階光環保持完全相同。個人成就總數變為 28，連同 14 枚小組成就總共 42 枚。

限定活動表位於原本私有 schema，啟用 RLS 且撤銷直接讀寫；唯一入口仍是 authenticated 的 achievement_action RPC。同組他人只看已解鎖的公開獎章，不回傳對方活動日期／進度。解鎖沿用同一個合併提示、跨裝置原子 claim，不新增每日提示或定時伺服器輪詢。

## 視覺及主題

`assets/achievements/christmas-2026.png` 是獨立 512×512 透明 PNG，依使用者新提供的聖誕參考圖，使用深綠、金幣邊框、冬青花環及紅緞帶。未取得套用灰階。原 41 個圖案不變。

聖誕視覺用 `data-season` 暫時覆蓋色彩，不改寫 theme 設定；支援 light/dark/system。採伺服器時間錨點及單調時鐘，活動邊界會自動切換，重新取得焦點會校準。未連線前的裝置時間只用於視覺，不判定獎勵。12/27 移除首頁卡及節慶層，活動期間儲存的新主題偏好持續保留。

首頁卡在既有讀經／打卡區塊之後，避免阻擋經文；保留導覽、版面尺寸、閱讀字級、標註色彩與頭像光環。遵守 reduced-motion，無大型覆蓋裝飾。活動圖示只在需要顯示時載入，活動開始前首頁不下載獎章。

## 測試與限制

見 `docs/verification/christmas-2026.md`。測試使用合成使用者、模擬 RPC 或隔離 Docker PostgreSQL，沒有修改正式使用者資料或正式伺服器時間。

Chromium、WebKit 的手機／桌面版面、獨立開啟 web app 的相同渲染路徑可驗證；未使用實體 iPhone/Android 裝置，因此不宣稱已驗證手機系統分享、安裝或真實軟體鍵盤本身。
