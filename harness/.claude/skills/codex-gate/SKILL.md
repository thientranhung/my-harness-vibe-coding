---
name: codex-gate
description: Invocation mechanics for the cross-vendor arm inside Rin's milestone gates — the adversarial pass at plan END and the review pass at review END. Covers the exact runtime invocation, argv/quoting gotchas, intent-loaded focus text, and where to record the outcome. THOMAS fires the arm — never Rin, who is dispatched per round — and only AFTER a gate loop converges; the arm NEVER runs inside an iteration loop (owner 2026-07-16) and is no longer a standalone gate layer: Rin owns the gate, this skill owns only the HOW.
---

# Codex invocation (the cross-vendor arm of Rin's gates — two points, ≤2 passes each)

Policy owner: `docs/governance/rules.md` §3 (Rin's milestone gates). This skill is only
the HOW of invoking the Codex runtime; it is not an independent gate layer. On a Claude
root, the gate's cross-vendor arm IS this Codex invocation. **THOMAS runs it — never Rin**,
who is dispatched fresh per round and would fire it inside the loop; Thomas also records
which vendor ran, in the report he persists. Codex unavailable/out of quota →
the arm DID NOT RUN (see Failover below); the native Claude lens is advisory and never
completes it. The
symmetric arm (Codex root → a `claude -p` pass, same ≤2-per-point cap) lives in the
runtime-neutral
`.agents/skills/codex-plan-gate` + `codex-review-with-rin`.

## The two legal invocation points — and nowhere else
Rin's OWN gate loops at both points; the arm opens only AFTER that loop converges, and at
each point runs at most TWICE — the second pass ONLY when the first produced BLOCKING
findings, and it re-reviews the **FULL artifact**, not merely those findings, since a fix
can introduce defects of its own (owner 2026-08-05).

1. **Plan END** — adversarial pass on the finalized, COMMITTED plan, inside Rin's
   `mode=adversarial` gate, once that gate has run to findings-exhausted. Record each
   round under a `## Plan gate` heading in the plan file (fix or wontfix-with-reason)
   → build.
2. **Review END** — review pass on the final SHA, inside Rin's `mode=code-review`
   gate after the slice converges → fix → merge.
Doc-only governance diff: ONE review pass + owner accept (no full Rin gate, no /code-review).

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

## Focus text carries the OWNER INTENT (the pass is only as good as this)
An intent-blind pass finds internal inconsistencies; an intent-loaded pass finds betrayals of
what the owner actually wants (proven 2026-07-16, incident from the origin project: a
prod-database-wipe critical only surfaced with intent packed in). Structure the focus as: (1) the owner goals in plain words, (2) the
safety floors / must-not-break list, (3) the instruction "attack the diff AGAINST THIS INTENT".

## Failover and recording
Codex unavailable or out of quota → **the cross-vendor arm DID NOT RUN**. Rin's own
fresh-context lens is advisory and never completes the arm: the report records
`cross-vendor arm: NOT RUN — <reason>` and only the OWNER may accept closing the
milestone without it. Single-provider mode is legal; a same-vendor lens silently counted
as the arm is not. Never fake a vendor verdict.

## Record the outcome
Plan gate → `## Plan gate` section in the plan file, **one section per ROUND** carrying only
what that round can know: date, verdict, per-finding resolution. The vendor that ran (or
`cross-vendor arm: NOT RUN — <reason>`) belongs to the CONVERGED OUTCOME, recorded once —
the arm fires after the loop ends, so no round section can name it. Review gate → the merge
decision trail (PR/commit message). Folding findings is the canonical fix loop, NOT a single pass — it is owned by
`/review-with-rin` §4 (Rin → Thomas → Dan → James, re-gate, terminate on real findings
exhausted). Escalate to the owner on a genuine fork or when rounds stop converging.
