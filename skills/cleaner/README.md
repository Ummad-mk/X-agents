# cleaner

A storage & process cleanup skill (used by callsign **WARD** / `system-guardian`) that scans every drive, tells you how much storage can actually be freed, and cleans up only after you say yes.

## What it does

`scan.ps1` measures reclaimable space per drive and per category — user temp, Windows temp, Windows Update download cache, Delivery Optimization, error reports, npm/pip/uv caches, crash dumps and the Recycle Bin — plus report-only items (`Windows.old`, hibernation file). Default run is read-only.

```
powershell -NoProfile -ExecutionPolicy Bypass -File scan.ps1
```

Cleanup runs only with an explicit category list:

```
powershell -NoProfile -ExecutionPolicy Bypass -File scan.ps1 -Clean -Categories "npm cache","User temp"
```

## Install

Copy this folder to `~/.config/opencode/skills/cleaner/` (or `~/.claude/skills/`). The agent picks it up automatically; it also works standalone as a PowerShell script.

- Windows PowerShell 5.1 or PowerShell 7+.
- Categories marked "Admin = yes" need an elevated terminal.
- Locked/in-use files are skipped, not force-killed.

## Safety

Read-only by default. Nothing outside fixed system/cache paths is ever deleted, and the skill requires an explicit yes in conversation before cleaning.
