---
name: distilled-team
description: Thomas-only Claude Code workflow for selecting BMAD department context from docs/governance/distilled and delegating it to a focused subagent or, when explicitly appropriate, an experimental agent team.
---

# Distilled Department Delegation for Claude Code

Use `docs/governance/distilled/` as selective context, never as a folder to preload.
Thomas remains the lead and owns routing, synthesis, validation, and final decisions.

## 1. Select the department context

Read `docs/governance/distilled/roster.md`. Choose one role and one primary capability;
add at most one supporting capability. A worker reads only its role entry and those exact
files (1–3 distilled files total).

Route by ownership: Mary for analysis/research; John and Sally for product/UX; Winston
for architecture/database/spec; Amelia for implementation; Murat for testing; Paige for
documentation; Builder for agent/workflow/module design.

## 2. Choose Claude Code's execution primitive

Use the main session for short work that depends heavily on the current conversation.

Use a **subagent** for a bounded specialist task whose result can return to Thomas as a
compact handoff. Dispatch through the Agent tool using an existing project agent when its
contract fits, otherwise a general-purpose subagent. The prompt must include:

- selected role and exact distilled capability paths;
- task boundary, inputs, owner intent, and expected artifact;
- read-only versus editing authority;
- explicit checkout/worktree and file ownership for writers.

Subagents have fresh context and cannot spawn more subagents. Thomas chains phases and
passes only the required handoff to the next specialist. Use `isolation: "worktree"` for
any subagent that may change Git-tracked files.

Use an **agent team** only when teammates must communicate or challenge one another
directly. Agent teams are experimental and must already be enabled with
`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`; never enable the setting silently. If it is not
enabled, ask the owner before changing settings or fall back to Thomas-coordinated
subagents.

When creating a team:

- obtain explicit owner approval and name each teammate predictably;
- use reusable `.claude/agents/*.md` types where they fit;
- repeat the exact distilled role/capability paths in each spawn prompt because a
  teammate does not apply the subagent definition's `skills:` preload;
- partition writable files so teammates never edit the same files;
- wait for required teammates, synthesize their messages, then shut the team down.

## 3. Handoff contract

Every specialist returns: role and capability used; evidence consulted; decisions or
findings; artifact paths; open questions; and the recommended next role. Thomas verifies
the artifact against repository truth before continuing.
