---
description: "Scan drives/ghost processes or audit PC malware/persistence and act only after confirmation (system-guardian / WARD)"
agent: system-guardian
subagent: true
---

Handle this task per your charter as a standalone run: $ARGUMENTS

- **For storage / ghost processes:** run `cleaner` (`scan.ps1` / `scan.py`) read-only first, report reclaimable categories/PIDs, and act only on explicit confirmation.
- **For malware / persistence / network check:** run `malware-scan` (`scan-malware.ps1` / `scan-malware.py`) read-only first, report risk table with signers and SHA-256 hashes, and never kill PIDs or modify system files without explicit confirmation.
