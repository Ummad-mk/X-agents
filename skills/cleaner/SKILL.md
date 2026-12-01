---
name: cleaner
description: Scans every drive, reports how much space can actually be freed, then asks the user before cleaning anything. Use when the user asks how much space is free, how much storage can be freed, why the disk is full, "clean up my disk", "free up space", "scan the drives", "cleaner", "DUM-E", or says the C:/D: drive is running low. Reports per-category reclaimable sizes (temp folders, caches, Recycle Bin, Windows Update leftovers, dumps) and only deletes after explicit confirmation.
---

# Cleaner (callsign: DUM-E)

Scan first, ask second, delete third. Never the other order.

## Workflow

1. **Scan (read-only).** Run:
   ```
   powershell -NoProfile -ExecutionPolicy Bypass -File <skills>/cleaner/scan.ps1
   ```
   Optional: `-Drives "C:\,D:\"` to limit the scan. The scan never deletes anything.

2. **Report.** Give the user a short table: each drive's total/free, then the reclaimable categories with sizes and whether each needs admin, and the total auto-cleanable. Mention report-only items (`Windows.old`, `Hibernation file`) separately — they need manual action (`cleanmgr`, or `powercfg /h off` for hibernation), not deletion.

3. **Ask.** Use the `question` tool. Options:
   - Clean everything cleanable now (recommended when the total is worth it)
   - Pick categories
   - Just the report, nothing deleted
   Name the exact amount that will be removed and which categories need an elevated shell.

4. **Clean (only after a yes).** Pass the confirmed names exactly as printed:
   ```
   powershell -NoProfile -ExecutionPolicy Bypass -File <skills>/cleaner/scan.ps1 -Clean -Categories "npm cache","User temp"
   ```
   Report freed vs. left per category. Locked/in-use files are skipped silently by design — that is not a failure.

5. **Verify.** Re-read free space (`Get-PSDrive`) and confirm the delta. Report drives scanned, freed vs. left per category, what still needs an admin shell, and residual risk (open handles, caches that rebuild).

## Hard rules

- Never delete without a yes from the user in this conversation. No "cleanup in the background".
- Never touch Documents, Desktop, Downloads, Pictures, or anything the user did not name. The script only empties fixed system/cache paths.
- Categories marked `Admin = yes` fail in a non-elevated shell: report that as "needs an administrator terminal", do not retry in a loop.
- Do not run `-Clean` with a category that was not in the scan output.
- Deletion is one-way: Recycle Bin is emptied, not deleted-to-Recycle-Bin.

## Scope

`scan.ps1` measures fixed drives and these paths: user temp, Windows temp, Windows Update download cache, Delivery Optimization, WER error reports, npm/pip/uv caches, crash dumps, Recycle Bin (all drives), plus report-only `Windows.old` and `hiberfil.sys`.

Deliberately out of scope (say so in one line if asked): WinSxS component-store cleanup (`DISM /StartComponentCleanup`), moving large files to another disk, duplicate-file hunting, and browser profile caches — these need their own tool and their own consent.

## Notes

- Run with `powershell` (5.1) or `pwsh`; the script is 5.1-compatible.
- A full scan takes a few seconds; the Delivery Optimization and Windows Update folders can take longer on a slow disk.
- Sizes are estimates of folder content — free-space gain can be smaller when files are still held open by running processes.
