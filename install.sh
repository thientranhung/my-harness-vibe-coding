#!/usr/bin/env bash
# Install the Astraler vibe-coding harness into a target project repo.
#
# Usage:
#   ./install.sh <target-repo-path> [--project-name NAME] [--force]
#
#   --project-name NAME   Substituted into templates ({{PROJECT_NAME}}).
#                         Default: basename of the target path.
#   --force               Overwrite files that already exist in the target.
#                         Default: existing files are left untouched (reported as skipped),
#                         so re-running after a harness upgrade only adds/updates what you allow.
#   --skip-checks         Skip the machine requirements check (not recommended).
set -euo pipefail

HARNESS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PAYLOAD="$HARNESS_ROOT/harness"
TEMPLATES="$HARNESS_ROOT/templates"
VERSION="$(cat "$HARNESS_ROOT/VERSION")"

TARGET="${1:-}"
[ -n "$TARGET" ] || { echo "Usage: $0 <target-repo-path> [--project-name NAME] [--force]" >&2; exit 2; }
shift

PROJECT_NAME=""
FORCE=0
SKIP_CHECKS=0
while [ $# -gt 0 ]; do
  case "$1" in
    --project-name) PROJECT_NAME="${2:?--project-name needs a value}"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --skip-checks) SKIP_CHECKS=1; shift ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

# Machine requirements gate — the harness method depends on these being present.
if [ "$SKIP_CHECKS" -ne 1 ]; then
  if ! "$HARNESS_ROOT/check-requirements.sh"; then
    echo
    echo "Aborting install: machine requirements not met (see [MISS] above)." >&2
    echo "Fix them and re-run, or use --skip-checks to install anyway." >&2
    exit 1
  fi
  echo
fi

[ -d "$TARGET" ] || { echo "Target does not exist: $TARGET" >&2; exit 2; }
TARGET="$(cd "$TARGET" && pwd)"
[ -n "$PROJECT_NAME" ] || PROJECT_NAME="$(basename "$TARGET")"

if [ ! -d "$TARGET/.git" ]; then
  echo "WARNING: $TARGET is not a git repository. The harness assumes branch → PR → review flow."
fi

installed=0; skipped=0; overwritten=0

copy_file() { # $1 = src, $2 = dst
  local src="$1" dst="$2"
  if [ -e "$dst" ]; then
    if [ "$FORCE" -eq 1 ]; then
      mkdir -p "$(dirname "$dst")"; cp -p "$src" "$dst"; overwritten=$((overwritten+1))
      echo "  overwrote  ${dst#"$TARGET"/}"
    else
      skipped=$((skipped+1))
      echo "  skipped    ${dst#"$TARGET"/} (exists; use --force to overwrite)"
    fi
  else
    mkdir -p "$(dirname "$dst")"; cp -p "$src" "$dst"; installed=$((installed+1))
    echo "  installed  ${dst#"$TARGET"/}"
  fi
}

echo "Installing harness v$VERSION into $TARGET (project: $PROJECT_NAME)"

echo "-- payload (.claude, docs/governance, scripts)"
while IFS= read -r -d '' src; do
  copy_file "$src" "$TARGET/${src#"$PAYLOAD"/}"
done < <(find "$PAYLOAD" -type f ! -name '.DS_Store' -print0)

# Expose the bundled skill pack (.agents/skills/*) as project skills via symlinks in
# .claude/skills — same layout the origin project uses. Relative links so the repo moves.
if [ -d "$PAYLOAD/.agents/skills" ]; then
  echo "-- skill-pack symlinks (.claude/skills -> ../../.agents/skills)"
  mkdir -p "$TARGET/.claude/skills"
  for d in "$PAYLOAD/.agents/skills"/*/; do
    name="$(basename "$d")"
    link="$TARGET/.claude/skills/$name"
    if [ -e "$link" ] || [ -L "$link" ]; then
      skipped=$((skipped+1))
      echo "  skipped    .claude/skills/$name (exists)"
    else
      ln -s "../../.agents/skills/$name" "$link"; installed=$((installed+1))
      echo "  linked     .claude/skills/$name"
    fi
  done
fi

echo "-- templates (created only if absent)"
render_template() { # $1 = template path, $2 = dst
  local src="$1" dst="$2"
  if [ -e "$dst" ] && [ "$FORCE" -ne 1 ]; then
    skipped=$((skipped+1))
    echo "  skipped    ${dst#"$TARGET"/} (exists; use --force to overwrite)"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  sed "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" "$src" > "$dst"
  if [ -e "$dst" ] && [ "$FORCE" -eq 1 ]; then overwritten=$((overwritten+1)); else installed=$((installed+1)); fi
  echo "  rendered   ${dst#"$TARGET"/}"
}
render_template "$TEMPLATES/CLAUDE.md.template"       "$TARGET/CLAUDE.md"
render_template "$TEMPLATES/AGENTS.md.template"       "$TARGET/AGENTS.md"
render_template "$TEMPLATES/docs/SYSTEM.md.template"  "$TARGET/docs/SYSTEM.md"
render_template "$TEMPLATES/docs/INDEX.md.template"   "$TARGET/docs/INDEX.md"

mkdir -p "$TARGET/.claude"
echo "$VERSION" > "$TARGET/.claude/harness-version"

# Sync the watcher script to its canonical machine path (dispatch recipes call it there).
CANON="$HOME/.claude/scripts/herdr-watch-terminal.sh"
SRC_WATCHER="$PAYLOAD/scripts/herdr-watch-terminal.sh"
if [ -f "$SRC_WATCHER" ]; then
  if [ ! -f "$CANON" ]; then
    mkdir -p "$HOME/.claude/scripts"; cp -p "$SRC_WATCHER" "$CANON"
    echo "-- synced herdr-watch-terminal.sh to $CANON"
  elif ! cmp -s "$SRC_WATCHER" "$CANON"; then
    echo "-- NOTE: $CANON differs from the harness copy — reconcile them (they must stay in sync)."
  fi
fi

echo
echo "Done. installed=$installed overwritten=$overwritten skipped=$skipped (harness v$VERSION)"
cat <<'EOF'

Next steps in the target repo:
  1. Fill in docs/SYSTEM.md (What/Components/Rules) and docs/INDEX.md — the TODOs.
  2. Review AGENTS.md; add project ops skills (local dev, deploy, browser test) as needed.
  3. Start a root Claude Code session — it resolves to the Thomas role per .claude/rules/role-thomas.md.
EOF
