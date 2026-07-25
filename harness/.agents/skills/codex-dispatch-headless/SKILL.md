---
name: codex-dispatch-headless
description: Explicit Codex-only exception for visibility=headless implementation. Use only when the owner or prompt explicitly requests headless; never use for a normal Dan dispatch.
---

# Codex Headless Implementor — Explicit Exception

Preconditions: the request explicitly says `visibility=headless`, the task is bounded, and
an isolated worktree already exists. If any condition is absent, stop and route to the
shared `dispatch-dan` skill, whose default is visible Herdr.

Spawn the `codex-headless-implementor` custom agent with the worktree, branch, base, spec,
acceptance criteria, owner intent, validation commands, and artifact contract. Print the
resolved exception before spawn:

```text
role=codex-headless-implementor
runtime=codex
topology=headless
worktree=<absolute-path>
branch=<branch>
```

The headless author cannot approve its own work. Thomas must still verify the artifact,
dispatch the independent reviewer, run the configured final gate, and own merge/cleanup.
