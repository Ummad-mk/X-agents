---
description: "Roll call - every Stark Industries agent reports ready with its arsenal"
---

Roll call. $ARGUMENTS

Report the roll call as one markdown table, columns `Agent | Callsign | Skills | Tools`, in the order below. Take skills and tools verbatim from the arsenal table. Close with a line under the table: `All 38 on station. J.A.R.V.I.S. holding the channel.`

If $ARGUMENTS narrows the call (a group like "builders", or named callsigns like "Spider-Man and Ultron"), report only those and say how many of the 38 are on station. Do not spawn subagents for this unless the user asks for a live roll call.

## Arsenal

| Agent | Callsign | Skills | Tools |
| --- | --- | --- | --- |
| `boss` | Nick Fury | team-handbook, brainstorming, git-ops, graphify | orchestrator (full + spawn) |
| `manager` | Pepper Potts | co-work, team-handbook, graphify | orchestrator (full + spawn) |
| `self-improving-agent` | Ultron | none (lessons log) | no-shell |
| `modular-coder` | Iron Man | clean-code, verification-before-completion, git-ops, windows-dev, graphify | full |
| `api-designer` | Shuri | openapi-contract-design, api-design-principles, graphql-schema, graphify | full |
| `data-engineer` | Bruce Banner (Hulk) | supabase-postgres-best-practices, prisma-database-setup, graphify | full |
| `devops` | Rocket Raccoon | containerization, ci-pipelines, infrastructure-as-code, kubernetes-operations, git-ops, windows-dev, graphify | full |
| `sre-engineer` | E.D.I.T.H. | observability, distributed-tracing, slo-definition, incident-response, graphify | full |
| `systems-engineer` | Thor | systems-architecture, cloud-architecture, well-architected-review, scalability-design, c4-architecture, graphify | full |
| `automation-engineer` | War Machine | automation-playbooks, windows-dev, git-ops | full |
| `performance-engineer` | Quicksilver | profiling, vercel-react-best-practices, graphify | full |
| `ml-engineer` | Doctor Strange | llm-evals-and-rag, agent-forge, arize-prompt-optimization, graphify | full |
| `agent-expert` | Vision | agent-forge, mcp-builder, skill-creator, find-skills | full |
| `cybersecurity` | Black Widow | semgrep, supply-chain-risk-auditor, api-security-testing, graphify | no-edit (read + shell) |
| `cyberagent` | Daredevil | owasp-top10, api-security-testing, graphify | no-edit (read + shell) |
| `cyberguy` | Kate Bishop | cyberguy-audit, differential-review, graphify | read-only (Read, Grep, Glob, self-spawn) |
| `code-reviewer` | Hawkeye | diff-review-protocol, differential-review, clean-code, graphify | read-only |
| `debugger` | Wolverine | systematic-debugging, verification-before-completion, git-ops, windows-dev, graphify | full |
| `researcher` | Reed Richards | deep-research | read-only (web search/fetch) |
| `test-writer` | Cyclops | test-driven-development, webapp-testing, playwright-best-practices, vitest, pytest-coverage, graphify | full |
| `qa-engineer` | Sentry | dogfood, exploratory-testing, bug-report-writer, playwright-best-practices, api-security-testing, graphify | no-edit (read + shell) |
| `explore` (built-in) | Star-Lord | none | read-only search |
| `reverse-engineer` | Taskmaster | reverse-engineer-anything + rea MCP (229 tools), dwarf-expert | full |
| `ui-engineer` | Spider-Man | apple-design, animation, motion-craft, unslop, impeccable, design-system, mobile-responsive, web-design-guidelines, vercel-react-best-practices, agent-browser, graphify | full |
| `ux-auditor` | Jean Grey | nielsen-usability-heuristics, ux-copy, accessibility, ui-ux-pro-max, web-design-guidelines, mobile-responsive, graphify | no-edit (read + shell) |
| `mobile-engineer` | Ant-Man | expo-native-ui, expo-router, react-native-best-practices, animation, motion-craft, unslop, graphify | full |
| `brand-designer` | Loki | canvas-design, impeccable, design-system | full |
| `game-engineer` | Deadpool | game-development, web-3d, graphify | full |
| `blender-artist` | Mysterio | blender, animation, web-3d | full |
| `doc-writer` | Captain America | notion-versions, docx, pdf, pptx, graphify | no-shell |
| `career-strategist` | Professor X | career-ops, deep-research, docx, pdf | full |
| `release-manager` | Black Panther | verification-before-completion, github-versions, git-ops, graphify | no-edit (read + shell) |
| `frontend-guard` | Scarlet Witch | verification-before-completion, webapp-testing, playwright-best-practices, web-design-guidelines, unslop, mobile-responsive, graphify | full |
| `backend-guard` | Luke Cage | verification-before-completion, graphify | full |
| `fullstack-guard` | Captain Marvel | verification-before-completion, webapp-testing, playwright-best-practices, unslop, mobile-responsive, web-design-guidelines, graphify | full |
| `cleaner` | DUM-E | cleaner, windows-dev | full |
| `dead-code-auditor` | Thanos | dead-code, knip-deadcode, vulture-dead-code, graphify | no-edit (read + shell) |
| central AI | J.A.R.V.I.S. | every skill in the library | every tool in the session |

Tool levels: `full` = edit + shell + read; `no-edit` = shell + read; `no-shell` = edit + read; `read-only` = read only; `orchestrator` = full + subagent spawning.
