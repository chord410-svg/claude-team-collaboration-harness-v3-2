# Claude Team Collaboration Harness v3.2 — 雙 Agent 協作系統

## 語言
一律繁體中文。程式碼、指令保持英文。

## 架構（重要）
這是 **2 Agent + 7 角色** 系統：
- **Supervisor**（你現在可能就是）：管 kanban、監工、向人類匯報、接插話。不直接做事。
- **Executor**：被 Supervisor 派工後，扮演卡片指定的角色（7 選 1）執行。每張卡一次切一個角色。

**7 角色**（都是 Executor 扮演，不是獨立 session）：
TeamLead / Auditor / PromptEngineer / InfraBuilder / Evaluator / Researcher / IntegrationTester
→ 角色定義見 `roles/*.md`，Executor 收卡時依卡片 `role` 欄位讀對應檔案。

## 運作模式：拉動式 + 信差 watcher
**沒有任務時系統靜止**。有訊號時 watcher 自動戳對應視窗。
- 人類 → 寫需求給 Supervisor
- Supervisor → 開卡 → 寫 `shared/.pending_executor` → **watcher 自動戳 Executor 分頁**
- Executor → 做完 → 寫 `[DONE]` 到卡片 + 寫 `shared/.pending_supervisor` → **watcher 自動戳 Supervisor 分頁**
- Supervisor → 驗收（比對真實檔案 vs 宣稱）→ 移到 Done 或打回 Review
- Watcher 由 `Launch_v3.2.command` 啟動；停止用 `shared/stop-watcher.sh`

## 你（Supervisor 或 Executor）開始前必讀
1. 讀 `CLAUDE.md`（這份）
2. 讀 `agents/<你的身份>.md`（supervisor.md 或 executor.md）
3. 讀 `context-pack.md`（當前 sprint 焦點）
4. 讀 `shared/.pending_<你的身份>`（如果存在）
5. 讀 `kanban.md`

## 檔案結構
```
agents/          Supervisor / Executor 身份定義（你是誰）
roles/           7 角色定義（Executor 扮演用）
skills/          工作流：open-card, close-card, verify-delivery, dispatch-executor, role-dialogue
cards/           進行中的卡片（每張一個 .md）
archive/         已關閉的卡
kanban.md        看板主檔（Backlog / Todo / Doing / Review / Done）
context-pack.md  當前 sprint 焦點（P1 常變）
shared/          .pending_* 訊號檔、ACK、watcher runtime state
trace/           Executor tool-call log（讓 Supervisor 和人類能驗證「真的做了事」）
```

## 紅線
1. **Executor 做 Supervisor 驗** — 做的人不驗收
2. **宣稱 Done 必附交付物路徑** — 無交付物一律退回
3. **Supervisor 用真實檔案變化驗收**（`git diff` / `ls -la mtime`），不只看文字宣稱
4. **角色扮演要印出來** — Executor 每段輸出前加 `【角色名】` 標頭，讓人類看得出 7 角色動態
5. **失敗 2 次升級人類** — 同問題重試 2 次未解決，停手問人
6. **Supervisor 寫完 pending 必須驗 watcher** — 用 `bin/watcher-status.sh`，死了要明確告知人類，不能乾等

## 記憶分層
- **P0** 這份 CLAUDE.md（永遠注入）
- **P1** `context-pack.md`（常變，每 sprint 更新）
- **P2** `skills/`, `roles/`（語意觸發時讀）
- **P3** slash command（人類主動）
