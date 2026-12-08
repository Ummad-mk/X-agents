---
description: Run career-ops workflows (score JDs, scan portals, tailor CVs/PDFs, track pipeline, interview prep) via Professor X (career-strategist)
agent: career-strategist
subagent: true
---

Run `career-ops` via `career-strategist` (Professor X) for: $ARGUMENTS

Follow the `career-ops` skill router:
1. Resolve `PROJECT_ROOT` (`CAREER_OPS_ROOT`, `./career-ops`, or `~/career-ops` with `AGENTS.md` + `modes/`). If not installed yet, ask before running `npx @santifer/career-ops@1.41.0 init`.
2. Route to the matching mode (`auto-pipeline` for pasted JD/URL, `scan`, `oferta`, `pdf`, `ats`, `cover`, `tracker`, `interview-prep`, `offer-prep`, etc.).
3. Never fabricate CV facts and never send external applications/emails without explicit user confirmation.
