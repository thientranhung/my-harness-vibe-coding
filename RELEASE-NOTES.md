# Astraler Harness 0.8.1

## Release intent

Two corrections to the 0.8.0 Dan lifecycle release (FW-029): a workspace-cwd binding bug
found in review, and a Claude wrapper that drifted from 0.8.0's terminology and Codex
parity.

## Behavioral changes

- **Workspace cwd stays at repo-root, not the first slice's worktree.** `dispatch-dan`
  now creates a new project/epic workspace with `--cwd <repo-root>`. The workspace
  outlives any one slice, but a slice's worktree is removed at that slice's cleanup — so
  binding the durable workspace cwd to the first slice's (temporary) worktree left it
  pointing at a removed directory once that slice merged. The first slice's initial
  tab/pane is now renamed `dan:<slice-key>` and then explicitly directed into its
  worktree (`pane send-text "cd <worktree-path>"` + `send-keys Enter`) before Dan
  launches. The FW-028 cwd verification floor (confirm `git rev-parse --show-toplevel`
  matches the worktree) is unchanged and still backstops this. Later-slice tab creation
  (`herdr tab create --cwd <worktree-path>`) was already correct and is unchanged.
- **Claude Dan wrapper reaches parity with the Codex profile.** `.claude/agents/dan-implementor.md`
  now refers to the slice-labelled `dan:<slice-key>` tab (not "the visible Dan tab"),
  says "the root leader owns those steps" (matching the 0.8.0 root-leader phrasing used
  elsewhere), and carries the same context-boundary instruction the Codex profile already
  had: checkpoint durable state before manual compaction and re-ground after manual or
  automatic compaction; never use `/clear` to cross slice boundaries — a new slice
  requires a fresh dispatched session/tab/worktree.

## Migration guidance

- Installed projects: adaptation re-merges the `dispatch-dan` skill and the Claude Dan
  wrapper (`.claude/agents/dan-implementor.md`). Everything else from 0.8.0 is unchanged.
- No Codex profile change in this release; the 0.8.0 `dan-implementor.config.toml`
  already had the context-boundary instruction.

## Validation floors

- A newly created project/epic workspace's cwd survives the first slice's worktree
  cleanup (repo-root, not a removed path); the first slice's tab still lands in its
  worktree before Dan launches, verified by the existing FW-028 gate.
- The Claude and Codex Dan wrappers carry the same context-boundary (checkpoint/re-ground,
  no `/clear` across slices) and root-leader-owns-cleanup instructions.
