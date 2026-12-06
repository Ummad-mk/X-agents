---
description: Read-only dead-code and unused-function audit (dead-code-auditor / Thanos)
agent: dead-code-auditor
subagent: true
---

Run a read-only dead-code audit (DO NOT edit or delete any files) on: $ARGUMENTS

Scan for:
1. **Unused functions, classes, and methods** (zero callers outside tests or dead branches).
2. **Unreferenced exports and orphan files** (not reachable from any entrypoint, route, or manifest).
3. **Unused dependencies** in package/project manifests.

Cross-check dynamic imports, framework hooks, and public entrypoints to filter false positives. Return a confidence-ranked Dead Code Report (`Confidence | Kind | Location | Symbol | Evidence`) with `file:line` citations.
