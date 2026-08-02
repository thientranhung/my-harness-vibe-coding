# Orchestrator — role → runtime / model / effort

Owner-editable switchboard: every launch derives from these rows (mechanics and
validation: `.agents/skills/dispatch-slice/`). Edits apply from the next dispatch.
Runtime is one of `claude | codex | opencode`, chosen per role — mixing runtimes in one
slice is fine. Model is that runtime's model ID (opencode: full `provider/model` from
`opencode providers list`). Effort: claude `low…max` · codex `none…ultra` (mirrored in
the machine profile) · opencode = `--variant` value; blank = runtime default. A row must
name a runtime its role can actually dispatch through on the current root (Rin: match
the root runtime — FW-030); the Active row always wins — Fallback only on degradation or
an explicit override.

## Active

| Role | Runtime | Model | Effort |
| :--- | :--- | :--- | :--- |
| thomas | claude | opus | |
| dan-senior | claude | opus | medium |
| james-dev | codex | gpt-5.6-luna | max |
| rin-reviewer | claude | opus | medium |

## Fallback — used per-session when a role's runtime is unavailable; reported, never saved here

| Role | Runtime | Model | Effort |
| :--- | :--- | :--- | :--- |
| thomas | codex | gpt-5.6-sol | high |
| dan-senior | codex | gpt-5.6-sol | medium |
| james-dev | claude | claude-sonnet-4-6 | max |
| rin-reviewer | codex | gpt-5.6-sol | medium |

opencode row example (swap into either table to use it):
`| james-dev | opencode | opencode-go/gpt-5.6-luna | max |`
