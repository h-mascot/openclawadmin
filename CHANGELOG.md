# Changelog — openclawadmin

All notable changes to this merged skill pack are recorded here. Upstream-sync entries are written by `scripts/refresh-upstream.sh`; release entries below are human-authored.

## 2026-06-29 — v1.2.0 (initial merge)

**Author:** Enterprise Crew (Scotty)

- Initial release as a merged pack of `pejmanjohn/openclaw-admin-skills` and `rendrag-git/openclaw-admin-skill`.
- Umbrella `openclawadmin/` SKILL.md consolidates the diagnostic ladder + safe-config workflow, and keeps rendrag's reference docs (`config-map.md`, `update-failure-patterns.md`, `local-install.md`) inside the umbrella.
- Five action siblings preserved from pejman: `openclaw-update`, `openclaw-troubleshooting`, `openclaw-instance-discovery`, `openclaw-troubleshooting-compound`, `openclaw-babysit`.
- Added `scripts/refresh-upstream.sh` for weekly upstream sync.
- Install scripts ported to a flat layout (each skill is a top-level folder with `SKILL.md`) and adapted for Claude Code, Codex, and OpenClaw skill dirs.

## Upstream sync entries

_The refresh-upstream.sh cron writes a dated report at `local/sync-reports/<UTC-timestamp>-upstream.md` whenever it runs. Reports older than the latest CHANGELOG entry can be deleted._
