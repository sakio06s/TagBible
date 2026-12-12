# 聖誕同行 2026 驗收紀錄

| 驗收 | 證據 |
| --- | --- |
| 1–6：開始前、開始、淺／深／系統、結束恢復 | limited-core.cjs、limited-ui.cjs（信任的時鐘錨點跨邊界自動切換，無重載） |
| 7–8：同日期去重、第 10 次發獎 | limited-activities.sql、limited-races.py |
| 9–12：兩週截止前最後一秒、跨週與活動結束後 | limited-activities.sql（含 23:59:59.999999 與 00:00） |
| 13：一般逾時補打卡紀錄仍保留 | limited-activities.sql、既有成就 SQL 全套 |
| 14：取消與重新完成 | limited-activities.sql |
| 15：一次發獎、多裝置競爭 | limited-races.py：10 次唯一計數、一次獎章、兩裝置僅一次 claim；交易最終只有 9 次不誤發 |
| 16–18：永久收藏、分類、未取得者結束後不續得 | limited-activities.sql、limited-ui.cjs |
| 19：同組公開限定勳章、未得不公開 | limited-activities.sql 權限／RPC、limited-ui.cjs |
| 20–21：合併且只顯示一次、前往分類及詳情 | limited-ui.cjs（輸入時延後、與普通獎章同窗、重載不重播） |
| 22：標註、閱讀、留言、頭像不受影響 | annotations.cjs（兩引擎×六 viewport）、presentation.cjs、reply-keyboard.cjs、threaded-replies-ui.cjs、avatars-ui.cjs、achievements-ui.cjs；limited-ui.cjs 比對標註背景／文字顏色 |
| 23：原 41 枚條件及光環 | achievements-core.cjs、既有 SQL 套件、medal-art.cjs；與正式 config 的 41 個定義及 10 階光環逐字比對 |
| 24：手機、桌面及 web app 使用同一渲染 | limited-ui.cjs 320/390/1024px、原 manifest/導航不變；無實體裝置安裝測試 |
| 25：深淺對比與狀態 | limited-ui.cjs 深淺截圖；節慶小字／標示配色對比檢查，減少動態效果支援 |

執行方式（現有 Playwright 安裝）：

```
node tests/limited-core.cjs
node tests/achievements-core.cjs
node tests/medal-art.cjs
node tests/achievement-verses.cjs
sh tests/achievements-db.sh
docker exec -i tagbible-resolution-test psql -U postgres -v ON_ERROR_STOP=1 < tests/limited-activities.sql
python tests/limited-races.py
node tests/limited-ui.cjs
node tests/achievements-ui.cjs
node tests/annotations.cjs
node tests/presentation.cjs
node tests/reply-keyboard.cjs
node tests/threaded-replies-ui.cjs
node tests/avatars-ui.cjs
```

隔離環境另測從正式版 cloud/upgrade-achievements.sql 升級，再連續執行增量 migration 兩次，並跑活動 SQL 與雙裝置競爭測試。正式 Supabase migration 仍需管理者執行。
