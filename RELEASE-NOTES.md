# Astraler Harness 0.9.0

## Release intent

Move from a solo implementor to an orchestrated slice team, and consolidate independence
into one gate. Through 0.8.x, Dan both wrote and self-reviewed a slice, review authority
was split between Rin and a standalone end-of-phase Codex layer, and models were hardcoded
in role/launch files. 0.9.0 restructures the personas: **Dan becomes the senior slice
lead** (orchestrates, reviews formatively, stays read-only), a new **James executor role**
does all writing, **Rin becomes the sole independent milestone gate** with two modes and a
cross-vendor arm, and the owner-editable **`.agents/orchestrator.md` becomes the single
owner of role → runtime/model/effort** so the owner can retune token cost vs performance
and swap LLM providers without touching role contracts.

## Behavioral changes

- **Slice team topology (Dan orchestrates James):** the root leader creates the
  worktree/branch and one slice tab `slice:<slice-key>`, launching Dan in the lead pane
  `dan:<slice-key>`. Dan creates exactly one sibling pane `james:<slice-key>` (same tab,
  same worktree) and launches James from its model slot. **James is the only writer; Dan
  is read-only** — micro-briefs in, artifact verification and simplify/code-review
  findings out; James applies every fix and pushes on Dan's approval. Role rename:
  `dan-implementor` → `dan-senior` + new `james-dev`, `rin-pr-reviewer` → `rin-reviewer`; skill rename: `dispatch-dan` →
  `dispatch-slice`.
- **Formative vs summative review (anti-overlap contract):** Dan's in-loop senior review
  is author-side team confidence, never independent approval. Rin is the opposite pole —
  summative, milestone-only, never in-loop, never editing.
- **Rin gate consolidation:** Rin gates at milestones only — finalized plan/spec
  (`mode=adversarial`), product slice/PR and epic close (`mode=code-review`) — owning the
  official review tooling. Its cross-vendor arm absorbs the old standalone end-of-phase
  Codex gates: on a Claude root Rin prefers the codex-in-Claude plugin, on a Codex root
  native review is the arm, and on vendor unavailability/quota exhaustion the gate fails
  over to the other vendor's lens **and records which vendor actually ran**. The
  2026-07-16 owner rule survives inside Rin's gates: at most 2 cross-vendor passes per
  slice (plan END + review END), never inside an iteration loop. The `codex-gate` /
  `codex-plan-gate` / `codex-review-with-rin` skills persist as the invocation mechanics
  of that arm, no longer as an independent gate layer.
- **Orchestrator model config:** new owner-editable `.agents/orchestrator.md` maps each
  role to runtime/model/effort (defaults: thomas claude/opus; dan-senior
  claude/opus/medium; james-dev codex/gpt-5.6-luna/max, with the claude-sonnet-4-6/max
  alternative row kept discoverable; rin-reviewer claude/opus/xhigh). Thomas reads it at session
  start; when it is missing or ambiguous he ASKS the owner for the orchestrator model and
  scaffolds the file before dispatching; edits take effect at the next dispatch, never
  retro-changing a running slice. **Runtime is per role — mixing runtimes inside one
  slice is legal** (e.g. Dan on Claude + James on Codex). Effort maps to the Claude
  `--effort` flag (low|medium|high|xhigh|max) or Codex `model_reasoning_effort` in the
  machine profile TOML (none|minimal|low|medium|high|xhigh|max|ultra); the Codex profile
  templates mirror their rows (previous releases forbade pinning). Thomas applies the rin
  row at Rin dispatch. Adding a provider (e.g. an opencode adapter) = new rows + a
  launcher mapping, never a role-contract edit.
- **Lifecycle continuity (FW-028/FW-029 unchanged in substance):** one slice = one slice
  tab (two panes) + one worktree/branch + PR; parallel slices disjoint; sequential slices
  may reuse only the project/epic workspace; checkpoint-before-`/compact` and re-ground
  rules bind both slice sessions; `/clear` never crosses slices. Cleanup stays root-only:
  close the exact slice tab (retiring both panes) when another tab remains, the
  root-managed workspace when it is last, verify both panes gone, then Git cleanup. The
  FW ledger's `dan:<slice-key>` tab wording in FW-029 is historical and left untouched.
- **Role resolution:** `role-thomas.md` now resolves four spawn designations
  (`dan-senior`, `james-dev`, `rin-reviewer`, `thomas-leader`); Dan starting James is
  the one in-slice dispatch exception.

## Migration guidance

- Rename map for upgrades from ≤0.8.1: role `dan-implementor` → `dan-senior` (+ new
  `james-dev`; agent `rin-pr-reviewer` → `rin-reviewer`); skill `dispatch-dan` → `dispatch-slice`; tab `dan:<slice-key>` →
  `slice:<slice-key>` with `dan:`/`james:` panes. Adaptation migrates live references
  semantically and removes superseded harness-owned files only after confirming no unique
  project value remains.
- Machine-local `${CODEX_HOME}/dan-implementor.config.toml` is superseded; adaptation
  reports it and asks before removal. The two new profiles (`dan-senior`, `james-dev`)
  mirror their `.agents/orchestrator.md` codex rows and still require explicit owner
  approval to provision.
- On upgrade, preserve an existing project's tuned orchestrator.md values — merge new
  rows/columns, never reset owner tuning. A project with no orchestrator.md gets one at
  Thomas's next session start (ask + scaffold).
- Do not keep a second independent Codex gate layer: the plan/review cross-vendor passes
  now run inside Rin's gates with the vendor recorded.
- Worktree location/cwd verification (FW-028) and workspace-cwd durability (0.8.1) remain
  mandatory and unchanged.

## Validation floors

- A dispatched slice shows exactly one tab `slice:<slice-key>` with panes
  `dan:<slice-key>` + `james:<slice-key>` over one worktree/branch; James is the only
  writer; Dan's findings are report-only.
- The plan gate and PR gate both run as Rin modes; each gate report names the vendor that
  ran the cross-vendor arm (including any failover reason); the arm never exceeds one
  pass per phase end.
- Launch commands resolve runtime/model/effort from the role's `.agents/orchestrator.md`
  row; the Codex profiles match their codex rows; a session with no orchestrator.md makes
  Thomas ask the owner and scaffold it before any dispatch; a mixed-runtime slice
  (per-role runtimes differing) dispatches correctly.
- Terminal cleanup retires both panes (tab close, or workspace close when last and
  root-managed) before Git cleanup; survivors record owner, reason, next action.
- Staging modifies no path outside `.astraler/`; releases remain immutable.
- Branch-to-PR, unconditional worktree isolation, verify-by-artifact, and security floors
  remain unchanged.
