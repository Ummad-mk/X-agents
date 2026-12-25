# X-Agents

A **38-agent development team** (40 on roll call with RADAR & CORE), **105 skill packs**, and **37 commands** that plug into **any AI coding agent**. Every agent has a real job, a callsign, a skill loadout, a tool level and a one-line capability. Copy the files into your tool's config and the team is on station.

Plain Markdown charters, portable by design: the roles, callsigns, skills and roll-call rules are tool-agnostic, and the reference frontmatter maps to every major agent runner.

---

## Contents

- [What this is](#what-this-is)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [How it works](#how-it-works)
- [Visual demonstration](#visual-demonstration)
- [Architecture & identity boundaries](#architecture--identity-boundaries)
- [Portability](#portability)
- [Compatibility & tested environments](#compatibility--tested-environments)
- [Waking up an agent](#waking-up-an-agent)
- [Roll call](#roll-call)
- [The roster](#the-roster)
- [Skills](#skills)
- [Commands](#commands)
- [Optional integrations](#optional-integrations)
- [Customizing](#customizing)
- [Troubleshooting](#troubleshooting)
- [Security notes](#security-notes)
- [Repo layout](#repo-layout)
- [License](#license)

---

## What this is

A portable team definition: **38 agent charters**, **105 skill packs** and **37 commands**, built to work together. The agents are specialists (coding, design, data, security, release, 3D, games, docs) that a primary agent delegates to; each one answers to an ID (`ui-engineer`) and a callsign (`PIXEL`).

What makes it different from a folder of prompts:

- **Callsigns** — every agent answers to a name and an ID, and only that agent answers when called.
- **Declared arsenal** — each charter states its skills, tool level and capability, so the team can be inspected in one table.
- **Structured identity** — a direct call returns a fixed Field/Value table, not prose.
- **Real enforcement** — tool access is declared in permissions, not just promised in the prompt.
- **Roll call** — one command shows the whole roster with its loadout.
- **One owner per job** — every overlapping pair has a written boundary: what it owns, what is not theirs, and who receives the handoff. No agent approves its own high-risk work.
- **No runtime code** — no plugins, no SDK, no lock-in. Just files an agent reads.

## Requirements

| Need | Notes |
| --- | --- |
| An AI coding agent | Any tool that reads Markdown instructions and supports subagents, modes or custom agents |
| A model with tool calling | Any provider your tool supports |
| Optional CLIs | `graphify` (code graphs), `rea` (reverse engineering), `notion` (release notes) |

Agents degrade gracefully without the optional pieces — the skill simply is not used.

## Quick start

**1. Copy the folders into your tool's agent config directory.**

```powershell
# Windows (PowerShell) — lean daily profile (25 agents, 60 core skills, 27 commands)
.\scripts\sync.ps1 -Profile core

# Or sync the entire 38-agent / 105-skill / 37-command arsenal:
.\scripts\sync.ps1 -Profile full
```

```bash
# macOS / Linux — lean daily profile (25 agents, 60 core skills, 27 commands)
chmod +x ./scripts/sync.sh
./scripts/sync.sh core

# Or sync the entire 38-agent / 105-skill / 37-command arsenal:
./scripts/sync.sh full
```

If your tool uses a different directory, keep the same three-folder structure under its config path — see [Portability](#portability).

**2. Restart your agent.** Charters, skills and commands are discovered at startup.

**3. Verify.**

```text
/to-me-my-x-agents          # the whole roster, one table
pixel                       # one agent, structured identity card
ui-engineer                 # same agent, by ID
```

If the roll call table appears, the install worked.

## How it works

```
<config>/agents/<id>.md       one charter per agent  -> agent ID = filename
<config>/skills/<id>/SKILL.md one folder per skill  -> skill ID = folder name
<config>/commands/<name>.md   one file per command  -> command = /name
```

### An agent is a charter

```markdown
---
description: What it does and when to use it (shown to the model choosing agents)
mode: subagent            # primary | subagent | all
color: "#fd79a8"          # UI colour
permissions:              # ordered rules, last match wins
  - action: edit
    resource: "*"
    effect: deny
---

**Callsign: PIXEL.** ...

The system prompt: role, standards, method, report format.
```

| Field | Purpose |
| --- | --- |
| `description` | How the runner decides when to launch it — write it like a trigger |
| `mode` | `primary` (main session), `subagent` (child session only), `all` |
| `permissions` | `{ action, resource, effect }` rules: `allow`, `ask`, `deny` |
| `model` | Optional `provider/model` or `provider/model#variant` |
| `color` | Hex colour in the UI |
| `steps` | Optional max model steps |
| `hidden` | Hide from listings (not a security control) |

Permission actions: `shell`, `edit`, `subagent`, `read`, `glob`, `grep`, `webfetch`, `websearch`, `skill`.

### Tool levels used in this repo

| Level | Meaning |
| --- | --- |
| `full` | edit + shell + read |
| `no-edit` | shell + read (auditors, release) |
| `no-shell` | edit + read (memory, docs) |
| `read-only` | read only (reviewers) |
| `orchestrator` | full + may launch subagents |

## Compatibility & tested environments

| Platform / Environment | Status | Integration Path | Notes |
| --- | --- | --- | --- |
| **Antigravity (AGY)** | Tested | `~/.gemini/config/plugins/x-agents/` | Full support: 38 agents, 105 skills (`SKILL.md` in `/` menu), `rules/AGENTS.md` |
| **OpenCode** | Tested | `~/.config/opencode/` (`agents/`, `commands/`, `skills/`) | Native `mode`, `permissions`, `commands/`, and roll-call support |
| **Claude Code** | Compatible | `.claude/agents/`, `.claude/commands/`, `.claude/skills/` | Map `permissions:` → `tools:` / `disallowedTools:` |
| **Cursor / Codex / Cline** | Compatible | Rules / custom modes + skills | Uses `SKILL.md` standard and Markdown charters |
| **Windows (PowerShell 5.1+)** | Tested | Native sync & `windows-dev` skill | Tested with `npx skills`, Git, and Antigravity/OpenCode sync |
| **macOS / Linux (`bash`/`zsh`)** | Compatible | Standard POSIX copy to config dir | Portable Markdown + `SKILL.md` format |

### A skill is a folder

`skills/<id>/SKILL.md` with frontmatter (`name`, `description`) and instructions. The description is what tells the model when to load it. Skills load on demand, so they cost context only when used.

### A command is a file

```markdown
---
description: "Shown in the command list"
agent: ui-engineer        # which agent runs it
subagent: true            # run in the background and report back
---

Template. $ARGUMENTS is replaced with what the user typed.
```

## Visual demonstration

How **CORE** (router) and **CHIEF** (`boss`) orchestrate a multi-stream feature from request to release without letting any agent approve its own work:

```mermaid
flowchart LR
    U["User Goal / Command"] --> J["CORE (Triage)"]
    J -->|"Single-lane"| S["Direct Specialist"]
    J -->|"Multi-stream"| NF["CHIEF (boss)"]
    NF -->|"Strict order"| PP["ORDER (manager)"]
    NF -->|"Design & Contracts"| D["ATLAS / APEX / DATUM"]
    PP -->|"Parallel Builders"| B["LEGO · PIXEL · MOBI"]
    B -->|"Independent Audits (edit: deny)"| A["DELTA · AUDIT · FLOW · FUZZ · PRUNE"]
    A -->|"Release Gates"| G["UIGATE · BGATE · STACK"]
    G -->|"GO / NO-GO"| BP["SHIP (release-manager)"]
    BP -->|"Deploy"| R["RACK (devops)"]
```

**Example end-to-end trace (`/boss Build & ship a 1-click checkout flow`):**
1. **Triage (`CORE`):** Multi-stream task → hands off to **CHIEF (`boss`)**; loads lessons via **MEMO (`self-improving-agent`)**.
2. **Contract & Schema (parallel):** **APEX (`api-designer`)** drafts the OpenAPI contract while **DATUM (`data-engineer`)** writes the expand→migrate→contract SQL migration.
3. **Build & Tests (`ORDER`):** **LEGO (`modular-coder`)** implements backend endpoints, **PIXEL (`ui-engineer`)** builds the UI, and **ASSERT (`test-writer`)** writes Vitest/Playwright tests.
4. **Independent Audits (parallel, `edit: deny`):** **FLOW (`ux-auditor`)** verifies 1-tap ergonomics, **FUZZ (`qa-engineer`)** fuzzes runtime edges, **AUDIT (`cyberagent`)** runs OWASP Top 10 checks, and **DELTA (`code-reviewer`)** reviews the diff.
5. **Release Gate:** **STACK (`fullstack-guard`)** verifies live E2E, **SHIP (`release-manager`)** issues `GO`, and **RACK (`devops`)** prepares the deploy + rollback plan.

## Architecture & identity boundaries

- **X-Agents:** The AI workforce registry — defines the 38 specialist charters (+ built-in `RADAR` and central host `CORE`), their callsigns, acronym expansions, capabilities, tools, permissions, and personalities.
- **NOX:** The deterministic orchestration engine — controls task decomposition, scheduling, dependencies, execution state, resource allocation, verification, retries, and merging. Agent personalities never determine execution order, override permissions, bypass verification, or approve their own work.
- **CORE:** The central X-Agents host identity (`Central Operations & Reasoning Entity`) — routes requests to the right specialist and holds the channel without duplicating NOX's deterministic engine responsibilities.

### Callsign expansions & archetypes

| Callsign | Expansion | Archetype | Agent ID |
| --- | --- | --- | --- |
| `CHIEF` | Coordinated Head of Intelligent Engineering Flows | The Commander | `boss` |
| `ORDER` | Orchestrated Routing, Dependencies & Execution Registry | The Chief of Staff | `manager` |
| `MEMO` | Memory Evolution & Monitoring Operator | The Historian | `self-improving-agent` |
| `LEGO` | Layered Encapsulated Granular Objects | The Master Engineer | `modular-coder` |
| `APEX` | API Planning & Engineering eXpert | The Contract Specialist | `api-designer` |
| `DATUM` | Data Analysis, Transformation & Understanding Machine | The Evidence Specialist | `data-engineer` |
| `RACK` | Resource Administration & Configuration Keeper | The Infrastructure Veteran | `devops` |
| `PULSE` | Production Uptime, Logs & SLO Engine | The Calm Firefighter | `sre-engineer` |
| `ATLAS` | Architecture, Technology & Logic Analysis System | The Systems Thinker | `systems-engineer` |
| `AUTO` | Automated Utility & Task Operator | The Lazy Genius | `automation-engineer` |
| `VOLT` | Velocity Optimisation & Latency Tuning | The Speed Demon | `performance-engineer` |
| `NEURA` | Neural Exploration & Understanding Research Assistant | The Scientist | `ml-engineer` |
| `META` | Multi-agent Engineering, Tooling & Architecture | The Strategist | `agent-expert` |
| `LOCK` | Logical Operations & Cybersecurity Keeper | The Security Guardian | `cybersecurity` |
| `AUDIT` | Application Unified Defense & Injection Tester | The Hunter | `cyberagent` |
| `CIPHER` | Code Integrity, Patch, Hardening & Exploit Reviewer | The Quiet Investigator | `cyberguy` |
| `BREACH` | Boundary, Route, Endpoint & Auth Compromise Hunter | The Ethical Hacker | `pentester` |
| `DELTA` | Diff Evaluation, Logic & Test Auditor | The Critic | `code-reviewer` |
| `TRACE` | Targeted Root-cause Analysis & Correction Engine | The Detective | `debugger` |
| `ORACLE` | Official Reference, API & Citation Lookup Engine | The Explorer | `researcher` |
| `ASSERT` | Automated Spec, Suite & Edge-case Regression Tester | The Interrogator | `test-writer` |
| `FUZZ` | Flow Usability & Zero-edit Zapper | The Field Tester | `qa-engineer` |
| `RADAR` | Research, Discovery & Reconnaissance Assistant | The Adventurer | `explore` (built-in) |
| `RECON` | Reverse Engineering & Code Observation Network | The Forensic Analyst | `reverse-engineer` |
| `PIXEL` | Presentation Interface eXecution & Experience Logic | The Visual Perfectionist | `ui-engineer` |
| `FLOW` | Friction, Layout & One-tap Walkthrough | The Empath | `ux-auditor` |
| `MOBI` | Mobile Operations & Build Integrator | The Innovator | `mobile-engineer` |
| `ICON` | Identity, Creativity & Originality Network | The Creative Diva | `brand-designer` |
| `QUEST` | Quality-driven Engineering & Systematic Technology | The Player | `game-engineer` |
| `POLY` | Procedural Object & Lighting Yielder | The Eccentric Artist | `blender-artist` |
| `INK` | Intelligent Narrative & Knowledgekeeper | The Storyteller | `doc-writer` |
| `RANK` | Ranking, Audit, Niche & Keyword-engine | The Search Strategist | `seo-strategist` |
| `PATH` | Personal Advancement & Trajectory Helper | The Mentor | `career-strategist` |
| `SHIP` | Semver, Handoff, Inventory & Publisher | The Mission Controller | `release-manager` |
| `UIGATE` | User-Interface Gate for A11y, Tests & Errors | The Protector | `frontend-guard` |
| `BGATE` | Backend Gate for API, Transactions & Endpoints | The Silent Protector | `backend-guard` |
| `STACK` | System-wide Testing & API Contract Keeper | The Diplomat | `fullstack-guard` |
| `WARD` | Workstation Audit, Reclamation & Defense | The Workstation Guardian | `system-guardian` |
| `PRUNE` | Passive Repository Unused-symbol & Noise Extractor | The Forensic Undertaker | `dead-code-auditor` |
| `CORE` | Central Operations & Reasoning Entity | The Sophisticated Host | central AI |

## Portability

The charters are plain Markdown with YAML frontmatter. The callsign line, roster, roll-call rules and report formats are pure instructions and work anywhere. Only the frontmatter keys need mapping:

| Concept | Reference format (here) | Map to your tool |
| --- | --- | --- |
| Agent definition | `agents/<id>.md` | Claude Code: `.claude/agents/<id>.md` · Cursor: rules or custom modes · Codex/Cline: instruction files |
| When to launch | `description:` | Same key in Claude Code; a rule description elsewhere |
| Agent vs subagent | `mode: subagent` | Claude Code: subagents are separate files · others: a "subagent"/"mode" concept |
| Tool access | `permissions:` rules | Claude Code: `tools:` / `disallowedTools:` · others: tool allowlists |
| Slash command | `commands/<name>.md` | Claude Code: `.claude/commands/<name>.md` · others: prompt library or snippet |
| Skill | `skills/<id>/SKILL.md` | Claude Code: skills · others: project instructions or retrieval docs |

**Claude Code example** — the same charter with its native frontmatter:

```yaml
---
name: ui-engineer
description: Frontend UI specialist. Use for components, layouts, motion, design QA.
tools: Read, Grep, Glob, Write, Edit, Bash
model: inherit
---
```

**Cursor / Codex / Cline** — paste the charter body (everything after the frontmatter) as a custom mode, rule or instruction file, and state the tool allowlist in the tool's own setting.

The roll call, callsigns and identity tables need no changes: they are text the agent follows.

## Waking up an agent

Three equivalent ways to reach one agent:

| Way | Example | Notes |
| --- | --- | --- |
| Callsign | `pixel` | Natural language; the agent's charter claims it |
| Agent ID | `ui-engineer` or `@ui-engineer` | The filename minus `.md` |
| Slash command | `/ui <task>` | Fixed agent + task template |

A callsign or ID is a **direct call to that one agent** — nobody else answers. The agent greets and reports in a fixed table:

```text
you:   pixel

agent: Hello, I am PIXEL, your ui-engineer.

| Field | Value |
| --- | --- |
| Callsign | PIXEL (Presentation Interface eXecution & Experience Logic) |
| Agent | ui-engineer |
| Archetype | The Visual Perfectionist |
| Skills | apple-design, animation, motion-craft, unslop, impeccable, design-system, mobile-responsive, web-design-guidelines, vercel-react-best-practices, agent-browser, graphify |
| Tools | full |
| Can do | build and QA distinctive, accessible interfaces |
```

Then give it the work. Address several agents and only those answer:

```text
pixel and apex: build the settings page and its API
```

Subagents run in the background with fresh context, so briefs need paths, constraints and done criteria — they do not see this conversation.

## Roll call

```text
/to me my x agents
```

or the slash command:

```text
/to-me-my-x-agents
/to-me-my-x-agents builders
/to-me-my-x-agents PIXEL and MEMO
```

The roster answers as one table - `Agent | Callsign | Skills | Tools` - and closes with `All 40 on station. CORE holding the channel.` Narrowed calls report only the named agents and how many of the 40 are on station. Nothing is spawned: it is a status report from the roster table.

## The roster

| Agent | Callsign | Skills | Tools | Can do |
| --- | --- | --- | --- | --- |
| `boss` | CHIEF | team-handbook, brainstorming, git-ops, graphify | orchestrator (full + spawn) | run the whole job: plan, delegate, verify, deliver |
| `manager` | ORDER | co-work, team-handbook, graphify | orchestrator (full + spawn) | run multi-agent chains in strict order with gates |
| `self-improving-agent` | MEMO | none (lessons log) | no-shell | remember: recall lessons and capture every error and correction |
| `modular-coder` | LEGO | clean-code, verification-before-completion, rust-porting, git-ops, windows-dev, graphify | full | write and refactor modular, maintainable code |
| `api-designer` | APEX | openapi-contract-design, api-design-principles, graphql-schema, graphify | full | design API contracts as specs before code exists |
| `data-engineer` | DATUM | supabase-postgres-best-practices, prisma-database-setup, graphify | full | design schemas, safe migrations and indexes from evidence |
| `devops` | RACK | containerization, ci-pipelines, infrastructure-as-code, kubernetes-operations, git-ops, windows-dev, graphify | full | build reproducible Docker, CI/CD and deploy config |
| `sre-engineer` | PULSE | observability, distributed-tracing, slo-definition, incident-response, graphify | full | instrument telemetry, define SLOs and run incident triage |
| `systems-engineer` | ATLAS | systems-architecture, cloud-architecture, well-architected-review, scalability-design, c4-architecture, graphify | full | design architecture, boundaries, tech choices and ADRs |
| `automation-engineer` | AUTO | automation-playbooks, windows-dev, git-ops | full | build reusable, idempotent scripts, playbooks and scheduled jobs |
| `performance-engineer` | VOLT | profiling, vercel-react-best-practices, graphify | full | measure and kill latency, memory and build bottlenecks |
| `ml-engineer` | NEURA | llm-evals-and-rag, agent-forge, arize-prompt-optimization, graphify | full | ship LLM features with evals, structured output and RAG |
| `agent-expert` | META | agent-forge, mcp-builder, skill-creator, find-skills | full | design, build and debug AI agents and tool loops |
| `cybersecurity` | LOCK | semgrep, supply-chain-risk-auditor, api-security-testing, graphify | no-edit (read + shell) | threat-model and audit for exploitable weaknesses |
| `cyberagent` | AUDIT | owasp-top10, api-security-testing, graphify | no-edit (read + shell) | run the independent OWASP audit and formal security report |
| `cyberguy` | CIPHER | cyberguy-audit, differential-review, graphify | read-only (Read, Grep, Glob, self-spawn) | run zero-shell Regular/Janissaries/Basilica security audits |
| `pentester` | BREACH | web-app-penetration-testing, web-security-review, api-security-testing, owasp-top10, graphify | no-edit (read + shell) | probe authorized local/staging apps and APIs for entry points, auth bypasses, and logic flaws without editing code |
| `code-reviewer` | DELTA | diff-review-protocol, differential-review, clean-code, graphify | read-only | review diffs for correctness, security and regressions |
| `debugger` | TRACE | systematic-debugging, verification-before-completion, git-ops, windows-dev, graphify | full | reproduce, bisect and root-cause failures, then fix minimally |
| `researcher` | ORACLE | deep-research | read-only (web search/fetch) | deep web and docs research with sources |
| `test-writer` | ASSERT | test-driven-development, webapp-testing, playwright-best-practices, vitest, pytest-coverage, graphify | full | write adversarial test suites that pin behaviour |
| `qa-engineer` | FUZZ | dogfood, exploratory-testing, bug-report-writer, playwright-best-practices, api-security-testing, graphify | no-edit (read + shell) | hunt runtime bugs and file reproducible QA reports without editing code |
| `explore` (built-in) | RADAR | none | read-only search | map codebases fast: files, symbols, entry points |
| `reverse-engineer` | RECON | reverse-engineer-anything + rea MCP (229 tools), dwarf-expert | full | understand shipped apps and binaries without source |
| `ui-engineer` | PIXEL | frontend-design, apple-design, animation, motion-craft, unslop, impeccable, design-system, mobile-responsive, web-design-guidelines, vercel-react-best-practices, agent-browser, graphify | full | build and QA distinctive, accessible interfaces |
| `ux-auditor` | FLOW | nielsen-usability-heuristics, ux-copy, accessibility, ui-ux-pro-max, web-design-guidelines, mobile-responsive, graphify | no-edit (read + shell) | audit UX flows for friction, 1-tap ergonomics, clarity, and a11y without editing code |
| `mobile-engineer` | MOBI | mobile-responsive, web-design-guidelines, playwright-best-practices, expo-native-ui, expo-router, react-native-best-practices, flutter-apply-architecture-best-practices, flutter-build-responsive-layout, swiftui-pro, maestro-mobile-testing, ui-ux-pro-max, accessibility, animation, motion-craft, unslop, graphify | full | make mobile views of websites effortless for mobile users (320px–768px) and build mobile apps |
| `brand-designer` | ICON | canvas-design, impeccable, design-system, color-palette, algorithmic-color-palette, color-mode-and-theme | full | build identity systems: logos, icons, colour, type |
| `game-engineer` | QUEST | game-development, web-3d, graphify | full | build games that hit frame budgets and ship |
| `blender-artist` | POLY | blender, animation, web-3d | full | build 3D assets and animation script-first in Blender |
| `doc-writer` | INK | notion-versions, docx, pdf, pptx, graphify | no-shell | write accurate READMEs, API references and changelogs |
| `seo-strategist` | RANK | seo-audit, keyword-research, keyword-clustering, competitor-analysis, ai-visibility-audit, seo-report | full | audit technical SEO, research/cluster keywords, analyze competitors, and improve AI search visibility |
| `career-strategist` | PATH | career-ops, deep-research, docx, pdf | full | evaluate job offers/JDs, tailor CVs/PDFs, scan portals, track pipelines, and prep interviews |
| `release-manager` | SHIP | verification-before-completion, github-versions, git-ops, graphify | no-edit (read + shell) | own the pre-release gate and the GO/NO-GO call |
| `frontend-guard` | UIGATE | verification-before-completion, webapp-testing, playwright-best-practices, web-design-guidelines, unslop, mobile-responsive, graphify | full | verify frontend build, runtime smoke, unslop and mobile reflow |
| `backend-guard` | BGATE | verification-before-completion, graphify | full | verify backend tests, build, scratch-DB migrations and contracts |
| `fullstack-guard` | STACK | verification-before-completion, webapp-testing, playwright-best-practices, unslop, mobile-responsive, web-design-guidelines, graphify | full | verify cross-boundary contracts and live E2E user journeys |
| `system-guardian` | WARD | malware-scan, cleaner, windows-dev | full | scan drives, ghost processes, and OS malware/persistence read-only, acting only on confirmation |
| `dead-code-auditor` | PRUNE | dead-code, knip-deadcode, vulture-dead-code, graphify | no-edit (read + shell) | find unused functions, orphan files, dead exports, and unused deps without editing code |
| central AI | CORE | every skill in the library | every tool in the session | orchestrate the roster and hold the channel |

## Skills

| Skill | What it gives an agent |
| --- | --- |
| `accessibility` | WCAG 2.2 accessibility audit checklist, keyboard navigation, ARIA patterns, and screen-reader QA |
| `agent-browser` | Fast browser automation CLI via accessibility snapshots (`@eN`), forms, screenshots, and web QA |
| `agent-forge` | Design, build, debug and eval AI agents; tool schemas and agent loops |
| `ai-visibility-audit` | Audit brand visibility and citations in ChatGPT, Gemini, and Google AI answers (GEO/AEO) |
| `algorithmic-color-palette` | Derive perceptual OKLCH/HSL UI colour ramps, state variants, and brand-tinted greys from brand hexes |
| `animation` | Motion recipes: entrances, transitions, choreography, micro-interactions |
| `api-design-principles` | REST & GraphQL API design principles, versioning, pagination, and error standards |
| `api-security-testing` | OWASP API Security Top 10 testing (BOLA/IDOR, auth, SSRF, injection) with PoC verification |
| `apple-design` | Apple-grade interaction and motion physics translated to the web |
| `arize-prompt-optimization` | Data-driven LLM prompt debugging and optimization using production trace data and evals |
| `automation-playbooks` | Idempotent, dry-run-first automation: script contracts, scheduling, secrets, operability cards |
| `blender` | Headless Blender: bpy scripting, materials, lighting, render, GLB export |
| `brainstorming` | Clarifying questions, constraints, and 2–3 tradeoff options before coding or planning |
| `bug-report-writer` | Structured, reproducible bug reports with severity, steps, expected vs. actual, and log evidence |
| `c4-architecture` | C4 Model diagramming (Context, Container, Component) in Mermaid with boundaries and data ownership |
| `canvas-design` | Original visual art and poster/hero design philosophy exported as `.png` and `.pdf` |
| `career-ops` | Job search & career operations: score JDs, scan portals, tailor CVs/PDFs, track pipeline, interview prep |
| `ci-pipelines` | Fast, honest CI pipeline design: stage ordering, safe caching, and required merge gates |
| `clean-code` | Clean Code heuristics, naming, function decomposition, SOLID, and safe refactoring |
| `cleaner` | Scan drives, report reclaimable space, and clean only confirmed caches |
| `color-mode-and-theme` | Design light/dark mode semantic colour mappings, elevation surfaces, and theme switching |
| `color-palette` | Generate accessible 11-shade colour scales, semantic tokens, Tailwind v4 CSS, and WCAG contrast checks |
| `cloud-architecture` | Cloud topology, multi-region/AZ failure domains, managed vs. self-hosted tradeoffs, and exit costs |
| `co-work` | Multi-session concurrency: claim-before-edit, heartbeats, worktrees |
| `competitor-analysis` | Analyze a competitor's organic footprint, ranking keywords, content themes, and backlinks |
| `containerization` | Small, reproducible, non-root multi-stage Docker/OCI images and runtime config |
| `cyberguy-audit` | Deep read-only security audit playbook (Regular/Janissaries/Basilica), report format, and CVSS/CWE ratings |
| `dead-code` | Language-agnostic unused symbol, orphan file, and dead branch detection workflow |
| `deep-research` | Primary-source research discipline: triangulation, version/date pinning, and honest citations |
| `design-system` | Three-layer design token architecture (`primitive → semantic → component`), scales, and specs |
| `diff-review-protocol` | Risk-heat-mapped PR/diff review with Blocker/Major/Nit severity tiers and `file:line` evidence |
| `differential-review` | Security-focused differential review of PRs and commits with blast-radius and test checks |
| `distributed-tracing` | OpenTelemetry context propagation, span design, and sampling across service boundaries |
| `docx` | Create, read, edit, and format Word `.docx`/`.dotx` documents cleanly |
| `dogfood` | Autonomous web app exploratory QA: crawl flows, capture screenshots, and log console/UX bugs |
| `dwarf-expert` | Analyze DWARF debug info in compiled binaries using `dwarfdump` / `readelf` / `pyelftools` |
| `expo-native-ui` | Native-feeling Expo UI: Apple HIG styling, SF Symbols, native controls, and responsive layout |
| `exploratory-testing` | Session-based exploratory QA across web, APIs, and CLI to uncover edge-case bugs |
| `expo-router` | File-based Expo Router navigation, native stacks, tabs, modals, and search headers |
| `find-skills` | Discover and install new community `SKILL.md` skills from the open `skills.sh` ecosystem |
| `flutter-apply-architecture-best-practices` | Recommended layered Flutter architecture (UI, Logic, Data) for scalable apps |
| `flutter-build-responsive-layout` | Adaptive phone, foldable, and tablet Flutter layouts using `LayoutBuilder`, `MediaQuery`, and `Expanded`/`Flexible` |
| `frontend-design` | Create distinctive, production-grade frontend interfaces avoiding generic AI aesthetics |
| `game-development` | Cross-engine game architecture, loops, ECS, and engine workflows (Godot/Unity/Unreal/Web) |
| `git-ops` | Git discipline: conflict protocol, safe rebase, recovery, commit hygiene |
| `github-versions` | Reconstruct version + change inventory straight from GitHub |
| `graphify` | Codebase knowledge graph: query, path, explain instead of grepping |
| `graphql-schema` | GraphQL SDL design best practices: nullability, pagination, errors, and schema security |
| `impeccable` | Anti-slop visual craft: intentional typography, restrained palettes, contrast, and hierarchy |
| `incident-response` | Live incident command: mitigate before diagnosing, severity tiers, and structured comms |
| `infrastructure-as-code` | Version-controlled Terraform/Pulumi/CloudFormation state, plan review, and drift guardrails |
| `keyword-clustering` | Cluster keywords by search intent and map them to existing or proposed pages |
| `keyword-research` | Discover keyword opportunities, evaluate metrics and SERPs, and prioritize target terms |
| `knip-deadcode` | JS/TS dead-code detection for unused exports, orphan files, and unused dependencies via Knip |
| `kubernetes-operations` | Kubernetes workloads: resource budgets, probes, rollout/rollback, and pod debugging |
| `llm-evals-and-rag` | Eval-first LLM engineering: golden sets, structured outputs, RAG retrieval, and cost budgets |
| `maestro-mobile-testing` | Declarative Maestro YAML E2E flows, `testID` selectors, and CI mobile testing |
| `malware-scan` | Read-only OS malware, persistence, unsigned-process, socket & hash triage (no AV subscription needed) |
| `mcp-builder` | Build reliable Python (FastMCP) or TypeScript MCP servers with clean tool schemas |
| `mobile-responsive` | Overflow-free, intentional layouts from 320px to desktop |
| `motion-craft` | Exact easing/spring/duration values and the craft bar for UI motion |
| `nielsen-usability-heuristics` | Nielsen's 10 usability heuristics for auditing interaction flows, error messages, and friction |
| `notion-versions` | Publish per-version release notes to Notion |
| `observability` | Telemetry strategy: metrics, logs, and traces, RED/USE checklists, and cardinality budgets |
| `openapi-contract-design` | Contract-first OpenAPI 3.1 specs, RFC 9457 error taxonomy, cursor pagination, and versioning |
| `owasp-top10` | OWASP Top 10:2025 checklist for audits and code review |
| `pdf` | Read, extract, merge, split, fill forms, OCR, and generate PDF documents |
| `playwright-best-practices` | E2E, component, API, visual, and accessibility Playwright testing patterns without flakiness |
| `pptx` | Create, read, and edit PowerPoint `.pptx`/`.potx` decks, layouts, and speaker notes |
| `prisma-database-setup` | Prisma ORM schema design, migrations, and database connection setup |
| `profiling` | CPU/memory flamegraphs, DB query profiling, and runtime bottleneck isolation |
| `prune` | Read-only dead-code and unused-function audit via PRUNE (`dead-code-auditor`) |
| `pytest-coverage` | Run pytest with branch/line coverage and close untested Python code gaps |
| `qa` | Read-only exploratory QA and runtime bug hunting via FUZZ (`qa-engineer`) |
| `react-native-best-practices` | React Native performance: FPS, TTI, Hermes, FlashList, bundle size, and leak fixes |
| `rust-porting` | Incremental, behavior-preserving translation of JS/TS, Python, or Go codebases into idiomatic Rust |
| `scalability-design` | 10× load architecture: remove single-point bottlenecks, shared-state contention, and scaling tradeoffs |
| `scout` | Read-only reconnaissance & audit across any subagent, codebase, architecture, security, or QA target |
| `semgrep` | Multi-language Semgrep SAST scanning with batched rulesets and SARIF output |
| `seo-audit` | Technical and on-page SEO audit delivering data-backed, high-leverage organic growth changes |
| `seo-report` | Self-contained HTML SEO audit, check-in, and summary reports |
| `skill-creator` | Author, test, benchmark, and optimize `SKILL.md` skills and descriptions |
| `slo-definition` | Falsifiable SLIs, SLO targets, error budgets, and release-freeze policies |
| `supabase-postgres-best-practices` | Postgres indexing, query plans, RLS policies, and zero-downtime schema optimization |
| `supply-chain-risk-auditor` | Audit dependency trees and lockfiles for advisories, abandoned upstreams, and install scripts |
| `swiftui-pro` | Modern SwiftUI architecture, state management, concurrency, and Apple HIG craft |
| `systematic-debugging` | 4-phase scientific root-cause debugging with a 3-fix circuit breaker |
| `systems-architecture` | NFRs → smallest architecture → boundaries/contracts → ADRs and tradeoffs |
| `team-handbook` | How the multi-agent team runs: roles, gates, delegation laws |
| `test-driven-development` | Strict red-green-refactor workflow so tests pin real behavior before implementation |
| `ui-ux-pro-max` | UI/UX design intelligence: searchable styles, palettes, typography pairings, and UX guidelines |
| `unslop` | Turn AI-looking UI into designed UI: spacing, colour, type, detail |
| `ux` | Read-only UX & 1-tap friction-reduction audit via FLOW (`ux-auditor`) |
| `ux-copy` | Microcopy, CTAs, error messages, empty states, and onboarding UX copywriting |
| `vercel-react-best-practices` | React/Next.js performance guidelines: eliminate waterfalls, bundle bloat, and re-renders |
| `verification-before-completion` | Evidence-over-claims gate requiring real test/command output before marking work done |
| `vitest` | Fast Vitest unit testing, mocking (`vi.mock`), fixtures, and coverage configuration |
| `vulture-dead-code` | Python dead-code detection for unused functions, classes, and imports via Vulture & `deadcode` |
| `web-3d` | Three.js / R3F: GLB pipelines, draw calls, memory budgets, leaks |
| `web-app-penetration-testing` | Authorized security assessment and vulnerability probing for user-owned local/staging web apps |
| `web-design-guidelines` | Audit UI code against Web Interface Guidelines for accessibility and UX polish |
| `web-security-review` | Review web apps and server-side frameworks against OWASP Top 10 risks (auth, injection, XSS) |
| `well-architected-review` | 6-pillar architecture audit (Reliability, Security, Cost, Performance, Ops, Sustainability) |
| `webapp-testing` | Playwright toolkit for testing local web apps, inspecting logs, and capturing screenshots |
| `windows-dev` | Windows/PowerShell survival rules: syntax, paths, locks, exit codes |

## Commands

| Command | Agent | What it does |
| --- | --- | --- |
| `/boss` | boss | Run a goal through full orchestration until DELIVERED |
| `/pipeline` | manager | Strict ordered multi-agent execution |
| `/gate` | fullstack-guard | Nothing-broken gate for the current change |
| `/recall` | self-improving-agent | Get matching lessons and PROVEN FIXes |
| `/sweep` | self-improving-agent | Sweep this session's errors into the memory log |
| `/review` | code-reviewer | Ruthless read-only code review |
| `/secure` | cybersecurity | Threat-model and exploitable-weakness audit |
| `/audit` | cyberagent | Independent OWASP Top 10 audit and formal report |
| `/scout` | — | Read-only reconnaissance & audit across any subagent or target (never edits code) |
| `/tests` | test-writer | Adversarial behaviour-pinning suites |
| `/qa` | qa-engineer | Exploratory runtime QA and bug hunting (`edit: deny`) |
| `/prune` | dead-code-auditor | Read-only dead-code & unused-function audit (`edit: deny`) |
| `/debug` | debugger | Reproduce, root-cause, minimal fix |
| `/perf` | performance-engineer | Measure, profile, fix, prove the delta |
| `/pentest` | pentester | Authorized ethical security & entry-point probe (`edit: deny`) |
| `/modular` | modular-coder | Maximally modular build or refactor |
| `/api` | api-designer | Contract-first API design |
| `/data` | data-engineer | Schema, migrations, seeds |
| `/devops` | devops | Infrastructure, CI/CD, deploys |
| `/edith` | sre-engineer | Observability, SLOs, and live incident triage |
| `/systems` | systems-engineer | Architecture, technology choice, ADRs |
| `/automation` | automation-engineer | Idempotent scripts, playbooks, scheduled jobs |
| `/ml` | ml-engineer | AI/LLM feature work |
| `/ui` | ui-engineer | Distinctive accessible interfaces |
| `/ux` | ux-auditor | Read-only UX & 1-tap friction-reduction audit (`edit: deny`) |
| `/mobile` | mobile-engineer | Mobile web views (`320px–768px`) & mobile app craft |
| `/brand` | brand-designer | Identity system and exports |
| `/game` | game-engineer | Game engineering |
| `/blender` | blender-artist | Script-first 3D assets and renders |
| `/docs` | doc-writer | Source-verified documentation |
| `/seo` | seo-strategist | Technical SEO, keyword clustering, competitor & AI-visibility audits |
| `/career-ops` | career-strategist | Run career-ops workflows (JD scoring, CVs/PDFs, portal scans, pipeline, interview prep) |
| `/research` | researcher | Web/docs research |
| `/ship` | release-manager | Release gate: version, changelog, GO/NO-GO |
| `/clean` | system-guardian | Scan drives, ghost processes, or OS malware/persistence and act only on confirmation |
| `/malware-scan` | system-guardian | Read-only OS malware, persistence, unsigned executable, and socket audit |
| `/to-me-my-x-agents` | — | Roll call: the roster as one table |

## Optional integrations

| Integration | Unlocks | Setup |
| --- | --- | --- |
| `graphify` CLI | Knowledge-graph queries in `graphify`-loaded agents | Install the CLI, then build a graph for a project |
| `rea` MCP | 229 reverse-engineering tools for RECON | Add an MCP server running `npx rea-agents mcp` |
| `notion` MCP | Release notes published to Notion | Add the Notion MCP server, authenticate |
| `playwright` MCP | Real-browser verification for the UI and guard agents | Add a headless Playwright MCP server |
| `github` MCP | Releases, tags, change inventory for the release agent | Add the GitHub MCP server, authenticate |

Agents that need one of these say so when it is missing instead of failing silently.

## Customizing

### Add an agent

Create `agents/<id>.md`:

```markdown
---
description: What it does and when to launch it
mode: subagent
color: "#4ecdc4"
permissions:
  - action: edit
    resource: "*"
    effect: deny
---

You are <role> with <standards>. <Method, rules, report format.>
```

Add a callsign line if you want it addressable by name, and a row in `commands/to-me-my-x-agents.md` if it should answer roll call.

### Rename a callsign

Edit the `**Callsign: …**` line in the charter and the matching row in `commands/to-me-my-x-agents.md`. Both names (callsign and ID) keep working.

### Change what an agent can touch

Permissions are ordered and the last match wins:

```yaml
permissions:
  - { action: "*",     resource: "*",         effect: deny }   # start closed
  - { action: "read",  resource: "*",         effect: allow }
  - { action: "shell", resource: "npm test*", effect: allow }  # one command
```

`ask` prompts; `deny` blocks. Denying `edit` makes an agent a reviewer; denying `shell` keeps it out of the terminal. On tools without this format, use their equivalent allowlist.

### Add a skill

`skills/<id>/SKILL.md` with frontmatter (`name`, `description`) and the instructions. Name it in the agent's callsign line or body so it is loaded when relevant.

### Add a command

One file in `commands/` — `description` plus optional `agent` and `subagent: true`. `$ARGUMENTS` is the user's text.

## Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| Agent not in the list | Missing `mode`, so it defaults to `primary` | Set `mode: subagent` (or `all`) |
| Restrictions ignored | Permissions in another tool's format | Use your tool's allowlist, or map `permissions` to it |
| Agent appears but never launches | `description` does not say when to use it | Rewrite it as a trigger |
| Skill never loads | Not named in the charter, or `description` too vague | Name it in the charter; sharpen the description |
| Command missing | File not under `commands/`, or no frontmatter | Check the path and the `---` block |
| Weird characters in output | Console codepage, not the file | Read with an editor; files are UTF-8 |
| Callsign ignored | Charter has no callsign line | Add `**Callsign: …**` after the frontmatter |

Restart your agent after adding or renaming agents, skills or commands.

## Security notes

- **Permissions are the enforcement; prompts are not.** A charter that says "read-only" but has no permission block is not read-only.
- **Review before installing.** Agents can run shell commands and edit files according to their permissions. Read the frontmatter of anything you add.
- **Least privilege by default.** Reviewers deny `edit`; auditors deny `edit`; docs deny `shell`; only orchestrators may spawn subagents.
- **Secrets stay out of charters.** Use environment variables or your tool's provider auth; never paste keys into an agent file.

## Repo layout

```text
X-agents/
├── README.md
├── LICENSE
├── plugin.json      Antigravity plugin manifest
├── rules/
│   └── AGENTS.md    Routing, callsign map & token/orchestration rules
├── agents/          38 charters (all on roll call + RADAR + CORE)
├── skills/          105 skill packs
├── commands/        37 commands
└── scripts/
    ├── profiles.json  Shared core/full profile definition
    ├── sync.ps1       Windows PowerShell profile-aware sync
    ├── sync.sh        macOS / Linux profile-aware sync
    └── validate.py    CI consistency & token-budget validator
```

The roster table in `commands/to-me-my-x-agents.md` is the single source for the roll call. `scripts/profiles.json` is the single source for the `core` profile shared by `sync.ps1` and `sync.sh`.

## License

[MIT](LICENSE) — free to use, modify and redistribute, with attribution. Callsigns and roster inspired by the X-Agents team; all agent text is original.
