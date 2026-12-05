---
description: "Strict read-only audit (code, security, architecture, or agents) — report findings only, never edit code"
---

Audit only — DO NOT edit, create, patch, or delete any file: $ARGUMENTS

Rules:
1. **Zero code changes:** Inspect files, configs, git state, or read-only checks only. Never modify repository or system files.
2. **Route by scope (read-only only):**
   - Security / OWASP audit → `cyberagent` (Daredevil) or `cyberguy` (Kate Bishop)
   - Code / PR diff audit → `code-reviewer` (Hawkeye)
   - Runtime / UI / API bug hunt (no edits) → `qa-engineer` (Sentry)
   - Broad codebase/agent/system audit → inspect directly (or `explore` / read-only checks)
3. **Deliverable:** Structured findings (`Severity | Location | Finding | Recommendation`) with verified evidence (`file:line` or command output) and explicit "No files modified" confirmation.
