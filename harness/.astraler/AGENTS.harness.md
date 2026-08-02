# Astraler Harness Instructions

Read `docs/SYSTEM.md` first for project truth, then use `docs/INDEX.md` to load only the
owning documentation for the task.

## Runtime routing

- **Codex:** the root session is the leader. Dispatch Dan through the shared
  `.agents/skills/dispatch-dan/` recipe into a visible named Herdr tab. The tracked profile
  template is `.codex/profiles/dan-implementor.config.toml`; a hidden custom subagent is an
  explicit `visibility=headless` exception only.
- **Claude Code:** Thomas is the root leader. Persona contracts live in
  `.claude/agents/`; shared recipes live in `.agents/skills/`, with runtime-specific
  recipes in `.claude/skills/`. Use `/dispatch-dan`, `/review-with-rin`, `/codex-gate`,
  and `/code-scout`.
- **Dan:** the runtime-neutral role contract is `.agents/roles/dan-implementor.md`.
  Claude and Codex launchers are adapters of that same contract, never different roles.
- **Department context:** `docs/governance/distilled/` is a selective role/capability
  library. Codex uses `$codex-distilled-team`; Claude Code uses `/distilled-team`.
  Load only one role entry plus one or two relevant capabilities.

Never apply one runtime's launch, skill-invocation, subagent, or team mechanics to the
other runtime.

## Operating invariants

- Branch → PR → independent review. Never commit product changes directly to `main`.
- Any state-changing spawned agent works in an isolated worktree. Parallel writers must
  have disjoint file ownership.
- One active product slice owns one fresh `dan:<slice-key>` Herdr session/tab, worktree,
  branch, and PR. Sequential slices may reuse a project/epic workspace, never a Dan session.
  `/compact` stays inside a slice after a durable checkpoint; `/clear` is not continuation,
  cwd/worktree rebinding, or cleanup.
- The root leader (Thomas on Claude Code) alone completes both sides of terminal cleanup
  after verified merge or explicit abandonment. Close the exact Dan tab when another tab
  remains; if it is last, close only a root-managed workspace with no owner resources
  (Herdr cannot close a last tab), then retire the worktree/branch. Workspace ownership is
  durable across every parallel slice that reuses it; never infer ownership from the slice
  that happens to finish last. Never leave a survivor without a recorded owner, reason, and
  next action.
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
- Codex always-on operating instructions: project-owned `AGENTS.md` routed here; reusable
  workflow detail: `.agents/skills/`. Codex `.rules` files are command execution policy,
  not a behavioral substitute for these instructions.
- Claude always-on rules: `.claude/rules/*.md`; shared role/workflow outcomes remain
  runtime-neutral through `.agents/roles/`, `.agents/skills/`, and this file.

Project-specific commands, environment boundaries, browser configuration, and domain
rules belong in project-owned `AGENTS.md`, `CLAUDE.md`, docs, rules, and ops skills—not
in this harness-owned file.
