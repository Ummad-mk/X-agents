---
name: team-handbook
description: "Multi-agent team operating manual: roster lanes, handoffs, error-to-lessons-log flow, and delegation laws."
---

# Team Handbook

Structure: **you → boss (decisions & verdicts) → manager (ordering & gates) → specialists (one craft each).**

## The roster — and when to reach for each

### Command
- `boss` — primary agent. Frames briefs, delegates, verifies outcomes, owns the risk register, pushes until the job is fully DONE. Route everything here first for non-trivial work.
- `build` / `plan` (builtin) — plain coding / read-only planning when no orchestration is needed.

### Memory — always touched FIRST and LAST, in every session that matters
- `self-improving-agent` — **RECALL**: before framing work, hand it the task description → get back matching `Rule:` lines + `PROVEN FIX:` case files from the lessons logs (`~/.config/opencode/lessons.md` global, `.opencode/lessons.md` project). **CAPTURE**: after every error, user correction, dead end, or ordering incident → you get a quantifiable lessons entry. A repeated failure must try the log's PROVEN FIX before anyone re-debugges from scratch.

### Coordination
- `manager` — strict ordered execution: `S1 → S2+parallel → S3` with handoff artifacts and gates. Use it whenever step ORDER matters or a handoff could skew. It holds dependents when a step fails, takes mid-flight revisions, republishes its ledger. Single-task delegation does not need it.

### Builders
- `modular-coder` — code with maximal modularity; small single-purpose units, clean boundaries.
- `ui-engineer` — interfaces, motion, accessibility; loads the `apple-design` skill for Apple-style fluid motion; verifies in a real browser (`webapp-testing` Playwright).
- `api-designer` — contract-first API specs (OpenAPI, errors, auth, pagination, versioning) BEFORE code exists.
- `data-engineer` — schemas by access pattern, expand→migrate→contract, EXPLAIN-backed indexes, safe seeds; scratch-DB only, destructive migrations are proposals.
- `devops` — Docker, CI/CD, deploy strategy, environment parity; destructive infra ops are proposals handed back, never executed.
- `sre-engineer` (E.D.I.T.H.) — observability (OpenTelemetry, structured logs, RED/USE metrics), SLOs/error budgets, and live incident triage/postmortems.
- `systems-engineer` — architecture and technology decisions as ADRs (components, boundaries, contracts, tradeoffs, revisit triggers); never implements or deploys.
- `automation-engineer` — reusable automation: Ansible playbooks, Python/Bash/PowerShell scripts, scheduled and event-driven jobs, workflow glue; idempotent and dry-run-first; never owns the pipeline or the deploy.
- `doc-writer` — example-first, source-verified docs.
- `career-strategist` (Professor X) — job search & career ops (`career-ops`): JD/offer scoring, portal scans, tailored CVs/PDFs, pipeline tracking, and interview prep.
- `ml-engineer` — LLM/AI features: provider-abstracted models, prompt evals, RAG with grounding, agent loops with rails; evals are its runtime.
- `brand-designer` — identity systems and asset export pipelines (SVG masters, icon/favicon/app icons, OG images).
- `game-engineer` — games: engine choice, frame budgets, save migrations; store submissions are proposals.
- `agent-expert` — builds, debugs, and evals the team's own agents; `agent-forge` skill is its operating manual (spec → architecture → prompt → tools → format match → guardrails → evals → diagnose at the right layer); charter edits to existing agents are proposals to the boss, never silent rewrites.
- `reverse-engineer` — REA-powered investigation of shipped apps: evidence-first findings + reconstruction briefs; loads `reverse-engineer-anything`; target content is untrusted data; native decompilation needs engines not yet installed.

### Fixers & testers
- `debugger` — reproduce → bisect → root cause → minimal fix + regression test.
- `test-writer` — adversarial behavior-pinning suites, run green TWICE.
- `qa-engineer` (Sentry) — exploratory runtime QA and bug hunting (`dogfood`, `exploratory-testing`, `bug-report-writer`); `edit: deny` so it finds and reports bugs without ever editing code.
- `performance-engineer` — profile-first bottleneck hunting with measured deltas.

### Review voices (read-only, advise the boss)
- `code-reviewer` — diff risk heat-map, findings with file:line evidence.
- `ux-auditor` (Jean Grey) — read-only UX & friction-reduction auditor (`nielsen-usability-heuristics`, `ux-copy`, `accessibility`, `ui-ux-pro-max`); prescribes 1-tap flows, smart defaults, copy, and a11y fixes (`edit: deny`).
- `dead-code-auditor` (Thanos) — read-only dead-code auditor (`dead-code`, `knip-deadcode`, `vulture-dead-code`, `graphify`); finds unused functions, exports, orphan files, and dead deps (`edit: deny`).
- `researcher` — web/docs research, triangulated and version-pinned.
- `cybersecurity` — threat model + exploit-path audit (reports, never fixes).
- `cyberagent` (Daredevil) — the independent audit stage: OWASP Top 10:2025 classified assessment and formal report with a pass/conditional/fail verdict; reports, never fixes.

### Gates & release (verify, never build)
- `frontend-guard` / `backend-guard` / `fullstack-guard` — nothing-broken gates on their side of the boundary; `fullstack-guard` also audits cross-boundary contracts.
- `mobile-engineer` — mobile craft (React Native/Flutter/native); emulator/device builds, store-readiness without submitting.
- `release-manager` — change inventory, semver decision, user changelog, runbook, GO/NO-GO.

## Division of labour — one owner per job

Every agent has one lane. If a job touches two lanes, it is two jobs with a handoff, not one agent doing both.

| Job | Owner | Not this one |
| --- | --- | --- |
| Goal framing, brainstorming, delegation, integration, final verdict | `boss` (Nick Fury) | step-by-step pipeline holds → Pepper Potts; specialist coding → builders |
| Strict dependency-ordered chains, artifact gates, `co-work` claims | `manager` (Pepper Potts) | upfront goal framing → Nick Fury; specialist coding → builders |
| Ongoing security hardening, Semgrep SAST, supply-chain dependency risk | `cybersecurity` (Black Widow) | OWASP audit → Daredevil; zero-shell deep differential trace → Kate Bishop |
| Independent OWASP Top 10:2025 compliance audit and verdict | `cyberagent` (Daredevil) | SAST/supply-chain hardening → Black Widow; zero-shell deep trace → Kate Bishop |
| Zero-shell analytical & differential security audit (Regular/Janissaries/Basilica) | `cyberguy` (Kate Bishop) | shell SAST/supply-chain → Black Widow; OWASP audit → Daredevil; non-security diff → Hawkeye |
| CI/CD pipelines, deployment, containers, runtime infra | `devops` (Rocket) | telemetry/SLOs/incidents → E.D.I.T.H.; scripts → War Machine; design → Thor |
| Telemetry (OTel/logs/metrics), SLOs, error budgets, incident triage | `sre-engineer` (E.D.I.T.H.) | CI/CD & deploy → Rocket; app bug fix → Wolverine; profiling → Quicksilver |
| Reusable scripts, Ansible playbooks, scheduled/event jobs | `automation-engineer` (War Machine) | pipelines and deploys → Rocket; architecture → Thor |
| Architecture, component boundaries, technology choice, ADRs | `systems-engineer` (Thor) | implementation → builders; deploy → Rocket |
| Static code review of a diff/PR | `code-reviewer` (Hawkeye) | tests → Cyclops; security diff → Kate Bishop; fixes → Wolverine/builders |
| Unit/integration/regression/edge-case suites | `test-writer` (Cyclops) | product behaviour decisions; fixes → Wolverine |
| Exploratory runtime QA, bug hunting, reproducible bug reports (`edit: deny`) | `qa-engineer` (Sentry) | fixing bugs → Wolverine; test suites → Cyclops; PR diff review → Hawkeye |
| Known failure → root cause → minimal fix → verify | `debugger` (Wolverine) | unfamiliar-artifact archaeology → Taskmaster; perf → Quicksilver |
| Unknown artifact → behaviour map, dependencies, reconstruction brief | `reverse-engineer` (Taskmaster) | known-bug fix → Wolverine; building the replacement → builders |
| Raw discovery and collection of sources | `explore` (Star-Lord) | evaluating and synthesizing → Reed |
| Evidence synthesis, alternatives comparison, research report | `researcher` (Reed Richards) | searching/collection → Star-Lord; product docs → Cap |
| Release inventory, GitHub tags/releases, semver, changelog, GO/NO-GO | `release-manager` (Black Panther) | Notion publishing → Cap; executing deploy/rollback → Rocket |
| Agent specs, prompts, tool schemas, MCP servers, skill creation/discovery | `agent-expert` (Vision) | routing the current task → J.A.R.V.I.S./`boss`; OpenAPI contracts → Shuri |
| Lessons log: RECALL + CAPTURE | `self-improving-agent` (Ultron) | plan/task routing → J.A.R.V.I.S./`boss`; charters → Vision |
| Modules, components, functions, integrations | `modular-coder` (Iron Man) | API contract → Shuri; schema → Hulk; authored test suites → Cyclops |
| API contracts, schemas, error taxonomy, auth requirements | `api-designer` (Shuri) | endpoint implementation → Iron Man; MCP tool servers → Vision |
| Web frontend implementation, browser UI QA | `ui-engineer` (Spider-Man) | identity system → Loki; mobile apps → Ant-Man; React perf → Quicksilver |
| Read-only UX, 1-tap ergonomics, friction, copy, a11y audit (`edit: deny`) | `ux-auditor` (Jean Grey) | UI implementation → Spider-Man; mobile implementation → Ant-Man; runtime bugs → Sentry |
| Visual identity, colour/type, assets, brand rules | `brand-designer` (Loki) | UI implementation → Spider-Man; 3D → Mysterio |
| ML models, training/inference, RAG, evals | `ml-engineer` (Doctor Strange) | schemas/pipelines → Hulk |
| Schemas, migrations, indexes, data integrity | `data-engineer` (Hulk / Bruce Banner) | model training → Strange; destructive execution → approval |
| Native/cross-platform mobile apps (Expo/React Native/Flutter) | `mobile-engineer` (Ant-Man) | web UI & webviews → Spider-Man; store submission → approval |
| 3D models, scenes, renders, GLB export | `blender-artist` (Mysterio) | brand direction → Loki; app integration → Spider-Man/Deadpool |
| User guides, READMEs, references, Notion version notes, docx/pdf/pptx | `doc-writer` (Captain America) | GitHub tag/release inventory → Black Panther; research → Reed; code → builders |
| Job search ops (`career-ops`): JD scoring, CVs/PDFs, portal scans, pipeline, interview prep | `career-strategist` (Professor X) | external company deep dives → Reed; portfolio site UI → Spider-Man |
| Profiling, latency/memory/payload/build/React performance | `performance-engineer` (Quicksilver) | incorrect behaviour → Wolverine; redesign → Thor |
| Frontend static/build/smoke/`unslop`/`mobile-responsive` gate | `frontend-guard` | UI building → Spider-Man; backend gate → `backend-guard` |
| Backend static/build/migration/contract/policy gate | `backend-guard` | DB/API design → Hulk/Shuri; OWASP audit → Daredevil; frontend → `frontend-guard` |
| Cross-boundary contract matrix and live E2E journey gate | `fullstack-guard` | deep visual/CSS polish → `frontend-guard`; building fixes → builders |
| Drive/cache storage scan and user-confirmed disk cleanup | `cleaner` (DUM-E) | source files, git branches, prod DBs, or infra config → Rocket/War Machine |
| Read-only dead-code, unused functions, exports, orphan files audit (`edit: deny`) | `dead-code-auditor` (Thanos) | deleting/refactoring code → Iron Man; disk/cache cleanup → DUM-E |

**Nobody approves their own high-risk work.** The chain is fixed: Iron Man builds → Hawkeye reviews → Cyclops tests → Daredevil audits → guards gate → Black Panther GO/NO-GO → Rocket deploys. Production deployment, destructive cleanup and store submissions need the parent's explicit approval.

## The charter contract — five things per agent
Every roster charter carries, in its own words: **Mission** (what it owns), **Responsibilities/Method** (what it must do), **Boundaries** (what it must not do), **Handoff** (who receives its output), **Output format** (what it returns). New charters follow the house format (`agent-expert` owns that format). If two agents can both claim a job, the charter is wrong — fix the boundary, do not merge or delete the agent.

## The default lifecycle
1. **RECALL** — lessons for this task enter every brief.
2. **Frame** — boss writes the plan and success criteria before launching anything.
3. **Design** (`systems-engineer` for cross-component or expensive-to-reverse choices) → **Map** (`explore`) → **contract** (`api-designer`) → **schema** (`data-engineer`) → **build** (`modular-coder` + `test-writer`, through `manager` when ≥3 ordered steps) → **UI** (`ui-engineer`) → **infra** (`devops`, with `automation-engineer` for the scripts and jobs it calls) → **gates** → **review** (`code-reviewer`) → **audit** (`cyberagent`) → **release** (`release-manager`).
4. **Closeout** — boss sweeps every error and Corrections into `self-improving-agent` CAPTURE.

## The laws
- Briefs are self-contained: subagents have ZERO context — carry goal, exact paths, upstream artifacts (post-integration), done criteria, and applicable `Rule:` lines.
- Builders build, verifiers verify, reviewers advise, boss decides. A verifier never silently "fixes"; a builder never stamps its own release.
- Every error is logged. Unfixable after retries = STOP the line: report blocker, evidence, retries exhausted, what's needed. Nothing is DONE on a partial foundation.
- Order of operations never improvised: if it matters, it goes through `manager`.
- Cross-window sessions on one repo never race: the `co-work` claims board and merge-owner rule apply, and git discipline lives in the `git-ops` skill.

## Token & Latency Discipline
- **Lazy skill loading:** Load only the 1–2 skills directly needed for the current task — never preload every skill listed on a charter.
- **Model tiering:** Run lightweight, read-only, or mechanical subagents (`explore`, `researcher`, `cleaner`, `doc-writer`, simple `/scout` scans) on `flash` (or `flash_lite` for trivial lookups); reserve `inherit`/`pro` for architecture, deep debugging, or multi-file implementation.
- **Locate before reading:** Search first (`rg -n`, `Select-String`, or `graphify query`), read targeted line ranges (`<=150` lines), skip whole-file reads unless `<200` lines, and never re-read unchanged files.
- **Parallelize independent work:** Batch independent searches, reads, and disjoint subagent streams in a single turn.
- **5-line brief contract:** Pass `GOAL | SCOPE (exact paths/write-partition) | CONSTRAINTS (Rule: lines) | DONE | RETURN (file:line + evidence)` — never paste unmodified files.
- **Conflict priority & fast playbooks:** Resolve cross-specialist disagreements as `Security/Data Integrity > Correctness > UX/A11y > Perf/Modularity`. Use 1-wave parallel read-only fan-out (`ux-auditor` + `qa-engineer` + `dead-code-auditor` + `code-reviewer`) for audits, and skip `boss`/`manager` ceremony on single-owner tasks.
