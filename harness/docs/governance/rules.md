---
doc: rules
status: stable
owner: workspace-maintainers
last-reviewed: 2026-07-16
applies-to: workspace
lang: en
---

# Project Rules — Docs Sync

Terse by design (working-method §1): fragments OK, paths/commands verbatim. Project-specific
rules only. Generic process (phases, review, TDD) → [`working-method.md`](working-method.md).
Doc ownership/authority → [`truth-model.md`](truth-model.md).

## 1. Status classes (check before touching anything)

| Class | Paths | Rule |
| :--- | :--- | :--- |
| **Shipped** | the project's production source trees (e.g. `apps/*/`, `packages/*/`) | Production code; load the owning `docs/*.md` first (see `docs/SYSTEM.md` routing) |
| **Target design** | not-yet-existing folders / proposed docs: redesigns under `docs/architecture/`; UI/UX under `docs/stakeholder/design-guidelines/` (`DESIGN.md` + `wireframes/`) | Design only — never write as shipped. Authoritative for the *target*: load before building UI |
| **Stakeholder input** | `docs/stakeholder/` **except `design-guidelines/`** | Immutable input; not implementation truth |
| **Temporary** | `.scratch/` | Not canonical; feature-slug folders, date-prefixed |
| **Reference (historical)** | `docs/references/`, `docs/archive/` | Never source of truth; root `docs/*.md` wins |

## 2. Docs sync (core rule)

Concept change updates docs in the **same slice**. Loop: classify truth type →
find owner doc → check invariants → update docs → link tests/evidence.

| Change | Docs to update |
| :--- | :--- |
| Stakeholder requirement | `docs/stakeholder/` (never edit input meaning silently) |
| System scope / rule / status enum | `docs/SYSTEM.md` + ADR if durable |
| Architecture boundary | `docs/architecture/` + `docs/adr/01-architecture-decisions.md` if durable |
| API endpoint shape | `docs/api-contract.md` |
| DB schema / state machine | `docs/state-machine.md` |
| Core domain logic | the owning domain doc under `docs/` (per `docs/INDEX.md`) |
| External-provider integration | the provider's external-API doc under `docs/` |
| Client/surface behavior (extension, app UI) | the owning surface-design doc under `docs/` |
| App source structure (file added/moved/renamed, seam or entrypoint changed) | `apps/<app>/CODE-MAP.md` (WHERE-layer codemap; skeleton via `scripts/gen-code-map.sh`, prose curated) |
| Env var / secret | `.env.example` + `docs/env-setup.md` |
| Deploy / infra provisioning | `docs/deploy.md` |
| Process / governance | this file (or the owning governance doc / agent file) — **not** an ADR |

**ADR when:** architecture boundary, core domain/data-model, major stack/runtime,
orchestration/deployment. Durable **process/framework** decisions live in the owning
governance doc, not an ADR — ADRs stay product/architecture. **Not for:** typos,
formatting, local refactors, tests-only.

**Mechanism:** author the doc/ADR edits in the same slice (orchestrator, or a delegated
Sonnet subagent — [`working-method.md`](working-method.md) §5); the PR gate (§3) reviews
them (reviewer ≠ author, §5). Run docs-sync in the same slice, then the gates before merge.

**Links:** cite only docs that **exist**. Verify path with `rg` + read before
citing.

**When a decision REVERSES, delete the superseded prose — never stack the correction on
top of it.** A document holding both a claim and its retraction is WORSE than one holding
only the wrong claim: the reader cannot tell which line is live, and a decision cell that
asserts both directions at once will be read either way. Edit the original sentence, or
delete it and write the new one; record the history in the commit message, the ADR, or a
dated changelog entry — not as a contradictory layer in the body. A consuming project hit
this four times in a single plan (a related trap: a summary table marked "folded" while
the body text was untouched — a fix REPORT is not a fix, so verify against the body).

## 3. Gates (plan gate before build; PR gate before merge to `main`)

**Flow per slice: branch off `main` → build (James under Dan's direction) → Dan's
simplify findings applied (product-code slices; doc-only/test-only may skip, named in the
PR) → docs-sync (§2) → PR → gates → merge.**
Never commit product code straight to `main`.

**Upstream of Build:** which workflow feeds the branch (`grilling`/`to-spec`/`to-tickets`/
`wayfinder` vs straight-to-issue) is now agent-operated, not owner-typed — the agent runs the
workflow and answers as owner-proxy, escalating only genuine owner-scale decisions. Full
convention + entry ladder → `working-method.md` §3a. This does **not** change the gates below —
Plan gate and PR gate still apply to whatever the workflow produces, unweakened.

**Gate ownership (FW-026).** Role contracts live in the agent files
(`.claude/agents/thomas-leader.md`, `.agents/roles/dan-senior.md`,
`.agents/roles/james-dev.md`, `.claude/agents/rin-reviewer.md`) — summary: **James**
(the only writer) builds micro-briefs with TDD and repo tests to green under **Dan's**
direction; Dan verifies each increment by artifact and delivers simplify + code-review
lenses as findings James applies — Dan's approval is formative team confidence, never a
gate. **Rin** is the sole independent gate, at milestones only: `mode=adversarial` on the
finalized plan, `mode=code-review` on the explicit `<base>...<branch>` diff (fresh-context
review + PR checklist). **Thomas** authors the plan, dispatches both Rin gates, **fires the
cross-vendor arm once each gate's loop converges** (Rin is dispatched per round and never
fires it), verifies the artifact independently, and owns the merge — never rubber-stamping
'green'. Reviewer ≠ author holds because Rin is a separate isolated agent AND the gate's
cross-vendor arm prefers the other vendor's runtime (§5).

**Slice lifecycle (FW-029).** One active slice = one Herdr tab `slice:<slice-key>`
(panes `dan:` + `james:`), one isolated worktree/branch, one PR; James the only writer,
Dan read-only. Parallel slices share none of these; sequential slices may reuse a
project/epic workspace, never a slice session. `/compact` only within a slice after a
durable checkpoint (both sessions); `/clear` is not continuation or cleanup. After
verified merge or explicit owner-approved abandonment, Thomas retires the slice tab
first (both panes; last-tab / workspace-ownership branches per `dispatch-slice` —
ownership not provably root-managed → STOP for the owner), then the worktree/branch.
Ownership is durable, never inferred from finish order. A survivor records owner,
reason, next action.

**Independent gate frequency — Rin at milestones only; the gate's cross-vendor arm (Thomas-fired) end-of-phase,
never inside an iteration loop** (owner 2026-07-16: continuous cross-vendor
gates stalled delivery; Dan's formative senior review of James carries the in-loop work).
The slice pipeline has three phase ends; the cross-vendor arm runs at the two gate ends
only, and at each end at most TWICE — the second pass ONLY when the first produced
BLOCKING findings, re-reviewing the FULL artifact rather than just those findings, because
a fix can introduce defects of its own (owner 2026-08-05). **Rin's own gate LOOPS at both
ends; the arm opens only after that loop converges.**

**The order is the same at both ends: Rin loop → convergence → cross-vendor arm → go.**

1. **End of plan:** Rin `mode=adversarial` on the finalized plan (commit the plan first,
   `--base <ref>`; focus text advisory, not scope). Resolve each finding (fix or
   wontfix-with-reason under `## Plan gate` in the plan file, one section per ROUND) and
   **re-gate the revised plan until REAL findings are exhausted** — a plan gate is not one
   pass, since nothing else verifies that the fixes closed the findings. THEN the
   cross-vendor adversarial pass (≤2, vendor recorded) → build.
2. **Dev loop (Dan + James): author side only.** Dan directs and formatively reviews;
   James builds and fixes; neither counts as independent approval.
3. **End of review:** Rin `mode=code-review` on the candidate SHA, fix findings, **re-gate
   the new SHA with a fresh Rin, repeating until REAL findings are exhausted** (a recorded
   wontfix is a legal exit). THEN the cross-vendor pass on the final SHA, calling the
   OTHER vendor (`--base <ref>`; review ≠ rescue;
   Claude root → codex plugin, raw `codex exec` fallback-only; Codex root → `claude -p`;
   on vendor failover the arm DID NOT RUN — the native lens is advisory, the report
   records `cross-vendor arm: NOT RUN — <reason>`, and only the OWNER may accept it)
   → merge. What is capped is the CROSS-VENDOR pass, never Rin's own gate.

**Keep the PR diff small enough to REVIEW WELL** (memory `FW-007`) — this is guidance about
DIFF SIZE, not a limit on review rounds; rounds are cheap and uncapped. The diagnostic:
a gate surfacing *different* pre-existing findings every round means the diff is too big —
split the branch rather than grind.

**Triage non-convergence BEFORE splitting: is the ARTIFACT growing?** FW-007 points at the
slice, and on a PLAN gate that splits the wrong thing. **A growing artifact with a flat
finding count means the fixes are ADDITIVE — CUT, don't split.** Move the argument out of
the decisions into the gate record (`## Plan gate` owns "the earlier version said X and
that was wrong"). Measured: 7 → 9 → 9 blocking findings while a plan grew 272 → 497 lines
(+83%) in one round because every finding was answered by adding text; the next revision
folded all nine and came out 103 lines SHORTER, after a slice split had been tried and
reversed — the slice was one slice, the PLAN was oversized. Only if cutting also fails is
the work too big. Rounds that stop converging then go to the OWNER.

**A dispatcher who overrules nothing is relaying, not classifying.** Rin ADVISES and the
dispatcher classifies — the observable failure is countable: no finding rejected or
deferred across multiple rounds is the same defect as an unclassified gate, wearing
diligence (measured: 35 accepted, 0 overruled, three rounds deep before anyone noticed).

## 4. Evidence

- Self-reported "it works" = **not** evidence. Ground in source, tests, or a
  real-run artifact — not summaries.
- Browser-backed evidence is **agent-browser-owned**: browser-backed flows (third-party
  sites, extensions, the app UI) run only through the user's `agent-browser` Chrome
  session (per `AGENTS.md`), never a separate browser context. Re-snapshot after every
  navigation / SPA transition / modal change.
- Backend / client behavior: verify against a real run (local dev server / loaded
  client), console-errors == 0, real responses — **before** "done".
- Regression ratchet: a finding is not closed until a regression test covers it.

## 5. Review independence

Reviewer ≠ author: the gate never runs in the authoring context. Dan's senior review of
James is formative (author-side); for product code the independent gate is **Rin's
fresh-context milestone review (which LOOPS to findings-exhausted) + its end-of-review
cross-vendor pass, ≤2 at that point** (§3; the arm
calls the OTHER vendor — Claude root: `codex-companion.mjs review --wait --base <ref>`,
raw `codex exec review` fallback-only; Codex root: `claude -p` on named refs — vendor
unavailable → arm `NOT RUN — <reason>`, owner accepts) — any additional subagent review
is advisory, never a substitute.
Reviewer gets diff + spec, not the self-report. **Exception —
governance/docs-only changes:** gated by ONE cross-vendor review pass on the diff +
explicit human accept (§7); the full Rin gate is not required for doc-only diffs.

## 6. Security

(Plain language — not compressed.)

- **The production database is LIVE and is never wiped (fail-closed).** It holds real
  customer data. No destructive operation (recreate, drop, delete-and-reseed) ever runs
  against it; schema changes are incremental migrations only; anything that cannot apply
  incrementally escalates to the owner. Any wipe instruction in an older doc/ADR/blueprint
  is launch-day history — superseded (see `docs/deploy.md`).
- Never commit secrets, filled env files, browser session artifacts (Chrome
  profiles, cookies, tokens), database dumps, or private account material.
- Third-party credentials and platform secrets (runtime bindings, API tokens)
  are account-sensitive: keep them in `.env` / the platform's secret store, never in
  tracked files. `.env.example` holds names only, never values.
- Browser/session automation runs against a real logged-in third-party account —
  a bad automation can trip account protections. Do not run risky session
  automation without an explicit step and owner approval. Pattern: `AGENTS.md`.

## 7. Framework changes (the frame fixing the frame)

(Replaces the retired `evolution-loop.md` + `governance-maturity.md`, Bước 3 2026-07-16 —
the loop's essence, none of its ceremony.)

- **Capture** real friction concretely in
  [`memory/recurring-failure-modes.md`](memory/recurring-failure-modes.md) (FM-* product /
  FW-* framework) — don't silently absorb. The ledger is advisory memory, never primary
  truth (truth-model wins).
- **Propose the smallest change** that removes the friction — prefer deleting/clarifying
  over adding.
- **Gate:** governance diffs get ONE `/codex:review` + explicit human accept (§5 doc-only
  exception). Never self-commit a rule change.
- **Promote to a surface that BINDS at work-time** — strongest that fits: CI/machine check
  → runtime-neutral role/skill (`.agents/roles/`, `.agents/skills/`) → Codex always-on
  `AGENTS.md` / Claude always-on `.claude/rules/*.md` (path-scoped when possible) → runtime
  adapter/agent file → owning system doc. Codex `.rules` files govern command execution
  policy, not behavioral method. A lesson living only in the ledger is decoration.
- **Measure / self-audit driver: `scripts/docs-staleness-audit.sh`** — one command, three
  axes (old tracked \*.md · fossils of retired names in live docs · dead router links).
  Run it at each feature close and after any retire/rename; **when you retire or rename
  anything, APPEND its old name to the script's fossil list in the same commit** — that
  append is what keeps the audit total.
- **Stop conditions — owner required** before any change that would: weaken a gate (§3),
  weaken review independence (§5), change the truth hierarchy (`truth-model.md`), or touch
  the security rules (§6). The frame may refine itself; it may not quietly lower its floor.
