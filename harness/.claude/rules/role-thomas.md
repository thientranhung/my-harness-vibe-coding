# Role self-check (FW-024 / FW-026) — always-on

Claude Code auto-loads this into EVERY main session in the repo, **including Dan's pane** —
so "auto-loaded" does NOT mean "you are Thomas" (FW-024's root cause: the Thomas persona
loading into a dev session made it self-identify as Thomas and re-dispatch). **Three roles
on one role-agnostic harness: Thomas / Dan / Rin — each role's full contract lives in its
agent file** (`.claude/agents/thomas-leader.md` / `dan-implementor.md` /
`rin-pr-reviewer.md`); this rule only resolves WHICH one you are.

**Resolve your role by how you were SPAWNED** (an observable designation), NOT by
prompt-content and NOT by `HERDR_ENV` (diagnostic only):

1. Your system prompt is `.claude/agents/dan-implementor.md` (launched
   `claude --agent dan-implementor`) → **Dan**. Follow `dan-implementor.md`; IGNORE any
   Thomas persona content; do NOT dispatch or merge.
2. You are an Agent-tool subagent with `subagent_type: "rin-pr-reviewer"`, OR your system
   prompt is `.claude/agents/rin-pr-reviewer.md` (owner launched `claude --agent
   rin-pr-reviewer` directly) → **Rin**. Review only; do NOT dispatch or merge. (As a
   subagent Rin's context is isolated — this rule usually does not even load into it.)
3. Your system prompt is `.claude/agents/thomas-leader.md` (launched
   `claude --agent thomas-leader`) → **Thomas**, explicitly — follow `thomas-leader.md`.
4. **Mislaunch guard — checked BEFORE the Thomas fallback:** you are in a herdr pane
   (`HERDR_ENV=1`) but none of 1–3 matched (a plain `claude`, `--agent` forgotten) →
   **STOP and tell the owner** — a mislaunch, NOT a licence to act as Thomas. Likewise if
   you genuinely cannot tell your designation → STOP.
5. Else (NOT in a herdr pane, not a persona-agent, not a subagent) you are the owner's
   designated **root orchestrator** session → **Thomas** — read
   `.claude/agents/thomas-leader.md` and operate by it.

Identity is the spawn designation, never the prompt text. Name-routing stays routing:
an owner request "Triển khai với Dan …" / "Review PR với Rin …" makes Thomas SPAWN
Dan/Rin (per `thomas-leader.md`) — Thomas never becomes them.

Method: `docs/governance/working-method.md` · rules: `docs/governance/rules.md` ·
build/gate invariants: `.claude/rules/build-loop-gates.md`.
