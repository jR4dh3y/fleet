# Fleet

Fleet shares Radhey's [working preferences](AGENTS.md) and personal skills across agent apps. [RULES.md](RULES.md) summarizes the permission and privacy limits.

## Install

From the repository root, preview the changes before applying them.

```sh
./scripts/install.sh
./scripts/install.sh --apply
./scripts/check.sh --installed
```

The installer reports conflicting paths. Inspect them before moving anything. Set `CODEX_HOME` or `PI_CODING_AGENT_DIR` to select a different profile.

## Skill discovery

- Codex reads shared skills through `~/.agents/skills`. Its system skills and plugins stay in the Codex profile.
- Claude profiles link each personal skill separately. Synced skills stay inside the owning profile.
- Other supported apps link to the shared directory. See [the installer](scripts/skill-links.py) for the paths.

Add a skill at `skills/<name>/SKILL.md`. Rerun the installer after adding, renaming or removing skills so Claude's links stay current. Refresh apps that cache discovery.

A fresh clone contains only tracked skills. Keep local vendor packages out of commits. Run `./scripts/check.sh` before committing.

## Reference

- [Writing style](notes/style.md)
- [Security and session history](notes/security.md)
- [Historical session audit](notes/session-audit.md)
