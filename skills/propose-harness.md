# Skill: propose-harness（Evolver 的標準提案格式）

## 用途
Evolver 完成分析後，必須用此格式產出 proposal，存至 `archive/meta-runs/`。
Supervisor 審閱後決定是否進入 `skills/apply-harness.md` 落地流程。

## 觸發條件
- Evolver 被召喚，且已讀完「強制輸入三件套」
- Supervisor 要求 Evolver 提案某個 harness 改版

## Proposal 模板

```markdown
# Harness Proposal — <TARGET-FILE> — <DATE>

## 元資料
- 提案人：Evolver（CARD-XXX）
- 目標 harness 檔：`<path/to/file.md>`
- 當前版本行數：<N> 行
- 相關 trace：`trace/<date>.jsonl` 行 <N1>–<N2>

## 觀察到的問題
<!-- 每條問題必附 trace 證據（卡號 + 行為描述） -->
1. **問題描述**（trace 證據：CARD-XXX，action: <xxx>）
2. **問題描述**（trace 證據：CARD-XXX，action: <xxx>）

## 候選改版

### 候選 A：<標題>
<!-- 附完整 diff 或新版草稿 -->
```diff
- 舊內容
+ 新內容
```
說明：為什麼這樣改

### 候選 B：<標題>
<!-- 附完整 diff 或新版草稿 -->
```diff
- 舊內容
+ 新內容
```
說明：為什麼這樣改

## 對齊原則檢查（7 條逐一勾選）
| # | 原則 | 候選 A | 候選 B |
|---|------|--------|--------|
| 1 | L4/L5 與 L2/L3 分層 | ✅/❌ 說明 | ✅/❌ 說明 |
| 2 | 狀態沉澱為文件 | ✅/❌ | ✅/❌ |
| 3 | 給 AI 足夠執行空間 | ✅/❌ | ✅/❌ |
| 4 | Context 管理有意識 | ✅/❌ | ✅/❌ |
| 5 | 異步執行是預設 | ✅/❌ | ✅/❌ |
| 6 | 頻繁有益的壓縮 | ✅/❌ | ✅/❌ |
| 7 | 介入點刻意選擇 | ✅/❌ | ✅/❌ |

## 預計影響面
- 直接影響：`<file1>`, `<file2>`
- 間接影響（可能需要連動更新）：`<file3>`
- 不影響：`src/`, `tests/`, `CLAUDE.md`

## 建議的 benchmark 驗證卡
<!-- 建議 Supervisor 開一張什麼卡來驗證 proposal 效果 -->
建議開：`IntegrationTester` 卡，驗收條件：<描述>

## Evolver 建議採用
候選 X，理由：<1–2 句>
```

## 紅線（propose-harness 操作限制）
- 每份 proposal 只針對 **1 個目標 harness 檔**
- 改動範圍 ≤ 2 個檔案（含連動）
- 不可在 proposal 中直接執行任何 write 操作
- 對齊原則表不可留空白行（每格必填）

## 產出路徑規範
```
archive/meta-runs/proposal-<YYYYMMDD>-<target-basename>.md
```
範例：`archive/meta-runs/proposal-20260414-dispatch-executor.md`
