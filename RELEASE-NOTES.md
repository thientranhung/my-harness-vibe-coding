# Astraler Harness 0.11.3

## Release intent

Port-forward of live-project feedback on the code-scout: the scout fabricated a "missing
capability" finding and answered design questions itself. Root cause was contract + model,
not "AI hallucinates" — the contract had no law for negative claims, its report shape
invited answers the Facts-only rule forbids, and the role was pinned to a checklist-tier
model while its job (blast-radius seam derivation) is read-and-conclude.

## Behavioral changes

- **Negative-claim law (scout):** any "X is missing / doesn't exist / not implemented"
  must list the exact searches run (patterns + paths) and carry the label **UNPROVEN** —
  absence can't be proven by grep. New `NEGATIVE CLAIMS (UNPROVEN):` line in the report
  shape; negative claims are banned from SURPRISES. Thomas's side (`/code-scout` skill)
  treats them as hypotheses: re-run and extend the listed searches before a plan
  milestone depends on an absence.
- **QUESTIONS escape hatch (scout):** answers only with `file:line`; a question the code
  doesn't answer gets the mandatory reply "not answerable from code — design decision
  (Thomas's call)" — never an inference on Thomas's behalf. This closes the internal
  contradiction where the report shape invited answers the Facts-only rule forbids.
- **code-scout model: haiku → sonnet 4.6** (`model: claude-sonnet-4-6`), scout only —
  it is a read-and-conclude role, and one wrong conclusion (a phantom milestone in a
  plan) costs more than the token savings. `governance-advisor` stays haiku (genuinely a
  checklist/drift-check role). The Codex adapter gains the same two laws in its
  developer instructions; its model still follows the profile.
- **`orchestrator.md` rows (owner 2026-08-03):** Active dan-senior (claude) moves
  opus → `claude-sonnet-5` (CLI-verified id); Active james-dev (codex) stays
  `gpt-5.6-luna` with effort settled at `high` (CLI-verified enum ceiling is `max`,
  `high` chosen for cost). The ready-to-swap example stash grows to cover opencode (two
  models) and codex — owner convenience for quick table edits, no semantic change to
  resolution.
- **Cross-vendor symmetry — the gate arm always calls the OTHER vendor:** a Codex root
  now runs ONE `claude -p` pass (headless, on named `<base>...<head>` refs) at plan END
  and review END, mirroring the Claude-root → codex plugin direction. This closes the
  self-exempting wording where the Codex-native pass claimed to BE the cross-vendor arm.
  On failover the native lens carries the gate; the vendor that actually ran is always
  recorded. (`codex-plan-gate`, `codex-review-with-rin`, `codex-gate`, rules §3/§5,
  `build-loop-gates`.)
- **Rin pane dispatch path (owner 2026-08-03, ported back from a live-project
  instruction):** the canonical path stays the inline `isolation:"worktree"` subagent;
  Thomas may instead run Rin as Herdr pane `rin:<slice-key>` (own worktree, same
  isolation + read-only contract) for (1) long reviews / epic close, (2) cross-vendor
  mismatch where the root's subagent path can't dispatch the needed runtime, or (3)
  Thomas's judgment (duration, observability, quota). Pane Rin retires with the slice
  tab. (`review-with-rin`, `dispatch-slice` FW-030 table, the three always-on rules.)

## Migration guidance

- Doc-only diff: `code-scout` agent + skill, `working-method.md` §5 dispatch line, Codex
  scout adapter. The origin project should take this via adaptation rather than its
  planned local edit, so the wording converges instead of forking.

## Validation floors

- `harness/.claude/agents/code-scout.md` frontmatter reads `model: claude-sonnet-4-6`;
  the only remaining haiku pin in the payload is `governance-advisor`.
- A scout report with a negative claim shows the searches run and the UNPROVEN label.
- No payload text claims a native pass IS the cross-vendor arm; both root directions
  name their invocation (`codex-companion.mjs` / `claude -p`).
- A pane-dispatched Rin appears only as `rin:<slice-key>` with its own worktree and is
  retired with the slice tab.
- Always-on rules stay within the 0.11.0 word budget (≤1100 words total).
- All 0.11.2 floors unchanged.
