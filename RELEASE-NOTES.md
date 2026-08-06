# Astraler Harness 0.12.1

## Release intent

A defect-fix release. 0.12.0 replaced a discretionary choice of Rin's dispatch form with a
LOOKUP — the right instinct, the wrong question. It asked *"is there a live
`slice:<slice-key>` tab in this herdr session?"*, which was written for the code-review
gate, where a slice tab exists by definition. **A plan is gated BEFORE its slice is
dispatched**, so at every plan gate the question had no referent and answered "no" — making
every PLAN gate the unobservable form, at the one milestone where design decisions are
actually made. The consuming project that found it measured three consecutive plan gates
running unseen while owner-scale calls were made inside them.

Fixing that alone would have made the gate worse, because the observable form had no way to
deliver its verdict: a pane read cannot exceed the pane's visible row count, measured at 60
against gate reports that routinely run 300+ lines. So the two ship together — **Rin is
always a pane, and Rin's report travels as a file.**

Nothing here is new capability. It is the package paying back what it got wrong, plus one
method lesson the consuming project measured that no shipped file could have caught.

## Behavioral changes

### The gate form

- **Rin ALWAYS runs as a Herdr GATE PANE. The Agent-tool subagent is no longer a legal gate
  form on any runtime.** Its own `gate:<artifact-key>` tab, its own detached worktree at the
  reviewed SHA. If a pane cannot be created — herdr unreachable, workspace not nameable, no
  launcher for the `rin-reviewer` row's runtime — **STOP and tell the owner. Never
  substitute, never proceed ungated.** This adds no dependency: `check-requirements.sh`
  already treats herdr as hard-required rather than a warning.
- **The removed branch is the point.** A form that is "sometimes allowed" is the one a
  dispatcher reaches for under time pressure, which is exactly when independence matters
  most — and a subagent shares the dispatcher's session, so it is not structurally an
  independent cross-review. The owner's ground for the change was independence first and
  observability second; both are stronger than the lookup they replace.
- **`herdr tab list` is no longer suggested as a session probe.** A daemon answering proves
  the daemon is up, not that this dispatcher has a nameable workspace, and `HERDR_ENV` is
  absent for the root leader by design (Thomas is a terminal session, not a pane). The only
  question left is *can I name the workspace*, and an ambiguous workspace is a STOP.
- **New ledger entry FW-033: a lookup whose question has no referent at one of its call
  sites.** A rule that is mechanically evaluable but wrong is worse than a judgement call,
  because it is confidently wrong every time and nobody re-examines it. Enumerate the call
  sites and evaluate the question at each one before shipping it.

### The report

- **Rin writes the FULL report to ONE path outside every git checkout, and prints only the
  headline to the pane.** Headline = verdict line, blocking / non-blocking counts, one line
  per blocking finding. That keeps the gate observable to the owner without asking the pane
  to carry an artifact it cannot carry. Re-dispatching was never a remedy: the second
  attempt produces another report the pane cannot carry either.
- **The contract is restated as what its reasoning always meant: no Rin writes inside ANY
  git checkout.** The previous wording — "you never write a file" — contradicted the
  transfer mechanism in four shipped adapters, so a pane Rin obeying its own contract would
  have refused to create the report and every long gate would have failed with the reviewer
  behaving correctly.
- **The path is `${TMPDIR:-/tmp}/astraler-gates/`, never bare `/tmp`, and the directory is
  created with an explicit `chmod 700`.** On macOS `/tmp` is `1777` and a directory created
  under it is world-readable `0755`, while `$TMPDIR` is per-user `0700`. Gate reports quote
  production measurements and code, which makes them **evidence artifacts** under
  `no-secrets-in-exports` (FW-015). The mode is set explicitly rather than inherited so it
  cannot be "simplified" back.
- **Freshness, not existence.** A re-dispatch reuses the same artifact-key and SHA, so with
  a deterministic filename a Rin that never got as far as writing leaves the previous
  round's file in place and an existence check passes on it — a check that cannot fail
  (FW-032), blessing a stale verdict as this round's. Three things together prevent it: an
  `<attempt>` suffix, `rm -f` before dispatch, and an mtime-newer-than-dispatch comparison.
  The dispatcher creates the directory before dispatch, because Rin cannot create a nested
  path and the temp directory is empty after a reboot.
- **Missing, empty or stale — or unverifiable — is a FAILED gate: re-dispatch with
  `<attempt>` incremented.** Never reconstruct a partial report from the pane.

### Runtime consequence, stated rather than left to be discovered

- **A runtime whose permissions deny ALL writes cannot serve a pane gate**, so a
  `rin-reviewer` row naming one is a MISCONFIGURED ROW to raise with the owner (FW-030),
  not a form to work around. opencode's adapter sets `edit: deny` and is denied outright.
  For Codex the payload is now precise rather than convenient: the SUBAGENT adapter is
  `sandbox_mode="read-only"` and is no longer a gate form, while the PANE profile sets no
  `sandbox_mode` at all — **that posture is UNVERIFIED and this release does not measure
  it.** The row is a STOP because of the owner's ruling below, not because of a sandbox
  fact nobody has checked.
- **Sandboxes are NOT widened for this (owner 2026-08-06).** The enforced read-only posture
  is precisely what makes those reviewers worth having. Rin's LOOP runs on the root
  provider's runtime; **Codex's role in this method is the cross-vendor ARM**, which the
  root leader fires after convergence and which needs no write from Rin.
- **Honest consequence: combined with "Rin's Runtime matches the ROOT runtime", the Rin
  loop in practice requires a Claude root today.** That is a real limitation of this
  release, not a footnote.
- `.codex/agents/rin-reviewer.toml` is marked **SUPERSEDED as a gate form** rather than
  deleted — a read-only Codex reviewer is still useful for non-gate second opinions, which
  bind nothing and close no milestone.

### Single owner for the form

- **`dispatch-slice`'s `rin-reviewer` row carries argv ONLY.** It restated the form rule
  verbatim, so a consumer who fixed `review-with-rin` and not the matrix restored the exact
  defect one file over — which happened in the consuming project and was caught only by its
  second cross-vendor pass. The row now cites `review-with-rin` for the form, lifecycle,
  report path and misconfigured-row rule, the same discipline the tables already apply to
  runtime/model/effort.

### Method — measured, and not a defect in any shipped file

- **Triage non-convergence BEFORE splitting: measure whether the ARTIFACT is growing.**
  FW-007 points at the slice, and applied to a plan gate it splits the wrong thing. **A
  growing artifact with a flat finding count means the fixes are ADDITIVE, and the remedy
  is to CUT** — move the argument out of the decisions into the gate record. Measured:
  7 → 9 → 9 blocking findings while a plan grew 272 → 497 lines (+83%) in one round because
  every finding was answered by adding text; the next revision folded all nine and came out
  **103 lines SHORTER**. A slice split was tried first and the owner reversed it — the slice
  was one slice, the PLAN was oversized.
- **Relay detector.** "Rin ADVISES, the dispatcher classifies" had no observable symptom.
  It has one now, and it is countable: **a dispatcher who has not rejected or deferred a
  single finding across multiple rounds is not classifying, they are relaying** — the same
  defect as an unclassified gate, wearing diligence. Measured at 35 findings accepted and
  0 overruled, three rounds deep, before anyone noticed.

## Migration guidance

- **Every consumer on 0.12.0 is gating its PLANS invisibly** — upgrade before the next plan
  gate. The lookup cannot select a pane at a plan gate, so the milestone where design is
  decided is the one nobody can watch.
- **Adaptation must check the FORM, not just the loop laws.** A project can pass every
  0.12.0 conformance item while still carrying the lookup. `ADAPT-HARNESS` now verifies that
  Rin is always a pane, that the subagent is not a legal gate form anywhere, that Rin writes
  its report outside every checkout, and that no local text still says Rin "never writes a
  file".
- **If your `rin-reviewer` row names Codex or opencode, it will now STOP.** That is the
  intended behaviour, not a regression; move Rin to the root provider's runtime and let
  Codex serve the cross-vendor arm.
- Doc-only diff plus one deletion of contract wording; no new files.

## Validation floors

- No payload text offers a subagent as a gate form, and no file states the dispatch form as
  a lookup. The form has exactly one owner (`review-with-rin`); every other mention cites it.
- No contract tells Rin it "never writes a file"; every Rin adapter names the one path it
  writes and states that it is outside every git checkout.
- No gate path writes to bare `/tmp`; the report directory is created with an explicit
  `chmod 700`.
- The report verification sequence checks existence, non-emptiness AND mtime — an existence
  check alone would pass on the previous round's file.
- The ledger is append-only: FW-033 added, no earlier entry rewritten.
- Always-on rules stay within the 0.11.0 word budget: `wc -w harness/.claude/rules/*.md`
  totals ≤1100 words. The floor states the invariant and names the check rather than
  quoting a figure, which would go stale on the next edit.
- All 0.12.0 floors that these items do not supersede remain unchanged.

## Honest limits

Everything here is contract wording. Nothing in it is mechanically enforced: a Rin that
ignores its contract can still write where it likes on Claude, where read-only status is
CONTRACT rather than enforcement (its `tools:` grant Bash, deliberately, because reviewing
by explicit refs needs git). What changed is that the contract is now consistent with the
mechanism it describes, and that the dispatcher's verification steps — existence,
non-emptiness, freshness, truncation — are checks that can actually fail.

## Known limitations — named rather than left silent

- **The Rin loop requires a Claude root today.** See the runtime consequence above. Closing
  it means either widening a sandbox to permit exactly one directory — which the owner has
  ruled against, for good reason — or finding a transfer mechanism that needs no write at
  all. Neither is attempted here.
- **The Codex pane profile's write posture is UNVERIFIED.** `.codex/profiles/rin-reviewer.config.toml`
  deliberately sets no `sandbox_mode`, so a pane launched from it inherits the Codex
  default. This release does not measure it, and the file says so rather than asserting
  either way. The enforced read-only reviewer is the SUBAGENT adapter, which is no longer a
  gate form.
- **The cross-vendor arm is isolated on a Codex root but NOT on a Claude root.** Unchanged
  from 0.12.0: a Claude-root arm invokes the codex plugin from the shared checkout, which is
  asymmetric with FW-016. Closing it requires measuring the plugin's own isolation contract.
- **The `herdr plugin` exec-on-transition hook is NOT adopted.** Reported as not proven
  locally, so by this package's own scout law it cannot become a shipped mechanism.
- **Alternate-screen history reads are NOT claimed to work.** A probe on an idle Claude pane
  returned output byte-identical to `--source visible`, which does not establish whether the
  feature failed or the history was empty. Recorded as inconclusive. Note this is now less
  load-bearing than in 0.12.0: the report travels as a file, so the pane no longer needs to
  hand back more than a headline.
- **Herdr's last-tab refusal is unverified on 0.8.0.** Measured on 0.7.5; the cleanup
  guidance carries no version number rather than asserting something untested.
