---
name: codex-gate
description: Thomas-only recipe for the two end-of-phase Codex passes — the adversarial plan gate at plan END and the cross-vendor review at review END. Covers the exact runtime invocation, argv/quoting gotchas, intent-loaded focus text, and where to record the outcome. Codex NEVER runs inside an iteration loop (owner 2026-07-16).
---

# Codex gate (end-of-phase only — at most 2× per slice)

Policy owner: `docs/governance/rules.md` §3. This skill is the HOW.

## The two legal gate points — and nowhere else
1. **Plan END** — ONE adversarial pass on the finalized, COMMITTED plan. Resolve findings once
   (fix or wontfix-with-reason) under a `## Plan gate` heading in the plan file → build.
   No re-gate loop.
2. **Review END** — ONE review pass on the final SHA after Rin converges → fix → merge.
   Re-gate only for a structural fix (judgment, not a loop).
Doc-only governance diff: ONE review pass + owner accept (no Rin, no /code-review).

## Invocation (plugin runtime — raw `codex exec` is fallback-only, it has hung)
```bash
node "$CLAUDE_PLUGIN_ROOT/scripts/codex-companion.mjs" adversarial-review --wait --base <ref> <focus words>
node "$CLAUDE_PLUGIN_ROOT/scripts/codex-companion.mjs" review --wait --base <ref>
```
Plugin root: `~/.claude/plugins/cache/openai-codex/codex/<version>`. Run in background; the
completion notification is your bell.

Gotchas (each has burned us):
- Flags and focus are **separate argv tokens** — never one quoted blob.
- **No apostrophes AND no semicolons** in focus text (zsh: `unmatched '` / command split);
  no literal `--flag` inside focus (the parser consumes it).
- **Focus text goes to `adversarial-review` only** — plain `review` mode takes no focus
  (verified 2026-07-17 at the inception port); pack intent into the adversarial pass.
- Commit the plan/branch FIRST and scope with `--base <ref>` — focus text is advisory
  (prompt steering), NOT a scope filter.

## Focus text carries the OWNER INTENT (the gate is only as good as this)
An intent-blind pass finds internal inconsistencies; an intent-loaded pass finds betrayals of
what the owner actually wants (proven 2026-07-16, incident from the origin project: a
prod-database-wipe critical only surfaced with intent packed in). Structure the focus as: (1) the owner goals in plain words, (2) the
safety floors / must-not-break list, (3) the instruction "attack the diff AGAINST THIS INTENT".

## Record the outcome
Plan gate → `## Plan gate` section in the plan file (date, verdict, per-finding resolution).
Review gate → the merge decision trail (PR/commit message). Findings fold ONCE; escalate to
the owner only a genuine fork.
