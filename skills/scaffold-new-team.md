# Skill: scaffold-new-team（建立新 Claude team）

## 何時觸發
Supervisor 收到「幫我建一個新 team 叫 `X`」或「建立新 team，目標是 Y」類請求時，派 **InfraBuilder** 執行本 skill。

## 步驟

1. **確認 name 與目標**（Supervisor 向人類確認）
   - `<name>`：未來 team 的資料夾名稱（英文/中文皆可，不能有特殊字元）
   - `<目標>`：一句話描述這個 team 的目標（會寫進 CLAUDE.md 首句）

2. **派 InfraBuilder 執行**
   ```bash
   bash bin/scaffold-new-team.sh "<name>" "<目標>"
   ```
   - script 會在 `${CLAUDE_TEAM_ROOT:-~/Desktop/claude-teams}/<name>/` 建立完整骨架並 `git init`
   - 成功後 stdout 印出確認訊息

3. **回報人類**
   - 告知「新 team 已建在 `${CLAUDE_TEAM_ROOT:-~/Desktop/claude-teams}/<name>/`」
   - 提示人類到控制中心按 popup 確認加入

## 自動撞名排除

| 條件 | 錯誤訊息 | 行為 |
|------|----------|------|
| name 開頭 `.` | `team 名稱不能以 '.' 開頭` | exit 1 |
| name 含 `legacy` | `team 名稱不能含 'legacy'` | exit 1 |
| name 等於 `team-control-center` | `team 名稱不能為 '...'` | exit 1 |
| 目標資料夾已存在 | `已存在，請換一個 team 名稱` | exit 1 |

## 骨架內容（v3.2 copy 集合）

```
<name>/
├── CLAUDE.md                  # 首句：這個 team 的目標：<目標>
├── agents/
│   ├── supervisor.md          # copy v3.2
│   └── executor.md            # copy v3.2
├── roles/                     # copy v3.2 全部 7 個 *.md
├── skills/                    # core：open-card / close-card / dispatch-executor / role-dialogue / verify-delivery
├── cards/
│   └── _template.md           # copy v3.2
├── shared/
│   ├── .pending_supervisor    # 空
│   ├── .pending_executor      # 空
│   ├── acks/
│   └── watcher.sh             # copy v3.2
├── bin/
│   ├── watcher-ensure.sh      # copy v3.2
│   ├── watcher-status.sh      # copy v3.2
│   └── wait-ack.sh            # copy v3.2
├── kanban.md                  # 空骨架（Backlog/Todo/Doing/Review/Done）
└── context-pack.md            # 預設內容（目標 + 首個 sprint 占位）
```

## 紅線（InfraBuilder 不可做的事）

- ❌ **不得**寫入控制中心 `teams.yaml`（控制中心 popup 負責）
- ❌ **不得**啟動控制中心 app
- ❌ **不得**管理已存在的 team（刪除、改設定不在本 skill）
- ❌ **不得**產 per-team launcher（已廢除，走控制中心）
- ❌ **不得**自動 `cd` 或執行新 team 的 watcher（由人類決定啟動時機）

## 與控制中心的介面契約

- 資料夾位置：`${CLAUDE_TEAM_ROOT:-~/Desktop/claude-teams}/<name>/`
- 控制中心偵測條件：有 `CLAUDE.md` + `agents/` + `shared/` 三項即判定為合法 team
- 控制中心不自動加入，一定會先 popup 請人類按確認
