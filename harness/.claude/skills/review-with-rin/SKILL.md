---
name: review-with-rin
description: Thomas-only recipe to run Rin's independent milestone gates — mode=adversarial on a finalized plan/spec, mode=code-review on a product slice/PR or epic close. Pack the context brief (mode, refs, spec, owner intent, UI evidence), dispatch the rin-reviewer subagent with worktree isolation, act on the report, and run the fix loop to convergence. MANDATORY for every plan and every product-code slice. Use when a plan is finalized, the owner says "Review PR với Rin …", or Dan hands back an artifact.
---

# Review with Rin (independent milestone gates, isolated subagent)

Preconditions: you are **Thomas**. Rin's contract: `.claude/agents/rin-reviewer.md`.
Rin is the SOLE independent gate and fires at milestones only: every finalized plan/spec
(`mode=adversarial`), every product-code slice/PR and epic close (`mode=code-review`).
Dan's in-loop senior review of James's work is formative and never substitutes. The only
exception: doc-only governance diffs → ONE cross-vendor pass + owner accept instead.

## 1. Pack the brief — Rin is isolated; it knows ONLY what you send
The dispatch prompt MUST carry (a context-starved Rin judges "clean", never "right"):
- (a) **Mode**: `adversarial` (finalized, COMMITTED plan/spec — pass the plan path + base
  ref) or `code-review` (slice/PR/epic — pass explicit base + branch; Rin reviews
  `git diff <base>...<branch>` — three-dot, works from its main-based worktree; never rely
  on its HEAD).
- (b) **Spec/issue file path** + acceptance criteria (usually `.scratch/<slug>/issues/*.md`).
- (c) **Owner intent, one paragraph** — what the milestone is FOR + must-not-break floors
  (intent not packed = invisible to the reviewer).
- (d) UI slices: pointer to `docs/stakeholder/design-guidelines/frontend-gate-rubric.md` +
  the slice team's browser-verify evidence (screenshots).

## 2. Dispatch
Agent tool: `subagent_type: "rin-reviewer"` + `isolation: "worktree"` + `model` from the
`rin-reviewer` row of `.agents/orchestrator.md` — never hardcode it here
(run_in_background fine; the notification is your bell). If that row's Runtime does not
match this root's dispatch path (on a Claude root the Agent tool takes Claude models
only), STOP and report the misconfigured row to the owner (FW-030) — never silently
substitute a model.

**Dispatch path (owner 2026-08-03).** Default: the inline subagent above. Thomas MAY
instead run Rin as a Herdr pane — same isolation invariants, same read-only contract,
same brief and report shape — when: (1) the review is long or an epic close (observable,
and it doesn't consume Thomas's context); (2) cross-vendor mismatch — Rin must run a
runtime this root's subagent path can't dispatch (the pane is then the ONLY legal path);
(3) otherwise by Thomas's judgment (duration, need to observe, quota).

A pane Rin gets its OWN tab `gate:<slice-key>` and its OWN **detached** worktree at the
reviewed SHA, in the same workspace — NEVER a third pane in the slice tab (that tab holds
exactly `dan:` + `james:`), NEVER the slice worktree (sharing it destroys reviewer
independence and puts a shell-capable reviewer inside the author's checkout):

```bash
git worktree add --detach \
  <repo-parent>/<repo-dir-name>.worktrees/gate-<slice-key> <reviewed-sha>
git worktree list          # verify the exact path before anything uses it (FW-028)
herdr tab create --workspace <workspace-id> --label "gate:<slice-key>" \
  --cwd <gate-worktree> --no-focus
herdr pane rename <returned-root-pane-id> "rin:<slice-key>"
herdr pane get <returned-root-pane-id>    # foreground_cwd gate — mismatch is STOP (FW-028)
herdr agent start "rin-<slice-key>" --pane <returned-root-pane-id> --timeout 60000 \
  --kind <rin-reviewer row: Runtime> -- <argv from the dispatch-slice launcher matrix>
```

The argv comes from the launcher matrix in `.agents/skills/dispatch-slice/` (rows carry
runtime/model/effort, never argv) with the gate substitutions: Claude → `--agent
rin-reviewer`; Codex → the package ships `.codex/agents/rin-reviewer.toml` (a custom
agent, NOT a `--profile`) and no `rin-reviewer` profile exists, so a Codex pane-Rin has
NO verified launcher — STOP and tell the owner rather than improvising one;
opencode → `agent start --kind opencode` FAILS on herdr 0.7.5, so launch the TUI form via
`pane send-text` + `send-keys Enter`. No adapter for the needed runtime → STOP and tell
the owner; never improvise a launcher or a permission flag.

NEVER `--dangerously-skip-permissions` on a gate. The brief carries everything §1 lists
PLUS an explicit "stay inside this worktree, never touch another agent's checkout" line.
Cleanup is Thomas's, after the report: `herdr tab close <gate-tab-id>` → verify the pane
is gone → `git worktree remove <gate-worktree>` (never `--force`). A REFUSAL is a signal,
not an obstacle: git only refuses when the worktree holds modified or untracked files, so
a read-only Rin should never trigger it — inspect what was written before doing anything
else. Rin never removes its own worktree.

## 3. Read the report (Rin's contract)
**Rin WRITES the report to a FILE and replies with only the path + verdict.** Path:
`.scratch/<epic>/gates/<slice-key>-<short-sha>.md`. Two failures forced this: a pane's
readable scrollback is ~27 lines, so a verdict or an evidence block read off a screen
truncates SILENTLY; and a verdict held only in an orchestrator's context dies at the next
compaction. On file, the gate history is durable and greppable — months later "why did we
merge this SHA" is answerable from the repo instead of from memory. The rule generalizes:
**agents write evidence to files; panes and replies carry the pointer, never the artifact.**

The FILE must contain: mode + reviewed head SHA + base (or plan path) · verdict over the
explicit artifact · the 8-item PR checklist for `code-review`, every item ticked or N/A ·
**which vendor ran the cross-vendor arm** (codex plugin on a Claude root / isolated
`claude -p` gate on a Codex root; unavailable → `cross-vendor arm: NOT RUN — <reason>`, the
native lens is advisory and only the OWNER may accept closing without the arm) · findings
ranked with file:line + failure scenario + fix · CLEAN / NEEDS-ATTENTION bottom line. A
verdict is valid ONLY for its SHA. Record a plan gate outcome under `## Plan gate` in the
plan file (date, verdict, per-finding resolution — appended per ROUND, see §4).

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
you DECIDE, Dan DIRECTS. A reviewer can always produce one more finding, so "loop until
the gate is happy" has no natural stop and quietly hands the merge decision to the gate.
**wontfix-with-a-recorded-reason is a legitimate exit**, and the self-check that keeps it
honest is: *the reason must survive being written down.* Write it in the gate file.

**Cross-vendor arm: end-of-phase, never inside this loop, and it opens only AFTER Rin
passes.** Per gate (plan END, review END) at most TWO passes: the first always; a second
ONLY if the first produced BLOCKING findings, and that second pass reviews the **FULL
artifact, not just the earlier findings** — a fix can introduce defects of its own, so a
scoped re-check would be blind to exactly what the revision just created (owner
2026-08-05). Separating a real finding from noise is the human's call, not a reason to
skip the pass. Mechanics: `/codex-gate`.

## 5. After convergence
Verify by artifact (diff + gate transcripts, including the recorded vendor), then merge +
cleanup (`/dispatch-slice` "Review and cleanup").
