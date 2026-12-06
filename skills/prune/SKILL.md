---
name: prune
description: "Read-only dead-code and unused-function audit via Thanos (dead-code-auditor) — never edits or deletes code."
---

# Dead Code Audit (`/prune`)

Delegate a strict **read-only** dead-code sweep (`edit: deny`) to `dead-code-auditor` (Thanos).

1. **Unused symbols:** Find unused functions, classes, methods, and unreachable branches.
2. **Orphans & deps:** Find unreferenced exports, orphan files, and unused package dependencies.
3. **False-positive filtering:** Cross-check entrypoints, dynamic imports, CLI/plugin manifests, and framework hooks.
4. **Deliverable:** Confidence-ranked Dead Code Report (`HIGH` / `MEDIUM` / `LOW`) with `file:line` citations and zero file modifications.
