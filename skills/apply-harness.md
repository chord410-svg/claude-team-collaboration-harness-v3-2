# Skill: apply-harness（Supervisor 把批准的 proposal 落地）

## 用途
Supervisor 決定採用某份 proposal 後，用此 skill 執行落地流程。
含：InfraBuilder 派工 → Frontier 更新 → 差異歸檔 → rollback 預備。

## 觸發條件
- Supervisor 已閱讀並批准 `archive/meta-runs/proposal-*.md` 中的某個候選
- 人類已確認（口頭或卡片批注）

## 執行步驟

### Step 1：確認 apply 範圍
```
讀 proposal → 確認採用候選 X
列出要改的檔案清單（≤2 個）
確認排除清單：CLAUDE.md、agents/*.md、cards/、kanban.md 不在清單內
```

### Step 2：備份舊版
```bash
# Supervisor 執行或派 InfraBuilder 執行
cp <target-file> archive/meta-runs/backup-<YYYYMMDD>-<basename>-prev.md
```
**備份必須在任何修改前完成。**

### Step 3：開 InfraBuilder 卡執行替換
派工格式：
```
ROLE: InfraBuilder
INSTRUCTION: 依 archive/meta-runs/proposal-<DATE>-<TARGET>.md 候選 X，
  替換 <target-file>。
  備份已存在：archive/meta-runs/backup-<DATE>-<basename>-prev.md
  不得修改其他檔案。
  完成後寫 [DONE] + diff 輸出。
```

### Step 4：更新 Frontier
```
讀/建 knowledge/harness-frontier.md
追加一筆記錄：
  - date: <YYYY-MM-DD>
  - target: <file>
  - proposal: <proposal path>
  - candidate: <A/B>
  - reason: <1 句>
  - prev_backup: <backup path>
```

### Step 5：差異歸檔
```bash
diff archive/meta-runs/backup-<DATE>-<basename>-prev.md <target-file> \
  > archive/meta-runs/diff-<DATE>-<basename>.patch
```

### Step 6：驗收確認
- 通知 IntegrationTester 執行驗證卡（來自 proposal 的「建議驗證卡」）
- 若驗收通過 → 流程結束
- 若驗收失敗 → 進入 Rollback 流程（見下方）

---

## Rollback 步驟（驗收失敗時）

```bash
# Step R1：還原備份
cp archive/meta-runs/backup-<DATE>-<basename>-prev.md <target-file>

# Step R2：標記 Frontier 該筆為 ROLLED_BACK
# 在 knowledge/harness-frontier.md 對應行加 status: ROLLED_BACK

# Step R3：通知 Supervisor + 記錄原因
# 在 proposal 檔末尾追加：
# ## Rollback 記錄
# date: <YYYY-MM-DD>
# reason: <驗收失敗的具體問題>
```

Rollback 完成後系統回到 apply 前狀態，無任何淨變化。

---

## 紅線（apply-harness 操作限制）
1. **Supervisor 批准前不得執行 Step 3**（InfraBuilder 派工）
2. **Step 2 備份是前置條件**，跳過即違規
3. **不得在 apply 過程中擴大改動範圍**（嚴格照 proposal 候選）
4. **不改 CLAUDE.md、agents/*.md、kanban.md**
5. **一次 apply 只處理一份 proposal**

## 產出物清單
| 產出 | 路徑 |
|------|------|
| 備份 | `archive/meta-runs/backup-<DATE>-<basename>-prev.md` |
| diff patch | `archive/meta-runs/diff-<DATE>-<basename>.patch` |
| Frontier 更新 | `knowledge/harness-frontier.md` |
| InfraBuilder 卡 | `cards/CARD-XXX.md` |
