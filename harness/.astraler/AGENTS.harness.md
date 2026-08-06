# Astraler Harness Instructions

Read `docs/SYSTEM.md` first for project truth, then use `docs/INDEX.md` to load only the
owning documentation for the task.

## Runtime routing

- **Codex:** the root session is the leader — launch `codex --profile thomas-leader`
  (template `.codex/profiles/thomas-leader.config.toml`); a plain codex root still binds
  to these instructions. Dispatch the slice team via `.agents/skills/dispatch-slice/`
  into a visible Herdr slice tab: Dan (profile `dan-senior`) orchestrating James
  (profile `james-dev`). Role → runtime/model/effort: owner-editable
  `.agents/orchestrator.md`; per-role runtime mixing is legal. A hidden custom subagent
  is an explicit `visibility=headless` exception only.
- **opencode:** third runtime — reads this file natively via project `AGENTS.md`. Root
  leader: `opencode --agent thomas-leader -m <provider/model> --auto` (persistent TUI
  form). Role adapters are project-tracked `.opencode/agents/*.md` — no
  machine provisioning. Effort is UNREACHABLE on opencode so every opencode Effort cell
  stays blank (a non-blank one is a misconfigured row); models are full `provider/model`
  IDs from `opencode providers list`.
- **Single-provider mode:** a role's runtime unavailable (CLI missing, auth/quota) → the
  root leader resolves that role from the orchestrator.md fallback table and REPORTS the
  degradation (which roles, why). One provider alone can carry the whole team.
  Per-session only; never written back to the file.
- **Claude Code:** Thomas is the root leader; personas in `.claude/agents/`, shared
  recipes in `.agents/skills/`, Claude-native in `.claude/skills/` (`/dispatch-slice`,
  `/review-with-rin`, `/codex-gate`, `/code-scout`).
- **Dan and James:** runtime-neutral contracts `.agents/roles/dan-senior.md` (lead —
  orchestrates, read-only, findings-only review) and `.agents/roles/james-dev.md`
  (executor — the only writer). All launchers are adapters of these contracts.
- **Rin:** the sole independent gate, milestones only (finalized plan → adversarial;
  slice/PR + epic close → code-review). **ALWAYS a Herdr GATE PANE** in its own
  `gate:<artifact-key>` tab + detached worktree — the subagent is NOT a legal gate form on
  any runtime, and no pane possible is a STOP, never a substitution. **Both gates LOOP** —
  re-gate each revision until
  REAL findings are exhausted; the ROOT LEADER classifies which are real, a round with no
  blocking finding closes the loop, and rounds that stop converging go to the OWNER, not to
  a counter (measure first whether the ARTIFACT is growing — additive fixes call for
  CUTTING, not splitting the work). **Rin writes its report to ONE path outside every git
  checkout** (schema: `docs/governance/working-method.md` §4) and prints only the headline
  to the pane; the root leader copies and verifies that file before cleanup. A runtime
  whose sandbox denies that write cannot serve a gate — raise the row with the owner.
  **Findings route
  Rin → root leader → Dan → James; Rin and Dan never talk directly.** **The cross-vendor
  arm is the ROOT LEADER's to fire, never Rin's** — Rin is dispatched fresh per round and
  would run it inside the loop. The leader prefers the codex plugin on a Claude root; on a
  Codex root an isolated read-only `claude -p`
  gate, opening only after the loop converges, ≤2 per gate point (the second only after
  blocking findings, over the FULL artifact). The arm always
  calls the OTHER vendor; on failover it DID NOT RUN — the native lens is advisory, the
  report records `cross-vendor arm: NOT RUN — <reason>`, and only the owner may accept
  closing without it.
- **Department context:** `docs/governance/distilled/` — Codex `$codex-distilled-team`,
  Claude `/distilled-team`; load one role entry + one or two capabilities.

Never apply one runtime's launch, skill, subagent, or team mechanics to another runtime.

## Runtime parity map (parity = role outcomes, never file lists)

Thomas: `.claude/agents/thomas-leader.md` ↔ codex profile `thomas-leader` ↔
`.opencode/agents/thomas-leader.md` · Dan/James: `.claude/agents/` wrappers ↔
`~/.codex/` profiles ↔ `.opencode/agents/` files, over `.agents/roles/*.md` · Rin:
`.claude/agents/rin-reviewer.md` ↔ `.codex/agents/rin-reviewer.toml` ↔
`.opencode/agents/rin-reviewer.md` · always-on behavior: `.claude/rules/*.md` ↔ this
file (Codex and opencode reach it through `AGENTS.md`) · dispatch/models:
`.agents/skills/` + `.agents/orchestrator.md`. The cross-vendor arm is SYMMETRIC — a
Claude root calls Codex, a Codex root calls an isolated read-only `claude -p` gate, and
an opencode root has no second vendor so the arm is recorded `NOT RUN`. Intentionally
one-sided: `codex-headless-implementor` is an explicit exception; Claude/opencode
headless is unsupported; auxiliary scout/advisor/QA agents are not ported to opencode.
Any asymmetry not listed here is a defect — report it.

## Operating invariants

- Branch → PR → independent review. Never commit product changes directly to `main`.
- Any state-changing spawned agent works in an isolated worktree; parallel writers have
  disjoint file ownership.
- One active slice = one Herdr tab `slice:<slice-key>` (panes `dan:` + `james:`), one
  worktree, one branch, one PR; James is the only writer, Dan reviews findings-only.
  Sequential slices may reuse a project/epic workspace, never a slice session.
  `/compact` only inside a slice after a durable checkpoint (both sessions); `/clear`
  is not continuation, rebinding, or cleanup.
- Dan's review is formative team confidence; Rin's gate is the only independent
  approval. Never present one as the other.
- Terminal cleanup is root-leader-only, after verified merge or explicit abandonment:
  retire the slice tab (both panes) first — last-tab / workspace-ownership branches per
  `dispatch-slice`; ownership not provably root-managed → STOP for the owner — then the
  worktree/branch. Any survivor records owner, reason, next action.
- Verify by artifact: inspect the diff and run the real checks; never accept an agent's
  summary as proof.
- Keep project truth in its owning docs; update documentation in the same slice as the
  behavior change.
- Never commit secrets or PII. Browser-backed work requires the project's approved
  session and explicit authorization for mutations.

## Sources of truth

Method: `docs/governance/working-method.md` · rules/gates: `docs/governance/rules.md` ·
doc authority: `docs/governance/truth-model.md` · failure memory:
`docs/governance/memory/` · role → runtime/model/effort: `.agents/orchestrator.md`.
Codex/opencode always-on behavior: project `AGENTS.md` routed here (+
`.agents/skills/`); Codex `.rules` files are command execution policy, not behavior.
Claude always-on: `.claude/rules/*.md`.

Project-specific commands, environment boundaries, browser configuration, and domain
rules belong in project-owned `AGENTS.md`, `CLAUDE.md`, docs, rules, and ops skills —
not in this harness-owned file.
