# Skill: verify-delivery（Supervisor 驗收）

**核心原則：看檔案，不看嘴砲。**

## 驗收分級（先分級，再走步驟）

Executor 交卡後，Supervisor 先依「實機依賴度」分級：

| 級別 | 判準 | 是否可直接 PASS |
|---|---|---|
| **PASS** | 驗收條件全部可在本機靜態驗證（檔案、行數、pytest、grep） | ✅ 可 |
| **PASS-CODE** | 程式碼驗收全過，但**實機截圖/端到端鏈路**需要人類起 server / 瀏覽器 / 外部服務 | ⚠️ 暫緩 PASS，看下方閘門 |
| **BLOCKED-RUNTIME** | 與 PASS-CODE 同，但 Executor 主動標（本質相同） | ⚠️ 同上 |
| **REJECT** | 任一驗收條件 fail | ❌ 退回 |


> **gate log**：驗收分級確定後執行 `bin/log-gate-fire.sh 3-grade CARD-XXX <PASS|PASS-CODE|REJECT>`。

## 同 flow 連續 BLOCKED 閘門（硬性）

**規則**：當**同一 flow** 連續 ≥ 2 張卡處於 PASS-CODE / BLOCKED-RUNTIME 狀態（實機未驗），Supervisor 派下一張卡前必做以下 1 項：

1. **優先**：主動要求人類先實機驗**最早那張**，拿到人類 OK 再派下一張
2. **次選**：若人類短期無法實測 → 下一張卡必須**縮小範圍**（不要再動同 flow 的新程式碼；或改派不依賴實機的卡如資料 audit / 純文件）
3. **最差**：硬派下一張前，在匯報給人類的訊息中**明寫 risk level**：「連續 N 張未實機，若方向錯則累積 M 張要退回」

**判斷「同 flow」**：卡片的目標檔路徑前綴或 spec 段落若有 ≥ 50% 重疊，視為同 flow。

**紅線**：連續 ≥ 3 張 BLOCKED-RUNTIME 同 flow 還硬派第 4 張 → 直接升級人類，停派。
> **gate log**：閘門觸發 → `bin/log-gate-fire.sh 4-same-flow CARD-XXX fire`；未達條件 → `... skip`。

## 紅線 A：症狀驅動驗收（硬性）

**觸發條件**：任一卡片已 PASS 或 PASS-CODE 關閉後，人類回報「症狀未消 / 還是一樣 / 沒效果」≥ 1 次。

**停派規則**：禁止在拿到**真實錯誤訊息**之前，派出任何「基於假設原因」的修補卡。

**真實錯誤訊息定義**（至少須提供一項）：dev console 紅字 / log 檔 stack trace / error 截圖 / server response error code 等**可驗證的具體訊號**。不接受「我覺得是 X」「可能是 Y」等假設性描述。

**升級規則**：若連續 2 張 PASS 但症狀仍未消 → 立即升級人類，改派 **Auditor / Researcher** 卡做根因調查；**不得**再派 hot-fix 類工程卡。

**反例（CC CARD-219/220/221 三輪盲修）**：Tauri 白屏 → 派 CARD-219 hot-fix（假設原因 A）→ PASS → 症狀未消 → 派 CARD-220（假設原因 B）→ PASS → 未消 → 派 CARD-221 → PASS → 未消。三張卡全 PASS、從未 REJECT，最後靜態盤點才發現 tauri build CLI 從未跑過（binary 沒 embed dist）。根源：**症狀未消時未停手，持續派假設型修補卡**。
> **gate log**：症狀回報觸發 → `bin/log-gate-fire.sh 5-symptom CARD-XXX fire`；無症狀回報 → `... skip`。

## 紅線 B：工程卡跳過 TeamLead 防呆（硬性）

**觸發條件**：卡片 spec 含有「對齊外部 user-facing 系統」的需求（範例：legacy UI / 舊版 UI / 其他 repo / 既有產品畫面 / 客戶提供的截圖）。

**判定 user-facing**：若驗收條件能用「test 綠 + 檔案改了 + section render」這類靜態條件全通過，但實際上使用者打開產品會看到不對的結果 → 就是 user-facing 對齊需求，適用本紅線。

**強制前置**：必須先派 **TeamLead 卡做 Baseline Audit 三層盤點**（UX 基準層 / 資料層 / codebase 層），才可派 InfraBuilder / PromptEngineer 等工程卡；**禁止跳過 TeamLead 階段直接派工程卡**。

**反例（example-webapp CARD-048）**：直接派 BackendDev 補 BA 族資料，未先派 Architect 做 legacy UI 整體 baseline audit → `buildPriceRow type=service` 早 return 把 BA 單價全吃掉，D-S-OT 整個沒抓，stepper 沒做。工程卡跳過 TeamLead baseline audit 階段是根源。
> **gate log**：紅線 B 觸發（無 TeamLead 前置）→ `bin/log-gate-fire.sh 6-skip-architect CARD-XXX fire`；有 TeamLead 前置 → `... skip`。

## 步驟
1. 讀卡片 `[DONE]` 行列出的交付物路徑
2. 對每一條驗收條件逐一比對：
   - 檔案存在？`ls -la <path>`
   - 檔案 mtime 晚於卡片 `created` 時間？（代表這次真的有動）
   - 內容符合條件？（行數、段落、API 回傳...）
3a. 全 pass → 必執行 `bin/kanban-sync.sh CARD-XXX`（自動 mv archive + 更新 kanban；transactional + rollback；本步**不可省略**）
   ```bash
   bin/kanban-sync.sh CARD-XXX
   ```
3b. sync 成功後 → 必執行 `bin/pass-commit.sh CARD-XXX`（git commit 規範類變動 + tag CARD-XXX-PASS；無變動則 skip 不創 empty commit；本步**不可省略**）
   ```bash
   bin/pass-commit.sh CARD-XXX
   ```
3c. 若卡片符合 uf-judge mandatory trigger（見 `skills/llm-judge-uf-verify.md`）→ **必須** spawn LLM-as-judge sub-agent；`.gates-trigger.log` 無 `uf-judge` fire event 不得 close-card；hold/reject 升級人類
4. 有一條 fail → 在卡片 `Review 回饋` 區塊寫：
   ```
   [REJECT] HH:MM
   - 驗收條件 2 失敗：roles/auditor.md 行數 87，超過 80
   - 請修正後重新 [DONE]
   ```
   移卡回 **Todo**（或留 Review 等 Executor 修），寫 `shared/.pending_executor` 通知。

## 退回 2 次還不過
停手，告訴人類：
> CARD-XXX 已退回 2 次仍未通過驗收，需要你介入決策。

不要再退第 3 次，那代表需求或角色能力有落差，要人類判斷。

## 檔案 mtime 檢查快捷
```bash
stat -f "%Sm" -t "%Y-%m-%d %H:%M" <file>
```
與卡片 `created:` 比。若更早 → 這個檔案不是這張卡做的，驗收不算數。
