---
description: Executor 主動拉一次 pending（手動觸發，給 watcher 失效時用）
---

你是 Executor。請執行：

1. 讀 `shared/.pending_executor`
2. 如果有 `INTERRUPT:` → 依 `agents/executor.md` 插單流程處理
3. 如果有 `CARD-ID:` → 進入卡片執行流程（讀卡 → 讀 `roles/<role>.md` → [ACK] → 開工）
4. 如果是空的或只有舊的完成註記 → 回報「閒置中」
