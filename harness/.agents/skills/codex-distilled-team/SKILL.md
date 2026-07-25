---
name: codex-distilled-team
description: Select BMAD department roles and capability context from docs/governance/distilled when Codex should spawn a specialist or a small agent team.
---

# Form a Codex Team from Distilled Roles

Treat `docs/governance/distilled/` as a context library, not as instructions to preload.

1. Read `docs/governance/distilled/roster.md` and select the smallest set of roles that
   covers the request. Use the four-phase routing in that file.
2. For each selected role, choose exactly one primary capability and at most one supporting
   capability from `docs/governance/distilled/capabilities/`. Load only the role entry plus
   those files; keep each spawned agent to 1–3 distilled files total.
3. Use one subagent when one department owns the outcome. Form a team only when independent
   perspectives or parallel deliverables materially help. Avoid multiple writable agents
   touching the same checkout.
4. Spawn a built-in `default`, `explorer`, or `worker` agent according to the work, or use a
   project custom agent when its fixed role matches. The dispatch prompt must name the BMAD
   role, exact capability paths, task boundary, inputs, expected artifact, and whether the
   agent is advisory/read-only or may edit.
5. Ask every specialist to return a compact handoff artifact for the next role. The primary
   agent integrates results, resolves conflicts against repository truth, and remains
   accountable for final validation.

Common routing:

- Mary: discovery and research.
- John + Sally: product requirements and UX.
- Winston: architecture, database, and specification.
- Amelia: implementation; Murat: test strategy and quality evidence.
- Paige: documentation; Builder: creating agent, workflow, or module definitions.
- `party-mode.md`: genuine multi-perspective discussion, not routine delegation.
