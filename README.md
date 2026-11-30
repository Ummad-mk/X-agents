# X-Agents

A 25-agent development team for [OpenCode](https://opencode.ai) — every agent has a real job, a callsign, a skill loadout, a tool level and a one-line capability. Drop the three folders into your OpenCode config and the team is on station.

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

Restart OpenCode. Agents are addressable by ID (`@ui-engineer`) or callsign ("Spider-Man").

## Calling an agent

A callsign or an agent ID is a direct call to that one agent — both names are equivalent and nobody else answers. The agent greets and then reports in a fixed table:

```
you:   spider-man

agent: Hello, I am Spider-Man, your ui-engineer.

| Field | Value |
| --- | --- |
| Callsign | Spider-Man |
| Agent | ui-engineer |
| Skills | apple-design, animation, motion-craft, unslop, mobile-responsive, graphify |
| Tools | full |
| Can do | build and QA distinctive, accessible interfaces |
```

Address several at once and only those answer; a roll call gets the whole roster.

## The roster

| Agent | Callsign | Skills | Tools | Can do |
| --- | --- | --- | --- | --- |
| `boss` | Nick Fury | graphify, reverse-engineer-anything (rea MCP) | orchestrator (full + spawn) | run the whole job: plan, delegate, verify, deliver |
| `manager` | Pepper Potts | co-work, graphify | orchestrator (full + spawn) | run multi-agent chains in strict order with gates |
| `self-improving-agent` | Ultron | none (lessons log) | no-shell | remember: recall lessons and capture every error and correction |
| `modular-coder` | Iron Man | graphify | full | write and refactor modular, maintainable code |
| `api-designer` | Shuri | graphify | full | design API contracts as specs before code exists |
| `data-engineer` | Bruce Banner | graphify | full | design schemas, safe migrations and indexes from evidence |
| `devops` | Rocket Raccoon | graphify | full | build reproducible Docker, CI/CD and deploy config |
| `performance-engineer` | Quicksilver | graphify | full | measure and kill latency, memory and build bottlenecks |
| `ml-engineer` | Doctor Strange | graphify | full | ship LLM features with evals, structured output and RAG |
| `agent-expert` | Vision | agent-forge | full | design, build and debug AI agents and tool loops |
| `cybersecurity` | Black Widow | graphify | no-edit (read + shell) | threat-model and audit for exploitable weaknesses |
| `code-reviewer` | Hawkeye | graphify | read-only | review diffs for correctness, security and regressions |
| `debugger` | Wolverine | graphify | full | reproduce, bisect and root-cause failures, then fix minimally |
| `researcher` | Reed Richards | none | read-only (web search/fetch) | deep web and docs research with sources |
| `test-writer` | Cyclops | graphify | full | write adversarial test suites that pin behaviour |
| `explore` (built-in) | Star-Lord | none | read-only search | map codebases fast: files, symbols, entry points |
| `reverse-engineer` | Taskmaster | reverse-engineer-anything + rea MCP (229 tools) | full | understand shipped apps and binaries without source |
| `ui-engineer` | Spider-Man | apple-design, animation, motion-craft, unslop, mobile-responsive, graphify | full | build and QA distinctive, accessible interfaces |
| `mobile-engineer` | Ant-Man | apple-design, animation, motion-craft, unslop, mobile-responsive, graphify | full | build native-quality cross-platform apps, offline-first |
| `brand-designer` | Loki | canvas-design | full | build identity systems: logos, icons, colour, type |
| `game-engineer` | Deadpool | graphify | full | build games that hit frame budgets and ship |
| `blender-artist` | Mysterio | blender, animation, web-3d | full | build 3D assets and animation script-first in Blender |
| `doc-writer` | Captain America | notion-versions, github-versions, graphify | no-shell | write accurate READMEs, API references and changelogs |
| `release-manager` | Black Panther | github-versions, notion-versions, graphify | no-edit (read + shell) | own the pre-release gate and the GO/NO-GO call |
| central AI | J.A.R.V.I.S. | every skill in the library | every tool in the session | orchestrate the roster and hold the channel |

Tool levels: `full` = edit + shell + read · `no-edit` = shell + read · `no-shell` = edit + read · `read-only` = read only · `orchestrator` = full + subagent spawning.

Not on the roll-call roster: `frontend-guard`, `backend-guard`, `fullstack-guard`, `cyberagent` (own names), and `cyberguy` = **Kate Bishop** — read-only security auditor, answers to either name, stays off the 25.

## Roll call

```
/to me my x agents
```

or the slash command `/to-me-my-x-agents`, optionally narrowed: `/to-me-my-x-agents builders`, `... Spider-Man and Ultron`. The team answers as one matrix — agent, callsign, skills, tools — and closes with `All 25 on station. J.A.R.V.I.S. holding the channel.`

## How a callsign is defined

Each charter opens with one identity line, right after the frontmatter:

```markdown
**Callsign: Spider-Man.** You answer to `Spider-Man` and `ui-engineer` — either name
addresses you alone; no other agent answers. On a roll call, reply `Spider-Man ready.`
— ui-engineer — skills: apple-design, animation, … · tools: full. On a direct call,
greet `Hello, I am Spider-Man, your ui-engineer.` then a two-column `Field | Value`
table with rows Callsign, Agent, Skills, Tools, Can do.
```

That single line gives a spawned agent everything it needs: both names it answers to, that either name calls it alone, its loadout, its roll-call reply and its structured greeting.

## Customizing

- **Retire an agent** — delete its file in `agents/`.
- **Rename a callsign** — edit the `**Callsign: …**` line and the table in `commands/to-me-my-x-agents.md`.
- **Change a loadout** — edit the `skills:` / `tools:` text in the callsign line; keep the matching permissions in the frontmatter.
- **Add a skill** — drop a folder with a `SKILL.md` into `skills/`, then name it in the agent's charter.
- **Add a command** — one `.md` in `commands/` with frontmatter (`description`, optional `agent`, `subagent: true`).

## Requirements

- OpenCode with support for global agents, skills and commands.
- Optional: `graphify` CLI for knowledge-graph lookups, `rea` MCP for reverse engineering, `notion` MCP for release notes. Agents degrade gracefully without them.
