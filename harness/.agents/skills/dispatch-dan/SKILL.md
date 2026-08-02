---
name: dispatch-dan
description: Shared Claude Code and Codex recipe for dispatching visible Dan in a named Herdr tab and isolated worktree. Supports runtime=auto|claude|codex and visibility=herdr|headless; defaults to visibility=herdr and fails closed on ambiguous runtime.
---

# Dispatch Dan — Shared Visible Topology

Dan's role source of truth is `.agents/roles/dan-implementor.md`. Runtime changes the
executable, never the role, worktree, visible Herdr topology, review floor, or artifact
contract.

## Inputs and resolution

- `runtime=auto|claude|codex` (default `auto`)
- `visibility=herdr|headless` (default `herdr`)
- workspace label (project/epic), stable slice key, slice branch, base, worktree path,
  spec/issue path, owner intent, acceptance criteria, validation commands, and expected
  artifact

`visibility=headless` is legal only when explicitly requested and `runtime=codex`; route
to `codex-dispatch-headless`. Claude headless Dan is unsupported. There is no implicit
headless fallback.

For `runtime=auto`, resolve only from authoritative session/runtime identity exposed to
the current root agent. Do not infer from installed files, available binaries, prose, or
the requested task. If identity is unavailable or conflicting, stop and ask for
`runtime=claude` or `runtime=codex`.

Launcher matrix:

```text
claude → claude --dangerously-skip-permissions --agent dan-implementor --model sonnet
codex  → codex --profile dan-implementor --yolo
```

For Codex, first verify
`${CODEX_HOME:-$HOME/.codex}/dan-implementor.config.toml` exists and matches the tracked
template `.codex/profiles/dan-implementor.config.toml`. If absent or drifted, do not
provision or overwrite it silently; provide the exact copy/diff/validation actions and
request explicit owner confirmation.

## One slice, one session

The binding identity is:

```text
slice → Dan session → Herdr tab/pane → worktree → branch → PR
```

One active slice gets one fresh Dan session, one role-and-slice-labelled tab
(`dan:<slice-key>`), one worktree, and one branch. Herdr is the visible control surface;
the branch/worktree is the actual isolation boundary. Parallel slices never share a pane,
session, worktree, or branch. Sequential slices may reuse an existing project/epic
workspace, but they still get fresh tabs/sessions; `/clear` does not turn an old pane into
a new isolated slice.

Record a durable workspace-level entry in the project/epic `STATUS.md` or configured
dispatch ledger: workspace ID/label, repo/epic identity, and
`workspace_managed_by_root=true|false`. A workspace created by the root leader is managed
until it is closed; that ownership transfers to every later slice that reuses it and does
not disappear when the creating slice finishes. A pre-existing owner workspace is false.
Missing or ambiguous ownership fails closed to false. Copy this workspace entry plus the
returned tab and pane IDs into every slice handoff. Treat IDs as opaque; use them for watch,
steering, and cleanup, never labels, display order, or examples.

## Worktree and named tab

`<worktree-path>` is NOT free-form (FW-028):
it is the ABSOLUTE path `<repo-parent>/<repo-dir-name>.worktrees/<branch-slug>`
(branch name with `/` → `-`), never a relative path (a stale shell cwd once resolved
`../…` INSIDE the repo), never inside the repo checkout, never system tmp. Check
`git worktree list` first (reuse/repair strays), and verify it again after `add` before
anything else uses the path.

```bash
git worktree list
git worktree add -b <slice-branch> <worktree-path> <base>   # <worktree-path> ABSOLUTE
git worktree list   # verify the new entry is exactly <worktree-path>
herdr workspace list
```

Resolve the project/epic workspace from `herdr workspace list`. Reuse an exact existing
workspace only when it represents the same project/epic and its durable workspace entry
matches the returned ID. Otherwise create one with the repo-root cwd and immediately record
`workspace_managed_by_root=true` at workspace level. The workspace is project/epic-scoped
and outlives any one slice, while a slice's worktree is removed at that slice's cleanup —
so the workspace's default cwd must stay durable, not bound to the first slice's worktree:

```bash
herdr workspace create --label "<workspace-label>" --cwd <repo-root> --no-focus
```

A new workspace already owns an initial tab and root pane. Read the create response, then
`herdr tab list --workspace <workspace-id>` and `herdr pane list --workspace
<workspace-id>`; rename and use that initial tab/pane for the first slice instead of
creating a redundant shell, then direct that pane into the first slice's worktree
explicitly (the workspace cwd above is repo-root, not the worktree):

```bash
herdr tab rename <returned-initial-tab-id> "dan:<slice-key>"
herdr pane rename <returned-root-pane-id> "dan:<slice-key>"
herdr pane send-text <returned-root-pane-id> "cd <worktree-path>"
herdr pane send-keys <returned-root-pane-id> Enter
```

When the exact project/epic workspace already exists, never repurpose one of its existing
tabs (it may be owner-owned or another active slice). Create exactly one additional tab for
the new slice and read its returned pane ID:

```bash
herdr tab create --workspace <workspace-id> --label "dan:<slice-key>" \
  --cwd <worktree-path> --no-focus
```

**Mandatory cwd gate before launch:** `--cwd` on tab/workspace create is not guaranteed
to stick, and `claude --agent <name>` resolves the agent definition FROM the cwd
(launched from `$HOME` it errors "agent not found" — or runs an unintended default).
Verify the pane's `foreground_cwd` equals `<worktree-path>` via
`herdr pane get <pane-id>`; a mismatch is STOP (fix the cwd, e.g.
`herdr pane run <pane-id> "cd <worktree-path>"`, and re-verify) — never launch or send a
brief into an unverified pane.

Before launch, print:

```text
role=dan-implementor
runtime=<claude|codex>
topology=herdr
executable=<exact launcher command>
worktree=<absolute path>
branch=<slice branch>
workspace=<returned workspace id>
workspace_managed_by_root=<true|false inherited from durable workspace record>
tab=<returned tab id>
pane=<root pane id>
```

Launch in the tab's existing root pane:

```bash
herdr agent start "dan:<slice-key>" --kind claude --pane <pane-id> --timeout 60000 \
  -- --dangerously-skip-permissions --agent dan-implementor --model sonnet

herdr agent start "dan:<slice-key>" --kind codex --pane <pane-id> --timeout 60000 \
  -- --profile dan-implementor --yolo
```

Herdr 0.7.5 live smoke verified Codex `agent start` preserves the single-pane topology,
PATH/CODEX_HOME, and exact argv. If `agent start` fails readiness, inspect with
`herdr agent read`; the fail-closed fallback is:

```bash
herdr pane run <pane-id> "<exact launcher command>"
```

Never launch into the owner's active tab and never substitute a hidden subagent.

## Brief, watch, and steer

Submit the complete brief:

```bash
herdr agent prompt <pane-id> "<brief>" --wait --until working --timeout 30000
```

If it returns `agent_prompt_stalled` or the TUI is blocked by a modal, inspect first:

```bash
herdr agent read <pane-id> --source recent-unwrapped --lines 80
```

After resolving any auth/permission modal, use the low-level submission fallback
(last resort — split `send-text` + `send-keys` can drop input; prefer `agent prompt`,
and for shell commands always `pane run`):

```bash
herdr pane send-text <pane-id> "<brief>"
herdr pane send-keys <pane-id> Enter
```

If a documented `herdr` subcommand appears to be missing, check `herdr --version`
against the required 0.7.5 before diagnosing the app: an outdated local CLI has
already burned an hour of misdirected debugging in a deployed project.

Wait for any settled state with OR semantics:

```bash
herdr agent wait <pane-id> \
  --until done --until blocked --until idle --timeout <milliseconds>
```

Read progress/result:

```bash
herdr agent read <pane-id> --source recent-unwrapped --lines <N>
```

Steering uses the same `agent prompt` first, inspect-on-stall, then low-level fallback.
Status is a bell, never the verdict; verify branch movement, diff, tests, final SHA, and
reported artifact directly.

## Long slice context

Keep one slice in its assigned Dan session. When the conversation grows long, create a
durable checkpoint before `/compact`: current branch and SHA, clean or intentional WIP
state, completed acceptance criteria, exact validation results, blockers, and next action
in the configured issue/`STATUS.md`/handoff artifact. Then `/compact` and re-ground from
that artifact plus `git log`/the current diff. Runtime auto-compaction has the same
re-grounding requirement.

Do not use `/clear` mid-slice: it starts a fresh chat and discards the working thread. Do
not use it to cross slice boundaries either; a new slice gets a fresh Dan tab/session and
worktree. `/clear` is not cwd, branch, worktree, process, or lifecycle cleanup.

## Review and cleanup

Dan pushes and returns the artifact. The root leader (Thomas on Claude Code) reads the real
diff, dispatches the independent reviewer, runs the configured final gate, and alone decides
merge. A settled Herdr status does not authorize cleanup. The root leader first captures the
final transcript/artifact and verifies the merge or an explicit owner-approved abandonment.
Inspect the exact workspace first. Herdr 0.7.5 refuses to close the last tab in a workspace,
so cleanup must resolve the topology instead of blindly calling `tab close`:

```bash
herdr tab list --workspace <returned-workspace-id>
herdr pane list --workspace <returned-workspace-id>
```

- If another tab remains, close the exact Dan tab:
  `herdr tab close <returned-tab-id>`.
- If Dan is the last tab and the inherited durable
  `workspace_managed_by_root=true`, and no owner resource or active slice remains, close
  the exact workspace instead:
  `herdr workspace close <returned-workspace-id>`.
- If Dan is the last tab and workspace ownership is false, missing, or ambiguous, STOP: do
  not close an owner-owned workspace or pretend cleanup succeeded. Record the survivor and
  ask whether to close the workspace or retain it. Never create a dummy shell merely to
  hide an orphan.

Re-list the workspace (or all workspaces when it was closed) and verify the Dan tab/pane is
absent before removing the checkout.

After verified merge:

```bash
git worktree remove <worktree-path>
git branch -d <slice-branch>
git worktree prune
```

Use `-D` only for an explicitly owner-approved abandonment. Never close a workspace, tab,
or pane the root leader did not create. Cleanup is complete only when the Herdr Dan
tab/pane and Git worktree/branch are both retired, or an exact retained-state reason is
recorded for each survivor.
