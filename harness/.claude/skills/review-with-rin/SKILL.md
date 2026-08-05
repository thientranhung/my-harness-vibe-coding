---
name: review-with-rin
description: Thomas-only recipe to run Rin's independent milestone gates — mode=adversarial on a finalized plan/spec, mode=code-review on a product slice/PR or epic close. Pack the context brief (mode, refs, spec, owner intent, UI evidence), pick the dispatch form by lookup (live slice tab → gate pane, else isolated subagent), act on the report, and loop a FRESH Rin per round to convergence — then Thomas, never Rin, fires the cross-vendor arm. MANDATORY for every plan and every product-code slice. Use when a plan is finalized, the owner says "Review PR với Rin …", or Dan hands back an artifact.
---

# Review with Rin (independent milestone gates — always isolated, pane or subagent)

Preconditions: you are **Thomas**. Rin's contract: `.claude/agents/rin-reviewer.md`.
Rin is the SOLE independent gate and fires at milestones only: every finalized plan/spec
(`mode=adversarial`), every product-code slice/PR and epic close (`mode=code-review`).
Dan's in-loop senior review of James's work is formative and never substitutes. The only
exception: doc-only governance diffs → ONE cross-vendor pass + owner accept instead.

## 1. Pack the brief — Rin is isolated; it knows ONLY what you send
The dispatch prompt MUST carry (a context-starved Rin judges "clean", never "right"):
- (a) **Mode**: `adversarial` (finalized, COMMITTED plan/spec — pass the plan path + base
  ref) or `code-review` (slice/PR/epic — pass explicit base + branch; Rin reviews
  `git diff <base>...<branch>` — three-dot, works from any worktree whatever its HEAD
  (subagent: created at your HEAD; pane: detached at the reviewed SHA); never rely on its
  HEAD).
- (b) **Spec/issue file path** + acceptance criteria (usually `.scratch/<slug>/issues/*.md`).
- (c) **Owner intent, one paragraph** — what the milestone is FOR + must-not-break floors
  (intent not packed = invisible to the reviewer).
- (d) UI slices: pointer to `docs/stakeholder/design-guidelines/frontend-gate-rubric.md` +
  the slice team's browser-verify evidence (screenshots).

## 2. Dispatch

**Define `<artifact-key>` first — it names everything this gate creates.** A gate is not
always about a slice: `mode=adversarial` reviews a finalized PLAN, which has no slice key.
So resolve one key at dispatch and use it for the tab, the worktree directory, the pane,
the agent name and the report filename:

| mode | `<artifact-key>` |
| :--- | :--- |
| `adversarial` | the plan's slug (e.g. the `.scratch/<epic>/` plan filename without extension) |
| `code-review` | the slice key |

Never leave it as a literal placeholder and never invent a slice key for a plan gate — the
report would land somewhere nobody looks.

**Dispatch form is a LOOKUP, not a judgement (owner 2026-08-05).** Ask ONE question with
an observable answer:

> Is there a live `slice:<slice-key>` tab in this herdr session?

| answer | form |
| :--- | :--- |
| **yes** | **pane-Rin** in its own `gate:<artifact-key>` tab (mechanics below) |
| **no** | the `isolation:"worktree"` **subagent** |

`herdr tab list` answers it. Nothing else enters the decision — not length, not epic
close, not quota, not your read of the situation. One check, one answer, no discretion:
two Thomases facing the same session must pick the same form. **Both forms are fully
legal, carry the same contract, and RETURN their report for you to persist** (§3); they
differ only in whether the gate is observable in a pane. A pane is the default when a
slice is live because the owner can watch the gate that judges their slice — a gate
nobody can observe is trusted on your word, which is what the gate exists to remove.

**Subagent form.** Agent tool: `subagent_type: "rin-reviewer"` + `isolation: "worktree"` +
`model` from the `rin-reviewer` row of `.agents/orchestrator.md` — never hardcode it here
(run_in_background fine; the notification is your bell). If that row's Runtime does not
match this root's dispatch path (on a Claude root the Agent tool takes Claude models
only), STOP and report the misconfigured row to the owner (FW-030) — never silently
substitute a model. On a Codex or opencode root the subagent path may be unable to
dispatch the row's runtime at all; then the pane is the ONLY legal form regardless of the
lookup, and that is a mechanical fact, not a judgement call.

**Pane form.** A pane Rin gets its OWN tab `gate:<artifact-key>` and its OWN **detached** worktree at the
reviewed SHA, in the same workspace — NEVER a third pane in the slice tab (that tab holds
exactly `dan:` + `james:`), NEVER the slice worktree (sharing it destroys reviewer
independence and puts a shell-capable reviewer inside the author's checkout):

```bash
git worktree add --detach \
  <repo-parent>/<repo-dir-name>.worktrees/gate-<artifact-key> <reviewed-sha>
git worktree list          # verify the exact path before anything uses it (FW-028)
herdr tab create --workspace <workspace-id> --label "gate:<artifact-key>" \
  --cwd <gate-worktree> --no-focus
herdr pane rename <returned-root-pane-id> "rin:<artifact-key>"
herdr pane get <returned-root-pane-id>    # foreground_cwd gate — mismatch is STOP (FW-028)
herdr agent start "rin-<artifact-key>" --pane <returned-root-pane-id> --timeout 60000 \
  --kind <rin-reviewer row: Runtime> -- <argv from the dispatch-slice launcher matrix>
```

The argv comes from the launcher matrix in `.agents/skills/dispatch-slice/` (rows carry
runtime/model/effort, never argv) with the gate substitutions: Claude → `--agent
rin-reviewer`; Codex → `codex --profile rin-reviewer` for the PANE form (the package ships
`.codex/profiles/rin-reviewer.config.toml`; `.codex/agents/rin-reviewer.toml` is the
SUBAGENT form and is not a `--profile`) — both carry the same contract, so pick the one
matching the dispatch form the lookup chose;
opencode → `herdr agent start --kind opencode` (re-measured working on 0.8.0; it launches
opencode's persistent TUI form). No adapter for the needed runtime → STOP and tell
the owner; never improvise a launcher or a permission flag.

NEVER `--dangerously-skip-permissions` on a gate. The brief carries everything §1 lists
PLUS an explicit "stay inside this worktree, never touch another agent's checkout" line.
Cleanup is Thomas's, after the report: **persist Rin's returned report to
`.scratch/<epic>/gates/<artifact-key>-<short-sha>.md` in YOUR checkout FIRST** (the gate
worktree is about to be deleted, and nothing inside it survives) → `herdr tab close
<gate-tab-id>` → verify the pane is gone → `git worktree remove <gate-worktree>` (never
`--force`). Nothing should ever be written INSIDE the gate worktree by the reviewer, so
the tree stays clean and the remove succeeds. A REFUSAL is a signal,
not an obstacle: git only refuses when the worktree holds modified or untracked files, so
a read-only Rin should never trigger it — inspect what was written before doing anything
else. Rin never removes its own worktree.

## 3. Read the report (Rin's contract)
**Rin RETURNS the report; YOU persist it.** The decisive reason is mechanical and holds
whatever Rin's permissions are: Rin works inside a DETACHED GATE WORKTREE you delete at
cleanup, so anything written there is untracked, makes `git worktree remove` refuse, and
dies with the tree. Permissions reinforce it where they exist — `sandbox_mode="read-only"`
on Codex and `edit: deny` on opencode make the write impossible; on **Claude, Rin's
read-only status is CONTRACT, not enforcement** (its `tools:` include Bash, which can
write). Never build a guarantee on the Claude case (FW-031).

So write Rin's returned report yourself, into the checkout YOU own:

```bash
mkdir -p .scratch/<epic>/gates
# write the returned report to the path below
test -s .scratch/<epic>/gates/<artifact-key>-<short-sha>.md   # MUST pass before cleanup
```

**Verify the file exists and is NON-EMPTY before you clean up** — on a fresh project the
directory does not exist yet, and a write that "ran" is not a write that landed (FW-032
applied to this very step). Cleanup destroys the only other copy. Two failures make this
mandatory rather than nice: a pane read returns only the pane's VISIBLE ROW COUNT — no
`--lines` value or `--source` gets past it — and it reports SUCCESS while doing so, so a
verdict or evidence block longer than the viewport comes back silently cut with no error;
and a verdict held only in your context dies at the next compaction. The rule generalizes: **evidence goes to files owned
by the dispatcher; panes and replies carry pointers, never artifacts.** (Whether that path
is committed is the project's call — many projects gitignore `.scratch/`; if you want gate
history in git, track that subpath deliberately and apply `no-secrets-in-exports`.)

**Pane-Rin's honest limit, and it now bites the DEFAULT path — but the check is
mechanical.** A pane read returns only the pane's visible row count, and reports SUCCESS
while doing so. Do not judge truncation by eye: `herdr agent get <pane>` exposes
`scroll.viewport_rows`, and **a read returning exactly `viewport_rows` lines is the
truncation signal.**

```bash
herdr agent get <rin-pane>          # note scroll.viewport_rows
herdr agent read <rin-pane> --source recent-unwrapped --lines <viewport_rows + 1>
# returned line count == viewport_rows  →  TRUNCATED
```

The lookup deliberately removes "use the subagent instead" as an escape, because that was
the discretion it replaced. So when the check trips — or when you cannot establish that it
did not — **treat it as a FAILED gate and re-dispatch; never reconstruct a partial report
and treat it as the verdict.** A verdict you cannot read in full is not a verdict. Giving
the pane form a real transfer mechanism, without letting a read-only reviewer write, is
open work recorded in the release notes; this check makes the failure visible, it does not
remove it. (On an OPENCODE pane, also remember `idle` is fabricated — never let a terminal
state stand in for having read the report.)

**The report schema has ONE owner: `docs/governance/working-method.md` §4.** Check the
returned report against it there rather than against a copy here — a restatement drifts,
and this one already had (it omitted the blocking/non-blocking label the loop terminates
on). A verdict is valid ONLY for its SHA. Record a plan gate outcome under `## Plan gate`
in the plan file (date, verdict, per-finding resolution — appended per ROUND, see §4).

**Read the artifact, never the author's account of it.** A summary table saying a finding
was "folded" is not evidence the body changed: grep the body. Three times in one session a
consuming project recorded findings as folded while the text was untouched — all three
caught only because the reviewer refused to accept the summary as proof.

## 4. Fix loop — independent gate, author-side fixes
**BOTH gates loop.** A plan gate is not one pass: Rin re-gates each revision of the plan
until findings are exhausted, exactly as the code-review gate re-gates each new SHA. A
consuming project measured **7 rounds on a single plan, every round yielding real blocking
findings** — a false premise about imported data, an upsert that would have erased all
tracking, a mechanically wrong concurrency claim, a reaper predicate that could never fire,
six data-migration traps, and an interface shape that would have been unfixable one slice
later. Under a one-pass plan gate, rounds 2–7 do not exist. Nothing verified that the fixes
closed the findings; now something does.

**Routing: `Rin → Thomas → Dan → James`, and answers back the same way. Rin and Dan never
communicate directly** (owner, absolute) — the mirror of the existing ban on Thomas
instructing James. The middle link is a **JUDGEMENT, not a relay**: a raw findings list is
not a work order, and you triage it (in one round a consuming project rejected 5 of 16
proposals and deferred a 27-site refactor into the next slice's plan). Skipping the hop
costs both halves — your triage disappears, and a reviewer that can direct the build is
steering what it later judges.

Mechanics per round: findings → **your** work order to Dan via `herdr agent prompt
<dan-pane> "<guidance>"` (fallback: `herdr pane send-text` then `herdr pane send-keys
Enter`) → Dan directs **James** to fix in the slice worktree + push a new SHA → dispatch a
**fresh Rin** against the new SHA or revised plan (never re-bless a stale verdict). Dan's
senior review is formative, never independent approval.

**Terminate on REAL FINDINGS EXHAUSTED — not on "the gate is satisfied."** Rin ADVISES,
**YOU classify**, Dan DIRECTS: Rin labels each finding blocking / non-blocking, but that
label is advice and the decision to treat one as real is yours. A reviewer can always
produce one more finding, so "loop until the gate is happy" has no natural stop and quietly
hands the merge decision to the gate. **A round that yields no BLOCKING finding closes the
loop.** **wontfix-with-a-recorded-reason is a legitimate exit**, and the self-check that
keeps it honest is: *the reason must survive being written down.* Write it in the gate file.

**No round cap — rounds are cheap and productive** (7 productive rounds measured). But if
rounds stop CONVERGING — the same finding returning after a fix, or each round opening more
than it closes — that is not a longer loop, it is a signal the artifact or the brief is
wrong. **Escalate to the OWNER**, never to a counter.

**Cross-vendor arm: YOURS to fire — never Rin's — end-of-phase, never inside this loop, and
only AFTER Rin passes.** (Rin is dispatched per round; a self-firing Rin would run the arm
every round.) Per gate (plan END, review END) at most TWO passes: the first always; a second
ONLY if the first produced BLOCKING findings, and that second pass reviews the **FULL
artifact, not just the earlier findings** — a fix can introduce defects of its own, so a
scoped re-check would be blind to exactly what the revision just created (owner
2026-08-05). Separating a real finding from noise is the human's call, not a reason to
skip the pass. Mechanics: `/codex-gate`.

## 5. After convergence
Verify by artifact (diff + gate transcripts, including the recorded vendor), then merge +
cleanup (`/dispatch-slice` "Review and cleanup").
