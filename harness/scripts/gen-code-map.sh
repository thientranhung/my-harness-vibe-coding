#!/usr/bin/env bash
# gen-code-map.sh — CODE-MAP.md SKELETON generator (TS-monorepo port of
# inception's Go variant; owner-adopted 2026-07-17).
#
# Usage: scripts/gen-code-map.sh <app-dir>
#   e.g. scripts/gen-code-map.sh apps/<app>
#
# Emits a CODE-MAP.md skeleton to STDOUT ONLY. It never writes a file and
# never touches curated prose — redirect and hand-merge:
#   scripts/gen-code-map.sh apps/<app> > /tmp/<app>-skeleton.md
# then copy the entry lines you need into the curated apps/<app>/CODE-MAP.md,
# replacing "TODO: responsibility" with a real sourced one-line description.
# Every hot-file/gotcha must cite a file path or ADR/ledger id.
#
# Why stdout-only instead of an idempotent in-place merge: simpler, no
# marker-parsing to get wrong (same reasoning as inception wave-1). If a
# future wave needs auto-merge, add markers then — don't build ahead of need.
#
# Output has two independently-regenerable subsections under "## Package map":
#   ### src dirs        — every directory under src/ (depth ≤ 2)
#   ### top-level files — every source file directly in src/

set -euo pipefail

usage() {
  echo "Usage: $0 <app-dir>   (e.g. apps/<app>)" >&2
  exit 1
}

[ $# -eq 1 ] || usage
dir=$1
[ -d "$dir" ] || { echo "error: not a directory: $dir" >&2; exit 1; }
[ -f "$dir/package.json" ] || { echo "error: no package.json in $dir (not an app dir)" >&2; exit 1; }
[ -d "$dir/src" ] || { echo "error: no src/ in $dir" >&2; exit 1; }

app_name=$(basename "$dir")

echo "# CODE-MAP — $app_name"
echo "<!-- Skeleton: scripts/gen-code-map.sh · Semantics: curated · Docs-sync rules §2"
echo "     RULES: code>map · map points, grep confirms · ≤1 page -->"
echo
echo "## What it is (3 lines)"
echo "TODO"
echo
echo "## Package map (path · 1-line responsibility · ● hot files)"
echo
echo "### src dirs"
find "$dir/src" -mindepth 1 -maxdepth 2 -type d | sort | while IFS= read -r d; do
  rel=${d#"$dir"/}
  echo "- $rel/ — TODO: responsibility"
done
echo
echo "### top-level files"
find "$dir/src" -mindepth 1 -maxdepth 1 -type f \
    \( -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' \) \
  | sort | while IFS= read -r f; do
  rel=${f#"$dir"/}
  echo "- $rel — TODO: responsibility"
done
echo
echo "## Key seams (where a change plugs in)"
echo "TODO"
echo
echo "## Data flow (1 line)"
echo "TODO"
echo
echo "## Gotchas (fix-blocking only, each ← incident/ADR/doc ref)"
echo "TODO"
