#!/bin/bash
# SessionStart hook: bootstrap and keep ~/.claude/ in sync with
# watapon-euco/Environment.
#
# Cloud sessions (CLAUDE_CODE_REMOTE=true) always sync: a container may
# boot from an environment snapshot that already carries a stale
# ~/.claude/CLAUDE.md, and that stale copy must never block the refresh.
# Elsewhere, a marker file (~/.claude/.env-dotfiles-managed) records that
# this machine is managed by us and should keep re-syncing; without the
# marker, a pre-existing ~/.claude/CLAUDE.md is assumed to be a real
# user's own config and is left untouched.

set -uo pipefail

MARKER="$HOME/.claude/.env-dotfiles-managed"

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ] \
  && [ ! -f "$MARKER" ] && [ -f "$HOME/.claude/CLAUDE.md" ]; then
  exit 0
fi

DOTFILES_REPO="https://github.com/watapon-euco/Environment"
CLONE_DIR="/tmp/_env-dotfiles"

# Always track main explicitly — a bare clone follows the repo's default
# branch on GitHub, which has pointed at stale work branches before.
if [ -d "$CLONE_DIR/.git" ]; then
  git -C "$CLONE_DIR" fetch --quiet origin main \
    && git -C "$CLONE_DIR" checkout --quiet -B main origin/main || true
else
  rm -rf "$CLONE_DIR"
  if ! git clone --depth 1 --branch main --quiet "$DOTFILES_REPO" "$CLONE_DIR"; then
    echo "environment sync: clone failed; continuing without shared config" >&2
    exit 0
  fi
fi

echo "environment sync: applying $(git -C "$CLONE_DIR" rev-parse --short HEAD)"
bash "$CLONE_DIR/setup.sh"
touch "$MARKER"
