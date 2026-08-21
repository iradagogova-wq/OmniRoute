#!/bin/bash
# SessionStart hook — provision the graphify CLI.
#
# The repository carries the skill *instructions* in .claude/skills/graphify/;
# this script supplies the `graphify` *executable* those instructions drive.
# Without it the skill loads but every command in it fails with "not found".
set -euo pipefail

# Only provision remote containers (Claude Code on the web). A local checkout is
# a developer's own machine — never mutate its global tool state from a hook.
# Drop this guard if you want local sessions provisioned too.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

export PATH="$HOME/.local/bin:$PATH"

if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi

# --upgrade keeps this idempotent: a re-run upgrades in place instead of
# failing because the tool is already installed.
uv tool install --upgrade graphifyy

# Persist PATH so `graphify` resolves in every tool call for the whole session,
# not just inside this script.
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'
if [ -n "${CLAUDE_ENV_FILE:-}" ] && ! grep -qxF "$PATH_LINE" "$CLAUDE_ENV_FILE" 2>/dev/null; then
  echo "$PATH_LINE" >> "$CLAUDE_ENV_FILE"
fi

graphify --version
