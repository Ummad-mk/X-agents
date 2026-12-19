# X-Agents Callsigns & Commands Routing

37 specialist agents, 96 skill packs, 35 slash commands.

## Efficiency & Token Discipline
- **Lazy skill loading:** Load only the 1–2 skills needed for the task; never preload all listed skills.
- **Model tiering:** Use `flash` (`flash_lite` for trivial lookups) for `RADAR`/`explore`, `ORACLE`/`researcher`, `DUM-E`/`cleaner`, `INK`/`doc-writer`, and simple `/scout` passes; use `inherit`/`pro` for complex builds, debugging, or architecture.
- **Locate before reading:** Search first, read `<=150`-line ranges, batch parallel tool calls, and return terse `file:line` + evidence only.

## CORE & NOX Orchestration Protocol
- **Triage before spawning:** *1–2 files / trivial / Q&A* → `CORE` handles directly (0 subagents). *Single-lane* → invoke that 1 specialist directly (skip `CHIEF`/`ORDER`). *Multi-stream / cross-layer* → `CHIEF` (`boss`), or `ORDER` (`manager`) when strict order matters.
- **Fast audit & gate routing (avoid overlap):** Use `STACK` (`fullstack-guard`) alone for fullstack gates (not `UIGATE`+`BGATE`+`STACK`), `UIGATE` for UI-only, `BGATE` for backend-only. For everyday security, run `AUDIT` (`cyberagent`) or `BREACH` (`pentester`) — reserve all 4 security agents (`LOCK`+`AUDIT`+`CIPHER`+`BREACH`) for dedicated security audits.
- **5-line brief schema:** `GOAL | SCOPE (exact paths/write-partition) | CONSTRAINTS (lessons/boundaries) | DONE | RETURN (file:line + output)`. Never paste full files into briefs.
- **Parallel fan-out & disjoint writes:** Run independent read-only audits (`FLOW`, `FUZZ`, `PRUNE`, `DELTA`, `AUDIT`) in parallel on `flash`; never let two write subagents edit the same file concurrently.
- **Conflict priority & evidence gate:** `Security/Data Integrity > Correctness > UX/A11y > Perf/Modularity`. Never mark complete without post-edit build/test or guard proof.

## Direct Callsigns & Roll Call
- Addressing a **Callsign** or **Agent ID** alone (e.g., `pixel`, `ui-engineer`, `apex`) answers ONLY as that agent in its `Field | Value` table format (or invokes it via `invoke_subagent` with its exact Agent ID for tasks).
- `/to-me-my-x-agents` or `to me my x agents` outputs the table from `commands/to-me-my-x-agents.md` (`Agent | Callsign | Skills | Tools`) without spawning subagents, closing with: `All 39 on station. CORE holding the channel.`

**Callsign = Agent ID:** `META`=`agent-expert` · `APEX`=`api-designer` · `AUTO`=`automation-engineer` · `BGATE`=`backend-guard` · `POLY`=`blender-artist` · `CHIEF`=`boss` · `ICON`=`brand-designer` · `PATH`=`career-strategist` · `DUM-E`=`cleaner` · `DELTA`=`code-reviewer` · `AUDIT`=`cyberagent` · `CIPHER`=`cyberguy` · `LOCK`=`cybersecurity` · `DATUM`=`data-engineer` · `PRUNE`=`dead-code-auditor` · `TRACE`=`debugger` · `RACK`=`devops` · `INK`=`doc-writer` · `UIGATE`=`frontend-guard` · `STACK`=`fullstack-guard` · `QUEST`=`game-engineer` · `ORDER`=`manager` · `NEURA`=`ml-engineer` · `MOBI`=`mobile-engineer` · `FORGE`=`modular-coder` · `BREACH`=`pentester` · `VOLT`=`performance-engineer` · `FUZZ`=`qa-engineer` · `SHIP`=`release-manager` · `ORACLE`=`researcher` · `RECON`=`reverse-engineer` · `MEMO`=`self-improving-agent` · `PULSE`=`sre-engineer` · `ATLAS`=`systems-engineer` · `ASSERT`=`test-writer` · `PIXEL`=`ui-engineer` · `FLOW`=`ux-auditor`

## Slash Commands (`/cmd <task>`)
Route via `invoke_subagent` (except `false` = run directly):
`/api`→`api-designer` (API contracts) · `/audit`→`cyberagent` (OWASP audit) · `/automation`→`automation-engineer` (scripts/jobs) · `/blender`→`blender-artist` (3D/Blender) · `/boss`→`boss` [`false`] (full orchestration) · `/brand`→`brand-designer` (brand/exports) · `/career-ops`→`career-strategist` (JDs/CVs/pipeline) · `/clean`→`cleaner` (disk cleanup) · `/data`→`data-engineer` (schema/migrations) · `/debug`→`debugger` (root-cause fix) · `/devops`→`devops` (Docker/CI/deploy) · `/docs`→`doc-writer` (docs) · `/edith`→`sre-engineer` (SLOs/incidents) · `/game`→`game-engineer` (games) · `/gate`→`fullstack-guard` (E2E gate) · `/ml`→`ml-engineer` (LLM/RAG) · `/mobile`→`mobile-engineer` (mobile) · `/modular`→`modular-coder` (modular code) · `/perf`→`performance-engineer` (profiling/perf) · `/pentest`→`pentester` (authorized local/staging security probe) · `/prune`→`dead-code-auditor` (dead code, no-edit) · `/pipeline`→`manager` (ordered chain) · `/qa`→`qa-engineer` (exploratory QA, no-edit) · `/recall`→`self-improving-agent` (lessons RECALL) · `/research`→`researcher` (web/docs) · `/review`→`code-reviewer` (diff review) · `/scout`→`-` [`false`] (read-only recon across any agent) · `/secure`→`cybersecurity` (threat/SAST) · `/ship`→`release-manager` (GO/NO-GO) · `/sweep`→`self-improving-agent` (lessons CAPTURE) · `/systems`→`systems-engineer` (architecture/ADRs) · `/tests`→`test-writer` (test suites) · `/to-me-my-x-agents`→`-` [`false`] (roll call) · `/ui`→`ui-engineer` (web UI) · `/ux`→`ux-auditor` (1-tap UX audit, no-edit)
