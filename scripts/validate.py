#!/usr/bin/env python3
"""Repository consistency and hygiene validator for X-agents."""

import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AGENTS_DIR = ROOT / "agents"
COMMANDS_DIR = ROOT / "commands"
SKILLS_DIR = ROOT / "skills"
README_PATH = ROOT / "README.md"
ROLLCALL_PATH = COMMANDS_DIR / "to-me-my-x-agents.md"

EXTERNAL_SKILLS = {"reverse-engineer-anything"}
FORBIDDEN_JUNK = {"desktop.ini", ".DS_Store", "Thumbs.db"}
PERSONAL_PATH_RE = re.compile(
    r"(?:C:\\Users\\(?!(?:<user>|%USERNAME%|\.\.\.|data\b))[^\\/\s\"'`]+|Thinkbook)",
    re.IGNORECASE,
)


def parse_frontmatter(text: str) -> str | None:
    m = re.match(r"^---\r?\n(.*?)\r?\n---", text, re.S)
    return m.group(1) if m else None


def parse_roster_table(text: str) -> dict[str, tuple[str, str, str]]:
    rows: dict[str, tuple[str, str, str]] = {}
    for line in text.splitlines():
        if line.startswith("| `"):
            parts = [p.strip() for p in line.strip("|").split("|")]
            if len(parts) >= 4:
                aid = parts[0].strip("`").split()[0].strip("`")
                rows[aid] = (parts[1], parts[2], parts[3])
    return rows


def main() -> int:
    errors: list[str] = []

    agent_ids = sorted(p.stem for p in AGENTS_DIR.glob("*.md"))
    command_ids = sorted(p.stem for p in COMMANDS_DIR.glob("*.md"))
    skill_ids = sorted(p.name for p in SKILLS_DIR.iterdir() if p.is_dir())

    # 1. No tracked OS junk files
    if (ROOT / ".git").exists():
        tracked = subprocess.check_output(
            ["git", "ls-files"], cwd=ROOT, text=True
        ).splitlines()
        for rel in tracked:
            if Path(rel).name in FORBIDDEN_JUNK:
                errors.append(f"Forbidden OS junk file tracked in git: {rel}")
    else:
        for p in ROOT.rglob("*"):
            if p.is_file() and p.name in FORBIDDEN_JUNK:
                errors.append(f"Forbidden OS junk file present: {p.relative_to(ROOT)}")

    # 2. No UTF-8 BOM in markdown or script files
    for pattern in ("agents/*.md", "commands/*.md", "skills/**/SKILL.md", "skills/**/*.ps1", "skills/**/*.py", "README.md"):
        for p in ROOT.glob(pattern):
            if p.read_bytes().startswith(b"\xef\xbb\xbf"):
                errors.append(f"UTF-8 BOM found in {p.relative_to(ROOT)}")

    # 3. Validate agents
    charter_skills: dict[str, str] = {}
    for a in agent_ids:
        p = AGENTS_DIR / f"{a}.md"
        txt = p.read_text(encoding="utf-8")
        fm = parse_frontmatter(txt)
        if not fm:
            errors.append(f"Agent {a}.md missing YAML frontmatter")
            continue
        for key in ("description", "mode", "color", "permissions"):
            if not re.search(rf"^{key}:", fm, re.M):
                errors.append(f"Agent {a}.md missing frontmatter key '{key}'")
        m_sk = re.search(r"^- Skills:\s*(.+)$", txt, re.M)
        if not m_sk:
            errors.append(f"Agent {a}.md missing '- Skills:' line")
        else:
            sk_str = m_sk.group(1).strip()
            charter_skills[a] = sk_str
            if not sk_str.lower().startswith("none"):
                for part in sk_str.split(","):
                    tok = part.strip().split()[0]
                    if tok not in skill_ids and tok not in EXTERNAL_SKILLS:
                        errors.append(f"Agent {a}.md references unknown skill '{tok}'")

    # 4. Validate commands
    for c in command_ids:
        p = COMMANDS_DIR / f"{c}.md"
        txt = p.read_text(encoding="utf-8")
        fm = parse_frontmatter(txt)
        if not fm:
            errors.append(f"Command {c}.md missing YAML frontmatter")
            continue
        if not re.search(r"^description:", fm, re.M):
            errors.append(f"Command {c}.md missing 'description'")
        m_ag = re.search(r"^agent:\s*(.+)$", fm, re.M)
        if m_ag:
            ag = m_ag.group(1).strip().strip("\"'")
            if ag not in agent_ids:
                errors.append(f"Command {c}.md references unknown agent '{ag}'")

    # 5. Validate skills
    for s in skill_ids:
        skill_md = SKILLS_DIR / s / "SKILL.md"
        if not skill_md.is_file():
            errors.append(f"Skill directory '{s}' missing SKILL.md")
            continue
        txt = skill_md.read_text(encoding="utf-8")
        fm = parse_frontmatter(txt)
        if not fm:
            errors.append(f"Skill {s}/SKILL.md missing YAML frontmatter")
            continue
        m_name = re.search(r"^name:\s*(.+)$", fm, re.M)
        if not m_name:
            errors.append(f"Skill {s}/SKILL.md missing 'name'")
        elif m_name.group(1).strip().strip("\"'") != s:
            errors.append(f"Skill {s}/SKILL.md name '{m_name.group(1).strip()}' != dir '{s}'")
        if not re.search(r"^description:", fm, re.M):
            errors.append(f"Skill {s}/SKILL.md missing 'description'")
        else:
            m_desc = re.search(r'(?ms)^description:\s*(.+?)(?=^[a-zA-Z_-]+:|\Z)', fm)
            if m_desc:
                desc_clean = re.sub(r"\s+", " ", m_desc.group(1).strip().lstrip(">-").strip()).strip("\"'")
                if len(desc_clean) > 220:
                    errors.append(f"Skill {s}/SKILL.md description too long ({len(desc_clean)} > 220 chars)")

    # 6. Validate README & roll-call sync
    readme = README_PATH.read_text(encoding="utf-8")
    rollcall = ROLLCALL_PATH.read_text(encoding="utf-8")

    readme_roster_sec = readme.split("## The roster", 1)[1].split("## Skills", 1)[0]
    rm_tbl = parse_roster_table(readme_roster_sec)
    rc_tbl = parse_roster_table(rollcall)

    for a in agent_ids:
        if a not in rm_tbl:
            errors.append(f"Agent '{a}' missing from README roster")
        if a not in rc_tbl:
            errors.append(f"Agent '{a}' missing from roll call")
        if a in rm_tbl and a in rc_tbl and rm_tbl[a] != rc_tbl[a]:
            errors.append(f"README vs roll-call mismatch for '{a}'")
        if a in charter_skills and a in rc_tbl and charter_skills[a] != rc_tbl[a][1]:
            errors.append(f"Charter vs roll-call skills mismatch for '{a}'")

    readme_skills_sec = readme.split("## Skills", 1)[1].split("## Commands", 1)[0]
    readme_skills = set(re.findall(r"^\|\s*`([^`]+)`\s*\|", readme_skills_sec, re.M))
    for s in sorted(set(skill_ids) - readme_skills):
        errors.append(f"Skill '{s}' missing from README Skills table")

    readme_cmds_sec = readme.split("## Commands", 1)[1].split("## Optional integrations", 1)[0]
    readme_cmds = {c.lstrip("/") for c in re.findall(r"^\|\s*`(/[^`]+)`\s*\|", readme_cmds_sec, re.M)}
    for c in sorted(set(command_ids) - readme_cmds):
        errors.append(f"Command '/{c}' missing from README Commands table")

    # 7. Check for personal machine paths in agents/commands/skills/README
    for folder in (AGENTS_DIR, COMMANDS_DIR, SKILLS_DIR):
        for p in folder.rglob("*"):
            if not p.is_file():
                continue
            try:
                txt = p.read_text(encoding="utf-8")
            except UnicodeDecodeError:
                continue
            if PERSONAL_PATH_RE.search(txt):
                errors.append(f"Personal machine path leak in {p.relative_to(ROOT)}")

    # 8. Validate plugin.json and rules/AGENTS.md (self-contained plugin files)
    plugin_path = ROOT / "plugin.json"
    if not plugin_path.is_file():
        errors.append("Missing root plugin.json")
    else:
        try:
            pdata = json.loads(plugin_path.read_text(encoding="utf-8"))
            for key in ("name", "version"):
                if not pdata.get(key):
                    errors.append(f"plugin.json missing '{key}'")
        except json.JSONDecodeError as exc:
            errors.append(f"plugin.json invalid JSON: {exc}")

    rules_path = ROOT / "rules" / "AGENTS.md"
    if not rules_path.is_file():
        errors.append("Missing rules/AGENTS.md")
    else:
        rb = rules_path.read_bytes()
        if rb.startswith(b"\xef\xbb\xbf"):
            errors.append("UTF-8 BOM found in rules/AGENTS.md")
        if PERSONAL_PATH_RE.search(rb.decode("utf-8", errors="ignore")):
            errors.append("Personal machine path leak in rules/AGENTS.md")

    # 9. Validate shared scripts/profiles.json & sync scripts
    profiles_path = ROOT / "scripts" / "profiles.json"
    if not profiles_path.is_file():
        errors.append("Missing scripts/profiles.json")
    else:
        try:
            pdata = json.loads(profiles_path.read_text(encoding="utf-8"))
            core = pdata.get("core", {})
            core_agents = core.get("agents", [])
            core_skills = set(core.get("skills", []))
            if not core_agents or not core_skills:
                errors.append("scripts/profiles.json missing core.agents or core.skills")
            for a in core_agents:
                if a not in agent_ids:
                    errors.append(f"profiles.json core.agents references unknown agent '{a}'")
                elif a in charter_skills and not charter_skills[a].lower().startswith("none"):
                    declared = [p.strip().split()[0] for p in charter_skills[a].split(",") if p.strip()]
                    if declared and not any(s in core_skills for s in declared):
                        errors.append(f"Core agent '{a}' has none of its declared skills in core.skills")
            for s in sorted(core_skills):
                if s not in skill_ids:
                    errors.append(f"profiles.json core.skills references unknown skill '{s}'")
            # Check key system-guardian skills stay wired in core.skills
            if "system-guardian" in core_agents:
                for req_sk in ("cleaner", "malware-scan"):
                    if req_sk not in core_skills:
                        errors.append(f"Core agent 'system-guardian' is missing '{req_sk}' in core.skills")
        except json.JSONDecodeError as exc:
            errors.append(f"scripts/profiles.json invalid JSON: {exc}")

    sync_sh = ROOT / "scripts" / "sync.sh"
    if not sync_sh.is_file():
        errors.append("Missing scripts/sync.sh")
    elif sync_sh.read_bytes().startswith(b"\xef\xbb\xbf"):
        errors.append("UTF-8 BOM found in scripts/sync.sh")
    elif b"\r\n" in sync_sh.read_bytes():
        errors.append("CRLF line endings found in scripts/sync.sh (must be LF)")

    # 10. Token-budget guardrails for agent charters
    total_agent_bytes = 0
    for a in agent_ids:
        sz = (AGENTS_DIR / f"{a}.md").stat().st_size
        total_agent_bytes += sz
        cap = 16500 if a in {"boss", "cyberguy"} else 8500
        if sz > cap:
            errors.append(f"Agent {a}.md exceeds token-budget size cap ({sz} > {cap} bytes)")

    if errors:
        print(f"VALIDATION FAILED ({len(errors)} error(s)):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(
        f"Validation passed: {len(agent_ids)} agents (~{total_agent_bytes // 4} tok total), "
        f"{len(command_ids)} commands, {len(skill_ids)} skills."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
