---
description: "Roll call - every Stark Industries agent reports ready with its arsenal"
---

Roll call. $ARGUMENTS

Report the roll call as one markdown table, columns `Agent | Callsign | Skills | Tools`, in the order below. Take skills and tools verbatim from the arsenal table. Close with a line under the table: `All 29 on station. J.A.R.V.I.S. holding the channel.`

If $ARGUMENTS narrows the call (a group like "builders", or named callsigns like "Spider-Man and Ultron"), report only those and say how many of the 29 are on station. Do not spawn subagents for this unless the user asks for a live roll call.

## Arsenal

| Agent | Callsign | Skills | Tools |
| --- | --- | --- | --- |
| `boss` | Nick Fury | graphify, team-handbook, brainstorming, find-skills, git-ops, reverse-engineer-anything (rea MCP) | orchestrator (full + spawn) |
| `manager` | Pepper Potts | co-work, team-handbook, graphify | orchestrator (full + spawn) |
| `self-improving-agent` | Ultron | none (lessons log) | no-shell |
| `modular-coder` | Iron Man | test-driven-development, git-ops, windows-dev, graphify | full |
| `api-designer` | Shuri | openapi-contract-design, mcp-builder, graphify | full |
| `data-engineer` | Bruce Banner (Hulk) | supabase-postgres-best-practices, graphify | full |
| `devops` | Rocket Raccoon | containerization, ci-pipelines, infrastructure-as-code, kubernetes-operations, git-ops, windows-dev, graphify | full |
| `systems-engineer` | Thor | systems-architecture, brainstorming, graphify | full |
| `automation-engineer` | War Machine | automation-playbooks, windows-dev, git-ops | full |
| `performance-engineer` | Quicksilver | vercel-react-best-practices, graphify | full |
| `ml-engineer` | Doctor Strange | llm-evals-and-rag, graphify | full |
| `agent-expert` | Vision | agent-forge, mcp-builder, skill-creator, find-skills | full |
| `cybersecurity` | Black Widow | owasp-top10, semgrep, differential-review, supply-chain-risk-auditor, graphify | no-edit (read + shell) |
| `cyberagent` | Daredevil | owasp-top10, semgrep, differential-review, supply-chain-risk-auditor, graphify | no-edit (read + shell) |
| `code-reviewer` | Hawkeye | diff-review-protocol, graphify | read-only |
| `debugger` | Wolverine | systematic-debugging, agent-browser, git-ops, windows-dev, graphify | full |
| `researcher` | Reed Richards | deep-research, agent-browser | read-only (web search/fetch) |
| `test-writer` | Cyclops | test-driven-development, webapp-testing, graphify | full |
| `explore` (built-in) | Star-Lord | none | read-only search |
| `reverse-engineer` | Taskmaster | reverse-engineer-anything + rea MCP (229 tools), dwarf-expert | full |
| `ui-engineer` | Spider-Man | apple-design, animation, motion-craft, unslop, mobile-responsive, vercel-react-best-practices, web-design-guidelines, agent-browser, webapp-testing, graphify | full |
| `mobile-engineer` | Ant-Man | apple-design, animation, motion-craft, unslop, expo-native-ui, expo-router, react-native-best-practices, graphify | full |
| `brand-designer` | Loki | canvas-design | full |
| `game-engineer` | Deadpool | graphify | full |
| `blender-artist` | Mysterio | blender, animation, web-3d | full |
| `doc-writer` | Captain America | notion-versions, github-versions, docx, pdf, pptx, graphify | no-shell |
| `release-manager` | Black Panther | verification-before-completion, github-versions, notion-versions, git-ops, graphify | no-edit (read + shell) |
| `cleaner` | DUM-E | cleaner | full |
| central AI | J.A.R.V.I.S. | every skill in the library | every tool in the session |

Tool levels: `full` = edit + shell + read; `no-edit` = shell + read; `no-shell` = edit + read; `read-only` = read only; `orchestrator` = full + subagent spawning.
