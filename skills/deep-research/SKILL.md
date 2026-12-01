---
name: deep-research
description: Rigorous technical and web research discipline — primary-source preference, multi-source triangulation, version and date pinning, separating verified facts from inference, and structured citation output. Use when researching APIs, libraries, CVEs, benchmarks, vendor tradeoffs, or any factual question requiring current, verifiable evidence.
---

# Deep Research Protocol

Good research reduces uncertainty with primary evidence; bad research stitches together outdated blog posts with confident prose. Verify versions, dates, and primary sources before synthesizing.

## When to use
- Evaluating libraries, frameworks, cloud services, or architecture alternatives.
- Looking up current API behavior, breaking changes, deprecations, or CVEs.
- Answering open technical questions where accuracy and recency matter.

## Step 1 — Frame the question & constraints
- Identify the exact **stack, version, OS/runtime, and date sensitivity** of the question.
- Split broad questions into concrete sub-questions (capabilities, limits/quotas, pricing/licensing, maintenance health, known gotchas).

## Step 2 — Source hierarchy & triangulation
Rank sources from strongest to weakest:
1. **Primary sources**: official docs, RFCs/specs, source code, release notes/changelogs, official GitHub issues/PRs.
2. **Reputable engineering evidence**: official vendor engineering blogs, reproducible benchmarks with methodology, CVE advisories.
3. **Secondary commentary**: tutorials, StackOverflow, forum threads — treat as leads to verify against primary sources, never final proof.

Triangulate critical claims across at least two independent sources (or primary docs + source/changelog). Explicitly note publication date and version number for time-sensitive facts.

## Step 3 — Honest synthesis & citations
- Separate **Directly Observed** (quoted/read from a primary source with URL) from **Inferred / Unverified** (gaps, paywalled docs, untested edge cases).
- When comparing options, use a concrete **decision matrix** tied to the user's actual constraints (throughput, license, ecosystem fit, exit cost) — avoid generic pros/cons lists.
- Never extrapolate unprinted numbers, benchmarks, or API parameters. If a claim cannot be confirmed, state what could not be verified and why.

## Output checklist
- [ ] Direct answer / recommendation upfront with key constraints stated.
- [ ] Version numbers and dates pinned for every fast-moving library/API claim.
- [ ] Every non-obvious claim linked to its primary source URL.
- [ ] Explicit "Unknowns / Gaps" section when evidence is incomplete.
