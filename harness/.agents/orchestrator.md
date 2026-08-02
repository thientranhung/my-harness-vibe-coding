# Orchestrator Model — role → runtime / model / effort

The single owner of which runtime, model, and effort each role runs on — the switchboard
Thomas reads at session start. **Owner-editable:** the table exists to put the right model
at the right role — tune rows (cost vs performance), never role contracts. Edits take
effect at the **next dispatch** — a running slice is never retro-changed. Dispatch
(`.agents/skills/dispatch-slice/`) derives every launch command from these rows; role
contracts never hardcode models. Adding a provider (e.g. an opencode adapter) = new rows
here plus a launcher mapping in the dispatch skill — role contracts do not change. A
project may tune this file post-adaptation.

## Active assignment

| Role | Runtime | Model | Effort |
| :--- | :--- | :--- | :--- |
| thomas | claude | opus | |
| dan-senior | claude | opus | medium |
| james-dev | codex | gpt-5.6-luna | max |
| rin-reviewer | claude | opus | xhigh |

## Fallback provider (single-provider mode)

Every role has a row on another provider, so one provider alone can carry the whole
team:

| Role | Runtime | Model | Effort |
| :--- | :--- | :--- | :--- |
| thomas | codex | gpt-5.6-sol | high |
| dan-senior | codex | gpt-5.6-sol | medium |
| james-dev | claude | claude-sonnet-4-6 | max |
| rin-reviewer | codex | gpt-5.6-sol | xhigh |

**Single-provider mode:** when a role's assigned runtime is unavailable (CLI missing,
auth failed, quota exhausted), Thomas resolves that role from its fallback row and
REPORTS the degradation to the owner — which roles were re-routed and why. With three
providers, a fallback may name ANY other available provider. Rin's gate side is already
covered by its cross-vendor arm rule (failover to the other vendor's lens + record which
vendor ran). Degradation is per-session; it is never written back to this file.

## opencode slots (available)

`opencode` is a legal Runtime value. Fill Model with the full `provider/model` ID exactly
as shown by `opencode providers list`; swap a row into Active assignment to use it:

| Role | Runtime | Model | Effort |
| :--- | :--- | :--- | :--- |
| thomas | opencode | `<provider/model>` | high |
| dan-senior | opencode | `<provider/model>` | medium |
| james-dev | opencode | opencode-go/gpt-5.6-luna | max |
| rin-reviewer | opencode | `<provider/model>` | high |

Notes:

- **Runtime is per-role.** Mixing runtimes inside one slice is supported (e.g. Dan on
  Claude + James on Codex) — each pane has its own launcher.
- **Effort mapping:** Claude runtime → the `--effort` launch flag
  (`low|medium|high|xhigh|max`, Claude Code 2.1.220+); Codex runtime →
  `model_reasoning_effort` in the machine profile TOML
  (`none|minimal|low|medium|high|xhigh|max|ultra`); opencode runtime → the `--variant`
  launch flag (provider-specific values, e.g. `high`, `max`, `minimal`; binary-verified
  on opencode 1.18.11 — opencode does not use `--effort`). Blank effort = runtime
  default.
- **thomas row:** on a Claude root the owner launches the session themselves and the row
  records the intended root model; on a Codex root launch
  `codex --profile thomas-leader` (tracked template
  `.codex/profiles/thomas-leader.config.toml`, mirroring the thomas codex fallback row).
- **rin-reviewer row is applied by Thomas at dispatch** (the subagent `model` parameter; effort
  where the runtime supports it) — Rin does not read this file.
- **A Codex role requires its machine profile to match** these values
  (`${CODEX_HOME:-$HOME/.codex}/<role>.config.toml` vs the tracked template): drift is
  reported and needs owner approval to overwrite, never silent.
- **opencode roles need no machine profile:** model/variant travel on the launch command
  and the role adapters are project-tracked `.opencode/agents/<role>.md` files staged by
  install.
