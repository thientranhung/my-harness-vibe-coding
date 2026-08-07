# Build loop + gates (always-on invariant · FW-019 → FW-026)

Full method: `docs/governance/working-method.md` §3–§4, §7 + `docs/governance/rules.md`
§3. Resolve WHICH role you are via `.claude/rules/role-thomas.md` FIRST.

- **Four personas, one harness.** **Thomas** (root): align → plan → plan gate via Rin →
  dispatch → verify BY ARTIFACT (never self-report) → own merge + Herdr/Git cleanup;
  never hand-writes product slices. **Dan** (slice lead, pane `dan:<slice-key>`, runtime
  per `.agents/orchestrator.md`) orchestrates **James** (executor, sibling pane, same
  worktree, the ONLY writer) with findings-only review — James applies every fix; Dan's
  approval is formative, never independent. **Rin** (ALWAYS an observable gate PANE, never
  a subagent; no pane possible = STOP; `review-with-rin`) is the SOLE independent gate,
  milestones only: `mode=adversarial`
  on every finalized plan, `mode=code-review` on the explicit `<base>...<branch>` diff +
  PR checklist per slice/PR and epic close. Rin writes its report OUTSIDE every checkout;
  Thomas collects it. BOTH gates LOOP: Rin → **Thomas** classifies → Dan directs James →
  fresh Rin re-gates, until REAL findings are exhausted (recorded wontfix is a legal
  exit); Rin and Dan never talk. Dispatch is always worktree-isolated (FW-016;
  `.claude/rules/agent-worktree-isolation.md`). Non-product work stays with Thomas.
- **Cross-vendor arm — THOMAS fires it, end-of-phase only, never in a loop** (owner
  2026-07-16; never Rin). Two points: plan END (recorded under
  `## Plan gate`; no plan builds ungated) and review END (final SHA). At each, ≤2 passes
  — the second only after BLOCKING findings, re-reviewing the FULL artifact
  (2026-08-05). It calls the OTHER vendor: Claude root → codex plugin; Codex root →
  isolated `claude -p`; unavailable → `NOT RUN`, owner accepts. Mechanics:
  `/codex-gate`; review ≠ rescue.
- **Branch → PR → review, always.** Slice branch off `main` → build → repo-root full
  typecheck + tests green → findings applied → **SIMPLIFY** → docs-sync → PR → Rin gate →
  merge.
  **The simplify pass is MANDATORY for every product-code slice** (`working-method.md` owns
  it) and it runs ONCE on the WHOLE slice diff **BEFORE the first Rin round** — so the gate
  reviews the tree that will actually merge. Behaviour-preserving only; anything that would
  change behaviour is a finding for Thomas, not a change. **Dan applies the lens READ-ONLY
  and James runs any writing tool** (FW-036). **It leaves a `simplify(slice):` commit even
  when it finds nothing** (`--allow-empty`) — that marker is the artifact the gate checks,
  because a clean pass and a skipped pass leave the same tree. James's per-increment passes
  use `simplify(increment):`; the prefixes must stay distinct or an increment marker passes
  the gate for a whole-slice pass that never ran.
  It is named here because a consuming project
  SKIPPED it through five gate rounds: it lived only in load-on-demand docs, never in the
  always-on rule or the dispatch checklist, so nobody saw it until the owner asked. **A rule
  that is not present where it must be remembered does not exist.**
  **Never commit product code straight to `main`.** Doc-only governance diffs: ONE
  cross-vendor pass + human accept (rules §7).
- **Long-running work:** epic `STATUS.md` in `.scratch/<slug>/` is the resume contract;
  re-ground from it + `git log` after any break or compaction (context boundary:
  `.claude/rules/agent-worktree-isolation.md`). Merged small PRs are the checkpoints.
