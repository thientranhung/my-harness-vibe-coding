# Agent / worktree isolation (dispatch invariant)

Always-on invariant (FW-016 + FW-027 + FW-028); stories + recovery:
`docs/governance/memory/recurring-failure-modes.md`.

**One checkout, one driver (FW-027).** At most ONE root session treats the main checkout
as its working copy; any concurrent root session works in its OWN worktree/branch and
merges normally — never `git switch`/`checkout` of the main checkout's HEAD. EVERY
session re-verifies `git branch --show-current` before each commit; the orchestrator
re-asserts its branch each turn and checks the main checkout's reflog after each agent.

**Worktree isolation is UNCONDITIONAL (FW-016)** — not concurrency-gated; binds ANY
spawned agent that can run state-changing git, including READ-ONLY reviewers/advisors
with shell access (exempt only: a tool surface with no checkout-mutating git). No
spawned agent ever operates in the shared main checkout — each runs, and a resumed agent
STAYS, in its own worktree (`isolation: "worktree"`): no `cd` to another checkout, no
destructive git there (`reset --hard`, `clean -fd`, `checkout`/`switch`, `branch -D`).
Base hazard: a worktree branched from session-start HEAD is NOT `main` — rebase +
re-test before each gate.

**Slice team + lifecycle (FW-026, superseding FW-023; + FW-029). Full mechanics:
`.agents/skills/dispatch-slice/`.** One active slice = one tab `slice:<slice-key>` with
exactly panes `dan:<slice-key>` + `james:<slice-key>` (James the ONLY writer; Rin always
isolated — `isolation:"worktree"` subagent, or its OWN `gate:<artifact-key>` tab + detached
worktree per `review-with-rin`, never a slice pane) + one worktree + one branch; parallel
slices share none; sequential slices may share only a project/epic workspace. `/compact` only inside
the slice after a durable checkpoint, re-ground after any compaction; `/clear` is never
continuation, rebinding, or cleanup — binds Dan and James alike (FW-029). **CLEANUP IS
THOMAS-ONLY**, after captured artifact + verified merge or explicit owner-approved
abandonment: retire the slice tab (both panes) FIRST — last-tab / workspace-ownership
branches per `dispatch-slice`; ownership not provably root-managed → STOP for the owner.
Verify both panes gone, then `git worktree remove` + `git branch -d` (`-D` only on
explicit approved abandon; a running Dan/James/Rin never removes its own worktree).
Periodic: `git worktree prune`. Any survivor records owner, reason, next action.

## Location & naming

Canonical root: `<repo-parent>/<repo-dir-name>.worktrees/<branch-slug>` (branch `/` →
`-`); NEVER inside the repo checkout, never system tmp, never invented per-dispatch
(runtime-managed `isolation: "worktree"` trees excepted). Before any `git worktree add`:
`git worktree list` — reuse/repair existing entries; any path outside the canonical root
is drift.

## Path + cwd verification floor (FW-028 — both MANDATORY)

1. `<worktree-path>` is ALWAYS absolute; verify the `add` result via `git worktree list`
   before anything else uses the path.
2. Before launching ANY agent in a pane, verify `foreground_cwd` equals the worktree
   (`herdr pane get <pane>`); mismatch = STOP — `--cwd` on create may not stick, and
   `claude --agent` resolves the agent definition FROM the cwd. Never brief an
   unverified pane.
