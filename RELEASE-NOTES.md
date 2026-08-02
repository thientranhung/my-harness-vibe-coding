# Astraler Harness 0.9.1

## Release intent

Make the owner's two operating pillars explicit and enforceable, prompted by the parity
gap the owner found in the first 0.9.0 deployment. Pillar 1: **the harness runs on either
runtime** — Claude Code or Codex — including graceful **single-provider mode** when the
other vendor is absent; Thomas reads `.agents/orchestrator.md` as the single dispatch and
operations switchboard. Pillar 2: **cost efficiency** — the right model at the right
role, tuned in one file. 0.9.0 left three gaps: no Codex root (Thomas) profile, no
documented map explaining which Claude↔Codex asymmetries are intentional, and a machine
doctor that hard-failed without Codex.

## Behavioral changes

- **Codex Thomas root profile:** new tracked template
  `.codex/profiles/thomas-leader.config.toml`; a Codex root launches
  `codex --profile thomas-leader` and carries the same leader contract Claude roots get
  from `thomas-leader.md` (one leader, two adapters; `role-thomas.md` and
  `AGENTS.harness.md` state the pairing on their own sides).
- **orchestrator.md becomes the full switchboard:** the active-assignment table is joined
  by a complete **Fallback provider** table (every role has a row on the other vendor:
  thomas gpt-5.6-sol/high, dan-senior gpt-5.6-sol/medium, james-dev
  claude-sonnet-4-6/max, rin-reviewer gpt-5.6-sol/xhigh). When a role's assigned runtime
  is unavailable, Thomas resolves it from the fallback row and reports the degradation —
  per-session, never silent, never written back. Dispatch resolution order: active row →
  fallback row + degradation report.
- **Machine doctor degrades instead of failing:** with claude present and codex absent
  (or the mirror), `check-requirements.sh` reports the Codex-side (or Claude-side)
  surfaces as `[WARN] single-provider mode` and exits 0; only "no runtime CLI at all"
  remains fatal. The profile check now covers thomas-leader + dan-senior + james-dev.
- **Runtime parity map:** README (full table) and `AGENTS.harness.md` (compact form) now
  map every role/capability → Claude surface ↔ Codex surface ↔ shared truth, naming the
  intentional one-sided entries (cross-vendor arm, headless exception). Rule: **parity is
  measured at role outcomes, not file lists; any asymmetry not in the map is a defect.**
  Adaptation validates installed projects against the map.

## Migration guidance

- Adaptation re-merges `orchestrator.md` (adds the fallback table — preserve owner-tuned
  active rows), `check-requirements.sh`, README, `AGENTS.harness.md`, `role-thomas.md`,
  the dispatch-slice resolution order, and the ADAPT validation floors.
- The new `thomas-leader` Codex profile follows the same explicit-provisioning floor:
  report missing/drift, provision only with owner confirmation.
- No role contracts, slice lifecycle, gate rules, or model assignments change; 0.9.0
  active rows keep working untouched.

## Validation floors

- With one vendor CLI masked, `check-requirements.sh` exits 0 in single-provider mode
  and names the degradation; with both absent it fails.
- A dispatch whose role runtime is unavailable resolves from the fallback row and the
  session reports which roles re-routed and why; nothing is written back to
  orchestrator.md.
- A Codex root under `codex --profile thomas-leader` behaves as Thomas (align → plan →
  Rin gates → dispatch-slice → verify by artifact → merge + cleanup, Vietnamese
  conclusion-first reporting).
- Installed projects check clean against the runtime parity map; unexplained asymmetries
  are reported as defects.
- Staging modifies no path outside `.astraler/`; releases remain immutable; all 0.9.0
  floors (slice lifecycle, Rin gates, worktree isolation, security) unchanged.
