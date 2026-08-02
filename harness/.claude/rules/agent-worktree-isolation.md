# Agent / worktree isolation (dispatch invariant)

Always-on invariant (FW-016 + FW-027 + FW-028,
`docs/governance/memory/recurring-failure-modes.md`). Real incidents: parallel agents
sharing one checkout carried edits across branches; a build agent `cd`-ed to the MAIN
checkout and ran `git reset --hard`, nearly dropping uncommitted work.

**One checkout, one driver (FW-027, promoted 2026-07-17).** At any moment at most ONE root
session treats the main checkout as its working copy. A concurrent second root session
(e.g. harness maintenance beside a product Thomas) works in its OWN worktree/branch and
merges via the normal flow — it never `git switch`/`checkout`es the main checkout's HEAD.
EVERY session re-verifies `git branch --show-current` immediately before each commit (a
switch can happen between turns). Two live incidents 2026-07-17: three harness commits
stranded on another session's plan branch; a detached-SHA checkout made agent files vanish
mid-session. Recovery: lost commits stay in the object store — `git reflog` +
`git branch --contains <sha>`, re-apply on current main.

Under FW-026 (2026-07-16, supersedes FW-023's dispatch mechanism) the product build runs in the
**slice team** — **Dan (senior slice lead)** in the herdr pane `dan:<slice-key>` (launched
`claude --agent dan-senior`) directing **James (executor)** in the sibling pane `james:<slice-key>`
(launched `claude --agent james-dev`), both **in the slice's own `git worktree`** with **James as the
only writer** (Dan stays read-only) — and independent review runs in **Rin (review-gate role)**, an
Agent-tool subagent **always with `isolation: "worktree"`**.
All are worktree-isolated; this is UNCONDITIONAL, not concurrency-gated: the FW-016 incident was a
SINGLE agent in the main checkout running `git reset --hard`, so an isolated worktree protects the
shared checkout even for one agent.
It binds **any spawned agent that can run state-changing git** (write files OR run
`switch`/`checkout`/`reset`/`clean`/`branch -D`) — including READ-ONLY reviewers/advisors with shell
access (FW-016's incident was a read-only reviewer that `git switch`ed the PM's HEAD onto the wrong
branch, not a file writer):

- **No spawned agent ever operates in the shared main checkout.** EVERY such agent, regardless of
  concurrency or whether it intends to write files, runs in its own git worktree
  (`isolation: "worktree"`) — never the shared main checkout. (An agent given a truly read-only tool
  surface that cannot execute any checkout-mutating git is the only exception.)
- A spawned or **resumed** agent MUST stay inside its own worktree. It must NOT `cd` to another
  checkout (especially the main checkout) and MUST NOT run destructive git there
  (`reset --hard`, `clean -fd`, `checkout`/`switch` of another branch, `branch -D`).
- The orchestrator/PM re-asserts its own branch each turn and **verifies the main checkout's
  reflog after each agent** to confirm nothing was reset/moved.
- Worktree base hazard: a worktree branched from session-start HEAD is NOT `main` — rebase +
  re-test each slice before its gate (see `worktree-agents-stale-base`).
- **Lifecycle / cleanup (FW-026 + FW-029) — sessions and worktrees are temporary; clean
  them up or they pile up.** One active slice owns one fresh slice tab `slice:<slice-key>`
  holding exactly the Dan pane `dan:<slice-key>` and the James pane `james:<slice-key>`,
  one worktree, and one branch. Parallel slices never share any of them; sequential slices
  may share a project/epic workspace but never a slice session. Create the slice worktree
  at dispatch (`git worktree add -b <branch> <path> <base>`); Rin's is auto-created by
  `isolation: "worktree"`. **CLEANUP IS THOMAS-ONLY**, done only after the final
  transcript/artifact is captured and merge (or explicit owner-approved abandonment) is
  verified. Herdr 0.7.5 cannot close the last tab: close the exact returned slice tab ID
  (retiring BOTH panes) when another tab remains; when the slice tab is last, close the
  exact root-managed workspace only if no owner resource remains; otherwise STOP for an
  owner decision. Root-managed workspace ownership is durable and inherited by every
  parallel slice that reuses it; never infer it from the slice that finishes last. Verify
  both the Dan and James panes are gone, then `git worktree remove <path>` +
  `git branch -d <branch>` (merged) — use
  `git branch -D` only on an explicit owner-approved abandon. A **running** Dan/James/Rin
  must not remove its own active worktree or run `branch -D`. Periodic hygiene:
  `git worktree prune`.
  A retained tab/worktree needs an exact recorded owner, reason, and next action.

- **Context boundary (FW-029).** `/compact` is allowed only inside the same slice after a
  durable checkpoint (branch/SHA, acceptance progress, checks, blockers, next action) and
  requires re-grounding after manual or automatic compaction — this binds the Dan and
  James sessions alike. `/clear` starts a fresh chat;
  it is neither continuation nor cleanup and never authorizes reuse across slice/worktree
  boundaries. A new slice gets a fresh slice tab (both sessions) and worktree.

## Location & naming — worktrees never land "wherever"

- **Canonical worktree root: ONE sibling directory next to the repo checkout** —
  `<repo-parent>/<repo-dir-name>.worktrees/`. Every manually created worktree (a slice's, a
  second root session's) lives at `<repo-dir-name>.worktrees/<branch-slug>`, where
  `<branch-slug>` is the branch name with `/` replaced by `-`
  (e.g. branch `feat/checkout-flow` → `<repo-dir-name>.worktrees/feat-checkout-flow`).
- NEVER inside the repo checkout (pollutes `git status`/grep/build tooling and nests a
  checkout inside itself), never under system tmp (evaporates with uncommitted work),
  never a path invented per-dispatch. Runtime-managed worktrees (Agent-tool
  `isolation: "worktree"`) are the one exception — the runtime places and cleans them.
- Before any `git worktree add`, run `git worktree list`: reuse or repair an existing
  entry instead of adding a duplicate, and treat any listed path outside the canonical
  root as drift to clean up.

## Path + cwd verification floor (FW-028, incident 2026-07-30 in a deployed project — both MANDATORY)

1. `<worktree-path>` is ALWAYS an ABSOLUTE path, and the `git worktree add` result is
   verified via `git worktree list` before anything else uses the path. (Incident: a
   relative `../…` path resolved against a stale shell cwd — left behind by an earlier
   step — and silently created the worktree INSIDE the repo under an app subdirectory;
   every downstream step then failed confusingly.)
2. Before launching ANY agent in a pane, VERIFY the pane's `foreground_cwd` equals the
   worktree (`herdr pane get <pane>`), and treat a mismatch as STOP — `--cwd` on
   tab/workspace create is not guaranteed to stick, and `claude --agent <name>` resolves
   the agent definition FROM the cwd: launched from `$HOME` it errors "agent not found"
   (or worse, runs an unintended default in the user's home). Never send a brief into a
   pane whose cwd was not verified.
