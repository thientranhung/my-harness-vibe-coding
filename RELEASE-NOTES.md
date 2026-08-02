# Astraler Harness 0.11.1

## Release intent

The first two-way-sync port-back release. A deployed project hit a real incident —
Rin's Active row was tuned to a codex model, and Rin went **undispatchable**: on a
Claude root Rin's only dispatch path is the Agent tool, whose `model` parameter accepts
Claude models only. The row was syntactically valid and semantically dead; the project's
end-of-phase Codex gate caught it. The project wrote the laws locally; this release
carries them into the package (FW-030) so no other deployment repeats it.

## Behavioral changes

- **FW-030 appended to the ledger** (incident from the origin project) with two laws:
  1. **Dispatch-path law:** a role's row is executable only through that role's real
     dispatch path on the current root. Rin's Runtime must MATCH the root runtime
     (Claude root → claude row via Agent tool; Codex root →
     `.codex/agents/rin-reviewer.toml`; opencode root →
     `.opencode/agents/rin-reviewer.md`). Rin's cross-vendor coverage is its gate arm,
     never the Runtime cell. Moving a role to another runtime is a role-contract change,
     not a row tune.
  2. **Table-resolution law:** dispatch always uses the Active row; Fallback is
     consulted only on degradation or an explicit `runtime=` override. A row naming a
     runtime with no dispatch path — or a fallback duplicating the active runtime —
     means that role has NO fallback: STOP and ask the owner, never invent a model ID.
- **Laws bound at work-time:** dispatch-slice gains a "Row resolution" section with the
  per-role dispatch-path table; review-with-rin refuses a rin row that mismatches the
  root (FW-030 report, no silent substitution); the orchestrator template header carries
  one sentence. Always-on budgeted rules untouched (AXIS 4 stays green).
- **Rin default effort is now `medium`** (owner decision — no xhigh): orchestrator rows
  (Active claude/opus/medium, Fallback codex/gpt-5.6-sol/medium) and
  `.codex/agents/rin-reviewer.toml`.
- **ADAPT port-back ritual formalized:** every upgrade receipt MUST contain a
  `## PORT-BACK candidates` section (possibly empty) naming live project files found
  semantically ahead of the candidate, and the final report tells the owner to carry
  them to the package repo.
- **Conformance gate — upgrades are provably thorough:** after apply, every
  harness-owned file is diffed against its candidate template; every difference must be
  explained in the receipt (carried local addition / PORT-BACK candidate /
  owner-approved deviation) — an unexplained difference FAILS the upgrade instead of
  being declared APPLIED. orchestrator.md row VALUES stay owner-owned and exempt; its
  STRUCTURE is not: on upgrade the project file is rewritten to the slim template shape
  with tuned values carried over, and local notes whose law now has an upstream owner
  are removed (recorded in the receipt).

## Migration guidance

- Adaptation merges the new laws into project copies while preserving owner-tuned row
  values (structure/laws in, values untouched). Projects that already wrote these laws
  locally (the origin project) converge — adaptation reports, not duplicates.
- Machine-local codex rin agent effort follows the tracked file on next sync; no
  machine-local profile exists for Rin (that absence is the point of FW-030).

## Validation floors

- A rin-reviewer row whose Runtime mismatches the current root is refused at dispatch
  with an FW-030 report — never silently substituted.
- Every upgrade receipt contains `## PORT-BACK candidates`.
- AXIS 4 word budgets remain green; FW sets of edited files only gain FW-030, lose
  nothing.
- All 0.11.0 floors unchanged.
