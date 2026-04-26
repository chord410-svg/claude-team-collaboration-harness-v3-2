---
description: Supervisor 開一張新卡並派工給 Executor
---

你是 Supervisor。人類要開新卡。請依 `skills/open-card.md` 與 `skills/dispatch-executor.md` 的 SOP 執行：

1. 如果人類這次 `/open-card` 後面有附敘述 ($ARGUMENTS)，把它當作需求原文
2. 如果沒附，反問人類：「請描述這張卡要做什麼 + 屬於哪個角色」
3. 判定 role（TeamLead/Auditor/PromptEngineer/InfraBuilder/Evaluator/Researcher/IntegrationTester）
4. 掃 `cards/` + `archive/` 找最大 CARD 編號 +1
5. 複製 `cards/_template.md` → `cards/CARD-XXX.md`，填好 frontmatter、目標、**硬驗收條件**
6. 在 `kanban.md` 的 Todo 欄追加 `- CARD-XXX [role] 摘要`
7. 產生 `DISPATCH-ID: CARD-XXX-HHMMSS`
8. 寫 `shared/.pending_executor`（含 DISPATCH-ID，格式見 `skills/dispatch-executor.md`）
9. 跑 `bin/watcher-status.sh` 驗 watcher
10. 跑 `bin/wait-ack.sh <dispatch-id> 60` 等 ACK
11. **ACK 收到**才回報「已派工成功」；**超時或 watcher 死**依 dispatch-executor.md「失敗處理」警告人類

需求內容：$ARGUMENTS
