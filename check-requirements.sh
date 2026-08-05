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

HAVE_CLAUDE=0; command -v claude >/dev/null 2>&1 && HAVE_CLAUDE=1
HAVE_CODEX=0;  command -v codex  >/dev/null 2>&1 && HAVE_CODEX=1

# 1. Claude Code CLI — degradable to Codex-only single-provider mode when codex is present
if [ "$HAVE_CLAUDE" -eq 1 ]; then
  ok "claude CLI ($(command -v claude))"
elif [ "$HAVE_CODEX" -eq 1 ]; then
  warn "claude CLI not on PATH — single-provider mode (Codex-only)" "Claude-assigned roles resolve from the orchestrator.md fallback rows and Rin's gates run on the Codex lens only; install Claude Code to restore the cross-vendor arm: https://claude.com/claude-code"
else
  miss "no runtime CLI on PATH (need claude or codex)" "install Claude Code (https://claude.com/claude-code) and/or the OpenAI Codex CLI"
fi

# 2. git with worktree support (>= 2.5)
if command -v git >/dev/null 2>&1 && git worktree --help >/dev/null 2>&1; then
  ok "git with worktree support ($(git --version))"
else
  miss "git with worktree support" "install/upgrade git >= 2.5"
fi

# 3. herdr 0.7.5 command surface — slice dispatch runs in visible named Herdr tabs
if command -v herdr >/dev/null 2>&1; then
  HERDR_VERSION="$(herdr --version 2>/dev/null | awk '{print $NF}')"
  if herdr agent prompt --help >/dev/null 2>&1 &&
     herdr agent wait --help >/dev/null 2>&1 &&
     herdr agent read --help >/dev/null 2>&1 &&
     herdr agent start --help >/dev/null 2>&1; then
    ok "herdr modern agent API ($HERDR_VERSION; prompt/wait/read/start)"
  else
    miss "herdr lacks the required 0.7.5 agent API" "upgrade herdr; dispatch requires agent prompt, wait, read, and start"
  fi
else
  miss "herdr not on PATH" "install herdr (terminal multiplexer for coding agents), e.g. brew install herdr"
fi

# 4. herdr skill — agents drive herdr through this skill
if [ -d "$HOME/.agents/skills/herdr" ]; then
  ok "herdr skill (~/.agents/skills/herdr)"
else
  miss "herdr skill missing" "install the herdr skill into ~/.agents/skills/herdr"
fi

# 5–7. Codex surfaces — required for the cross-vendor arm, DEGRADABLE to
# single-provider mode: with the claude CLI present but codex absent, these report WARN
# (not MISS) and the harness runs Claude-only — Rin fails over to the same-vendor lens
# and Codex-assigned roles resolve from the fallback rows in .agents/orchestrator.md.
codex_gap() { # degradable codex-side gap: WARN in Claude-only mode, MISS otherwise
  if [ "$HAVE_CLAUDE" -eq 1 ] && [ "$HAVE_CODEX" -eq 0 ]; then
    warn "$1 — single-provider mode (Claude-only)" "cross-vendor arm unavailable: Rin fails over to the same-vendor lens; Codex-assigned roles resolve from the orchestrator.md fallback rows. $2"
  else
    miss "$1" "$2"
  fi
}

# 5. Codex CLI — the cross-vendor arm of Rin's gates
if [ "$HAVE_CODEX" -eq 1 ]; then
  ok "codex CLI ($(command -v codex))"
else
  codex_gap "codex CLI not on PATH" "install OpenAI Codex CLI to restore the cross-vendor arm, e.g. brew install codex"
fi

# 6. Codex plugin installed in Claude Code (provides /codex:review etc.) — a Claude-side
# surface: moot in Codex-only mode
PLUGINS_JSON="$HOME/.claude/plugins/installed_plugins.json"
if [ "$HAVE_CLAUDE" -eq 0 ] && [ "$HAVE_CODEX" -eq 1 ]; then
  warn "Codex plugin check skipped — single-provider mode (Codex-only)" "the plugin lives inside Claude Code; install Claude Code first to restore the cross-vendor arm on a Claude root"
elif [ -f "$PLUGINS_JSON" ] && grep -q '"codex@' "$PLUGINS_JSON"; then
  ok "Codex plugin in Claude Code (codex@… in installed_plugins.json)"
else
  codex_gap "Codex plugin not installed in Claude Code" "in an interactive claude session: /plugin → install 'codex' (marketplace: openai-codex)"
fi

# 7. Codex role profiles (thomas-leader + dan-senior + james-dev + rin-reviewer) — machine-local, never silently provisioned
for CODEX_PROFILE_NAME in thomas-leader dan-senior james-dev rin-reviewer; do
  if [ -f ".codex/profiles/${CODEX_PROFILE_NAME}.config.toml" ]; then
    CODEX_PROFILE_TEMPLATE=".codex/profiles/${CODEX_PROFILE_NAME}.config.toml"
  else
    CODEX_PROFILE_TEMPLATE="harness/.codex/profiles/${CODEX_PROFILE_NAME}.config.toml"
  fi
  CODEX_PROFILE_DEST="${CODEX_HOME:-$HOME/.codex}/${CODEX_PROFILE_NAME}.config.toml"
  if [ -f "$CODEX_PROFILE_TEMPLATE" ]; then
    if [ -f "$CODEX_PROFILE_DEST" ] && cmp -s "$CODEX_PROFILE_TEMPLATE" "$CODEX_PROFILE_DEST"; then
      ok "Codex ${CODEX_PROFILE_NAME} profile installed and matches tracked template"
    elif [ -f "$CODEX_PROFILE_DEST" ]; then
      warn "Codex ${CODEX_PROFILE_NAME} profile drift detected" "compare $CODEX_PROFILE_TEMPLATE with $CODEX_PROFILE_DEST; adaptation needs explicit confirmation before overwrite"
    else
      warn "Codex ${CODEX_PROFILE_NAME} profile not provisioned" "adaptation needs explicit confirmation before copying $CODEX_PROFILE_TEMPLATE to $CODEX_PROFILE_DEST"
    fi
  else
    warn "Codex ${CODEX_PROFILE_NAME} profile template not found in current directory" "run this check from the package or an adapted project root"
  fi
done

# 8. Canonical watcher script location used by dispatch recipes
if [ -f "$HOME/.claude/scripts/herdr-watch-terminal.sh" ]; then
  ok "~/.claude/scripts/herdr-watch-terminal.sh present"
else
  warn "~/.claude/scripts/herdr-watch-terminal.sh missing" "the adaptation agent must sync harness/scripts/herdr-watch-terminal.sh after inspecting local drift"
fi

# opencode — optional third provider; never gates the required flow
if command -v opencode >/dev/null 2>&1; then
  ok "opencode CLI ($(command -v opencode)) — optional third provider; can carry roles per orchestrator.md opencode rows"
fi

if [ "$CHECK_OPTIONAL" -eq 1 ]; then
  echo
  echo "OPTIONAL (project-dependent):"
  if ! command -v opencode >/dev/null 2>&1; then
    warn "opencode CLI not on PATH" "optional third provider; needed only when orchestrator.md assigns roles to opencode (e.g. brew install opencode)"
  fi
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
