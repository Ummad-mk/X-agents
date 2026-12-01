---
name: diff-review-protocol
description: Structured, evidence-backed code and diff review protocol — risk heat-mapping, severity tiers (Blocker, Major, Nit), correctness/concurrency/boundary/security checklist, and concise file:line feedback. Use when reviewing pull requests, local git diffs, patches, or verifying fixes before merge or release.
---

# Diff Review Protocol

A code review exists to catch defects, silent regressions, and hidden coupling before merge — not to rewrite style to personal taste. Every finding cites exact `file:line` evidence and a concrete failure mode.

## When to use
- Reviewing any PR, branch diff, or agent-produced patch.
- Auditing a refactor for unintended behavioral drift.
- Performing a pre-merge correctness and safety pass.

## Step 1 — Map the blast radius first
Before reading line-by-line, inspect the diff summary (`git diff --stat`) and group touched files by risk:
1. **High risk**: auth/authz, money/billing, migrations/schemas, concurrency/locks, external API contracts, crypto/secrets, shared core utilities.
2. **Medium risk**: business logic, API handlers, state management, background jobs, error handling.
3. **Low risk**: isolated UI copy, tests, docs, formatting.

Spend 80% of review depth on High and Medium risk files.

## Step 2 — Multi-pass defect check
Walk touched code against these lenses:
- **Correctness & edge cases**: off-by-one, null/undefined/empty inputs, timezone/locale, partial failures, silent fallbacks that swallow errors.
- **Boundary & contract drift**: changed function signatures, API payloads, DB column types/defaults, or shared types where callers were missed.
- **Concurrency & state**: race conditions, missing transactions on multi-write paths, non-idempotent retries, unclosed resources/listeners, N+1 queries.
- **Security & data safety**: missing auth checks on new routes, unvalidated user input reaching SQL/shell/DOM/paths, secrets or PII in logs.
- **Tests & observability**: do tests pin the new behavior and failure paths (not just mocked happy paths)? Are failures logged with context without leaking secrets?

## Step 3 — Severity tiers & feedback format
Classify every finding unambiguously:
- **Blocker**: correctness bug, data loss risk, security flaw, breaking contract, or missing critical test. Must fix before merge.
- **Major**: non-trivial edge case, performance cliff, brittle coupling, or misleading error handling. Fix or explicitly accept with an issue.
- **Nit**: minor clarity/naming/cleanup suggestion. Never blocks merge.

For each finding, include:
1. `[Severity] path/to/file.ext:line`
2. **What is wrong**: concrete trigger or failure scenario.
3. **Suggested fix**: minimal change or direction.

## Anti-patterns
- Approving with "LGTM" without naming what was checked and what was not tested.
- Nitpicking formatting that a formatter/linter should enforce while missing broken error paths.
- Inventing line numbers or citing code you did not directly read.
