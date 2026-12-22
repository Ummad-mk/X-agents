#!/usr/bin/env bash
# Sync X-Agents to Antigravity and OpenCode on macOS / Linux.
# Reads shared profile definitions from scripts/profiles.json.
# Usage: ./scripts/sync.sh [core|full]
set -euo pipefail

PROFILE="${1:-core}"
if [[ "$PROFILE" != "core" && "$PROFILE" != "full" ]]; then
  echo "Usage: $0 [core|full]" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PROFILES_JSON="$SCRIPT_DIR/profiles.json"

PYTHON_BIN=""
if command -v python3 >/dev/null 2>&1 && python3 -c "import sys" >/dev/null 2>&1; then
  PYTHON_BIN="python3"
elif command -v python >/dev/null 2>&1 && python -c "import sys" >/dev/null 2>&1; then
  PYTHON_BIN="python"
else
  echo "Error: python3 or python is required." >&2
  exit 1
fi

sync_target() {
  local target_dir="$1"
  local is_plugin="$2"

  if [[ ! -d "$target_dir" ]]; then
    return 0
  fi

  "$PYTHON_BIN" - "$REPO_ROOT" "$PROFILES_JSON" "$PROFILE" "$target_dir" "$is_plugin" <<'PY'
import json
import re
import shutil
import sys
from pathlib import Path

repo_root = Path(sys.argv[1])
profiles = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
profile = sys.argv[3]
target = Path(sys.argv[4])
is_plugin = sys.argv[5] == "true"

ag_dir = target / "agents"
sk_dir = target / "skills"
cm_dir = target / "commands"
for d in (ag_dir, sk_dir, cm_dir):
    d.mkdir(parents=True, exist_ok=True)

if profile == "full":
    desired_agents = sorted(p.stem for p in (repo_root / "agents").glob("*.md"))
    desired_skills = sorted(p.name for p in (repo_root / "skills").iterdir() if p.is_dir())
    desired_cmds = sorted(p.name for p in (repo_root / "commands").glob("*.md"))
else:
    core = profiles["core"]
    desired_agents = list(core["agents"])
    desired_skills = list(core["skills"])
    core_agent_set = set(desired_agents)
    desired_cmds = []
    for cf in sorted((repo_root / "commands").glob("*.md")):
        raw = cf.read_text(encoding="utf-8")
        fm = re.match(r"^---\r?\n(.*?)\r?\n---", raw, re.S)
        include = True
        if fm:
            ag_m = re.search(r"^agent:\s*(.+)$", fm.group(1), re.M)
            if ag_m:
                include = ag_m.group(1).strip().strip("\"'") in core_agent_set
        if include:
            desired_cmds.append(cf.name)

# Remove only stale entries not in the selected profile
ag_set = set(desired_agents)
sk_set = set(desired_skills)
cm_set = set(desired_cmds)
for p in ag_dir.glob("*.md"):
    if p.stem not in ag_set:
        p.unlink()
for p in sk_dir.iterdir():
    if p.is_dir() and p.name not in sk_set:
        shutil.rmtree(p)
for p in cm_dir.glob("*.md"):
    if p.name not in cm_set:
        p.unlink()

for a in desired_agents:
    src = repo_root / "agents" / f"{a}.md"
    if src.is_file():
        shutil.copy2(src, ag_dir / src.name)
for s in desired_skills:
    src = repo_root / "skills" / s
    dst = sk_dir / s
    if src.is_dir():
        if dst.exists():
            shutil.rmtree(dst)
        shutil.copytree(src, dst)
for cn in desired_cmds:
    src = repo_root / "commands" / cn
    if src.is_file():
        shutil.copy2(src, cm_dir / cn)

ag_count = len(list(ag_dir.glob("*.md")))
sk_count = len([p for p in sk_dir.iterdir() if p.is_dir()])
cm_count = len(list(cm_dir.glob("*.md")))

if is_plugin:
    plugin_src = repo_root / "plugin.json"
    if plugin_src.is_file():
        shutil.copy2(plugin_src, target / "plugin.json")
    rules_src = repo_root / "rules" / "AGENTS.md"
    if rules_src.is_file():
        rules_dst_dir = target / "rules"
        rules_dst_dir.mkdir(parents=True, exist_ok=True)
        txt = rules_src.read_text(encoding="utf-8")
        txt = re.sub(
            r"^\d+ specialist agents, \d+ skill packs, \d+ slash commands\.(?: \([^\)]+\))?$",
            f"{ag_count} specialist agents, {sk_count} skill packs, {cm_count} slash commands. (active profile: {profile})",
            txt,
            flags=re.M,
        )
        if profile == "core":
            installed_cmds = {p.stem for p in cm_dir.glob("*.md")}
            sep = " \u00b7 "
            arrow = "\u2192"
            txt = re.sub(
                r"^(\*\*Callsign = Agent ID:\*\* )(.+)$",
                lambda m: m.group(1) + sep.join(
                    item for item in m.group(2).split(sep)
                    if (am := re.search(r"=`([^`]+)`", item)) and am.group(1) in ag_set
                ),
                txt,
                flags=re.M,
            )
            txt = re.sub(
                rf"^(`/[a-z0-9-]+`{re.escape(arrow)}.+)$",
                lambda m: sep.join(
                    item for item in m.group(1).split(sep)
                    if (cm := re.match(r"^`/([a-z0-9-]+)`", item)) and cm.group(1) in installed_cmds
                ),
                txt,
                flags=re.M,
            )
        (rules_dst_dir / "AGENTS.md").write_text(txt, encoding="utf-8", newline="\n")

print(f"Synced [{profile}] -> {target} ({ag_count} agents, {sk_count} skills, {cm_count} commands)")
PY
}

AG_DIR="$HOME/.gemini/config/plugins/x-agents"
OC_DIR="$HOME/.config/opencode"

# Create Antigravity plugin dir if parent config exists, otherwise sync if already present
if [[ -d "$AG_DIR" ]]; then
  sync_target "$AG_DIR" "true"
fi
if [[ -d "$OC_DIR" ]]; then
  sync_target "$OC_DIR" "false"
fi
