#!/usr/bin/env bash
###############################################################################
# sync.sh — keep this snapshot folder and the live Claude Code setup in sync.
#
#   ./sync.sh snapshot   copy LIVE config -> this folder (refresh the backup)
#   ./sync.sh install    copy this folder -> LIVE config (new machine setup)
#
# Live locations: ~/.claude/{CLAUDE.md,commands,skills}.
#
# This is the non-AWS variant: no deploy kit, no platform terraform, no
# Terraform provider cache. The `main` branch carries those.
#
# Deliberately NOT synced:
#   ~/.claude/settings.json   can hold plaintext MCP tokens; per-machine only
#   ~/.claude/plugins/        org-managed + marketplace, not file-copyable
###############################################################################
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-}" in
  snapshot)
    cp ~/.claude/CLAUDE.md claude/CLAUDE.md

    # ALL slash commands, not just setup.md — the global CLAUDE.md references
    # /polish, /critique, /audit, /teach-impeccable and friends by name.
    rm -rf claude/commands
    mkdir -p claude/commands
    cp ~/.claude/commands/*.md claude/commands/

    # ALL skills (checkpoint, ...)
    rm -rf claude/skills
    mkdir -p claude/skills
    cp -R ~/.claude/skills/. claude/skills/
    # Drop Python build artifacts if a skill ships any.
    find claude/skills -name '__pycache__' -type d -prune -exec rm -rf {} + 2>/dev/null || true
    find claude/skills -name '*.pyc' -delete 2>/dev/null || true

    echo "Snapshot refreshed from live config ($(date '+%Y-%m-%d %H:%M'))."
    echo "  commands:   $(ls -1 claude/commands/*.md | wc -l | tr -d ' ') files"
    echo "  skills:     $(ls -1d claude/skills/*/ | wc -l | tr -d ' ') dirs"
    ;;
  install)
    mkdir -p ~/.claude/commands ~/.claude/skills
    cp claude/CLAUDE.md ~/.claude/CLAUDE.md
    cp claude/commands/*.md ~/.claude/commands/

    # Replace only the skills this snapshot ships; leave any others in place.
    for d in claude/skills/*/; do
      n=$(basename "$d")
      rm -rf ~/.claude/skills/"$n"
      cp -R "$d" ~/.claude/skills/"$n"
    done
    # Restore the executable bit that git does not preserve on copy. Guarded,
    # because which scripts exist changes between skill versions and this
    # script runs under `set -e`.
    find ~/.claude/skills -name '*.sh' -exec chmod +x {} + 2>/dev/null || true

    echo "Live config installed. See docs/NEW-MACHINE-SETUP.md for the rest."
    echo "Reminder: plugins and MCP servers are NOT installed by this script."
    ;;
  *)
    echo "usage: $0 snapshot|install" >&2
    exit 1
    ;;
esac
