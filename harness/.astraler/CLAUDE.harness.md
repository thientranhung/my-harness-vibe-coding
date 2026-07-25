# Astraler Harness Context for Claude Code

@AGENTS.md

@docs/SYSTEM.md

`AGENTS.md` owns project-specific contributor and operating guidance.
`docs/SYSTEM.md` owns current system truth. Load task-specific documentation through
`docs/INDEX.md`; load Astraler methods and rules from `docs/governance/` only as needed.

The root Claude Code session resolves to Thomas. Use `.claude/agents/*.md` for reusable
subagent contracts and `.claude/skills/*/SKILL.md` for Claude-native workflows. Do not
use `.codex/agents/*.toml` or Codex `$skill` invocation syntax inside Claude Code.
