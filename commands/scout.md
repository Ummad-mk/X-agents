---
description: "Read-only reconnaissance & audit across any subagent, codebase, architecture, security, or QA target — never edits code"
---

Scout / Audit only — DO NOT edit, create, patch, or delete any file: $ARGUMENTS

Rules:
1. **Zero code changes:** Inspect files, configs, git state, or run read-only checks/subagents only. Never modify repository or system files.
2. **Works with every subagent:** Route or delegate read-only inspection to whichever specialist fits `$ARGUMENTS` (e.g., `explore` for codebase mapping, `code-reviewer` for diff/code audit, `cyberagent` / `cyberguy` / `cybersecurity` for security, `qa-engineer` for runtime bug hunting, `systems-engineer` for architecture review, `researcher` for web/docs, or any named callsign/ID in read-only audit mode).
3. **Deliverable:** Structured findings (`Severity | Location | Finding | Recommendation`) with verified `file:line` or command evidence and explicit "No files modified" confirmation.
