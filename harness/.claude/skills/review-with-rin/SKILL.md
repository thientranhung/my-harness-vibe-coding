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
instead run Rin as a Herdr pane `rin:<slice-key>` — own worktree, same isolation
invariants, same read-only contract, same brief and report shape — when: (1) the review
is long or an epic close (observable, and it doesn't consume Thomas's context); (2)
cross-vendor mismatch — Rin must run a runtime this root's subagent path can't dispatch
(the pane is then the ONLY legal path); (3) otherwise by Thomas's judgment (duration,
need to observe, quota). A pane Rin is retired with the slice tab per the lifecycle
rules — it never removes its own worktree.

## 3. Read the report (Rin's contract)
Expect: mode + reviewed head SHA + base (or plan path) · verdict over the explicit
artifact · the 8-item PR checklist for `code-review`, every item ticked or N/A · **which
vendor ran the cross-vendor arm** (codex plugin / codex native / failover-to-Claude with
reason) · findings ranked with file:line + failure scenario + suggested fix ·
CLEAN / NEEDS-ATTENTION bottom line. A verdict is valid ONLY for its SHA. Record a plan
gate outcome under `## Plan gate` in the plan file (date, verdict, per-finding resolution).

## 4. Fix loop — independent gate, author-side fixes
Findings → relay to **Dan** with `herdr agent prompt <dan-pane> "<guidance>"` (fallback:
`herdr pane send-text` then `herdr pane send-keys Enter`) → Dan directs **James** to fix
in the slice worktree + push a new SHA → dispatch a **fresh Rin** against the new SHA
(never re-bless a stale verdict). Repeat to convergence. Dan's senior review is formative,
never independent approval. The cross-vendor arm stays end-of-phase: at most one pass at
plan END and one at review END, never inside this loop.

## 5. After convergence
Verify by artifact (diff + gate transcripts, including the recorded vendor), then merge +
cleanup (`/dispatch-slice` "Review and cleanup").
