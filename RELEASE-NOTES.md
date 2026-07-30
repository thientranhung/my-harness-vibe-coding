# Astraler Harness 0.7.0

## Release intent

Close the "worktrees land wherever" gap. 0.6.x mandated worktree isolation and lifecycle
but left `<worktree-path>` free-form; a live incident in a deployed project (2026-07-30,
promoted as FW-028) showed a relative path resolving against a stale shell cwd, creating
the worktree INSIDE the repo and cascading into an hour of misdirected Herdr debugging.
This release adds a binding location/naming convention plus a mandatory path + cwd
verification floor.

## Behavioral changes

- **Canonical worktree location** (`.claude/rules/agent-worktree-isolation.md`,
  "Location & naming"): every manually created worktree lives at
  `<repo-parent>/<repo-dir-name>.worktrees/<branch-slug>` (branch name with `/` → `-`).
  Never inside the repo checkout, never system tmp, never a per-dispatch invention.
  Runtime-managed worktrees (Agent-tool `isolation: "worktree"`) remain the exception.
- **Path verification floor (FW-028 §1):** `<worktree-path>` is always ABSOLUTE;
  `git worktree list` runs before `add` (reuse/repair strays — paths outside the
  canonical root are drift) and again after `add` before anything uses the path.
- **Pane cwd verification floor (FW-028 §2):** before launching or briefing ANY agent in
  a pane, verify the pane's `foreground_cwd` equals the worktree via
  `herdr pane get <pane>`; a mismatch is STOP. `--cwd` on tab/workspace create is not
  guaranteed to stick, and `claude --agent <name>` resolves the agent definition from the
  cwd (from `$HOME` it errors "agent not found" or runs an unintended default).
- `dispatch-dan` embeds both floors in the recipe, demotes split
  `send-text`+`send-keys` to explicit last resort, and adds: a "missing" herdr
  subcommand means check `herdr --version` against the required 0.7.5 before diagnosing
  the app.
- New ledger entry FW-028 records the incident; FW-016/FW-027 entries untouched
  (append-mostly ledger).

## Migration guidance

- Installed projects: adaptation merges the new rule sections and dispatch-dan changes;
  audit `git worktree list` in each project and relocate/remove worktrees outside
  `<repo-dir-name>.worktrees/` (Thomas-only cleanup, after verifying merge/abandon state).
- No installer, template, or requirements-surface changes; staging semantics unchanged.

## Validation floors

- Staging modifies no path outside `.astraler/`; releases remain immutable.
- Branch-to-PR, isolated worktrees, artifact verification, Rin independence,
  cross-runtime/cross-vendor final review, and security floors remain unchanged.
