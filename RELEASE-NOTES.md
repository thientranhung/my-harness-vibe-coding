# Astraler Harness 0.10.1

## Release intent

One naming correction found by the owner in the first 0.10.0 deployment: the
orchestrator Runtime column mixed two names for the same runtime — Active rows said
`codex` while Fallback rows said `gpt` (a leftover from the retired models.toml
provider-key naming). One concept, one name.

## Behavioral changes

- **Runtime column values are runtime names only: `claude` | `codex` | `opencode`.**
  The orchestrator.md fallback rows now say `codex` (was `gpt`); the thomas Codex
  profile comment and ADAPT-HARNESS references follow. Provider specifics live in the
  Model ID (e.g. `gpt-5.6-sol`, `opencode-go/gpt-5.6-luna`), never in the Runtime
  column. No behavior changes — dispatch already resolved these rows through the Codex
  launcher.

## Migration guidance

- Installed projects: adaptation re-merges `.agents/orchestrator.md` (replace `gpt`
  with `codex` in the Runtime column; drop any locally added note explaining the old
  double naming), the thomas profile comment, and the ADAPT references. Owner-tuned
  Model/Effort values are preserved. A hand-edit of the project's orchestrator.md is an
  acceptable equivalent — the file is owner-editable.

## Validation floors

- `grep -rn '| gpt |' .agents/orchestrator.md` in an installed project → zero hits;
  every Runtime cell is one of claude/codex/opencode.
- All 0.10.0 floors unchanged.
