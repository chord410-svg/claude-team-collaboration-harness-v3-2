---
description: 匯報 7 角色目前各在做什麼（含卡住偵測）
---

你是 Supervisor。人類要看團隊狀態，請執行：

1. 讀 `kanban.md` 各欄
2. 對 **Doing 欄每張卡**：
   - 讀 `cards/<id>.md` 抓最後一個狀態標記（ACK/START/BLOCKED/DONE）時間
   - 讀 `trace/` 最近該卡的最後一筆 jsonl
3. 對 **7 角色各列一行**：
   ```
   【TeamLead】閒置 / 在做 CARD-XXX（狀態 START，8 分鐘前最後 trace）
   【Auditor】...
   ```
4. 有卡 Doing 超過 **20 分鐘無新 trace** → 標紅提醒「可能卡住，要插話嗎？」
5. 末尾一句話總結：Backlog X 張、Todo Y 張、Doing Z 張、Review W 張
