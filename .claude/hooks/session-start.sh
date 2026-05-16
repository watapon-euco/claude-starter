#!/bin/bash
# SessionStart hook for repositories created from the claude-starter template.
#
# Purpose:
#   When a Claude Code session starts in a cloud/remote environment (e.g.
#   the GitHub connector or a fresh ephemeral container), pull the latest
#   shared dotfiles from watapon-euco/Environment and run setup.sh so that
#   ~/.claude/ is populated with the team's CLAUDE.md, agents, and settings.
#
# Local sessions are skipped: ~/.claude/ already persists locally and there
# is no need to re-sync on every session start.

set -euo pipefail

# Skip in local environments. Remote/ephemeral Claude Code containers set
# CLAUDE_CODE_REMOTE=true; if the variable is unset we assume local.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

DOTFILES_REPO="https://github.com/watapon-euco/Environment"
CLONE_DIR="/tmp/_env-dotfiles"

if [ -d "$CLONE_DIR/.git" ]; then
  git -C "$CLONE_DIR" pull --ff-only --quiet || true
else
  rm -rf "$CLONE_DIR"
  git clone --depth 1 --quiet "$DOTFILES_REPO" "$CLONE_DIR"
fi

bash "$CLONE_DIR/setup.sh"
