---
name: codex-review-with-rin
description: Codex-primary workflow for an independent, read-only review by the rin-pr-reviewer custom subagent against explicit Git refs.
---

# Review with Rin in Codex

1. Resolve and record the exact base ref and candidate head SHA.
2. Spawn `rin-pr-reviewer` with: base and branch/head refs; spec path and acceptance
   criteria; one paragraph of owner intent; required validation evidence; and UI evidence
   when applicable.
3. Rin is read-only. It reviews the explicit net diff and returns findings plus the exact
   SHA reviewed. A verdict for an older SHA cannot authorize a merge.
4. Send valid findings back to `dan-implementor` or fix them in the owning implementation
   thread. After changes, request a fresh Rin review of the new SHA.
5. The primary agent verifies the final artifact and runs the repository's required tests.
   Merge only when the final SHA is clean and all required evidence is present.
