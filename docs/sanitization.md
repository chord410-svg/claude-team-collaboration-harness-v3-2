# Sanitization Notes

This repository was prepared as a public template. The source workspace contained local runtime state and private project records, so the public copy intentionally keeps only the reusable harness.

## Excluded

- `archive/CARD-*.md`
- `cards/CARD-*.md`
- `trace/*.jsonl`
- `logs/`
- `shared/acks/`
- `shared/.pending_*`
- watcher runtime files
- private knowledge reports
- local absolute paths

## Included

- agent operating rules
- role definitions
- reusable skills
- empty card template
- empty Kanban
- watcher and dispatch scripts
- Claude command shortcuts
- placeholder knowledge files

## Before Publishing Updates

Run:

```bash
rg -n "/Users/|Desktop/|TOKEN|SECRET|PASSWORD|API_KEY|PRIVATE KEY|github_pat|ghp_|sk-" .
```

If any match appears, inspect it before pushing.

