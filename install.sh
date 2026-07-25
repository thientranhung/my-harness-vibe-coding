#!/usr/bin/env bash
# Stage an immutable Astraler harness release inside a target repository.
#
# This script is deliberately not the semantic installer. It never edits project files.
# After staging, an LLM agent reads ADAPT-HARNESS.md and integrates the release using
# project context, the previously applied release, and the new candidate.
set -euo pipefail

HARNESS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PAYLOAD="$HARNESS_ROOT/harness"
TEMPLATES="$HARNESS_ROOT/templates"
ADAPT_PROMPT="$HARNESS_ROOT/prompts/ADAPT-HARNESS.md"
RELEASE_NOTES="$HARNESS_ROOT/RELEASE-NOTES.md"
VERSION="$(cat "$HARNESS_ROOT/VERSION")"

if ! grep -Fqx "# Astraler Harness $VERSION" "$RELEASE_NOTES"; then
  echo "ERROR: RELEASE-NOTES.md must start with a heading for version $VERSION." >&2
  exit 1
fi

TARGET="${1:-}"
[ -n "$TARGET" ] || {
  echo "Usage: $0 <target-repo-path> [--project-name NAME]" >&2
  exit 2
}
shift

PROJECT_NAME=""
while [ $# -gt 0 ]; do
  case "$1" in
    --project-name) PROJECT_NAME="${2:?--project-name needs a value}"; shift 2 ;;
    # Accepted for compatibility with older commands. Staging performs no machine checks
    # and never overwrites project files, so these flags have no effect.
    --skip-checks|--force)
      echo "NOTE: $1 is retained for command compatibility and has no effect in stage-only mode."
      shift
      ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

[ -d "$TARGET" ] || { echo "Target does not exist: $TARGET" >&2; exit 2; }
TARGET="$(cd "$TARGET" && pwd)"
[ -n "$PROJECT_NAME" ] || PROJECT_NAME="$(basename "$TARGET")"

STATE_ROOT="$TARGET/.astraler"
RELEASES_DIR="$STATE_ROOT/releases"
RELEASE_DIR="$RELEASES_DIR/$VERSION"
CANDIDATE_FILE="$STATE_ROOT/CANDIDATE"
PROJECT_NAME_FILE="$STATE_ROOT/PROJECT_NAME"

mkdir -p "$RELEASES_DIR"
STAGING_DIR="$(mktemp -d "$STATE_ROOT/staging.XXXXXX")"
cleanup() {
  [ ! -d "$STAGING_DIR" ] || rm -rf "$STAGING_DIR"
}
trap cleanup EXIT

cp -R "$PAYLOAD" "$STAGING_DIR/harness"
cp -R "$TEMPLATES" "$STAGING_DIR/templates"
cp "$ADAPT_PROMPT" "$STAGING_DIR/ADAPT-HARNESS.md"
cp "$HARNESS_ROOT/README.md" "$STAGING_DIR/README.md"
cp "$RELEASE_NOTES" "$STAGING_DIR/RELEASE-NOTES.md"
cp "$HARNESS_ROOT/check-requirements.sh" "$STAGING_DIR/check-requirements.sh"
cp "$HARNESS_ROOT/VERSION" "$STAGING_DIR/VERSION"
find "$STAGING_DIR" -name '.DS_Store' -delete

if [ -d "$RELEASE_DIR" ]; then
  if ! diff -qr "$STAGING_DIR" "$RELEASE_DIR" >/dev/null; then
    echo "ERROR: staged release $VERSION differs from this package source." >&2
    echo "Astraler releases are immutable; bump VERSION before staging changed content." >&2
    exit 1
  fi
  echo "Astraler release $VERSION is already staged and unchanged."
else
  mv "$STAGING_DIR" "$RELEASE_DIR"
  echo "Staged Astraler release $VERSION at $RELEASE_DIR"
fi

printf '%s\n' "$VERSION" > "$CANDIDATE_FILE"
printf '%s\n' "$PROJECT_NAME" > "$PROJECT_NAME_FILE"

cat <<EOF

No project files were changed. The agent-driven install/upgrade is ready.

Give your root Claude Code or Codex agent this instruction:

  Read .astraler/releases/$VERSION/ADAPT-HARNESS.md completely and execute it.

The agent will inspect this project, compare any previously applied release, integrate
the candidate semantically, validate the result, and record the applied version.
EOF
