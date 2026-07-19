# Agent / worktree isolation (dispatch invariant)

Always-on invariant (FW-016 + FW-027,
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

Under FW-026 (2026-07-16, supersedes FW-023's dispatch mechanism) the product build runs in **Dan
(dev-team role)** — a herdr pane running `claude --agent dan-implementor` **in its own `git worktree`** — and PR
review runs in **Rin (PR-review role)**, an Agent-tool subagent **always with `isolation: "worktree"`**.
Both are worktree-isolated; this is UNCONDITIONAL, not concurrency-gated: the FW-016 incident was a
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
- **Lifecycle / cleanup (FW-026) — worktrees are temporary; clean them up or they pile up.** Create
  Dan's worktree at dispatch (`git worktree add -b <branch> <path> <base>`); Rin's is auto-created by
  `isolation: "worktree"`. **CLEANUP IS THOMAS-ONLY**, done AFTER the agent has terminated and the merge
  (or abandonment) is verified: `git worktree remove <path>` + `git branch -d <branch>` (merged) — use
  `git branch -D` ONLY on an explicit owner-approved abandon. A **running** Dan/Rin must NOT remove its
  own active worktree or run `branch -D` (that is the destructive-git ban above). Periodic hygiene:
  `git worktree prune`.
