# Astraler Harness 0.11.6

## Release intent

A field-report release. A consuming project ran two real product slices end-to-end
through the FW-026 personas over one long session and sent back what it learned — some of
it defects in this package, some of it laws the package never wrote down. Two themes run
through nearly all of it. First, **a signal that cannot fail is not evidence** (new ledger
entry FW-032): a watcher in a pipeline, a dead process still reporting ready, a filtered
test run that matched nothing, a subagent reporting idle without having handed back its
result. Second, **evidence belongs in files, not in panes and not in context** — a pane read
returns only the pane's visible row count no matter what `--lines` asks for, and reports
success while truncating, while a verdict held only in an orchestrator's context dies at
the next compaction.

Several structural items are deliberately NOT in this release — they change dispatch
shape or need empirical work first, and they are listed under **Known limitations** at
the end with what closing each one requires.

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
- **The loop terminates on REAL FINDINGS EXHAUSTED, not on the gate being satisfied — and
  THOMAS classifies which findings are real.** Rin labels each finding blocking /
  non-blocking as ADVICE; Thomas decides and may overrule. **A round that raises no
  blocking finding closes the loop**, and **wontfix-with-a-recorded-reason is a legitimate
  exit** whose self-check is that *the reason must survive being written down*. There is
  deliberately **no round cap** — seven rounds were measured productive, so a counter would
  cut real findings. Instead, rounds that stop CONVERGING (a finding returning after its
  fix, or each round opening more than it closes) escalate to the **OWNER**: that pattern
  means the artifact or the brief is wrong, not that the loop should run longer.
- **The gate report is persisted by the DISPATCHER, not written by Rin.** Rin RETURNS its
  report; Thomas writes it to `.scratch/<epic>/gates/<artifact-key>-<short-sha>.md` in the
  checkout HE owns, before cleanup — creating the directory and verifying the file is
  non-empty BEFORE cleanup destroys the only other copy. **The reason is mechanical and
  does not depend on Rin's permissions at all:** Rin works inside a detached gate worktree
  that Thomas deletes, so a report written there is untracked, makes `git worktree remove`
  refuse, and dies with the tree. Persisting from the dispatcher side mirrors what 0.11.5
  proved with `GATE-DIFF.patch`, needs no new file and no permission grant, and leaves
  cleanup untouched. Permissions reinforce the design only where they genuinely exist:
  **Codex enforces read-only (`sandbox_mode="read-only"`) and opencode enforces it
  (`edit: deny`), but on Claude Rin is read-only by CONTRACT, not enforcement** — its
  `tools:` grant Bash, and Bash writes. Rin keeps Bash on purpose (reviewing by explicit
  refs needs git; FW-031 settled that the line is a tool's PURPOSE, not raw capability),
  so the honest claim is that no Rin is handed a writing tool AS a writing tool — not that
  every Rin is sandboxed. **Honest limits:** whether that path is committed is the project's call
  (`.scratch/` is commonly gitignored — tracking it deliberately means applying
  `no-secrets-in-exports`), and a PANE cannot hand back more than its visible row count,
  so a long report is a reason to use the subagent path rather than to accept a truncated
  one. Generalized in `dispatch-slice`: panes are for OBSERVATION, never for
  artifact transfer; an agent that may write persists its own evidence, a read-only agent
  returns it and its dispatcher persists it.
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
- **THOMAS fires the cross-vendor arm — never Rin.** This follows directly from the loop
  and is the change most likely to bite an existing install. Rin's contract used to open
  "Cross-vendor arm — yours, at the two legal points", which was coherent when a gate was
  ONE pass. Now that a fresh Rin is dispatched per round, a self-firing Rin would run the
  arm **every round**: inside the loop, before Thomas classifies findings, and straight
  through the ≤2 cap — burning the other vendor's quota on every revision. Rin keeps what
  it needs to judge whether a milestone may close (which vendor is legal, that a
  same-vendor lens is never the arm, the `NOT RUN` semantics) and fires nothing. Thomas
  fires the arm after convergence and fills the vendor field, which is the one report
  field no single round can supply.
- **Gate resources are keyed by `<artifact-key>`, not `<slice-key>`.** A `mode=adversarial`
  gate reviews a finalized PLAN, which has no slice — so the old key left a plan gate
  writing its report to a path with a literal placeholder in it, or to an invented slice
  key nobody would look under. `<artifact-key>` is resolved at dispatch (plan slug for
  adversarial, slice key for code-review) and names Rin's gate tab, gate pane, gate agent,
  gate worktree and report filename. **Slice-team resources are unchanged** and keep
  `<slice-key>`: the slice tab, the `dan:`/`james:` panes, the slice worktree and branch.
- **Observing is always permitted; only COMMANDING is restricted.** Thomas's contract
  named the James pane exactly once, and only to restrict it — so a Thomas reading it
  carefully could conclude the pane was off-limits entirely, while duty 3 (verify by
  artifact) requires reading it. Reading or watching ANY pane is now explicitly legal;
  `herdr agent prompt` remains Dan-only, with the existing stalled/orphaned-executor
  exception.
- **Watcher targeting.** The watcher is a watcher for a NEWLY SUBMITTED turn — its start
  guard waits to observe `working`, so `NO_START` on an already-idle pane is the script
  telling the truth, not failing. Point it at the pane whose turn you just opened; when
  waiting on an artifact, watch its PRODUCER. Watching is never exclusive: concurrent
  watchers on one pane run independently (measured upstream), so no role's observation
  blocks another's.
- **`herdr agent start` names cannot contain `:`.** Only lowercase, digits, `-`, `_`. All
  five launcher snippets in `dispatch-slice` and `review-with-rin` passed the PANE LABEL
  as the agent name and would have failed the dispatch; the agent is now `dan-<slice-key>`
  / `james-<slice-key>` / `rin-<artifact-key>` while the pane label keeps its `:`.
- **The packaged watcher gains the SELF-CAFFEINATE block** (invariant 5, two-way sync).
  The canonical machine copy grew an idle-sleep assertion after five watchers died to
  system sleep in one session; the package copy never received it. At port time a full diff
  confirmed that block and its header bullet were the only divergence; this release then
  ADDS the stop-a-watch recipe below, so the package copy is now a strict superset of the
  canonical one — comments only, executable code identical (see Validation floors).
- **Signal-honesty rules, from FW-032.** The watcher's exit status is the whole signal, so
  the old "never piped" rule is generalized — and stated PRECISELY, because the blanket
  version was itself inaccurate. Measured: a pipe always discards the status; **`|| rhs`
  discards it exactly when the watcher FAILS**, so `watch.sh … || true` converts a real
  TIMEOUT(1) or NO_START(2) into 0 — the sharpest trap of the set, since it hides in the
  idiom people reach for when trying to be careful; `$(…)` discards it everywhere except a
  bare assignment; and `&& rhs` is safe on failure, overwriting only a success. The
  instruction stays simple: call it alone and branch on `$?`. `idle` is not "handed back"
  (a subagent that wrote its
  report and never sent it reads as idle). A `killed` background task is not `completed`.
  A filtered test run that matched NOTHING still exits 0, so read what actually ran, never
  the exit code alone. `$(ls -d …)` captures garbage wherever `ls` is aliased.
- **Stopping a watch takes the process GROUP** — the harness's own script is an instance of
  FW-032. Because the watcher re-execs under `caffeinate`, `caffeinate` is the visible PID
  and killing it leaves the wrapped shell orphaned and still polling (verified locally:
  the child outlived the parent). `kill -TERM -<pgid>`, then re-check for survivors. The
  script's structure and exit contract are unchanged — the exit codes 0/1/2 do survive
  `exec caffeinate`, and `HERDR_WATCH_CAFFEINATED=1` prevents recursion.
- **One report schema, one owner.** `working-method.md` §4 now owns the field list, the
  8-item PR checklist and the vendor record; the Claude, Codex and opencode Rin adapters
  point at it instead of each restating a shorter, drifting version.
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
- **Three items change what an operator does, not just what a document says.** (1) The plan
  gate now loops — budget for it; rounds are minutes and findings are lines. (2) **Thomas
  fires the cross-vendor arm.** A project whose local Rin adapter still says the arm is
  Rin's has a live defect, not stale prose: it fires the arm every round and blows the ≤2
  cap. Grep your adapters for arm ownership before the next slice. (3) Any project
  scripting `herdr agent start` with a `:` in the agent name was already failing and should
  adopt the `dan-<slice-key>` form.
- **Adaptation now checks the gate laws it used to miss.** `ADAPT-HARNESS.md`'s conformance
  step verified the arm's vendor rules but neither of the laws this release exists for — so
  a project could pass conformance while still gating once per milestone. It now checks that
  both gates loop, that the root leader (not Rin) fires the arm, and that Rin returns rather
  than writes its report.
- Projects that keep a copy of `herdr-watch-terminal.sh` at the canonical machine path
  should compare it against this release's copy; adaptation syncs it rather than the
  package mutating machine-local state.

## Validation floors

- **No ACTIVE guidance** teaches a one-pass plan gate, "resolve findings once", "no re-gate
  loop", "findings fold ONCE", or diff sizing phrased as a cap on review rounds; plan and
  review gates both loop and both terminate on real findings exhausted. **The historical
  ledger is exempt as a category**, not by naming entries: `recurring-failure-modes.md` is
  append-only and records what was true when each lesson was promoted, so FW-007, FW-011
  and FW-012 all keep their original superseded wording — several are explicitly headed
  `superseded`. Editing them to match current law would destroy the history the ledger
  exists to hold.
- **Both gates run one ordering everywhere: Rin loop → convergence → cross-vendor arm (≤2)
  → build/merge.** No file runs the arm before the loop converges or inside it.
- No payload text routes findings from Rin to Dan directly, and no file describes the
  Thomas hop as a relay.
- Every `herdr agent start` invocation in the payload uses a `:`-free agent name.
- No contract instructs Rin (or any read-only agent) to WRITE a file, on any runtime, and
  **Rin's REPORT is never written inside the gate worktree** — it is returned and persisted
  by the dispatcher. (The dispatcher's own `GATE-DIFF.patch` / `GATE-LOG.txt` DO live in
  that worktree by design since 0.11.5; it writes them and deletes them before removal.)
  Both persist paths — Claude and Codex — create the directory and verify a non-empty file
  BEFORE cleanup.
- No document claims Rin is permission-enforced read-only on Claude. Where the claim is
  made it names the runtime: enforcement on Codex and opencode, CONTRACT on Claude.
- **`working-method.md` §4 is the sole OWNER of the report schema** — it names the required
  fields, the eight checklist items, and the blocking / non-blocking label the loop
  terminates on. `rin-reviewer.md` additionally carries per-item OPERATING GUIDANCE for
  ticking those items (the reviewer's working instrument, deliberately kept); §4 wins on
  conflict and that file says so. Every other adapter and skill references §4 without
  restating it.
- **The ARM cap and the doc-only rule are distinct and both consistent.** Checked by
  enumerating every payload line where `one` appears in a sentence with
  `pass|arm|gate|vendor|review` and reading each: inside a Rin gate the arm is ≤2 per
  point; the doc-only governance path stays ONE pass + human accept (`thomas-leader.md`,
  `codex-gate`, `review-with-rin`, `working-method.md` §4/§7, `rules.md` §5/§7). Historical
  FW ledger entries record superseded caps as history and are not edited.
- Always-on rules stay within the 0.11.0 word budget: `wc -w harness/.claude/rules/*.md`
  totals **≤1100 words**. The floor states the invariant and names the check rather than
  quoting a figure — an exact count is true only at the commit that measured it, and this
  release already shipped one that drifted.
- `harness/scripts/herdr-watch-terminal.sh` differs from the canonical machine copy by
  ADDED COMMENT LINES ONLY (the FW-032 stop-a-watch recipe): `diff` shows insertions and
  zero deletions, so the executable code is identical.
- The survivor check in that recipe can actually PASS — it uses `pgrep`, not a bare
  `ps | grep <pattern>`, which would match its own command line and never return empty.
- All 0.11.5 floors remain unchanged; nothing in this release relaxes one-writer,
  unconditional isolation, or the failover `NOT RUN` semantics.

## Honest limits

Everything here is CONTRACT WORDING, not mechanical enforcement. Nothing in this release
prevents an agent from piping the watcher, reading a verdict off a pane, or recording a
finding as folded without touching the body — these are laws a model is asked to follow,
and the reason FW-032 exists is that the previous wording was followed and still produced
false confidence. The one exception is the watcher's caffeinate block, which is real code.

## Known limitations — deferred to 0.12.0, named rather than left silent

- **The cross-vendor arm is isolated on a Codex root but NOT on a Claude root.** A
  Codex-root arm runs `claude -p` inside a detached `gate-arm-<artifact-key>` worktree with
  `--allowedTools "Read,Grep,Glob"`. A Claude-root arm invokes the codex plugin
  (`codex-companion.mjs review --base <ref>`) **from the shared checkout**. That is
  asymmetric with FW-016, which says isolation is unconditional. It is NOT fixed here on
  purpose: closing it means knowing the plugin's own isolation contract — whether it can be
  pointed at a worktree, what sandbox it runs under — and nobody has measured that.
  Inventing a worktree step for an invocation we have not tested would be precisely the
  unverified-mechanism mistake this release spent its whole review cycle removing. Closing
  it needs empirical work on the plugin first.
- **A Codex-root plan gate has a second independent reviewer identity.** `plan-challenger`
  is a distinct persona with its own model row and report, while the harness states Rin is
  the SOLE independent gate. 0.11.6 made it CONFORM (§4 schema, blocking/non-blocking
  label, return-don't-write, dispatcher persistence) but conformance is not resolution.
  Predates this release.
- **Rin's default dispatch form stays the subagent**, with the pane as the sanctioned
  exception. Inverting it — and shipping the `.codex/profiles/rin-reviewer.config.toml`
  that inversion needs, since a Codex pane-Rin currently has no verified launcher — changes
  the default dispatch shape and is the owner's call.
- **Not adopted, unverified on our floor:** herdr 0.8.0 (raising the documented floor from
  0.7.5 forces every consuming project to upgrade), its alternate-screen history reads, and
  the `herdr plugin` exec-on-transition hook — the last reported as not proven locally, so
  by this package's own scout law it is an UNPROVEN claim and cannot become a shipped
  mechanism. No new `herdr agent prompt --wait` usage was introduced either.
- **Two field-report items are queued, not dropped:** making "could this test stay GREEN
  while the guarantee it names is deleted?" a required review section, and the four
  port/replatform standing questions for `code-scout`.
