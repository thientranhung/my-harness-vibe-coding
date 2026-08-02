# Astraler Harness 0.11.0

## Release intent

The owner found the always-on surfaces billing every session for incident narratives and
restated mechanics. This release is a token diet: **zero semantic change** — compression
and de-duplication only, with FW-reference conservation machine-verified per file.

## Behavioral changes (of the text, not the method)

- **Always-on `.claude/rules/` slimmed 2129 → ~1030 words** (isolation 1036 → ~440,
  build-loop 516 → ~290, role-thomas 442 → ~200, no-secrets 135 → ~95). Rules now carry
  the law + `FW-xxx` code only; incident stories and recovery patterns stay in the
  ledger (`docs/governance/memory/`), which already owned them.
- **Personas slimmed:** `rin-reviewer.md` 1729 → ~1000, `thomas-leader.md` 1426 → ~910;
  `AGENTS.harness.md` 872 → ~690. All contracts, modes, checklists, and boundaries
  retained; duplicated explanations said once.
- **6-way lifecycle text de-duplicated.** Single owners: full mechanics =
  `dispatch-slice` skill (unchanged); binding summary = rules §3; always-on floor = one
  block in `agent-worktree-isolation.md`. build-loop-gates, thomas-leader,
  working-method §7 and AGENTS.harness now point instead of restating.
- **Regrowth stopper:** `docs-staleness-audit.sh` gains AXIS 4 — word budgets for the
  always-on surfaces (`.claude/rules/` total ≤ 1100; rin ≤ 1200; thomas ≤ 1100); over
  budget fails the audit. Raising a budget requires an owner decision in the same
  commit.
- Dropped one dangling pointer (`worktree-agents-stale-base`, referenced nowhere else).

## Migration guidance

- These files are harness-owned: adaptation replaces their bodies wholesale on upgrade
  and REPORTS any project-local additions it had to carry over instead of silently
  dropping them.
- Skills are untouched — on-demand surfaces are the right place for full detail.

## Validation floors

- Per edited file, `grep -o 'FW-[0-9]*' | sort -u` is identical before/after.
- `docs-staleness-audit.sh` AXIS 4 passes on the installed project.
- All 0.10.x behavioral floors unchanged (this release changes no behavior).
