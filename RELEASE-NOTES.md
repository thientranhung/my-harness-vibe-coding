# Astraler Harness 0.14.0

## Release intent

**0.13.0 shipped a release about not skipping review, by skipping review.** It went straight
to `main` from a consuming-project session — no branch, no PR, no cross-vendor pass. The
content was sound; the process was not, and three defects survived that one more pair of eyes
catches cheaply. 0.14.0 is those three, plus the guard that stops the fourth.

One contract DOES change, and it is the reason to take this release: 0.13.0's
**"check the ARTIFACT, not the record" named no artifact.** The cross-vendor pass caught it.
Because an empty clean pass is legitimate, a pass that ran and found nothing left a tree
IDENTICAL to a pass that was skipped — so the gate was told not to trust self-report and
given nothing else to look at. The rule was un-evaluable at the one moment it mattered.

**The artifact is now named: every simplify run lands a marker commit** — real cleanup, or
`git commit --allow-empty` when it finds nothing. The whole-slice pass uses
`simplify(slice):`, James's per-increment passes use `simplify(increment):`, and the split is
load-bearing: the first draft of this fix gave both ONE prefix, which meant the first
increment's marker satisfied the gate's check for a whole-slice pass that never ran — a false
green built into the mechanism written to stop false greens. The confirmation round of the
cross-vendor pass caught that; it is recorded in FW-034 rather than quietly corrected.

Verification is mechanical, in history the gate already reads:
`git log --oneline <base>..<head> --grep '^simplify(slice):'` returns exactly one. An empty
pass stays legitimate; an ABSENT marker is the finding. The marker cannot appear by
forgetting; a record can. Bound in all five 0.13.0 surfaces plus FW-034.

Stated plainly, because the ledger states it: a marker cannot prove the lens was genuinely
applied — `--allow-empty` can be typed by anyone. Its job is to make a SKIP visible, not to
prove diligence. The ceiling for a judgement pass is a second reader, which is why Dan
reviews it as its own diff.

Otherwise every 0.13.0 contract is untouched: the pass is still pinned
BEFORE the first gate round on the whole slice diff, James still runs it per increment under
all three conditions, Dan still reviews that clean pass as its own diff with an empty pass
explicitly legitimate, and the PR checklist still asks whether it RAN by ARTIFACT.

## What changed

1. **`README.md` — the claim had outrun the artifact.** Its "Branch → PR → review, always"
   bullet still stated the pre-0.13.0 form of the law, with no simplify step, while
   `build-loop-gates.md` had just been edited to name it. The README now carries the full
   ordered line and the pinned position. This is the same class as the defect 0.13.0 exists
   to fix — a rule true in the contract and absent from the surface people read first.

2. **`recurring-failure-modes.md` — FW-034 promoted.** 0.13.0 changed the METHOD and cited
   its incident only in prose; the ledger is where a recurring failure mode becomes
   retrievable. FW-034 records both measurements as evidence — skipped through FIVE
   consecutive gate rounds and caught by the OWNER, not by eight same-vendor review rounds;
   and on a 68-file diff the pass edited ONE file while missing a helper declared THREE times
   in one package — plus the corollary this release earned: **the author of a rule is the
   worst-placed person to notice they are exempting themselves from it.**

3. **FW-025's tension recorded, not resolved.** FW-025 parks gate-able conventions OUT of the
   always-on rule tier on the premise that a PR gate catches them. 0.13.0 does the opposite
   and was right to, because the five skipped rounds measure that premise failing. Both
   entries now point at each other; no existing FW text was rewritten or shortened. The
   placement is to be re-derived when FW-025's gate-wiring lands, not inherited.

4. **`.gitignore` — `/.claude/worktrees/`.** Two worktree gitlinks landed in the first 0.13.0
   commit and were caught only by amend. Root-anchored deliberately: a bare `.claude/` rule
   would silently untrack the payload's own `harness/.claude/`.

---

# Astraler Harness 0.13.0

## Release intent

**A rule that is not present where it must be remembered does not exist.**

The simplify pass has been mandatory in this harness since the beginning. It was written
into `working-method.md` and into both role contracts. In the consuming project it was
**skipped through five consecutive gate rounds** — and the OWNER caught it, not the
orchestrator, not the lead, not eight independent review rounds.

Nobody ignored it. It was invisible: it lived only in load-on-demand docs, and appeared in
NEITHER the always-on rule tier NOR the dispatch checklist — the two surfaces an
orchestrator actually reads while running a slice. This release moves it to where it is
seen, and then moves it to where it WORKS.

## Behavioral changes

### 1. The simplify pass is named in the always-on rule tier

`.claude/rules/build-loop-gates.md` now carries it inside the `branch → PR → review` line,
with its position pinned: **ONCE, on the WHOLE slice diff, BEFORE the first gate round.**

Order is the load-bearing part. Gate first and one of two things happens: the pass never
runs at all, or it lands on a tree the reviewer has already judged — so **what merges is not
what was gated**. Both were observed.

### 2. The pass moved INTO the build loop, per increment

`.agents/roles/james-dev.md` §4b — the executor runs the lens on his OWN increment, every
increment, under three conditions:

- **only on GREEN and COMMITTED code** — a bad clean pass then costs one revert, not the work;
- **the clean pass is committed SEPARATELY** from the behaviour change, so it can be reviewed
  as its own diff;
- **behaviour-preserving ONLY** — anything else is a finding reported upward, never a change.

Cadence is per completed unit, **not per edit**: cleaning code the next increment overwrites
is wasted work and diff noise.

Why per-increment rather than end-of-slice: when the pass finally ran on the consuming
project's 68-file slice diff, it edited ONE file and missed a helper declared **three times
inside a single package** — two files away from the one it opened. The reviewer found that,
not the pass. **The lens does not scale to a diff that large.** It now runs where the diff is
small, and the end-of-slice whole-diff pass survives to catch what falls BETWEEN increments.

### 3. The lead reviews that clean pass as its own diff

`.agents/roles/dan-senior.md` §4a. The executor is cleaning code he wrote minutes earlier and
**carries his own assumptions into it without noticing** — seeing what he cannot is the whole
reason this is a separate review rather than a rubber stamp. Reject anything that changed
behaviour, however tidy; on a slice touching money or state, an out-of-scope "improvement" is
the failure mode, not the messy code.

**An empty clean pass is an explicitly legitimate answer.** A rule that forces frequent runs
will otherwise breed the habit of finding something to justify the run.

### 4. The reviewer's PR checklist now asks whether the pass RAN

`docs/governance/working-method.md` — "Reuse/simplify" asks TWO questions: did the pass
actually run (**check the artifact, not the record**), and is the diff clean by the lens.
**An unrun pass is a FINDING.** This is the backstop that makes a skip audible instead of
silent, and it is why this release is not just documentation: the gate now enforces the rule
the humans forgot.

### 5. `dispatch-slice` carries the pass as a checklist step

A section before "Review and cleanup": ordering, the read-only/writing split (the lead reads,
the executor runs writing tools — FW-036), and behaviour-preserving scope with the parallel-
fork scar spelled out.

## Upgrade notes

Doc-and-contract only in the FILES it touches — but this IS an operating-protocol change,
and calling it otherwise is what let 0.13.0 claim the doc-only gate exemption (see the
0.14.0 notes above). It adds a mandatory per-increment action for James, a new review
obligation for Dan, an ordered dispatch step, and a gate-enforcement contract; see
"Behavioral changes" above. No script or launcher change; nothing to re-install beyond
syncing the five files. Running slices are unaffected — role contracts load as system prompts
at spawn, so **the change applies at the NEXT dispatch and must never be retro-applied to a
live slice**.

## What this release does not claim

It does not make the simplify pass find more. It makes it **run**, at a diff size where it can
see, and it makes NOT running it visible to someone other than the person who forgot.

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
- **A random per-dispatch TOKEN in the filename, which removes the stale-evidence failure
  mode rather than testing for it.** With a deterministic name, a re-dispatch reuses the
  same artifact-key and SHA, so a Rin that never got as far as writing leaves the previous
  round's file in place and an existence check passes on it — a check that cannot fail
  (FW-032), blessing a stale verdict as this round's. The token makes the path unique to
  one dispatch: it cannot pre-exist, so **existence at it proves this dispatch produced
  it**. That also means no mtime comparison and therefore no `stat -f` (BSD) versus
  `stat -c` (GNU) portability trap, and it makes **concurrent dispatchers safe** — two
  roots gating the same SHA get different paths and cannot delete or collect each other's
  reports. One mechanism instead of three.
- **Setup is fail-closed under `set -euo pipefail`, and the temp root is validated.**
  `mkdir`, `chmod` and token generation are STOPs rather than best-effort — setup that
  "ran" but did not land is the same defect the collection check exists to catch.
  `pipefail` is load-bearing rather than stylistic: `set -e` alone does not catch a
  mid-pipeline failure, so a failing `od` leaves `tr` exiting 0 and the token EMPTY,
  collapsing the path back to the deterministic form it exists to prevent — FW-032 inside
  the mechanism written to satisfy FW-032. The token's length is validated before use. The
  dispatcher also requires the temp path to be ABSOLUTE and outside the repo root, because
  a repo-internal temp dir would put the report exactly where cleanup deletes it.
- **The durable destination is NOT tokenized, and collection refuses to overwrite it.**
  `.scratch/<epic>/gates/` is the human-readable gate history that answers "why did we
  merge this SHA" later, so it keeps plain names. An existing destination means two gates
  converged on the same artifact AND SHA — pathological, and surfaced to the owner rather
  than silently disambiguated.
- **Missing or empty is a FAILED gate: re-dispatch, which takes a fresh token.** Never
  reconstruct a partial report from the pane.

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
  Codex serve the cross-vendor arm. **The `rin-reviewer` Fallback row is DELETED** (owner
  2026-08-06): per FW-030 an absent row means the role has no fallback, so Claude
  unavailable is a STOP rather than a substitution. Fail-closed was chosen deliberately
  over swapping in another model that could not gate anyway.
- **A machine without Claude now FAILS the doctor.** `check-requirements.sh` previously
  warned that "Rin's gates run on the Codex lens only" — teaching the opposite of the law
  and letting an ungateable machine pass. Codex-only remains legal for Dan and James; it
  was never legal for the gate.
- **The two Codex skills are ARM-ONLY.** `codex-plan-gate` and `codex-review-with-rin` no
  longer dispatch Rin; each owns exactly the `claude -p` pass its root fires after the loop
  has converged elsewhere.
- Doc-only diff plus one deletion of contract wording; no new files.

## Validation floors

These bind **active gate guidance and gate adapters**. Two categories are exempt by their
nature and must stay that way: **non-gate adapters** (a reviewer that closes no milestone
correctly returns its answer inline) and **append-only historical material** (ledger entries
record what was true when promoted; rewriting them destroys the history they exist to hold).

- No ACTIVE gate guidance offers a subagent as a gate form, and no file states the dispatch
  form as a lookup. The form has exactly one owner (`review-with-rin`); every other mention
  cites it.
- No GATE adapter tells Rin it "never writes a file"; each names the one path it writes and
  states that it is outside every git checkout.
- No gate path writes to bare `/tmp`; the report directory is created with an explicit
  `chmod 700`, and the temp root is verified absolute and outside the repo root.
- Setup and collection are fail-closed throughout under `set -euo pipefail`, and the TEMP
  report path carries a random per-dispatch token whose length is validated — so existence
  at that path proves this dispatch produced it, with no mtime comparison and no
  platform-specific `stat` invocation anywhere. The durable destination is untokenized and
  collection refuses to overwrite it.
- No skill instructs a Codex or opencode root to host Rin's loop; the Codex skills are
  ARM-ONLY, and `rin-reviewer` has no fallback row, so no Claude means STOP.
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
