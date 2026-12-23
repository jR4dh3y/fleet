import argparse
import os
import sys
from pathlib import Path


FLEET = Path(__file__).resolve().parents[1]
SKILLS = FLEET / "skills"
HOME = Path.home()
CODEX = Path(os.environ.get("CODEX_HOME") or HOME / ".codex")
OMP = Path(os.environ.get("PI_CODING_AGENT_DIR") or HOME / ".omp/agent")

SKILL_PATHS = (
    ".agents/skills",
    ".cursor/skills",
    ".gemini/skills",
    ".gemini/config/skills",
    ".gemini/antigravity/skills",
    ".gemini/antigravity-cli/skills",
    ".config/opencode/skills",
    ".pi/agent/skills",
    ".commandcode/skills",
    ".grok/skills",
    ".copilot/skills",
    ".factory/skills",
    ".hermes/skills",
    ".kiro/skills",
    ".config/devin/skills",
)


def main():
    parser = argparse.ArgumentParser(description="Link each harness to Fleet's shared skills.")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--apply", action="store_true")
    mode.add_argument("--check", action="store_true")
    args = parser.parse_args()

    if not SKILLS.is_dir():
        print(f"MISSING: {SKILLS}", file=sys.stderr)
        return 1

    # Codex discovers personal skills via ~/.agents/skills and manages its own .system.
    links = {HOME / path: SKILLS for path in SKILL_PATHS}
    links[OMP / "skills"] = SKILLS
    links[CODEX / "AGENTS.md"] = FLEET / "AGENTS.md"
    links[OMP / "AGENTS.md"] = FLEET / "AGENTS.md"
    links[OMP / "RULES.md"] = FLEET / "RULES.md"

    pending = {}
    conflicts = []
    for root in (HOME / ".claude/skills", HOME / ".config/claude-jr4/skills"):
        if root.is_symlink() or (root.exists() and not root.is_dir()):
            conflicts.append(root)
            continue
        for manifest in SKILLS.glob("*/SKILL.md"):
            if manifest.parent.name != "synced" and not manifest.parent.name.startswith("."):
                links[root / manifest.parent.name] = manifest.parent
        for entry in root.glob("*"):
            if entry.is_symlink() and entry.resolve().parent == SKILLS and not entry.exists():
                if args.apply:
                    entry.unlink()
                else:
                    print(f"STALE: {entry}")
                    if args.check:
                        return 1
    for target, source in links.items():
        if target.is_symlink():
            if target.resolve() != source:
                conflicts.append(target)
        elif target.exists() and (
            source != SKILLS or not target.is_dir() or any(target.iterdir())
        ):
            conflicts.append(target)
        else:
            pending[target] = source

    if conflicts:
        for target in sorted(conflicts):
            print(f"CONFLICT: {target} has existing contents or points elsewhere.", file=sys.stderr)
        return 1

    for target, source in sorted(pending.items()):
        if args.check:
            print(f"MISSING FLEET LINK: {target}", file=sys.stderr)
            continue
        if args.apply:
            target.parent.mkdir(parents=True, exist_ok=True)
            if target.is_dir():
                target.rmdir()
            target.symlink_to(source, target_is_directory=source.is_dir())
        action = "LINKED" if args.apply else "WOULD LINK"
        print(f"{action}: {target} -> {source}")

    if args.check and pending:
        return 1
    if args.apply or not pending:
        print("Fleet skill links are current.")
    else:
        print("Preview only. Run with --apply to create the links.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
