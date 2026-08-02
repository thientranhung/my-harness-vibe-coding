# Astraler Harness 0.8.0

## Release intent

Close the Dan session-lifecycle gap. Earlier releases isolated Git worktrees but created
Herdr topology more eagerly than they retired it: a new workspace was followed by another
tab even though the workspace already owned an initial tab/pane, Git cleanup did not close
the Dan tab, and Thomas suggested `/clear` for a new slice without changing process cwd or
worktree. Repeated slices could therefore leave indistinguishable Dan terminals whose
ownership and activity were unclear. FW-029 promotes one auditable identity and terminal
cleanup contract across Claude Code and Codex.

## Behavioral changes

- **One slice, one session:** every active product slice owns one fresh
  `dan:<slice-key>` Herdr session/tab, isolated worktree/branch, and PR. Parallel slices
  share none of those resources. Sequential slices may reuse only a project/epic workspace.
- **No redundant first tab:** a newly created workspace's initial tab/pane becomes the
  first Dan slice tab. An additional tab is created only for another active slice in the
  same workspace.
- **Opaque lifecycle identity:** dispatch records returned workspace, tab, and pane IDs
  with the slice handoff. Watch, steering, and cleanup use those exact IDs, never labels or
  display order.
- **Context boundary:** before manual `/compact`, Dan records branch/SHA, acceptance
  progress, exact checks, blockers, and next action; manual or automatic compaction is
  followed by re-grounding from durable state. `/clear` is neither continuation,
  worktree/cwd rebinding, nor cross-slice reuse.
- **Two-sided terminal cleanup:** after final artifact capture and verified merge or
  explicit owner-approved abandonment, the root leader (Thomas on Claude Code) closes the
  exact slice-owned Dan tab when another tab remains. Herdr 0.7.5 refuses to close the last
  tab, so when Dan is last the leader closes only the exact root-managed workspace with no
  owner resources; otherwise it stops for an owner decision. Workspace ownership is a
  durable project/epic record inherited by every parallel slice, regardless of finish
  order. Git cleanup runs only after the Dan pane is gone. Any retained resource records
  owner, reason, and next action.
- **Runtime parity:** the shared role/skill owns the lifecycle; Claude receives its
  always-on projection through `.claude/rules/`, while Codex receives persistent behavioral
  instructions through `AGENTS.md` → `.astraler/AGENTS.harness.md` and workflow detail
  through `.agents/skills/`. Codex `.rules` remains command execution policy, not a copy of
  Claude behavioral rules.
- **Adapter correction:** the Claude build-loop summary no longer describes Dan's build
  loop as Claude-only; Claude and Codex remain adapters of the same runtime-neutral role.

## Migration guidance

- Installed projects: adaptation semantically merges the shared dispatch/role changes,
  Claude rules/Thomas adapter changes, and the Codex `AGENTS.md` route. Do not translate
  `.claude/rules/*.md` into Codex `.rules` files.
- Audit current Herdr tabs against active slice → branch → worktree mappings. The root
  leader may close only tabs/workspaces it can resolve and verify; unexplained survivors
  are reported, not guessed or bulk-closed.
- Existing machine-local Codex Dan profiles become drifted because the tracked profile
  template changed. Adaptation reports the diff and still requires explicit owner approval
  before overwriting `${CODEX_HOME:-$HOME/.codex}/dan-implementor.config.toml`.
- Worktree location/cwd verification from 0.7.0 (FW-028) remains mandatory and unchanged.

## Validation floors

- Fresh project/epic workspace uses its initial tab/pane for the first Dan slice.
- A parallel slice creates exactly one additional tab and owns a disjoint worktree/branch.
- A long slice checkpoints before `/compact` and re-grounds afterward; `/clear` is not used
  to continue or cross slices.
- Verified merge and explicit-abandon paths exercise both Herdr terminal branches: close a
  Dan tab while another tab remains, and close a root-managed workspace when Dan is its last
  tab, including parallel slices that finish out of creation order; Git cleanup follows
  only after the pane is gone.
- Claude and Codex launch the same Dan role contract and receive equivalent lifecycle
  outcomes through runtime-native instruction surfaces.
- Staging modifies no path outside `.astraler/`; releases remain immutable.
- Branch-to-PR, Rin independence, artifact verification, end-of-phase Codex gates, and
  security floors remain unchanged.
