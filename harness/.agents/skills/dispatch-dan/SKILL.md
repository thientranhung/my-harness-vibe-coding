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
- workspace label, slice branch, base, worktree path, spec/issue path, owner intent,
  acceptance criteria, validation commands, and expected artifact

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

## Worktree and named tab

```bash
git worktree add -b <slice-branch> <worktree-path> <base>
herdr workspace list
herdr workspace create --label "<workspace-label>" --cwd <repo-root> --no-focus
herdr tab create --workspace <workspace-id> --label dan-implementor \
  --cwd <worktree-path> --no-focus
```

Before launch, print:

```text
role=dan-implementor
runtime=<claude|codex>
topology=herdr
executable=<exact launcher command>
worktree=<absolute path>
branch=<slice branch>
pane=<root pane id>
```

Launch in the tab's existing root pane:

```bash
herdr agent start dan-implementor --kind claude --pane <pane-id> --timeout 60000 \
  -- --dangerously-skip-permissions --agent dan-implementor --model sonnet

herdr agent start dan-implementor --kind codex --pane <pane-id> --timeout 60000 \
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

After resolving any auth/permission modal, use the low-level submission fallback:

```bash
herdr pane send-text <pane-id> "<brief>"
herdr pane send-keys <pane-id> Enter
```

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

## Review and cleanup

Dan pushes and returns the artifact. Thomas reads the real diff, dispatches the independent
reviewer, runs the configured final gate, and alone decides merge. After verified merge:

```bash
git worktree remove <worktree-path>
git branch -d <slice-branch>
git worktree prune
```

Use `-D` only for an explicitly owner-approved abandonment.
