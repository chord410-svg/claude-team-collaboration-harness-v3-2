---
description: 檢查信差 watcher 是否健康
---

執行 `bin/watcher-status.sh` 並把輸出原樣回報給人類。

如果輸出 DEAD 或 STALE，提醒人類可以用 `/watcher-restart` 或直接跑 `bin/watcher-ensure.sh`。
