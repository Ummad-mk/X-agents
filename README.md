# X-Agents

A 25-agent development team for [OpenCode](https://opencode.ai) — every agent has a real job, a callsign, a skill loadout and a tool level. Drop the three folders into your OpenCode config and the team is on station.

## What's inside

| Folder | Contents |
| --- | --- |
| `agents/` | 28 agent charters (`.md`) — the 23 roster charters plus 3 release guards, the OWASP auditor and `cyberguy`; `explore` ships with OpenCode |
| `skills/` | 16 skill packs (`SKILL.md` each) the agents load on demand |
| `commands/` | 24 slash commands, including `/to-me-my-x-agents` (roll call) |

## Install

Copy the folders into your OpenCode config directory:

```powershell
# Windows
Copy-Item -Recurse .\agents,.\skills,.\commands "$env:USERPROFILE\.config\opencode\" -Force
```

```bash
# macOS / Linux
cp -r agents skills commands ~/.config/opencode/
```

Restart OpenCode. Agents are addressable by ID (`@ui-engineer`) or callsign ("have Spider-Man build the settings page"). Commands appear as `/boss`, `/gate`, `/to-me-my-x-agents`, etc.

## The roster

| Agent | Callsign | Skills | Tools |
| --- | --- | --- | --- |
| `boss` | Nick Fury | graphify, reverse-engineer-anything (rea MCP) | orchestrator (full + spawn) |
| `manager` | Pepper Potts | co-work, graphify | orchestrator (full + spawn) |
| `self-improving-agent` | Ultron | none (lessons log) | no-shell |
| `modular-coder` | Iron Man | graphify | full |
| `api-designer` | Shuri | graphify | full |
| `data-engineer` | Bruce Banner | graphify | full |
| `devops` | Rocket Raccoon | graphify | full |
| `performance-engineer` | Quicksilver | graphify | full |
| `ml-engineer` | Doctor Strange | graphify | full |
| `agent-expert` | Vision | agent-forge | full |
| `cybersecurity` | Black Widow | graphify | no-edit (read + shell) |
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
| central AI | J.A.R.V.I.S. | every skill in the library | every tool in the session |

Tool levels: `full` = edit + shell + read · `no-edit` = shell + read · `no-shell` = edit + read · `read-only` = read only · `orchestrator` = full + subagent spawning.

Not on the roll-call roster (they report under their own names): `frontend-guard`, `backend-guard`, `fullstack-guard`, `cyberagent`, `cyberguy`.

## Roll call

```
/to me my x agents
```

or the slash command `/to-me-my-x-agents` (optionally narrowed: `/to-me-my-x-agents builders`, `... Spider-Man and Ultron`). The team answers as one matrix — agent, callsign, skills, tools — and closes with `All 25 on station. J.A.R.V.I.S. holding the channel.`

## How a callsign is defined

Each charter opens with its identity line, right after the frontmatter:

```markdown
**Callsign: Spider-Man.** You answer to `Spider-Man` and `ui-engineer` — either name addresses you alone; no other agent answers. On a roll call, reply `Spider-Man ready.` — ui-engineer — skills: … · tools: full
```

So a spawned agent knows both names it answers to, that either name calls it and it alone, and the loadout it brings. The roll-call table itself is the single source in `commands/to-me-my-x-agents.md`.

## Customizing

- **Retire an agent** — delete its file in `agents/`.
- **Rename a callsign** — edit the `**Callsign: …**` line and the table in `commands/to-me-my-x-agents.md`.
- **Add a skill** — drop a folder with a `SKILL.md` into `skills/`, then name it in the agent's charter.
- **Add a command** — one `.md` in `commands/` with frontmatter (`description`, optional `agent`, `subagent: true`).

## Requirements

- OpenCode with support for project/global agents, skills and commands.
- Optional: `graphify` CLI for knowledge-graph lookups, `rea` MCP for reverse engineering, `notion` MCP for release notes. Agents degrade gracefully without them.
