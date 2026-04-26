#!/bin/bash
# scaffold-new-team.sh — 建立新 Claude team 骨架
# 用法：bash bin/scaffold-new-team.sh <name> <目標一句話>
set -euo pipefail

NAME="${1:-}"
GOAL="${2:-}"

if [ -z "$NAME" ] || [ -z "$GOAL" ]; then
  echo "用法：bash bin/scaffold-new-team.sh <name> <目標一句話>" >&2
  exit 1
fi

# 撞名排除檢查
if [[ "$NAME" == .* ]]; then
  echo "錯誤：team 名稱不能以 '.' 開頭（控制中心會忽略）" >&2
  exit 1
fi
if [[ "$NAME" == *legacy* ]]; then
  echo "錯誤：team 名稱不能含 'legacy'（控制中心會忽略）" >&2
  exit 1
fi
if [ "$NAME" = "team-control-center" ]; then
  echo "錯誤：team 名稱不能為 'team-control-center'" >&2
  exit 1
fi

TEAMS_BASE="${CLAUDE_TEAM_ROOT:-$HOME/Desktop/claude-teams}"
TARGET="$TEAMS_BASE/$NAME"

# 路徑存在檢查
if [ -d "$TARGET" ]; then
  echo "錯誤：'$TARGET' 已存在，請換一個 team 名稱" >&2
  exit 1
fi

# v3.2 自身路徑（本 script 的 ..）
V32="$(cd "$(dirname "$0")/.." && pwd)"

echo "→ 建立骨架：$TARGET"
mkdir -p "$TEAMS_BASE"
mkdir -p "$TARGET"/{agents,roles,skills,cards,shared/acks,bin,archive,trace,logs}

# CLAUDE.md（最小樣板，首句寫目標）
cat > "$TARGET/CLAUDE.md" <<CLAUDEMD
# $(basename "$TARGET") — Claude Team

這個 team 的目標：$GOAL

## 語言
一律繁體中文。程式碼、指令保持英文。

## 架構
這是 **2 Agent + 7 角色** 系統（v3.2 架構）：
- **Supervisor**：管 kanban、監工、向人類匯報、接插話。不直接做事。
- **Executor**：被 Supervisor 派工後，扮演卡片指定的角色執行。

**7 角色**（都是 Executor 扮演）：
TeamLead / Auditor / PromptEngineer / InfraBuilder / Evaluator / Researcher / IntegrationTester
→ 角色定義見 \`roles/*.md\`

## 運作模式：拉動式 + 信差 watcher
- 人類 → 寫需求給 Supervisor
- Supervisor → 開卡 → 寫 \`shared/.pending_executor\` → watcher 自動戳 Executor
- Executor → 做完 → 寫 \`[DONE]\` 到卡片 + 寫 \`shared/.pending_supervisor\` → watcher 自動戳 Supervisor
- Supervisor → 驗收 → 移到 Done 或打回 Review

## 你（Supervisor 或 Executor）開始前必讀
1. 讀 \`CLAUDE.md\`（這份）
2. 讀 \`agents/<你的身份>.md\`
3. 讀 \`context-pack.md\`
4. 讀 \`shared/.pending_<你的身份>\`（如果存在）
5. 讀 \`kanban.md\`

## 紅線
1. Executor 做 Supervisor 驗
2. 宣稱 Done 必附交付物路徑
3. Supervisor 用真實檔案變化驗收
4. 角色扮演要印出來（每段輸出前加【角色名】標頭）
5. 失敗 2 次升級人類
CLAUDEMD

# agents（copy v3.2）
cp "$V32/agents/supervisor.md" "$TARGET/agents/"
cp "$V32/agents/executor.md"   "$TARGET/agents/"

# roles（copy v3.2 全部 7 檔）
cp "$V32/roles/"*.md "$TARGET/roles/"

# skills（核心集合）
for skill in open-card.md close-card.md dispatch-executor.md role-dialogue.md verify-delivery.md; do
  [ -f "$V32/skills/$skill" ] && cp "$V32/skills/$skill" "$TARGET/skills/"
done

# shared
touch "$TARGET/shared/.pending_supervisor"
touch "$TARGET/shared/.pending_executor"
cp "$V32/shared/watcher.sh" "$TARGET/shared/"

# bin
cp "$V32/bin/watcher-ensure.sh" "$TARGET/bin/"
cp "$V32/bin/watcher-status.sh" "$TARGET/bin/"
cp "$V32/bin/wait-ack.sh"       "$TARGET/bin/"
chmod +x "$TARGET/bin/"*.sh "$TARGET/shared/watcher.sh"

# cards/_template.md
cp "$V32/cards/_template.md" "$TARGET/cards/"

# kanban.md（空骨架）
cat > "$TARGET/kanban.md" <<'KANBAN'
# Kanban

> 格式：`- CARD-XXX [role] 一句話摘要`
> 只有 Supervisor 能移動卡片。Executor 只寫 `cards/<id>.md` 內容。

## Backlog（待構思 / 排隊）
_（空）_

## Todo（待執行）
_（空）_

## Doing（Executor 進行中）
_（空）_

## Review（待 Supervisor 驗收）
_（空）_

## Done（最近 10 張，更舊請看 archive/）
_（空）_
KANBAN

# context-pack.md（預設內容）
cat > "$TARGET/context-pack.md" <<CTXPACK
# Context Pack — $(basename "$TARGET")

## 本 Team 目標
$GOAL

## 當前 Sprint 焦點
_（請 Supervisor 在開第一張卡後更新此欄）_

## P1 關注點
_（待補）_

## 注意事項
_（待補）_
CTXPACK

# git init + 首 commit
cd "$TARGET"
git init -q
git add .
git commit -q -m "scaffold: initial skeleton for $NAME"

echo ""
echo "✅ 新 team 已建在 \`$TEAMS_BASE/$NAME\`，請到控制中心按 popup 確認加入。"
