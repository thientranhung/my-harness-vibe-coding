---
name: review-with-rin
description: Thomas-only recipe to run Rin's independent PR review — pack the context brief (refs, spec, owner intent, UI evidence), dispatch the rin-pr-reviewer subagent with worktree isolation, act on the report, and run the Rin↔Dan fix loop to convergence. MANDATORY for every product-code slice. Use when the owner says "Review PR với Rin …" or Dan hands back an artifact.
---

# Review with Rin (independent PR review, isolated subagent)

Preconditions: you are **Thomas**; Dan pushed the slice branch. Rin's contract:
`.claude/agents/rin-pr-reviewer.md`. Rin is MANDATORY for every product-code slice (the only
exception: doc-only governance diffs → ONE Codex + owner accept instead).

## 1. Pack the brief — Rin is isolated; it knows ONLY what you send
The dispatch prompt MUST carry (a context-starved Rin judges "clean", never "right"):
- (a) **Explicit refs**: base + branch (Rin reviews `git diff <base>...<branch>` — three-dot,
  works from its main-based worktree; never rely on its HEAD).
- (b) **Spec/issue file path** + acceptance criteria (usually `.scratch/<slug>/issues/*.md`).
- (c) **Owner intent, one paragraph** — what the slice is FOR + must-not-break floors
  (same discipline as Codex focus text: intent not packed = invisible to the reviewer).
- (d) UI slices: pointer to `docs/stakeholder/design-guidelines/frontend-gate-rubric.md` +
  Dan's browser-verify evidence (screenshots).

## 2. Dispatch
Agent tool: `subagent_type: "rin-pr-reviewer"` + `isolation: "worktree"` + `model: sonnet`
(run_in_background fine; the notification is your bell).

## 3. Read the report (Rin's contract)
Expect: reviewed head SHA + base · verdict over the explicit diff · the 8-item PR checklist
every item ticked or N/A · findings ranked with file:line + failure scenario + suggested fix ·
CLEAN / NEEDS-ATTENTION bottom line. Rin never runs codex — that is your end-of-review pass.
A verdict is valid ONLY for its SHA.

## 4. Fix loop — independent reviewer, author-runtime fixes
Findings → relay to Dan with `herdr agent prompt <pane> "<guidance>"` (fallback:
`herdr pane send-text` then `herdr pane send-keys Enter`) → Dan fixes in its selected
runtime + pushes a new SHA → dispatch a
**fresh Rin** against the new SHA (never re-bless a stale verdict). Repeat to convergence.
Dan's author self-review is not independent approval.

## 5. After convergence
Run the ONE end-of-review Codex pass on the final SHA (`/codex-gate`), verify by artifact,
then merge + cleanup (`/dispatch-dan` “Review and cleanup”).
