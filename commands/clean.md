---
description: "Scan drives for reclaimable space and clean only confirmed caches (cleaner / DUM-E)"
agent: cleaner
subagent: true
---

Handle this task per your charter as a standalone run: $ARGUMENTS

Scan read-only first (`scan.ps1` on Windows or `scan.py` on macOS/Linux), report reclaimable categories and sizes, and ask for explicit confirmation before deleting anything.
