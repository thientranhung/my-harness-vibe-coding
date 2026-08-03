# Astraler Harness 0.11.5

## Release intent

A defect-fix release. 0.11.3 and 0.11.4 shipped wording that broke two load-bearing
guarantees — one writer per worktree, and unconditional isolation for reviewers with
shell access — and left a third (the cross-vendor arm) contradicted in three files that
the earlier fix missed. A consuming project found all of them while adapting 0.11.4,
gated the adaptation with one cross-vendor pass, and proved each fix locally before
filing them upstream. Nothing here is new capability; it is the package paying back what
it got wrong.

## Behavioral changes

- **Dan never INVOKES a tool whose PURPOSE is modifying source (FW-031).** 0.11.4 let read-only Dan run
  Claude Code's built-in `/simplify` — whose contract is "review … then apply the fixes" —
  under the prose guard "findings only, edit no files". Dan launches with permission
  prompts disabled, so nothing could refuse the write: the guard was a request, not a
  boundary, and the one-writer invariant rested on a model honouring a sentence. Now the
  hazard is removed at the source: a lens that only READS, Dan may run; a lens that
  WRITES, JAMES runs on Dan's direction and Dan reviews the resulting diff. **Honest
  limit:** this is not a sandbox. Dan's launcher still grants write capability because
  duty 3 requires him to run the repo's real checks, and typecheck/test/build write to
  disk. What is enforceable — and now enforced — is that Dan is never handed a tool whose
  PURPOSE is modifying source, and never edits, commits, or pushes. The slice still gets its
  mandatory simplify pass on the whole diff before PR, and the 0.11.4 timing split
  (code-review per increment, simplify before PR) stands.
- **The Codex-root Claude gate arm is isolated and read-only.** Both Codex gate skills
  shipped `claude -p … --model sonnet` FROM THE REPO ROOT — a full agent with Edit and
  Bash, inside the shared authoring checkout, contradicting the harness's own rule that
  isolation is unconditional and binds read-only reviewers WITH shell access (FW-016).
  The arm now runs in a detached `gate-<slug>` worktree where the DISPATCHER first
  materializes `GATE-DIFF.patch` + `GATE-LOG.txt`, then grants exactly
  `--allowedTools "Read,Grep,Glob"` — NO `Bash(...)` prefix, because a prefix is not a
  read boundary (`git diff --output=<path>` writes to any absolute path). Never
  `--dangerously-skip-permissions`, model ID pinned explicitly, and the dispatcher
  deletes the two evidence files and then removes the gate worktree (`git worktree
  remove` refuses a worktree holding untracked files — verified — and a refusal on a
  read-only gate means something wrote, so it is investigated, never `--force`d).
- **The cross-vendor law is now consistent everywhere.** Three owners still taught the
  pre-0.11.2 version — `rin-reviewer.md`, `working-method.md`, and the `review-with-rin`
  report contract, which accepted `codex native` as a legal cross-vendor value. Native
  Codex on a Codex root is the SAME vendor, so an operator could skip Claude entirely and
  still record the gate as cross-vendor. And failover no longer COMPLETES the arm
  anywhere: preferred vendor unavailable → `cross-vendor arm: NOT RUN — <reason>`, the
  native lens is advisory, and only the OWNER may accept closing the milestone without
  it. Single-provider mode stays legal; silently counting a same-vendor lens does not.
- **Pane-Rin has a runnable lifecycle.** The sanctioned pane path shipped with no
  worktree, tab, cwd gate, launcher or cleanup — and contradicted the two-pane slice
  invariant. Rin's pane now gets its OWN `gate:<slice-key>` tab and its OWN detached
  worktree at the reviewed SHA: never a third slice pane, never the slice worktree. Full
  mechanics (worktree verify → tab → rename → mandatory `foreground_cwd` gate → launch →
  Thomas-owned cleanup) live in `review-with-rin`.
- **opencode Effort must be blank, and the opencode launcher now matches reality.** A
  non-blank opencode Effort row is a MISCONFIGURED row: STOP and ask the owner. The
  launcher matrix moves to the TUI form, and five measured opencode/herdr facts from a
  consuming project's four-arm bake-off are recorded in `dispatch-slice` — including that
  `herdr agent start --kind opencode` fails despite being listed, and that a DEAD opencode
  process still reports `interactive_ready: true` for at least one poll interval.
- **Never pipe `herdr-watch-terminal.sh`** (template + Thomas's watcher item): a pipeline
  returns the last command's status, so `watch.sh <pane> | tail -3` exits 0 whether the
  watcher hit a terminal state or never ran.
- **Scout negative-claim carve-out:** DRIFTED cross-checks and zero-hit seam sweeps are
  NOT negative claims — each names the evidence it ran — so the 0.11.3 law can no longer
  be over-applied to them.

## Migration guidance

- **Every consumer on 0.11.4 is exposed to the first two items — upgrade before running
  another slice.** A Dan on 0.11.4 is authorized to write, and a Codex-root gate on
  0.11.4 can mutate the tree it reviews.
- Doc-only diff; no new files, no new skills. Projects that already fixed these locally
  converge on the upstream wording.

## Validation floors

- No contract permits Dan to invoke a source-modifying tool; the simplify pass is
  dispatched to James and reviewed by Dan. Validation commands stay Dan's.
- No gate invocation runs from the shared checkout, and no gate carries
  `--dangerously-skip-permissions`.
- No payload text lets a same-vendor lens complete the cross-vendor arm; every failover
  path records `cross-vendor arm: NOT RUN` and defers to the owner.
- A pane-dispatched Rin appears only in its own `gate:<slice-key>` tab over a detached
  worktree, and is retired by Thomas.
- Every opencode row in `orchestrator.md` has a blank Effort cell.
- Always-on rules stay within the 0.11.0 word budget (≤1100 words total).
- All 0.11.4 floors that these items do not supersede remain unchanged.
