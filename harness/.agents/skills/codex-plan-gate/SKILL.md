---
name: codex-plan-gate
description: Codex-runtime arm of Rin's adversarial plan gate — an independent read-only review by a fresh subagent before a non-trivial plan is sent to implementation.
---

# Codex Plan Gate (Rin's adversarial mode on the Codex runtime)

This is the Codex-runtime workflow for Rin's `mode=adversarial` milestone gate. The
gate's cross-vendor arm always calls the OTHER vendor: on a Codex root that is ONE
Claude pass at plan END — `claude -p "<intent-loaded focus + exact <base>...<head>
refs>" --model sonnet` from the repo root (headless print mode; commit the plan FIRST —
Claude resolves the diff itself from the refs named in the prompt). Claude
unavailable/out of quota → the native lens carries the gate. Record which vendor
actually ran in the gate outcome.

1. Finish the plan and make its scope, acceptance criteria, dependencies, validation, and
   safety floors explicit.
2. Spawn `plan-challenger` with the plan path, owner intent, relevant system-doc paths,
   and safety floors. It challenges assumptions, missing cases, unnecessary complexity,
   hidden coupling, rollback, and whether the plan serves the stated intent.
3. Run one pass at the end of planning. Resolve each finding as fixed or
   `wontfix` with a reason; do not turn the gate into an iteration loop.
4. Record the date, verdict, reviewed plan path, vendor that ran, and finding resolutions
   under `## Plan gate` in the plan artifact.
5. Dispatch implementation only after blocking findings are resolved.
