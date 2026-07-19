#!/usr/bin/env bash
# Doctor for the Astraler vibe-coding harness — verifies the MACHINE has everything
# the harness depends on. Run before install.sh, and again on any new machine.
#
# Usage: ./check-requirements.sh [--optional-too]
# Exit:  0 = all REQUIRED checks pass · 1 = at least one REQUIRED check failed
set -uo pipefail

CHECK_OPTIONAL=0
[ "${1:-}" = "--optional-too" ] && CHECK_OPTIONAL=1

fail=0
ok()   { printf '  [OK]   %s\n' "$1"; }
miss() { printf '  [MISS] %s\n         → %s\n' "$1" "$2"; fail=1; }
warn() { printf '  [WARN] %s\n         → %s\n' "$1" "$2"; }

echo "Astraler harness — requirements check"
echo
echo "REQUIRED:"

# 1. Claude Code CLI
if command -v claude >/dev/null 2>&1; then
  ok "claude CLI ($(command -v claude))"
else
  miss "claude CLI not on PATH" "install Claude Code: https://claude.com/claude-code"
fi

# 2. git with worktree support (>= 2.5)
if command -v git >/dev/null 2>&1 && git worktree --help >/dev/null 2>&1; then
  ok "git with worktree support ($(git --version))"
else
  miss "git with worktree support" "install/upgrade git >= 2.5"
fi

# 3. herdr binary — Dan dispatch panes run inside herdr
if command -v herdr >/dev/null 2>&1; then
  ok "herdr binary ($(command -v herdr))"
else
  miss "herdr not on PATH" "install herdr (terminal multiplexer for coding agents), e.g. brew install herdr"
fi

# 4. herdr skill — agents drive herdr through this skill
if [ -d "$HOME/.agents/skills/herdr" ]; then
  ok "herdr skill (~/.agents/skills/herdr)"
else
  miss "herdr skill missing" "install the herdr skill into ~/.agents/skills/herdr"
fi

# 5. Codex CLI — the end-of-phase cross-vendor gate
if command -v codex >/dev/null 2>&1; then
  ok "codex CLI ($(command -v codex))"
else
  miss "codex CLI not on PATH" "install OpenAI Codex CLI (the harness's end-of-phase gate), e.g. brew install codex"
fi

# 6. Codex plugin installed in Claude Code (provides /codex:review etc.)
PLUGINS_JSON="$HOME/.claude/plugins/installed_plugins.json"
if [ -f "$PLUGINS_JSON" ] && grep -q '"codex@' "$PLUGINS_JSON"; then
  ok "Codex plugin in Claude Code (codex@… in installed_plugins.json)"
else
  miss "Codex plugin not installed in Claude Code" "in an interactive claude session: /plugin → install 'codex' (marketplace: openai-codex)"
fi

# 7. Canonical watcher script location used by dispatch recipes
if [ -f "$HOME/.claude/scripts/herdr-watch-terminal.sh" ]; then
  ok "~/.claude/scripts/herdr-watch-terminal.sh present"
else
  warn "~/.claude/scripts/herdr-watch-terminal.sh missing" "install.sh will offer to copy it; or copy harness/scripts/herdr-watch-terminal.sh there yourself"
fi

if [ "$CHECK_OPTIONAL" -eq 1 ]; then
  echo
  echo "OPTIONAL (project-dependent):"
  if command -v agent-browser >/dev/null 2>&1; then
    ok "agent-browser CLI ($(command -v agent-browser))"
  else
    warn "agent-browser CLI not on PATH" "needed only for projects that browser-test through a real logged-in Chrome session"
  fi
  if [ -d "$HOME/.agents/skills/agent-browser" ]; then
    ok "agent-browser skill (~/.agents/skills/agent-browser)"
  else
    warn "agent-browser skill missing" "needed only for browser-backed projects"
  fi
fi

echo
if [ "$fail" -eq 0 ]; then
  echo "All required checks passed."
else
  echo "REQUIRED checks failed — fix the [MISS] items above before installing the harness."
fi
exit "$fail"
