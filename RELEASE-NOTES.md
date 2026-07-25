# Astraler Harness 0.6.0

## Release intent

Make Dan one stable, visible role across Claude Code and Codex. Runtime selection now
chooses only the executable adapter; it no longer changes the team topology.

## Behavioral changes

- Dan's source of truth is `.agents/roles/dan-implementor.md`.
- `/dispatch-dan` is shared and accepts `runtime=auto|claude|codex` plus
  `visibility=herdr|headless`; visibility defaults to `herdr`.
- Runtime auto-detection fails closed unless the current root runtime is authoritative.
- Both default paths create an isolated worktree and named Herdr tab `dan-implementor`.
- The resolved role, runtime, topology, executable, worktree, branch, and pane are printed
  before launch.
- Dan's author gate is runtime-neutral: repository tests, simplify, docs-sync, and a
  Standards/Spec self-review. Rin and the final cross-runtime/cross-vendor gate remain
  independent and mandatory.

## Runtime adapters

- Claude: `claude --dangerously-skip-permissions --agent dan-implementor --model sonnet`.
- Codex: `codex --profile dan-implementor --yolo`.
- `.codex/profiles/dan-implementor.config.toml` is a tracked template. It owns only Dan
  developer instructions and does not pin model or reasoning effort.
- Adaptation reports profile drift and asks for explicit confirmation before writing
  `${CODEX_HOME:-$HOME/.codex}/dan-implementor.config.toml`.
- Hidden implementation is retained only as the explicit
  `codex-headless-implementor` / `$codex-dispatch-headless` exception.

## Herdr 0.7.5 migration

- Dispatch uses `herdr agent start` as primary after a live smoke confirmed exact argv,
  inherited PATH, and single-pane topology. `herdr pane run` remains the launch fallback.
- Prompting uses `herdr agent prompt`; status uses multi-`--until` `herdr agent wait`;
  output uses `herdr agent read`.
- Composer/modal fallback is `herdr pane send-text` followed by
  `herdr pane send-keys ... Enter`.
- The watcher retains its stale-task start guard, blocked wake-up, terminal debounce,
  bell-not-verdict semantics, and exit contract: terminal `0`, timeout `1`, no-start `2`.

## Migration guidance

- Retire the old `codex-dispatch-dan` skill and `.codex/agents/dan-implementor.toml`.
  Do not alias either old name to hidden execution.
- Merge the neutral role contract and both adapters as one unit.
- Compare the Codex profile template with the machine-local destination. Never create or
  overwrite the destination without owner confirmation during adaptation.
- Preserve project-owned `AGENTS.md`, `CLAUDE.md`, `docs/SYSTEM.md`, and `docs/INDEX.md`;
  semantically merge only the runtime references they need.

## Validation floors

- Staging modifies no path outside `.astraler/`; releases remain immutable.
- Candidate 0.6.0 contains the neutral role, Codex profile template, shared dispatch,
  watcher, and these release notes.
- Both launcher argv paths are validated without accessing production projects.
- Herdr wait treats `done|blocked|idle` as OR and watcher exits remain `0/1/2`.
- No live default routes Dan to a hidden Codex subagent or a Claude-only build loop.
- Branch-to-PR, isolated worktrees, artifact verification, Rin independence,
  cross-runtime/cross-vendor final review, and security floors remain unchanged.
