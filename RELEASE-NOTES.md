# Astraler Harness 0.10.2

## Release intent

Owner feedback from live use: `orchestrator.md` had grown into config-plus-manual and was
hard to edit confidently. It is the owner's switchboard — it should read like one.

## Behavioral changes

- **orchestrator.md slimmed 75 → 29 lines, zero semantic change.** Two tables (Active,
  Fallback) + a six-line header + one opencode example row. All explanatory prose was
  deleted, not moved: every removed fact already had a single owner elsewhere —
  effort-flag mapping and the Codex-profile-match floor in
  `.agents/skills/dispatch-slice/`, the session-start read and rin-row application in
  `thomas-leader.md`, root launch commands in `AGENTS.harness.md`. The
  "opencode slots" placeholder table is gone; opencode is used by swapping the example
  row into a table.

## Migration guidance

- Installed projects: adaptation replaces the file's structure while preserving the
  project's tuned rows (three-way merge; owner values win). A hand-edit to the slim
  shape is an acceptable equivalent — the file is owner-editable.

## Validation floors

- orchestrator.md contains exactly two role tables + header + example; every Runtime
  cell is one of claude/codex/opencode; dispatch still resolves all four roles.
- All 0.10.x floors unchanged.
