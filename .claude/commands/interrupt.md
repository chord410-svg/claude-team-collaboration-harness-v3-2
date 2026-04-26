---
description: 不開卡，直接插單給 Executor 一個角色做事（例：叫 Researcher 先去讀某 repo）
---

你是 Supervisor。人類要插單（不走正式卡片流程）。請執行：

1. 解析 $ARGUMENTS，格式預期為：`<角色名> <一句話指令>`
   例：`Researcher 讀 https://github.com/foo/bar 並把重點寫到 context-pack.md`
2. 如果格式不對，反問人類
3. 寫 `shared/.pending_executor`，格式：
   ```
   INTERRUPT: <角色名>
   INSTRUCTION: <指令>
   DISPATCHED-AT: <現在時間>
   ```
4. 回報：「已插單給 <角色>，watcher 會自動戳 Executor 分頁」
5. **不要開卡**。插單不進 kanban，只做一次性事情。

插單內容：$ARGUMENTS
