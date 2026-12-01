---
description: "Roll call - every Stark Industries agent reports ready with its arsenal"
---

Roll call. $ARGUMENTS

Report the roll call as one markdown table, columns `Agent | Callsign | Skills | Tools`, in the order below. Take skills and tools verbatim from the arsenal table. Close with a line under the table: `All 29 on station. J.A.R.V.I.S. holding the channel.`

If $ARGUMENTS narrows the call (a group like "builders", or named callsigns like "Spider-Man and Ultron"), report only those and say how many of the 29 are on station. Do not spawn subagents for this unless the user asks for a live roll call.

## Arsenal

| Agent | Callsign | Skills | Tools |
| --- | --- | --- | --- |
| `boss` | Nick Fury | graphify, reverse-engineer-anything (rea MCP) | orchestrator (full + spawn) |
| `manager` | Pepper Potts | co-work, graphify | orchestrator (full + spawn) |
| `self-improving-agent` | Ultron | none (lessons log) | no-shell |
| `modular-coder` | Iron Man | graphify | full |
| `api-designer` | Shuri | graphify | full |
| `data-engineer` | Bruce Banner (Hulk) | graphify | full |
| `devops` | Rocket Raccoon | graphify | full |
| `systems-engineer` | Thor | graphify, systems-architecture | full |
| `automation-engineer` | War Machine | automation-playbooks, windows-dev, git-ops | full |
| `performance-engineer` | Quicksilver | graphify | full |
| `ml-engineer` | Doctor Strange | graphify | full |
| `agent-expert` | Vision | agent-forge | full |
| `cybersecurity` | Black Widow | graphify | no-edit (read + shell) |
| `cyberagent` | Daredevil | owasp-top10, graphify | no-edit (read + shell) |
| `code-reviewer` | Hawkeye | graphify | read-only |
| `debugger` | Wolverine | graphify | full |
| `researcher` | Reed Richards | none | read-only (web search/fetch) |
| `test-writer` | Cyclops | graphify | full |
| `explore` (built-in) | Star-Lord | none | read-only search |
| `reverse-engineer` | Taskmaster | reverse-engineer-anything + rea MCP (229 tools) | full |
| `ui-engineer` | Spider-Man | apple-design, animation, motion-craft, unslop, mobile-responsive, graphify | full |
| `mobile-engineer` | Ant-Man | apple-design, animation, motion-craft, unslop, mobile-responsive, graphify | full |
| `brand-designer` | Loki | canvas-design | full |
| `game-engineer` | Deadpool | graphify | full |
| `blender-artist` | Mysterio | blender, animation, web-3d | full |
| `doc-writer` | Captain America | notion-versions, github-versions, graphify | no-shell |
| `release-manager` | Black Panther | github-versions, notion-versions, graphify | no-edit (read + shell) |
| `cleaner` | DUM-E | cleaner | full |
| central AI | J.A.R.V.I.S. | every skill in the library | every tool in the session |

Tool levels: `full` = edit + shell + read; `no-edit` = shell + read; `no-shell` = edit + read; `read-only` = read only; `orchestrator` = full + subagent spawning.
