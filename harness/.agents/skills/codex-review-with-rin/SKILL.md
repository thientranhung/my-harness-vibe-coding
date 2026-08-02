---
name: codex-review-with-rin
description: Codex-primary workflow for Rin's independent code-review milestone gate — a read-only review by the rin-reviewer custom subagent against explicit Git refs.
---

# Review with Rin in Codex (mode=code-review)

Rin is the sole independent gate and fires at milestones only; Dan's in-loop senior
review of James's work is formative and never substitutes. On a Codex root this native
review IS the cross-vendor arm (Claude is the other vendor); record which vendor ran.

1. Resolve and record the exact base ref and candidate head SHA.
2. Spawn `rin-reviewer` with: base and branch/head refs; spec path and acceptance
   criteria; one paragraph of owner intent; required validation evidence; and UI evidence
   when applicable.
3. Rin is read-only. It reviews the explicit net diff and returns findings plus the exact
   SHA reviewed. A verdict for an older SHA cannot authorize a merge.
4. Send valid findings back to Dan (`dan-senior`), who directs James (`james-dev`) to fix
   in the slice worktree. After changes, request a fresh Rin review of the new SHA.
5. The primary agent verifies the final artifact and runs the repository's required tests.
   Merge only when the final SHA is clean and all required evidence is present.
