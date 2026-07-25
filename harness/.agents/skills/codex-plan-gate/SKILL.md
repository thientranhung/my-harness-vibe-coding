---
name: codex-plan-gate
description: Independent Codex plan review using a fresh read-only subagent before a non-trivial plan is sent to implementation.
---

# Codex Plan Gate

1. Finish the plan and make its scope, acceptance criteria, dependencies, validation, and
   safety floors explicit.
2. Spawn `plan-challenger` with the plan path, owner intent, relevant system-doc paths,
   and safety floors. It challenges assumptions, missing cases, unnecessary complexity,
   hidden coupling, rollback, and whether the plan serves the stated intent.
3. Run one pass at the end of planning. Resolve each finding as fixed or
   `wontfix` with a reason; do not turn the gate into an iteration loop.
4. Record the date, verdict, reviewed plan path, and finding resolutions under
   `## Plan gate` in the plan artifact.
5. Dispatch implementation only after blocking findings are resolved.
