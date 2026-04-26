# Skill: dispatch-executor（派工給 Executor）

## 關鍵原則
**「watcher ALIVE」≠「派工成功」**。真正代表 Executor 接單的是 **ACK 檔**。
派工流程必須等到 ACK 才回報成功，否則視為失敗。

## 派工步驟

1. **產生 dispatch-id**：格式 `CARD-XXX-HHMMSS`（正式卡）或 `INT-HHMMSS`（插單）
2. **寫入 `shared/.pending_executor`**（正式派工格式）：
   ```
   DISPATCH-ID: CARD-013-153042
   CARD-ID: CARD-013
   ROLE: PromptEngineer
   CARD-FILE: cards/CARD-013.md
   INSTRUCTION: 請讀卡片目標，依驗收條件交付。
   DISPATCHED-AT: 2026-04-13 15:30:42
   SNAPSHOT: logger.py 已存在；5 模組已注入；只差 test_gui_smoke.py
   ```
   **SNAPSHOT 欄位（選填）**：限 1 行，≤ 100 字。Supervisor「確實知道相關現況」時填（例：哪些檔案已存在、哪些尚缺），否則省略，由 Executor 自行探索。目的：讓 Executor 冷啟動時有狀態快照，減少探索開銷（對齊「狀態→文件」原則）。
3. **驗 watcher 健康**：跑 `bin/watcher-status.sh`
   - DEAD / STALE → 跳到「失敗處理」
4. **等 ACK**：跑 `bin/wait-ack.sh CARD-013-153042 60`
   - 回 0 → 派工成功，回報人類「已派 PromptEngineer（CARD-013），Executor 已 ACK」
   - 回 1（timeout）→ 跳到「失敗處理」

## 中途插單格式
```
DISPATCH-ID: INT-153512
INTERRUPT: Researcher
INSTRUCTION: 讀 <url> 並把重點寫到 context-pack.md
DISPATCHED-AT: 2026-04-13 15:35:12
```
同樣要等 ACK。

## 失敗處理（watcher 死 或 ACK 超時）
**先診斷，再告知人類**：

1. 查 watcher log，判斷 poke 是否送出：
   ```bash
   tail -20 shared/watcher.log | grep "poke\|failed\|poking"
   ```
2. 根據診斷結果判讀：
   - `poke_tab failed for Executor`（或類似）→ **pane 名稱不符**
   - `poking Executor` 有出現 → poke 送出，Executor 端問題
   - log 無 poke 記錄 → watcher 未偵測到 pending 變化

明確警告人類，給**三個**修復選項（依診斷結果標記建議項）：
> ⚠️ 派工未收到 Executor ACK（原因：ACK timeout 60s）
> 診斷：`<poke_tab failed — pane 名稱不符 / poke 送出但未 ACK / watcher 未記錄 poke>`
> 請擇一：
> 1. 若診斷為「pane 名稱不符」→ 確認 `shared/watcher.sh` 搜尋字串符合 Executor pane 實際名稱
> 2. 若 watcher DEAD/STALE → 跑 `bin/watcher-ensure.sh` 重啟後我重新派工
> 3. 若 poke 已送出但無 ACK → 到 Executor 視窗輸入 `/pull` 手動拉卡
>
> 在你處理前，這張卡不會被執行。

**絕對不要**寫「已派工成功」或「去 Executor 視窗按 Enter」—— 那是舊版措辭，會誤導判斷。
