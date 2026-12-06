---
name: qa
description: "Read-only exploratory QA and runtime bug hunting via Sentry (qa-engineer) — never edits code."
---

# Exploratory QA (`/qa`)

Delegate a strict **read-only** exploratory QA & runtime bug-hunting pass (`edit: deny`) to `qa-engineer` (Sentry).

1. **Exercise live flows:** Test web UI, APIs, CLI, state transitions, boundary values, and error paths.
2. **Hunt silent failures:** Inspect console errors, hydration warnings, 4xx/5xx responses, and server logs.
3. **Deliverable:** Severity-ranked reproducible bug reports (`Critical` / `High` / `Medium` / `Low`) with exact repro steps, observed evidence, and zero file modifications.
