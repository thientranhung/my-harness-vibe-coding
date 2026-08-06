# Orchestrator — role → runtime / model / effort

Owner-editable switchboard: every launch derives from these rows (mechanics and
validation: `.agents/skills/dispatch-slice/`). Edits apply from the next dispatch.
Runtime is one of `claude | codex | opencode`, chosen per role — mixing runtimes in one
slice is fine. Model is that runtime's model ID (opencode: full `provider/model` from
`opencode providers list`). Effort: claude `low…max` · codex `none…ultra` (mirrored in
the machine profile) · **opencode MUST be blank** — opencode effort is unreachable in the
launcher form herdr can see, so a non-blank opencode Effort is a MISCONFIGURED row: STOP
and ask the owner, never dispatch it. Blank = runtime default. A row must
name a runtime its role can actually dispatch through on the current root (Rin: match
the root runtime — FW-030); the Active row always wins — Fallback only on degradation or
an explicit override.

**A role with NO Fallback row has no fallback, deliberately.** That is a legal, meaningful
state, not an omission to be filled in: when its Active runtime is unavailable the answer
is **STOP and ask the owner**, never substitute. Distinguish it from the other two
non-choices FW-030 names — a fallback naming a runtime with no dispatch path for that role,
and a fallback duplicating the active runtime — which are MISCONFIGURED rows to report.
**`rin-reviewer` is deliberately fallback-less** (owner 2026-08-06): the gate is a Herdr
pane on the root provider's runtime and no Codex or opencode adapter can host it, so a
substitute row would be a row that cannot gate. Codex's role is the cross-vendor ARM,
which Thomas fires after the loop converges. No Claude = no gate = STOP.

## Active

| Role | Runtime | Model | Effort |
| :--- | :--- | :--- | :--- |
| thomas | claude | opus | |
| dan-senior | claude | claude-sonnet-5 | medium |
| james-dev | codex | gpt-5.6-luna | high |
| rin-reviewer | claude | opus | medium |

## Fallback — used per-session when a role's runtime is unavailable; reported, never saved here

| Role | Runtime | Model | Effort |
| :--- | :--- | :--- | :--- |
| thomas | codex | gpt-5.6-sol | high |
| dan-senior | codex | gpt-5.6-sol | medium |
| james-dev | claude | claude-sonnet-4-6 | high |

**`rin-reviewer` has no row here on purpose — do not add one.** The gate cannot run on
Codex or opencode (see the header), so any fallback would name a runtime that cannot gate.
Claude unavailable → STOP and ask the owner.

Ready-to-swap row examples (paste into either table to use one — opencode Effort stays
blank by rule):
`| james-dev | opencode | opencode-go/gpt-5.6-luna | |`
`| james-dev | codex | gpt-5.6-luna | max |`
