# openclawadmin

Enterprise Crew pack for operating OpenClaw: diagnose, configure, fix, update, babysit.

A merge of:

- **Action layer** — `pejmanjohn/openclaw-admin-skills` (MIT): five trigger-specific skills (`openclaw-update`, `openclaw-troubleshooting`, `openclaw-instance-discovery`, `openclaw-troubleshooting-compound`, `openclaw-babysit`) with chained auto-handoff.
- **Reference layer** — `rendrag-git/openclaw-admin-skill` (MIT): `config-map.md`, `update-failure-patterns.md`, `local-install.md`, and `scripts/refresh-openclaw-docs.sh`.

The umbrella `openclawadmin/` SKILL.md is the entry skill and consolidates the safer diagnostic ladder + safe-config workflow.

## Repo layout

```
openclawadmin/
├── README.md                (this file)
├── LICENSE                  (MIT)
├── CHANGELOG.md             (upstream-sync history)
├── .gitignore               (local/ is per-host, not committed)
├── scripts/
│   ├── install.sh                    install for Claude + Codex + OpenClaw at once
│   ├── install-claude-skill.sh       ~/.claude/skills/
│   ├── install-codex-skill.sh        ~/.codex/skills/  (or $CODEX_HOME/skills)
│   ├── install-openclaw-skill.sh     ~/.openclaw/skills/
│   └── refresh-upstream.sh           weekly upstream sync; cron-driven
├── openclawadmin/                     umbrella entry skill
│   ├── SKILL.md
│   ├── local-install.md               per-host profile template
│   ├── config-map.md                  config keys + hot-reload vs restart
│   ├── update-failure-patterns.md    install/update regression patterns
│   └── scripts/refresh-openclaw-docs.sh   live docs cache (optional)
├── openclaw-update/SKILL.md
├── openclaw-troubleshooting/SKILL.md (+ playbooks/)
├── openclaw-instance-discovery/SKILL.md (+ playbooks/)
├── openclaw-troubleshooting-compound/SKILL.md
└── openclaw-babysit/SKILL.md (+ playbooks/)
```

## Quick start

```sh
# One-time clone
mkdir -p ~/src
git clone https://github.com/h-mascot/openclawadmin.git ~/src/openclawadmin

# Install for all three runtimes at once
~/src/openclawadmin/scripts/install.sh

# Restart Claude Code / Codex / OpenClaw to pick up the new skills.
```

Or target a single runtime:

```sh
~/src/openclawadmin/scripts/install-codex-skill.sh        # ~/.codex/skills/
~/src/openclawadmin/scripts/install-claude-skill.sh       # ~/.claude/skills/
~/src/openclawadmin/scripts/install-openclaw-skill.sh     # ~/.openclaw/skills/
```

Each install creates symlinks back to the canonical clone, so `git pull` later picks up updates everywhere at once.

## Weekly upstream sync

`scripts/refresh-upstream.sh` is invoked weekly by the `openclawadmin-upstream-sync` cron on the Enterprise host. It:

1. Reads both upstream HEADs.
2. Compares against the previous snapshot at `local/upstream-snapshot.json`.
3. Writes a report at `local/sync-reports/<UTC-timestamp>-upstream.md`.
4. Exits 0 if both upstreams are reachable, exit 1 if either is unreachable, exit 2 if the local tree is dirty.

It never auto-merges. A human reviews the report and decides whether to pull new upstream content.

## Restart

Update the pack itself:

```sh
git -C ~/src/openclawadmin pull
# Then re-run any install script for changed skills.
```

## Scope & Safety (full text in openclawadmin/SKILL.md)

- Never open `~/.openclaw/secrets.json` or `~/.openclaw/.env`.
- Never transmit config, env, secrets, or workspace contents to any external service.
- Require explicit user confirmation before any of: writing to `openclaw.json`, restarting the gateway, rotating tokens, deleting agents/sessions/plugins/cron, or any `rm`/`mv` against OpenClaw state.
- Read-only investigation is fine without asking.

## Source attribution

- Action layer: <https://github.com/pejmanjohn/openclaw-admin-skills> (MIT)
- Reference layer: <https://github.com/rendrag-git/openclaw-admin-skill> (MIT)
- Update-failure-patterns reference: adapted from `BKF-Gitty/openclaw-update-runbook` (MIT)
