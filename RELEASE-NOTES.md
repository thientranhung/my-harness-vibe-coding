# Astraler Harness 0.11.6

## Release intent

A field-report release. A consuming project ran two real product slices end-to-end
through the FW-026 personas over one long session and sent back what it learned — some of
it defects in this package, some of it laws the package never wrote down. Two themes run
through nearly all of it. First, **a signal that cannot fail is not evidence** (new ledger
entry FW-032): a watcher in a pipeline, a dead process still reporting ready, a filtered
test run that matched nothing, a subagent reporting idle without having handed back its
result. Second, **evidence belongs in files, not in panes and not in context** — a pane's
readable scrollback is about 27 lines, and a verdict held only in an orchestrator's
context dies at the next compaction.

Two structural items from that report — inverting Rin's default dispatch form to a
visible pane, and shipping the Codex `rin-reviewer` profile that inversion would require —
are deliberately NOT in this release; they change the default dispatch shape and are
queued for 0.12.0.

## Behavioral changes

- **The PLAN gate loops (this is the big one).** `working-method.md` §2/§4 and
  `build-loop-gates.md` all taught "resolve findings once, no re-gate loop" — so nothing
  ever verified that the fixes closed the findings. Rin now re-gates each revision of a
  plan exactly as it already re-gated each new SHA, and the cross-vendor arm opens only
  after that loop converges. The consuming project measured **7 rounds on a single plan,
  every round yielding real blocking findings** — a false premise about imported data, an
  upsert that would have erased all tracking, a mechanically wrong concurrency claim, a
  reaper predicate that could never fire, six data-migration traps, and an interface shape
  that would have been unfixable one slice later. Under the old wording, rounds 2–7 did
  not exist.
- **The loop terminates on REAL FINDINGS EXHAUSTED, not on the gate being satisfied.** A
  reviewer can always produce one more finding, so "loop until Rin is happy" has no
  natural stop and quietly transfers the merge decision to the gate. Rin ADVISES, Thomas
  DECIDES, Dan DIRECTS. **Wontfix-with-a-recorded-reason is a legitimate exit**, and the
  self-check that keeps it honest is that *the reason must survive being written down*.
- **Rin writes its report to a FILE and replies with only the path + verdict**
  (`.scratch/<epic>/gates/<slice-key>-<short-sha>.md`). Generalized in `dispatch-slice`:
  panes are for OBSERVATION, never for artifact transfer. A slice lead could not verify
  three witnessed-RED proofs because the raw output had scrolled past and had to make the
  executor reproduce them; the gate history is now durable and greppable in the repo.
- **Rin and Dan never communicate** (owner, absolute). Findings route
  `Rin → Thomas → Dan → James` and answers return the same way — the mirror of the
  existing ban on Thomas instructing James. The word "relay" is gone from `review-with-rin`
  §4: the middle link is a **judgement**. A raw findings list is not a work order (in one
  round the orchestrator rejected 5 of 16 proposals and deferred a 27-site refactor into
  the next slice's plan), and a reviewer that can direct the build steers what it later
  judges.
- **Cross-vendor: at most TWO passes per gate point** (owner 2026-08-05, superseding the
  one-pass rule at each point). The second opens ONLY when the first produced BLOCKING
  findings, and it re-reviews the **FULL artifact rather than just those findings** —
  a fix can introduce defects of its own, so a scoped re-check would be blind to exactly
  what the revision just created. The arm stays end-of-phase and never runs inside the fix
  loop. Separating a real finding from noise is the human's call.
- **Observing is always permitted; only COMMANDING is restricted.** Thomas's contract
  named the James pane exactly once, and only to restrict it — so a Thomas reading it
  carefully could conclude the pane was off-limits entirely, while duty 3 (verify by
  artifact) requires reading it. Reading or watching ANY pane is now explicitly legal;
  `herdr agent prompt` remains Dan-only, with the existing stalled/orphaned-executor
  exception.
- **Watcher targeting and ownership.** The watcher is a watcher for a NEWLY SUBMITTED
  turn — its start guard waits to observe `working`, so `NO_START` on an already-idle pane
  is the script telling the truth, not failing. Point it at the pane whose turn you just
  opened; when waiting on an artifact, watch its PRODUCER. **One pane, one watcher** — a
  second watcher on a pane kills the first (measured twice in one session), so the
  assignment follows the role model: the lead watches the executor, the root watches the
  lead.
- **`herdr agent start` names cannot contain `:`.** Only lowercase, digits, `-`, `_`. All
  five launcher snippets in `dispatch-slice` and `review-with-rin` passed the PANE LABEL
  as the agent name and would have failed the dispatch; the agent is now `dan-<slice-key>`
  / `james-<slice-key>` / `rin-<slice-key>` while the pane label keeps its `:`.
- **The packaged watcher gains the SELF-CAFFEINATE block** (invariant 5, two-way sync).
  The canonical machine copy grew an idle-sleep assertion after five watchers died to
  system sleep in one session; the package copy never received it. A full diff confirmed
  that block and its header bullet were the ONLY divergence between the two files.
- **Signal-honesty rules, from FW-032.** The watcher's exit status is the whole signal, so
  the old "never piped" rule is generalized to any context that replaces it — pipe, `;`,
  `&&`/`||`, command substitution. `idle` is not "handed back" (a subagent that wrote its
  report and never sent it reads as idle). A `killed` background task is not `completed`.
  A filtered test run that matched NOTHING still exits 0, so read what actually ran, never
  the exit code alone. `$(ls -d …)` captures garbage wherever `ls` is aliased. Killing
  `caffeinate` leaves the child it wrapped orphaned.
- **Verify against the ARTIFACT, never the author's ACCOUNT of it.** A fix REPORT is not a
  fix: a summary table saying "folded" is not evidence the body changed. Added to Thomas's
  and Rin's contracts.
- **On reversal, DELETE the superseded prose — never stack the correction** (`rules.md`
  §2). A document holding both a claim and its retraction is worse than one holding only
  the wrong claim, because the reader cannot tell which line is live.
- **Mutation testing prefers SEMANTIC mutations** (Rin's Tests checklist): a deletion that
  breaks compilation goes red for the wrong reason and proves nothing.
- **Doctrine: thin plan + hard gate beats thick plan** (`working-method.md` §4). Measured:
  13 findings on one plan, 21 across seven rounds on the next, each round 2–6 minutes,
  nearly every finding a one-to-three-line fix; three cross-vendor passes CUT scope rather
  than adding it. Stated explicitly because the instinct under delivery pressure is the
  opposite.

## Migration guidance

- Doc/script diff only; **no new files, no new skills**. Consumers on 0.11.5 converge by
  staging this release and running the adaptation agent.
- **Two items change what an operator does, not just what a document says**: the plan gate
  now loops (budget for it — rounds are minutes, findings are lines), and any project
  scripting `herdr agent start` with a `:` in the agent name was already failing and
  should adopt the `dan-<slice-key>` form.
- Projects that keep a copy of `herdr-watch-terminal.sh` at the canonical machine path
  should compare it against this release's copy; adaptation syncs it rather than the
  package mutating machine-local state.

## Validation floors

- No payload text teaches a one-pass plan gate, "resolve findings once", or "no re-gate
  loop"; plan and review gates both loop and both terminate on real findings exhausted.
- No payload text routes findings from Rin to Dan directly, and no file describes the
  Thomas hop as a relay.
- Every `herdr agent start` invocation in the payload uses a `:`-free agent name.
- Rin's report contract names a FILE path in every file that states it; no contract
  accepts a pane or a chat reply as the delivery form.
- The cross-vendor arm's per-point cap reads the same in `rin-reviewer.md`,
  `review-with-rin`, `working-method.md` §4, and `build-loop-gates.md`.
- Always-on rules stay within the 0.11.0 word budget — **1095/1100 words**.
- `harness/scripts/herdr-watch-terminal.sh` matches the canonical machine copy apart from
  the FW-032 orphan note added here.
- All 0.11.5 floors remain unchanged; nothing in this release relaxes one-writer,
  unconditional isolation, or the failover `NOT RUN` semantics.

## Honest limits

Everything here is CONTRACT WORDING, not mechanical enforcement. Nothing in this release
prevents an agent from piping the watcher, reading a verdict off a pane, or recording a
finding as folded without touching the body — these are laws a model is asked to follow,
and the reason FW-032 exists is that the previous wording was followed and still produced
false confidence. The one exception is the watcher's caffeinate block, which is real code.
