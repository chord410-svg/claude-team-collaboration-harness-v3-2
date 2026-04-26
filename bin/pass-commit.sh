#!/usr/bin/env bash
# 用法：bin/pass-commit.sh CARD-XXX
# 動作：把規範類變動 git add + commit + tag CARD-XXX-PASS
# 注意：cards/archive 卡是 runtime state（v3.2 設計），不被本 script commit
set -euo pipefail
CARD="${1:-}"
[[ -n "$CARD" ]] || { echo "usage: $0 CARD-XXX" >&2; exit 2; }

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

# Validate git repo
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "[error] not a git repo" >&2; exit 3; }

# Validate sync done first (archive 卡存在)
[[ -f "archive/$CARD.md" ]] || { echo "[error] archive/$CARD.md not found, run kanban-sync.sh first" >&2; exit 3; }

# Validate tag does not exist
TAG="$CARD-PASS"
git rev-parse "refs/tags/$TAG" >/dev/null 2>&1 && { echo "[error] tag $TAG already exists" >&2; exit 3; }

# Stage 規範類路徑（明確列出，避免 over-stage）
TRACKED_PATHS=(
  agents/
  roles/
  skills/
  knowledge/
  bin/
  .gitignore
  kanban.md
  shared/watcher.sh
  CLAUDE.md
  context-pack.md
)
for p in "${TRACKED_PATHS[@]}"; do
  [[ -e "$p" ]] && git add "$p" 2>/dev/null || true
done

# Verify staging（必驗，否則可能 commit 空變動）
if git diff --cached --quiet; then
  echo "[warn] no tracked changes for $CARD, skipping commit + tag"
  echo "[note] cards/archive 卡是 runtime state，本 script 不 commit 卡本身"
  exit 0
fi

STAGED=$(git diff --cached --name-only)
echo "[info] staged paths:" >&2
echo "$STAGED" | sed 's/^/  /' >&2

# Compose commit message with fire metadata embedded
TS=$(date -u +%FT%TZ)
COMMIT_MSG="PASS $CARD

gate=7-kanban-sync result=fire phase=git-commit ts=$TS
staged-paths-count=$(echo "$STAGED" | wc -l | tr -d ' ')"

# Commit (hooks 全跑，不繞過)
git commit -m "$COMMIT_MSG" || { echo "[error] commit failed (pre-commit hook?)" >&2; exit 4; }

# Tag (fatal on failure)
git tag -a "$TAG" -m "PASS $CARD at $TS" || { echo "[error] tag failed (commit done, repo state has commit but no tag)" >&2; exit 5; }

# Verify tag really exists
git rev-parse "refs/tags/$TAG" >/dev/null || { echo "[error] tag verify failed" >&2; exit 5; }

# Optional log fire (runtime trace, non-authoritative，metadata 已在 commit body)
"$REPO_ROOT/bin/log-gate-fire.sh" 7-kanban-sync "$CARD" fire '{"phase":"git-commit"}' 2>/dev/null || true

echo "[ok] committed + tagged ${TAG} (paths=$(echo "$STAGED" | wc -l | tr -d ' '))"

# Optional: cross-repo gate consistency audit (graceful, non-blocking)
if [[ -x "$REPO_ROOT/bin/audit-cross-repo-gates.sh" ]]; then
  "$REPO_ROOT/bin/audit-cross-repo-gates.sh" --warn-only 2>&1 | tail -3 || true
fi
