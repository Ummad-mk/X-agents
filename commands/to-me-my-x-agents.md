---
description: "Roll call - every X-Agents specialist reports ready with its arsenal"
---

Roll call. $ARGUMENTS

Report the roll call as one markdown table, columns `Agent | Callsign | Skills | Tools`, in the order below. Take skills and tools verbatim from the arsenal table. Close with a line under the table: `All 38 on station. CORE holding the channel.`

If $ARGUMENTS narrows the call (a group like "builders", or named callsigns like "PIXEL and MEMO"), report only those and say how many of the 38 are on station. Do not spawn subagents for this unless the user asks for a live roll call.

## Arsenal

| Agent | Callsign | Skills | Tools |
| --- | --- | --- | --- |
| `boss` | AEGIS | team-handbook, brainstorming, git-ops, graphify | orchestrator (full + spawn) |
| `manager` | PIVOT | co-work, team-handbook, graphify | orchestrator (full + spawn) |
| `self-improving-agent` | MEMO | none (lessons log) | no-shell |
| `modular-coder` | FORGE | clean-code, verification-before-completion, git-ops, windows-dev, graphify | full |
| `api-designer` | APEX | openapi-contract-design, api-design-principles, graphql-schema, graphify | full |
| `data-engineer` | DATUM | supabase-postgres-best-practices, prisma-database-setup, graphify | full |
| `devops` | RACK | containerization, ci-pipelines, infrastructure-as-code, kubernetes-operations, git-ops, windows-dev, graphify | full |
| `sre-engineer` | ECHO | observability, distributed-tracing, slo-definition, incident-response, graphify | full |
| `systems-engineer` | ATLAS | systems-architecture, cloud-architecture, well-architected-review, scalability-design, c4-architecture, graphify | full |
| `automation-engineer` | AUTO | automation-playbooks, windows-dev, git-ops | full |
| `performance-engineer` | VOLT | profiling, vercel-react-best-practices, graphify | full |
| `ml-engineer` | NEURA | llm-evals-and-rag, agent-forge, arize-prompt-optimization, graphify | full |
| `agent-expert` | MAVEN | agent-forge, mcp-builder, skill-creator, find-skills | full |
| `cybersecurity` | LOCK | semgrep, supply-chain-risk-auditor, api-security-testing, graphify | no-edit (read + shell) |
| `cyberagent` | GAUNT | owasp-top10, api-security-testing, graphify | no-edit (read + shell) |
| `cyberguy` | BASIL | cyberguy-audit, differential-review, graphify | read-only (Read, Grep, Glob, self-spawn) |
| `code-reviewer` | SAGE | diff-review-protocol, differential-review, clean-code, graphify | read-only |
| `debugger` | BUGSY | systematic-debugging, verification-before-completion, git-ops, windows-dev, graphify | full |
| `researcher` | ORBIT | deep-research | read-only (web search/fetch) |
| `test-writer` | PROBE | test-driven-development, webapp-testing, playwright-best-practices, vitest, pytest-coverage, graphify | full |
| `qa-engineer` | SCOUT | dogfood, exploratory-testing, bug-report-writer, playwright-best-practices, api-security-testing, graphify | no-edit (read + shell) |
| `explore` (built-in) | RADAR | none | read-only search |
| `reverse-engineer` | RECON | reverse-engineer-anything + rea MCP (229 tools), dwarf-expert | full |
| `ui-engineer` | PIXEL | frontend-design, apple-design, animation, motion-craft, unslop, impeccable, design-system, mobile-responsive, web-design-guidelines, vercel-react-best-practices, agent-browser, graphify | full |
| `ux-auditor` | SENSE | nielsen-usability-heuristics, ux-copy, accessibility, ui-ux-pro-max, web-design-guidelines, mobile-responsive, graphify | no-edit (read + shell) |
| `mobile-engineer` | NOVA | expo-native-ui, expo-router, react-native-best-practices, animation, motion-craft, unslop, graphify | full |
| `brand-designer` | ICON | canvas-design, impeccable, design-system, color-palette, algorithmic-color-palette, color-mode-and-theme | full |
| `game-engineer` | QUEST | game-development, web-3d, graphify | full |
| `blender-artist` | POLY | blender, animation, web-3d | full |
| `doc-writer` | INK | notion-versions, docx, pdf, pptx, graphify | no-shell |
| `career-strategist` | PATH | career-ops, deep-research, docx, pdf | full |
| `release-manager` | LIFT | verification-before-completion, github-versions, git-ops, graphify | no-edit (read + shell) |
| `frontend-guard` | GUARD | verification-before-completion, webapp-testing, playwright-best-practices, web-design-guidelines, unslop, mobile-responsive, graphify | full |
| `backend-guard` | BOLT | verification-before-completion, graphify | full |
| `fullstack-guard` | UNIFY | verification-before-completion, webapp-testing, playwright-best-practices, unslop, mobile-responsive, web-design-guidelines, graphify | full |
| `cleaner` | DUM-E | cleaner, windows-dev | full |
| `dead-code-auditor` | GHOST | dead-code, knip-deadcode, vulture-dead-code, graphify | no-edit (read + shell) |
| central AI | CORE | every skill in the library | every tool in the session |

Tool levels: `full` = edit + shell + read; `no-edit` = shell + read; `no-shell` = edit + read; `read-only` = read only; `orchestrator` = full + subagent spawning.
