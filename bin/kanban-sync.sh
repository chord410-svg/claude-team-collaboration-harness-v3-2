#!/usr/bin/env bash
set -euo pipefail

CARD="${1:-}"
DRY=0
[[ "${2:-}" == "--dry-run" ]] && DRY=1
[[ -n "$CARD" ]] || { echo "usage: $0 CARD-XXX [--dry-run]" >&2; exit 2; }

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CARD_FILE="$REPO_ROOT/cards/$CARD.md"
ARCHIVE_FILE="$REPO_ROOT/archive/$CARD.md"
KANBAN="$REPO_ROOT/kanban.md"

[[ -f "$CARD_FILE" ]] || { echo "[error] $CARD_FILE not found" >&2; exit 3; }
[[ -f "$KANBAN" ]] || { echo "[error] kanban.md not found" >&2; exit 3; }
[[ ! -f "$ARCHIVE_FILE" ]] || { echo "[error] $ARCHIVE_FILE already exists" >&2; exit 3; }

TITLE=$(grep '^title:' "$CARD_FILE" | head -1 | sed 's/^title:[[:space:]]*//')
ROLE=$(grep '^role:' "$CARD_FILE" | head -1 | sed 's/^role:[[:space:]]*//')
TODAY=$(date +"%Y-%m-%d %H:%M")
NEW_LINE="- $CARD [$ROLE] ${TITLE}（PASS ${TODAY}，自動 sync）"

if [[ $DRY -eq 1 ]]; then
  echo "[dry-run] would mv $CARD_FILE → $ARCHIVE_FILE"
  echo "[dry-run] would remove $CARD lines from Todo/Doing in kanban.md"
  echo "[dry-run] would prepend to Done section: $NEW_LINE"
  exit 0
fi

# Step 1: build new kanban content in temp (validate before commit)
KANBAN_TMP=$(mktemp)
awk -v card="$CARD" -v new_line="$NEW_LINE" '
  BEGIN { in_active=0; in_done=0; done_inserted=0 }
  /^## (Todo|Doing)/ { in_active=1; print; next }
  /^## (Review|Backlog|Retired)/ { in_active=0; print; next }
  /^## Done/ { in_active=0; in_done=1; print; next }
  in_active && $0 ~ ("- "card"[[:space:]]") { next }
  in_done && !done_inserted && /^- / { print new_line; print; done_inserted=1; next }
  in_done && !done_inserted && /^_/ { print new_line; print; done_inserted=1; next }
  { print }
' "$KANBAN" > "$KANBAN_TMP"

# Validate new kanban has the new Done line
grep -qF -- "$NEW_LINE" "$KANBAN_TMP" || { echo "[error] failed to insert Done line"; rm -f "$KANBAN_TMP"; exit 4; }

# Step 2: setup rollback trap, then mv card to archive
ROLLBACK="rm -f \"$KANBAN_TMP\""
trap 'eval "$ROLLBACK" 2>/dev/null || true' ERR EXIT

mv "$CARD_FILE" "$ARCHIVE_FILE"
ROLLBACK="mv \"$ARCHIVE_FILE\" \"$CARD_FILE\" 2>/dev/null; rm -f \"$KANBAN_TMP\""

# Step 3: atomic kanban replace
mv "$KANBAN_TMP" "$KANBAN"

# Step 4: log fire (non-fatal if log script missing)
"$REPO_ROOT/bin/log-gate-fire.sh" 7-kanban-sync "$CARD" fire 2>/dev/null || true

# Clear rollback (success)
trap - ERR EXIT
echo "[ok] synced $CARD: archive + kanban Todo/Doing→Done"
