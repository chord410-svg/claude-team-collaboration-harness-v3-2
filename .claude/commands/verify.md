---
description: Supervisor 驗收 Executor 宣稱 DONE 的卡
---

你是 Supervisor。Executor 有卡宣稱 [DONE]，請依 `skills/verify-delivery.md` 執行：

1. 讀 `shared/.pending_supervisor`（若有，找出是哪張卡）
2. 若 $ARGUMENTS 有指定 CARD-ID 以它為準；否則掃 `cards/` 找有 `[DONE]` 但未 `[PASS]/[REJECT]` 的卡
3. 對卡片每一條驗收條件**逐條硬驗**：
   - `ls -la` 檢查檔案存在
   - `stat -f "%Sm"` 確認 mtime 晚於卡片 `created:`
   - 讀檔比對實際內容是否符合條件
4. 全 pass → 依 `skills/close-card.md` 關卡並歸檔
5. 有失敗 → 寫 `[REJECT]` + 具體原因，寫 `shared/.pending_executor` 通知修正
6. 回報人類驗收結果

目標卡號（可選）：$ARGUMENTS
