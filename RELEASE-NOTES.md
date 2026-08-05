# Astraler Harness 0.12.0

## Release intent

A consuming project ran two real product slices end-to-end through the FW-026 personas and
sent back what it learned. Some of it was defects in this package; some was laws the
package had never written down. The version is 0.12.0 rather than a patch because **the
gate changed shape**: it is no longer one pass per milestone, its default dispatch form is
no longer the subagent, and the reviewer no longer fires the cross-vendor arm.

Two themes run through nearly all of it. First, **a signal that cannot fail is not
evidence** (new ledger entry FW-032): a watcher in a pipeline, a dead process still
reporting ready, a filtered test run that matched nothing, a subagent reporting idle
without having handed back its result. Second, **evidence belongs in files, not in panes
and not in context** — a pane read returns only the pane's visible row count no matter what
`--lines` asks for, and reports success while truncating, while a verdict held only in an
orchestrator's context dies at the next compaction.

This release adds exactly **one new file** — `.codex/profiles/rin-reviewer.config.toml` —
and **deletes one contract**, `plan-challenger`. Everything else is wording.

## Behavioral changes

### The gate

- **Both gates LOOP.** `working-method.md` §2/§4 and `build-loop-gates.md` all taught
  "resolve findings once, no re-gate loop", so nothing ever verified that the fixes closed
  the findings. A fresh Rin now re-gates each revision of a plan exactly as it already
  re-gated each new SHA. The consuming project measured **7 rounds on a single plan, every
  round yielding real blocking findings** — a false premise about imported data, an upsert
  that would have erased all tracking, a mechanically wrong concurrency claim, a reaper
  predicate that could never fire, six data-migration traps, and an interface shape that
  would have been unfixable one slice later. Under the old wording, rounds 2–7 did not
  exist.
- **The loop terminates on REAL FINDINGS EXHAUSTED, and THOMAS classifies which are real.**
  Rin labels each finding blocking / non-blocking as ADVICE; Thomas decides and may
  overrule. **A round that raises no blocking finding closes the loop**, and
  **wontfix-with-a-recorded-reason is a legitimate exit** whose self-check is that *the
  reason must survive being written down*. There is deliberately **no round cap** — seven
  rounds were measured productive, so a counter would cut real findings. Rounds that stop
  CONVERGING (a finding returning after its fix, or each round opening more than it closes)
  escalate to the **OWNER**: that pattern means the artifact or the brief is wrong.
- **THOMAS fires the cross-vendor arm — never Rin.** This follows from the loop and is the
  change most likely to bite an existing install. Rin's contract used to open "Cross-vendor
  arm — yours, at the two legal points", coherent when a gate was ONE pass. Now that a
  fresh Rin is dispatched per round, a self-firing Rin would run the arm **every round**:
  inside the loop, before Thomas classifies, and past the cap — burning the other vendor's
  quota on every revision. Rin keeps what it needs to judge whether a milestone may close
  (which vendor is legal, that a same-vendor lens is never the arm, the `NOT RUN`
  semantics) and fires nothing.
- **Cross-vendor: at most TWO passes per gate point** (owner 2026-08-05). The second opens
  ONLY when the first produced BLOCKING findings, and it re-reviews the **FULL artifact
  rather than just those findings** — a fix can introduce defects of its own, so a scoped
  re-check would be blind to what the revision just created. The arm stays end-of-phase and
  opens only after the loop converges. **One ordering everywhere: Rin loop → convergence →
  arm (≤2) → build/merge.**
- **Rin's dispatch form is a LOOKUP, not a judgement.** Ask one question with an observable
  answer — *is there a live `slice:<slice-key>` tab in this herdr session?* Yes → pane-Rin
  in its own `gate:<artifact-key>` tab. No → the `isolation:"worktree"` subagent.
  `herdr tab list` answers it. The 0.11.3 clause allowing a pane for "long/epic reviews,
  cross-vendor mismatch, or **Thomas judgment**" is deleted; that last clause was the
  discretion this replaces, and removing it made the rule shorter. Both forms are equally
  legal, carry the same contract, and RETURN their report for the dispatcher to persist. A
  pane is the default while a slice is live because the owner can watch the gate that
  judges their slice — a gate nobody can observe is trusted on the orchestrator's word,
  which is what the gate exists to remove. One mechanical carve-out remains, because it is
  a fact and not a discretion: where a root's subagent path cannot dispatch the row's
  runtime at all, the pane is the only legal form.
- **`plan-challenger` is deleted — one gate identity on every runtime.** A Codex root now
  gates plans with Rin in `mode=adversarial` like everywhere else, so the Codex Rin adapter
  gained the adversarial mode it had never carried. This removes a whole contract that had
  to be kept in sync.
- **`.codex/profiles/rin-reviewer.config.toml` ships** — the one new file. Without it a
  Codex root had no verified pane launcher and `review-with-rin` had to STOP, which the
  lookup turns from an edge case into a blocker. Effort stays `medium`; never `xhigh` for a
  gate. `check-requirements.sh`, ADAPT's provisioning block and the README requirement row
  now cover four profiles, not three.

### The report

- **The gate report is persisted by the DISPATCHER, not written by Rin.** Rin RETURNS its
  report; Thomas writes it to `.scratch/<epic>/gates/<artifact-key>-<short-sha>.md` in the
  checkout HE owns, creating the directory and verifying the file is non-empty BEFORE
  cleanup destroys the only other copy. **The reason is mechanical and does not depend on
  Rin's permissions:** Rin works inside a detached gate worktree that Thomas deletes, so a
  report written there is untracked, makes `git worktree remove` refuse, and dies with the
  tree. Permissions reinforce it only where they genuinely exist — **Codex enforces
  read-only (`sandbox_mode`) and opencode enforces it (`edit: deny`), but on Claude Rin is
  read-only by CONTRACT, not enforcement**, since its `tools:` grant Bash and Bash writes.
  Rin keeps Bash on purpose (reviewing by explicit refs needs git; FW-031 settled that the
  line is a tool's PURPOSE, not raw capability).
- **`working-method.md` §4 is the single owner of the report schema** — fields, the 8-item
  PR checklist, the blocking/non-blocking label the loop terminates on, and the vendor
  record. All three Rin adapters point at it instead of restating drifting copies.
  `rin-reviewer.md` additionally keeps per-item operating guidance; §4 wins on conflict.
- **GREEN-mutation is a REQUIRED report section** (§4 field (f), never "N/A"): *could this
  test stay GREEN while the guarantee it names is deleted?* That one question found ~10
  asserting-nothing tests across two slices — a mutation writing a byte-identical row under
  RLS, a visibility test that seeded no row, a "positive control" satisfied by a 500, a
  redaction test masked because Go consults `fmt.Formatter` before `Stringer`, and a floor
  item over an empty fixture set. Every one passed its suite.
- **Gate resources are keyed by `<artifact-key>`, not `<slice-key>`.** An adversarial gate
  reviews a PLAN, which has no slice — so the old key left plan-gate reports landing on a
  literal placeholder or an invented slice key. `<artifact-key>` is resolved at dispatch
  (plan slug for adversarial, slice key for code-review) and names the gate tab, pane,
  agent, worktree and report file. **Slice-team resources keep `<slice-key>`.**
- **Rin and Dan never communicate.** Findings route `Rin → Thomas → Dan → James` and answers
  return the same way. The word "relay" is gone: the middle link is a **judgement**. A raw
  findings list is not a work order (in one round the orchestrator rejected 5 of 16
  proposals and deferred a 27-site refactor), and a reviewer that can direct the build
  steers what it later judges.

### Herdr, signals and the watcher

- **Observing is always permitted; only COMMANDING is restricted.** Thomas's contract named
  the James pane exactly once and only to restrict it, while duty 3 requires reading it.
  Reading or watching ANY pane is legal; `herdr agent prompt` stays Dan-only, with the
  existing stalled/orphaned-executor exception. Watching is never exclusive — concurrent
  watchers on one pane run independently (measured upstream).
- **`herdr agent prompt --wait` is adopted for same-process prompt-and-wait**, verified on
  0.7.5 (`--wait`, repeatable `--until`, `--timeout`, 5000 ms start guard returning
  `agent_prompt_stalled`) and still present under the 0.8.0 floor, where its `timeout`
  failure path was separately measured. It collapses submit + start-guard + settle into one
  call for a lead driving its own executor. **Two hard limits:** herdr's help states it
  *"does not track turns: if the agent is already working, that active turn's completion
  may match"*, so `--wait` is legal ONLY on a pane whose turn you opened in that same call;
  and for every other pane the hand-rolled start guard stays MANDATORY, because it observes
  `working` for THIS turn before blessing anything.
- **Watcher targeting.** It watches a NEWLY SUBMITTED turn, so `NO_START` on an
  already-idle pane is the script telling the truth. Point it at the pane whose turn you
  just opened; when waiting on an artifact, watch its PRODUCER.
- **`herdr agent start` names cannot contain `:`** — only lowercase, digits, `-`, `_`. All
  five launcher snippets passed the PANE LABEL as the agent name and would have failed;
  agents are now `dan-<slice-key>` / `james-<slice-key>` / `rin-<artifact-key>` while pane
  labels keep their `:`.
- **The packaged watcher gains the SELF-CAFFEINATE block** (invariant 5, two-way sync)
  after five watchers died to system sleep in one session, plus the stop-a-watch recipe. It
  is now a strict superset of the canonical machine copy — comments only, code identical.
- **Signal-honesty rules (FW-032), stated precisely** because the blanket version was
  itself inaccurate. Measured: a pipe always discards the exit status; **`|| rhs` discards
  it exactly when the watcher FAILS**, so `watch.sh … || true` converts a real TIMEOUT(1)
  or NO_START(2) into 0 — the sharpest trap, hiding in the idiom people reach for when
  being careful; `$(…)` discards it everywhere except a bare assignment; `&& rhs` is safe
  on failure. The instruction stays simple: call it alone and branch on `$?`. Also: `idle`
  is not "handed back"; a `killed` task is not `completed`; a filtered test run that matched
  NOTHING still exits 0; `$(ls -d …)` captures garbage under an `ls` alias.
- **The herdr floor rises to 0.8.0 — and the doctor now actually checks it.**
  `check-requirements.sh` surface 3 never compared versions: it probed that
  `agent prompt|wait|read|start --help` succeed — all four exist in 0.7.5 too — then printed
  the version without testing it. The floor has therefore been an unverified claim since it
  was written, inside the script whose job is verifying claims: FW-032 in our own doctor. It
  now runs a real `sort -V` comparison AND the capability probe, with distinct failure
  messages. **Nothing in the payload uses a 0.8.0-only command**, so the floor's reason is
  the #2063 prompt-submission fix — a BEHAVIOUR change no `--help` probe can observe, which
  is exactly why a version test is required rather than optional.
- **`herdr agent start --kind opencode` WORKS on 0.8.0 — the previous "it fails" fact is
  retired.** Re-measured: exit 0, agent detected as `opencode`, process confirmed alive with
  `pgrep` rather than by trusting `interactive_ready`. `agent start` is now the launch for
  all three runtimes and the opencode-specific `send-text` launcher is gone; "TUI form"
  survives only where it names opencode's persistent SHAPE, which is still accurate.
- **opencode's `idle` is FABRICATED, and this bounds what the harness can promise there.**
  `agent explain` reports `rule: none · fallback_reason: default_known_agent_idle_fallback`,
  and `--until idle` returned rc=0 in **8 ms** on an untouched pane. opencode's manifest has
  3 rules (claude 12, codex 7) covering only `blocked` and `working`; nothing establishes
  idle, so it is what is left when no rule matches. The start guard still works (`working`
  is rule-backed); **terminal-state detection does not**, and `--wait --until idle` is
  meaningless there. This is also the mechanism behind the older "a dead opencode process
  still reports `interactive_ready: true`" — that status was never measured. **For an
  opencode executor, verify-by-artifact is the only instrument that works.**
- **Detection quality is a per-runtime property.** Codex's top rules are `osc_title`
  (1100, 1050) — the agent's own terminal title, better than scraping. Claude tops out at
  `osc_title` 1100 then falls to text regions 975–900, including `prompt_box_body` at 950
  whose evidence is literally `"❯\n"` — **an empty composer reads as idle**, measured live
  when `--wait --until idle` returned success on a Claude pane whose prompt had not run.
  That is the concrete mechanism behind the `--wait` restriction, not just herdr's
  "does not track turns" note.
- **herdr fails LOUDLY, so branching on its exit status is legitimate.** Measured: exit 1
  with a JSON `error` for `agent_not_idle` (read above viewport on a working pane, with the
  fix named), `agent_not_found`, and `timeout`. The exit status is trustworthy; the
  `agent_status` FIELD returned on success is the thing that lies.
- **Truncation is mechanically detectable.** `tab create` and `agent get` expose
  `scroll.viewport_rows` (60 measured); a read returning exactly that many lines IS the
  truncation signal. The pane-Rin failed-gate rule now has an observable trigger instead of
  resting on Thomas noticing.
- **Stopping a watch takes the process GROUP** — the harness's own script is an instance of
  its own law. `caffeinate` is the visible PID after the re-exec, and killing it leaves the
  wrapped shell orphaned and still polling (verified locally). `kill -TERM -<pgid>`, then
  re-check with `pgrep` — **not** `ps | grep <pattern>`, which matches its own command line
  and so can never return empty.

### Discipline

- **Verify against the ARTIFACT, never the author's ACCOUNT of it.** A fix REPORT is not a
  fix: a summary table saying "folded" is not evidence the body changed.
- **On reversal, DELETE the superseded prose — never stack the correction** (`rules.md` §2).
  A document holding both a claim and its retraction is worse than one holding only the
  wrong claim, because the reader cannot tell which line is live.
- **`code-scout` gains four PORT/REPLATFORM questions** — unit/scale/representation change
  at the boundary; columns with TWO writers and whether the shape is a contract; what the
  legacy write path preserves BY OMISSION; which NULL/EMPTY/ZERO values mean the opposite
  of the intuitive reading. Six data-migration traps were caught by the GATE rather than the
  scout, which is the argument for asking them earlier. It also now reports candidates
  **CHECKED AND DISCARDED** with the reason, so the planner knows the vein was worked.
- **Mutation testing prefers SEMANTIC mutations**: a deletion that breaks compilation goes
  red for the wrong reason and proves nothing.
- **Doctrine: thin plan + hard gate beats thick plan.** Measured: 13 findings on one plan,
  21 across seven rounds on the next, each round 2–6 minutes, nearly every finding a
  one-to-three-line fix; three cross-vendor passes CUT scope rather than adding it. Stated
  because the instinct under delivery pressure is the opposite.

## Migration guidance

- **Four items change what an operator does, not just what a document says.**
  1. Both gates now loop — budget for it; rounds are minutes and findings are lines.
  2. **Thomas fires the cross-vendor arm.** A project whose local Rin adapter still says the
     arm is Rin's has a live defect, not stale prose: it fires the arm every round and blows
     the cap. Check your adapters before the next slice.
  3. **Rin's default form is now the pane while a slice is live.** Expect a
     `gate:<artifact-key>` tab and a detached gate worktree per gate, and expect Thomas to
     clean both up.
  4. Any project scripting `herdr agent start` with a `:` in the agent name was already
     failing and should adopt the `dan-<slice-key>` form.
- **Upgrade herdr to 0.8.0 before adapting** — the floor is now enforced, so an under-floor
  herdr fails `check-requirements.sh` surface 3 rather than passing silently as it did
  before. Projects scripting opencode launches via `pane send-text` can move to
  `herdr agent start --kind opencode`.
- **Provision the new Codex profile** if you use a Codex root:
  `.codex/profiles/rin-reviewer.config.toml` → `${CODEX_HOME:-~/.codex}/`, with owner
  confirmation, exactly as for the other three. Adaptation compares all four.
- **Delete any local `plan-challenger`** and point the Codex plan gate at Rin
  `mode=adversarial`.
- Adaptation's conformance step now checks the gate laws it used to miss — a project could
  previously pass conformance while still gating once per milestone.
- Projects keeping a copy of `herdr-watch-terminal.sh` at the canonical machine path should
  compare it against this release's copy; adaptation syncs it rather than the package
  mutating machine-local state.

## Validation floors

- **No ACTIVE guidance** teaches a one-pass plan gate, "resolve findings once", "no re-gate
  loop", "findings fold ONCE", or diff sizing phrased as a cap on review rounds. **The
  historical ledger is exempt as a category**, not by naming entries:
  `recurring-failure-modes.md` is append-only and records what was true when each lesson was
  promoted, so FW-007, FW-011, FW-012 and FW-030 keep their superseded wording — several are
  explicitly headed `superseded`. Editing them would destroy the history the ledger holds.
- **One ordering everywhere: Rin loop → convergence → cross-vendor arm (≤2) → build/merge.**
  No file runs the arm before the loop converges or inside it, and no file assigns the arm
  to Rin.
- **Rin's dispatch form is stated as a lookup everywhere it is stated at all** — no
  surviving clause admits length, epic close, quota or judgement.
- No payload text routes findings from Rin to Dan directly, and no file describes the Thomas
  hop as a relay.
- Every `herdr agent start` invocation uses a `:`-free agent name.
- No contract instructs Rin (or any read-only agent) to WRITE a file, on any runtime, and
  **Rin's REPORT is never written inside the gate worktree**. (The dispatcher's own
  `GATE-DIFF.patch` / `GATE-LOG.txt` DO live there by design since 0.11.5; it writes them
  and deletes them before removal.) Both persist paths create the directory and verify a
  non-empty file BEFORE cleanup.
- No document claims Rin is permission-enforced read-only on Claude; where the claim is made
  it names the runtime.
- `working-method.md` §4 is the sole owner of the report schema, including the required
  GREEN-mutation section; every adapter and skill references it without restating it.
- No `plan-challenger` reference survives in the payload.
- Always-on rules stay within the 0.11.0 word budget: `wc -w harness/.claude/rules/*.md`
  totals **≤1100 words**. The floor names the check rather than quoting a figure — an exact
  count is true only at the commit that measured it.
- `harness/scripts/herdr-watch-terminal.sh` differs from the canonical machine copy by ADDED
  COMMENT LINES ONLY: `diff` shows insertions and zero deletions, so the executable code is
  identical. The survivor check in its recipe can actually PASS — it uses `pgrep`.
- `check-requirements.sh` compares the herdr VERSION against the 0.8.0 floor, not only the
  command surface; verified across 0.7.5 FAIL / 0.8.0 PASS / 0.9.1 PASS / 0.10.0 PASS /
  empty FAIL (0.10.0 is the case a lexical compare gets wrong).
- No payload text claims `herdr agent start --kind opencode` fails, and no opencode launcher
  routes through `pane send-text`.
- All 0.11.5 floors remain unchanged; nothing here relaxes one-writer, unconditional
  isolation, or the failover `NOT RUN` semantics.

## Honest limits

Everything here except the watcher's caffeinate block and the new Codex profile is CONTRACT
WORDING, not mechanical enforcement. Nothing prevents an agent from piping the watcher,
reading a verdict off a pane, or recording a finding as folded without touching the body —
these are laws a model is asked to follow, and the reason FW-032 exists is that the previous
wording was followed and still produced false confidence.

## Known limitations — named rather than left silent

- **A pane cannot hand back a report longer than its viewport, and the lookup makes the pane
  the default while a slice is live.** A pane read returns only the visible row count and
  reports success while truncating. The lookup deliberately removes "use the subagent
  instead" as an escape, since that was the discretion it replaced. The rule is therefore:
  a truncated or unverifiable pane report is a FAILED gate — re-dispatch; never reconstruct
  a partial report and treat it as the verdict. Giving the pane form a real transfer
  mechanism, without letting a read-only reviewer write, is open work.
- **The cross-vendor arm is isolated on a Codex root but NOT on a Claude root.** A Codex-root
  arm runs `claude -p` in a detached `gate-arm-<artifact-key>` worktree with
  `--allowedTools "Read,Grep,Glob"`; a Claude-root arm invokes the codex plugin from the
  shared checkout, which is asymmetric with FW-016. Closing it requires measuring the
  plugin's own isolation contract — whether it can be pointed at a worktree, what sandbox it
  runs under — and shipping an untested worktree step would be exactly the
  unverified-mechanism mistake this release removed.
- **The `herdr plugin` exec-on-transition hook is NOT adopted.** It is reported as not
  proven locally, so by this package's own scout law it is an UNPROVEN claim and cannot
  become a shipped mechanism.
- **Alternate-screen history reads are NOT claimed to work.** Probing one on an idle Claude
  pane returned output byte-identical to `--source visible`, which does not establish
  whether the feature failed or the history was simply empty. The probe was inconclusive and
  is recorded as inconclusive; **0.8.0 does not resolve the pane truncation limit above.**
- **Herdr's last-tab refusal is unverified on 0.8.0.** The behaviour was measured on 0.7.5;
  `dispatch-slice`'s cleanup guidance no longer attaches a version number to it rather than
  asserting something untested.
