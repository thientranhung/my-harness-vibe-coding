# Astraler Harness 0.10.0

## Release intent

Add **opencode** as the third supported provider — the first real proof of the 0.9
orchestrator/adapter architecture: a new provider is orchestrator rows + a launcher
mapping + thin project-tracked adapters, with **zero role-contract changes**. This
directly serves the owner's two pillars (run on any provider, degrade gracefully to
fewer; right model at the right role for cost).

## Behavioral changes

- **opencode role adapters:** new project-tracked
  `.opencode/agents/{thomas-leader,dan-senior,james-dev,rin-reviewer}.md` (docs-canonical
  plural directory, verified against opencode 1.18.11 which reads both `agent/` and
  `agents/`). Thin wrappers over the same runtime-neutral contracts; `mode: primary`;
  Rin additionally carries `permission: edit: deny`. Staged by install — **no
  machine-local provisioning** (intentional asymmetry vs Codex profiles, recorded in the
  parity map).
- **Launchers:** `opencode run -i --auto -m <provider/model> --variant <effort>
  --agent <role>`, started in panes via `herdr agent start --kind opencode` (a supported
  herdr 0.7.5 kind). `--agent` and `--variant` are binary-verified on opencode 1.18.11;
  `--variant` is opencode's reasoning-effort control (provider-specific values, e.g.
  high, max, minimal) — opencode does not use `--effort`.
- **orchestrator.md:** `opencode` is a legal Runtime value; a new "opencode slots
  (available)" table covers all four roles (james-dev concrete:
  `opencode-go/gpt-5.6-luna` / max; the other rows are `<provider/model>` placeholders
  the owner fills from `opencode providers list` — models must be full `provider/model`
  IDs). Single-provider mode generalizes: with three providers a fallback may name any
  other available provider.
- **Always-on route confirmed by docs:** opencode reads project `AGENTS.md` natively
  (`CLAUDE.md` fallback), so the existing `AGENTS.md` → `.astraler/AGENTS.harness.md`
  route serves opencode unchanged.
- **check-requirements.sh:** opencode is an optional third provider — `[OK]` when
  present, an optional-section note when absent; it never gates the required flow. The
  claude/codex single-provider degradation logic is unchanged.
- **Parity map** (README + AGENTS.harness.md) gains the opencode column; intentional
  one-sided entries: no cross-vendor arm (Rin's own lens carries the gate, recorded), no
  headless, auxiliary scout/advisor/QA agents not ported.

## Migration guidance

- Adaptation stages `.opencode/agents/` into the project; no machine provisioning and no
  new owner confirmations are required for opencode.
- The owner fills the opencode slot rows (full `provider/model` IDs from
  `opencode providers list`) and swaps a row into Active assignment to route a role
  through opencode; `opencode providers login` manages credentials.
- Everything from 0.9.x (slice team, Rin gates, switchboard, single-provider mode,
  Codex profiles) is unchanged.

## Validation floors

- The four `.opencode/agents/` adapters appear in `opencode agent list` from the project
  root; an opencode row derives a valid launcher; the mandatory cwd gate applies
  (opencode resolves project agents from the cwd).
- A dispatch with an opencode-assigned role produces the same slice topology, one-writer
  rule, artifact contract, and cleanup as the other runtimes. **Pending:** the first live
  opencode dispatch smoke (herdr `--kind opencode` readiness + `--variant` acceptance
  end-to-end).
- Absent opencode CLI changes nothing: check-requirements still passes and claude/codex
  behavior is untouched.
- Staging modifies no path outside `.astraler/`; releases remain immutable.
