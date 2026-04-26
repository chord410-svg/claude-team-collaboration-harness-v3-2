<!-- source-version: v3.2-CARD-088 2026-04-25 -->
# Skill: llm-judge-uf-verify（LLM-as-judge user-facing 驗收）

治 CARD-048 類根因：驗收條件全靜態通過，但 user-facing 實際壞掉。
**Fail-closed + Evidence-required + Mandatory triggers。**

---

## Mandatory Triggers（objective grep，命中任一 → 必跑，close-card 阻塞）

對卡片 `.md` 執行以下 grep，任一命中即觸發：

```bash
grep -qiE "legacy UI|screenshot|截圖|使用者真實|端到端" "$CARD_FILE"     # 關鍵字
grep -qE  "https?://"                            "$CARD_FILE"     # 外部 URL 基準
grep -qE  "\.(html|tsx|jsx|vue)|web_a|web_b|bot/share|renderer\.py|templates/" "$CARD_FILE"  # user-facing 檔
grep -qP  "(BackendDev|FrontendDev|AIEngineer)" "$CARD_FILE" && grep -qE "對齊|對照|比照" "$CARD_FILE"
```

**不命中**任何觸發 → 跳過 uf-judge（純規範卡如 PromptEngineer 寫 supervisor.md 不需跑）。

> **gate log**（skip 時）：`bin/log-gate-fire.sh uf-judge CARD-XXX skip`

---

## Mandatory Evidence（pre-judge artifact，呼叫前必備）

Supervisor 觸發 uf-judge 前**必須**先準備至少一項 evidence artifact：

| 類型 | 範例路徑 |
|---|---|
| 真實截圖 | `/tmp/card-XXX-screenshot.png` |
| 瀏覽器 console log | `/tmp/card-XXX-console.txt` |
| 實際 API response | `/tmp/card-XXX-api-resp.json` |
| curl 抓回 DOM/HTML | `/tmp/card-XXX-dom.html` |
| r.jina.ai 文字輸出 | `/tmp/card-XXX-jina.txt` |

**無 evidence artifact → judge 自動回 `verdict=reject`（missing-evidence），不執行 reasoning。**

---

## 呼叫機制：Agent tool（fail-closed）

Supervisor 使用 Agent tool（`subagent_type="general-purpose"`）spawn sub-agent：

### Prompt 模板

```
你是 user-facing 對齊驗證 sub-agent。**Anchored to observable evidence only.**

任務：
1. 讀卡片：<CARD-FILE>
2. 讀宣稱交付物：<DELIVERABLES-LIST>
3. 讀 evidence artifacts：<EVIDENCE-PATHS>（截圖 / log / DOM）
4. 對照 CARD-048 regression fixture：
   v3.2/knowledge/工程卡-user-facing-對齊盤點-2026-04-25.md §5
   問：本卡是否屬同類「驗收條件全靜態但 user-facing 壞」pattern？

回應 JSON：
{
  "covers_uf": true|false,
  "evidence_cited": ["path1", "path2"],
  "alignment": "high|medium|low|missing",
  "predicted_user_view": "描述 evidence 顯示的 UI 行為（非檔案內容）",
  "card_048_similarity": "high|medium|low|none",
  "concerns": ["..."],
  "verdict": "approve|hold|reject"
}

自動拒絕條件（必觸發 verdict=reject）：
- evidence_cited 為空陣列
- predicted_user_view 全來自卡片 spec 文字（非 evidence 觀察）
- card_048_similarity ≥ medium 但驗收條件未含 user-facing 對齊檢查

紅線：不接受純文字推理。必引用 evidence 檔案內容。
```

### Agent tool 不可用時（fail-closed）

Claude Code Codex / host runtime 不支援 Agent tool → **強制 `hold`，不允許 PASS**。

Supervisor 必須提供等價 fallback 才能解 hold：
1. 人類手動實機驗 + 截圖貼進卡片（`cards/CARD-XXX-evidence.png`）
2. 或：人類確認「此卡無 user-facing 路徑，誤觸 trigger」→ 降級為 skip

---

## 處理 sub-agent 回應

| verdict | 行動 |
|---|---|
| `approve` | close-card 解鎖，可正式 PASS |
| `hold` | 升級人類，附 concerns + evidence_cited |
| `reject` | 退回 Executor，附 evidence vs 宣稱 diff |

---

## Fire-event 記錄

```bash
bin/log-gate-fire.sh uf-judge CARD-XXX <fire|skip|reject> '{"verdict":"...","evidence_count":N}'
```

**Close-card 阻塞**：卡片符合 Mandatory Trigger 且 `.gates-trigger.log` 無 `uf-judge` fire event
→ 不得 close-card，不得 PASS，直到 fire event 存在或人類解鎖 hold。
