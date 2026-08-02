# Orchestrator Model — role → runtime / model / effort

The single owner of which runtime, model, and effort each role runs on. **Owner-editable:**
tune token cost vs performance here (e.g. move James between Codex and Claude, lower Dan's
effort) without touching any role contract. Thomas reads this file at session start; edits
take effect at the **next dispatch** — a running slice is never retro-changed. Dispatch
(`.agents/skills/dispatch-slice/`) derives every launch command from these rows; role
contracts never hardcode models. Adding a provider (e.g. an opencode adapter) = new rows
here plus a launcher mapping in the dispatch skill — role contracts do not change. A
project may tune this file post-adaptation.

| Role | Runtime | Model | Effort |
| :--- | :--- | :--- | :--- |
| thomas | claude | opus | |
| dan-senior | claude | opus | medium |
| james-dev | codex | gpt-5.6-luna | max |
| rin-reviewer | claude | opus | xhigh |

Alternative slot kept discoverable (swap the `james-dev` row to route James through
Claude Code):

| Role | Runtime | Model | Effort |
| :--- | :--- | :--- | :--- |
| james-dev | claude | claude-sonnet-4-6 | max |

Notes:

- **Runtime is per-role.** Mixing runtimes inside one slice is supported (e.g. Dan on
  Claude + James on Codex) — each pane has its own launcher.
- **Effort mapping:** Claude runtime → the `--effort` launch flag
  (`low|medium|high|xhigh|max`, Claude Code 2.1.220+); Codex runtime →
  `model_reasoning_effort` in the machine profile TOML
  (`none|minimal|low|medium|high|xhigh|max|ultra`). Blank effort = runtime default.
- **thomas row is informative:** the owner launches the root session themselves; the row
  records the intended root model.
- **rin-reviewer row is applied by Thomas at dispatch** (the subagent `model` parameter; effort
  where the runtime supports it) — Rin does not read this file.
- **A Codex role requires its machine profile to match** these values
  (`${CODEX_HOME:-$HOME/.codex}/<role>.config.toml` vs the tracked template): drift is
  reported and needs owner approval to overwrite, never silent.
