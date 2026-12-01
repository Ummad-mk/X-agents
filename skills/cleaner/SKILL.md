---
name: cleaner
description: Scans every drive, reports how much space can actually be freed (system, dev, Docker, AI caches, large files, and stale build artifacts), and detects orphaned/ghost dev processes, then asks the user before cleaning anything or terminating processes. Use when the user asks how much space is free, how much storage can be freed, why the disk is full, "clean up my disk", "free up space", "scan the drives", "kill ghost processes", "stuck node/python processes", "cleaner", "DUM-E", or says the C:/D: drive is running low. Reports per-category reclaimable sizes and candidate PIDs, and only deletes or terminates after explicit confirmation.
---

# Cleaner (callsign: DUM-E)

Scan first, ask second, delete third. Never the other order.

## Workflow

1. **Scan (read-only).**
   - On Windows:
     ```powershell
     powershell -NoProfile -ExecutionPolicy Bypass -File <skills>/cleaner/scan.ps1
     ```
     Optional flags: `-Drives "C:\,D:\"`, `-TopLarge` (find top 15 largest files >= 500 MB when the user asks why a drive is full), `-StaleProjects "<workspace-root>"` (find `node_modules`/`target`/`.venv`/`dist`/`.next`/`__pycache__` untouched for 30+ days), `-GhostProcesses` (list orphaned/dev processes holding RAM or file locks with PID, RAM, start time, and command line).
   - On macOS / Linux (or cross-platform):
     ```bash
     python3 <skills>/cleaner/scan.py [--top-large] [--stale-projects <path>] [--ghost-processes]
     ```
   The scan never deletes files or kills processes.

2. **Report.** Give the user a short table: each drive's total/free, then the reclaimable categories with sizes and whether each needs admin, and the total auto-cleanable. Mention report-only items (`Windows.old`, `Hibernation file`, `Ollama models`, `Docker Desktop data`) separately — they need manual action (`cleanmgr`, `powercfg /h off`, `ollama rm`, or `docker system prune`), not blind file deletion.

3. **Ask.** Use the `question` tool. Options:
   - Clean everything cleanable now (recommended when the total is worth it)
   - Pick categories
   - Just the report, nothing deleted
   Name the exact amount that will be removed, whether `-Recycle` (send to Recycle Bin on Windows) is desired, and which categories need an elevated shell.

4. **Clean / Terminate (only after a yes).** Pass the confirmed names or PIDs exactly as printed:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File <skills>/cleaner/scan.ps1 -Clean -Categories "npm cache","User temp"
   powershell -NoProfile -ExecutionPolicy Bypass -File <skills>/cleaner/scan.ps1 -KillPids 1234,5678
   ```
   Add `-Recycle` when the user wants reversible deletion to Recycle Bin. Locked/in-use files are skipped silently by design — that is not a failure. For ghost processes, `scan.ps1` and `scan.py` automatically refuse to kill protected OS processes or the running agent/shell ancestor tree.

5. **Verify.** Re-read free space (`Get-PSDrive` / `df -h`) and confirm the delta. Report drives scanned, freed vs. left per category, what still needs an admin shell, and residual risk (open handles, caches that rebuild).

## Hard rules

- Never delete without a yes from the user in this conversation. No "cleanup in the background".
- Never touch Documents, Desktop, Downloads, Pictures, or anything the user did not name. The script only empties fixed system/dev/AI cache paths.
- Categories marked `Admin = yes` fail in a non-elevated shell: report that as "needs an administrator terminal", do not retry in a loop.
- Do not run `-Clean` with a category that was not in the scan output.
- Deletion without `-Recycle` is one-way: Recycle Bin is emptied, not deleted-to-Recycle-Bin.

## Scope

- **Windows (`scan.ps1`):** user temp, Windows temp, Windows Update download cache, Delivery Optimization, WER error reports, crash dumps, `npm`/`pnpm`/`yarn`/`pip`/`uv`/NuGet/Gradle/Maven/Cargo/Go caches, Playwright/Puppeteer/HuggingFace caches, Recycle Bin (all drives), plus report-only `Windows.old`, `hiberfil.sys`, `Ollama models`, `Docker Desktop data`, optional `-TopLarge`, and `-StaleProjects`.
- **macOS / Linux (`scan.py`):** user/system caches, Xcode DerivedData, Homebrew cache, Trash, `npm`/`pnpm`/`pip`/`uv`/Cargo/Go/HuggingFace caches, report-only `Ollama models`, optional `--top-large`, and `--stale-projects`.
- **Out of scope:** WinSxS component-store cleanup (`DISM /StartComponentCleanup`) and duplicate-file hunting — hand back exact commands if asked.
