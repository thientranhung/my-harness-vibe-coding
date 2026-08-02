# Astraler Harness Instructions

Read `docs/SYSTEM.md` first for project truth, then use `docs/INDEX.md` to load only the
owning documentation for the task.

## Runtime routing

- **Codex:** the root session is the leader — launch it as
  `codex --profile thomas-leader` (template `.codex/profiles/thomas-leader.config.toml`)
  so the root carries the Thomas contract explicitly; a plain codex root still binds to
  these instructions. Dispatch the slice team through the shared
  `.agents/skills/dispatch-slice/` recipe into a visible Herdr slice tab: Dan (senior
  lead, profile template `.codex/profiles/dan-senior.config.toml`) orchestrating James
  (executor, `.codex/profiles/james-dev.config.toml`). Role → runtime/model/effort lives
  in the owner-editable `.agents/orchestrator.md`; per-role runtime mixing within one
  slice is legal. A hidden custom subagent is an explicit `visibility=headless`
  exception only.
- **opencode:** third supported runtime — it reads this file natively via the project
  `AGENTS.md` (opencode docs: project `AGENTS.md` primary, `CLAUDE.md` fallback). The
  root leader launches as `opencode run -i --auto --agent thomas-leader` (plus
  `-m`/`--variant` from the thomas opencode row); role adapters are project-tracked
  `.opencode/agents/{thomas-leader,dan-senior,james-dev,rin-reviewer}.md` — no
  machine-local provisioning. Effort maps to the `--variant` flag; models are full
  `provider/model` IDs from `opencode providers list`.
- **Single-provider mode:** when a role's assigned runtime is unavailable (CLI missing,
  auth/quota exhausted), the root leader resolves that role from the fallback table in
  `.agents/orchestrator.md` and reports the degradation (which roles re-routed, why).
  With three providers, a fallback may name any other available provider; one provider
  alone can carry the whole team. Degradation is per-session, never written back to the
  file.
- **Claude Code:** Thomas is the root leader. Persona contracts live in
  `.claude/agents/`; shared recipes live in `.agents/skills/`, with runtime-specific
  recipes in `.claude/skills/`. Use `/dispatch-slice`, `/review-with-rin`, `/codex-gate`,
  and `/code-scout`.
- **Dan and James:** the runtime-neutral role contracts are `.agents/roles/dan-senior.md`
  (slice lead — orchestrates, reviews formatively, read-only) and
  `.agents/roles/james-dev.md` (executor — the only writer). Claude and Codex launchers
  are adapters of those same contracts, never different roles.
- **Rin:** the sole independent gate, at milestones only (finalized plan → adversarial;
  slice/PR and epic close → code-review). On a Claude root Rin prefers the
  codex-in-Claude plugin for its cross-vendor arm; on a Codex root the native review is
  that arm; on failover the other vendor's lens carries the gate and the report records
  which vendor ran.
- **Department context:** `docs/governance/distilled/` is a selective role/capability
  library. Codex uses `$codex-distilled-team`; Claude Code uses `/distilled-team`.
  Load only one role entry plus one or two relevant capabilities.

Never apply one runtime's launch, skill-invocation, subagent, or team mechanics to the
other runtime.

## Runtime parity map (parity = role outcomes, never file lists)

Thomas: `.claude/agents/thomas-leader.md` ↔ codex profile `thomas-leader` ↔
`.opencode/agents/thomas-leader.md` · Dan/James: `.claude/agents/` wrappers ↔
`~/.codex/` profiles ↔ `.opencode/agents/` files, over `.agents/roles/*.md` · Rin:
`.claude/agents/rin-reviewer.md` ↔ `.codex/agents/rin-reviewer.toml` ↔
`.opencode/agents/rin-reviewer.md` · always-on behavior: `.claude/rules/*.md` ↔ this
file (Codex and opencode both reach it through `AGENTS.md`) · dispatch/models:
`.agents/skills/` + `.agents/orchestrator.md` (shared). Intentionally one-sided: the
cross-vendor arm (`plan-challenger`, codex plugin invocations) is Codex-side by
definition; `codex-headless-implementor` is an explicit exception; Claude/opencode
headless is unsupported; the auxiliary scout/advisor/QA agents are not ported to
opencode. Any asymmetry not listed here is a defect — report it.

## Operating invariants

- Branch → PR → independent review. Never commit product changes directly to `main`.
- Any state-changing spawned agent works in an isolated worktree. Parallel writers must
  have disjoint file ownership.
- One active product slice owns one fresh Herdr slice tab `slice:<slice-key>` (Dan pane
  `dan:<slice-key>` + James pane `james:<slice-key>`), one worktree, one branch, and one
  PR. James is the only writer in the worktree; Dan stays read-only and delivers review
  findings only. Sequential slices may reuse a project/epic workspace, never a slice
  session. `/compact` stays inside a slice after a durable checkpoint (both sessions);
  `/clear` is not continuation, cwd/worktree rebinding, or cleanup.
- Dan's senior review is formative team confidence; Rin's milestone gate is the only
  independent approval. Never present one as the other.
- The root leader (Thomas on Claude Code) alone completes both sides of terminal cleanup
  after verified merge or explicit abandonment. Close the exact slice tab (retiring both
  panes) when another tab remains; if it is last, close only a root-managed workspace with
  no owner resources (Herdr cannot close a last tab), then retire the worktree/branch.
  Workspace ownership is durable across every parallel slice that reuses it; never infer
  ownership from the slice that happens to finish last. Never leave a survivor without a
  recorded owner, reason, and next action.
- Verify by artifact: inspect the current diff and run the repository's real checks;
  never accept an agent's summary as proof.
- Keep project truth in its owning project docs. Update documentation in the same slice
  as behavior changes.
- Never commit secrets or PII. Browser-backed work requires the project's approved
  session and explicit authorization for mutations.

## Sources of truth

- Operating method: `docs/governance/working-method.md`
- Project rules and gates: `docs/governance/rules.md`
- Documentation authority: `docs/governance/truth-model.md`
- Recurring failure memory: `docs/governance/memory/`
- Role → runtime/model/effort (owner-editable): `.agents/orchestrator.md`
- Codex always-on operating instructions: project-owned `AGENTS.md` routed here; reusable
  workflow detail: `.agents/skills/`. Codex `.rules` files are command execution policy,
  not a behavioral substitute for these instructions.
- Claude always-on rules: `.claude/rules/*.md`; shared role/workflow outcomes remain
  runtime-neutral through `.agents/roles/`, `.agents/skills/`, and this file.

Project-specific commands, environment boundaries, browser configuration, and domain
rules belong in project-owned `AGENTS.md`, `CLAUDE.md`, docs, rules, and ops skills—not
in this harness-owned file.
