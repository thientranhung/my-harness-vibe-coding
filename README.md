# Astraler Harness — Vibe-Coding Operating Framework

A reusable, installable operating framework ("harness") for running serious product work
with Claude Code or Codex: specialized roles on one harness, isolated dispatch,
independent PR review, end-of-phase gates, and a governance/doc discipline that keeps a
long-running project coherent across sessions.

Extracted from a production project where it ran the full build → review → deploy cycle.

## What you get

| Layer | Contents |
|---|---|
| `harness/.agents/roles/` | Runtime-neutral role contracts, including **Dan** (visible named Herdr tab + isolated worktree) |
| `harness/.claude/agents/` | Claude adapters/personas: **Thomas**, Dan's thin adapter, **Rin**, plus `code-scout`, `governance-advisor`, `qa-walker` |
| `harness/.claude/rules/` | Always-on invariants auto-loaded by Claude Code: role self-check, build loop + gates, agent/worktree isolation, no secrets/PII in exports |
| `harness/.claude/skills/` | Claude Code-native recipes: `/review-with-rin`, `/codex-gate`, `/code-scout`, `/distilled-team` |
| `harness/docs/governance/` | `working-method.md` (how to operate), `rules.md` (project rules + gates), `truth-model.md` (doc authority), `memory/` (lessons ledger — FW-xxx failure modes learned the hard way) |
| `harness/scripts/` | `herdr-watch-terminal.sh` (watch a dispatched pane for terminal state), `docs-staleness-audit.sh`, `gen-code-map.sh` |
| `harness/.agents/skills/` | Shared methods and orchestration, including runtime-neutral `/dispatch-dan`; the installer exposes applicable shared skills to each runtime |
| `harness/.claude/settings.json` | Per-repo plugin enablement (Codex plugin on) — installed only if the target has none |
| `harness/.codex/` | Codex project config, explicit headless custom agents, and the tracked Dan profile template under `.codex/profiles/` |
| `harness/.agents/skills/codex-*` | Codex-native plan/review/team recipes plus the explicitly named headless implementation exception |
| `harness/docs/governance/distilled/` | Self-contained BMAD department roster and capability library, loaded selectively as spawn/team context |
| `harness/.astraler/` | Harness-owned runtime guidance the adaptation agent can wire into project entry docs |
| `templates/` | Project-owned bootstrap shapes used intelligently by the adaptation agent only when files are missing |
| `prompts/ADAPT-HARNESS.md` | Master agent contract for both fresh installation and semantic three-way upgrades |
| `RELEASE-NOTES.md` | Required semantic intent, breaking changes, migration guidance, and validation floors for the current immutable release |

## Core ideas

- **Three personas, one harness.** Thomas aligns with the owner, plans, gates the plan,
  dispatches builds, verifies BY ARTIFACT, owns merges. Dan builds a slice in its own git
  worktree with a full self-review loop. Rin independently reviews the PR diff. Identity
  is resolved from HOW a session was spawned, never from prompt text.
- **One Dan, two runtime adapters.** The default on both clients is an isolated worktree
  plus one fresh visible `dan:<slice-key>` Herdr session/tab per active slice. Parallel
  slices share no session, worktree, or branch; sequential slices may share only their
  project/epic workspace. Claude launches
  `claude --dangerously-skip-permissions --agent dan-implementor --model sonnet`; Codex
  launches `codex --profile dan-implementor --yolo`. Hidden Codex implementation is an
  owner-requested `visibility=headless` exception, never a Dan alias.
- **Unconditional worktree isolation.** No spawned agent ever operates in the shared main
  checkout.
- **Terminal-state hygiene.** `/compact` continues one long slice only after a durable
  checkpoint; `/clear` is not cross-slice reuse. After verified merge or approved
  abandonment, the root leader (Thomas on Claude Code) closes the exact Dan tab when another
  tab remains, or its root-managed workspace when Dan is last, before retiring the
  worktree/branch. Workspace ownership persists across parallel slices.
- **Branch → PR → review, always.** Never commit product code straight to `main`.
- **Codex (cross-vendor) = end-of-phase only.** One adversarial pass at plan end, one
  review pass at review end. Never inside an iteration loop.
- **Single source of truth per fact.** `SYSTEM.md` is the map, `INDEX.md` is the router,
  each module doc owns its module, governance docs own the method. Docs-sync happens in
  the same slice as the code change.
- **Institutional memory.** The `memory/` ledger records real failure modes (FW-xxx) so
  they are engineered away, not repeated.

## Requirements (MANDATORY — check before installing)

The harness method leans on real tooling. Staging does not inspect the machine; the
adaptation agent runs `./check-requirements.sh` while validating the applied runtime:

| # | Requirement | Why the harness needs it |
|---|---|---|
| 1 | **Claude Code CLI** (`claude`) | Claude root and Claude Dan runtime |
| 2 | **git ≥ 2.5** (worktree support) | Unconditional worktree isolation for Dan/Rin |
| 3 | **herdr 0.7.5+** on PATH | Named visible Dan tabs; modern prompt/wait/read/start API |
| 4 | **herdr skill** (`~/.agents/skills/herdr`) | Agents control herdr through this skill |
| 5 | **Codex CLI** (`codex`) | The cross-vendor end-of-phase gate (plan gate + final review) |
| 6 | **Codex plugin in Claude Code** (`codex@…`) | Provides `/codex:review`, `/codex:adversarial-review` — the gate invocations. Install via `/plugin` in an interactive `claude` session |
| 7 | **Codex Dan profile** | Adaptation compares `.codex/profiles/dan-implementor.config.toml` with `${CODEX_HOME:-~/.codex}/dan-implementor.config.toml`; it asks before creating/overwriting |
| 8 | `~/.claude/scripts/herdr-watch-terminal.sh` | Canonical watcher path; adaptation verifies or syncs it |

Optional, project-dependent: **agent-browser** CLI + skill (only for projects that
browser-test through a real logged-in Chrome session).

```bash
./check-requirements.sh                # required items
./check-requirements.sh --optional-too # also report optional tooling
```

## Install into a project

```bash
git clone <this-repo>
cd astraler-harness-vibe-coding
./install.sh /path/to/your/project                     # project name = folder name
./install.sh /path/to/your/project --project-name "My App"
```

`install.sh` is a **stager, not the semantic installer**. It copies one immutable package
release to `.astraler/releases/<version>/`, updates `.astraler/CANDIDATE`, and changes
nothing else in the project. Then give the root Claude Code or Codex agent the printed
instruction:

```bash
Read .astraler/releases/<version>/ADAPT-HARNESS.md completely and execute it.
```

The agent inspects the real project, classifies package material, integrates the harness,
validates the artifact, and records `.astraler/state/applied-version` plus an adaptation
report. Templates never outrank mature project docs.

### Agent-driven upgrades

Pull the package repo and run the same staging command. Releases are immutable and kept
side-by-side:

```bash
git -C /path/to/astraler-harness-vibe-coding pull
/path/to/astraler-harness-vibe-coding/install.sh /path/to/your/project
```

The adaptation agent compares:

```text
previous staged release → live project → candidate staged release
```

It replaces unchanged upstream material, semantically merges project customizations,
preserves project-owned truth, and escalates only genuinely ambiguous ownership. This is
an agent installation workflow; deterministic scripts only stage and validate evidence.

### Use with Codex

After installation, open Codex at the target repository root. Codex reads `AGENTS.md` and
discovers shared skills under `.agents/skills/`. Ask it to use `$dispatch-dan` for the
default visible Dan topology, or `$codex-plan-gate`, `$codex-review-with-rin`, and
`$codex-distilled-team` for their named workflows. `$codex-dispatch-headless` is an
explicit exception and requires `visibility=headless` in the owner request.

Codex receives persistent behavioral invariants through `AGENTS.md`, which the adaptation
routes to `.astraler/AGENTS.harness.md`; `.agents/skills/` supplies the reusable workflow
detail. Codex `.rules` files control command execution policy and are not the equivalent of
Claude's behavioral `.claude/rules/*.md`.

The adaptation agent checks the tracked Dan profile template against the machine-local
profile. It prints the exact provision and validation commands and must receive explicit
confirmation before creating or overwriting that machine-local file. The profile inherits
the user's default Codex model and reasoning effort.

Claude Code uses `/distilled-team` for the department library through Claude-native
mechanics. It favors a focused subagent for bounded work. It uses agent teams only when
teammates need direct coordination and the experimental feature has already been enabled
with owner approval.

If the target already has `CLAUDE.md`, `AGENTS.md`, `SYSTEM.md`, or `INDEX.md`, staging
does not touch them. The adaptation agent decides whether a small runtime reference is
needed and preserves existing project truth.

## First session in the target (adapt the harness to the project)

The same agent contract handles greenfield projects, existing projects, legacy Astraler
installs, and later upgrades. Open a root Claude Code or Codex session in the target and
paste the instruction printed by `install.sh`:

```text
Read .astraler/releases/<candidate>/ADAPT-HARNESS.md completely and execute it.
```

The staged prompt owns project discovery, fresh-versus-upgrade detection, semantic
three-way integration, runtime separation, project-doc preservation, validation, and the
applied-version receipt. Do not maintain a second copy of that procedure in project docs.

## Versioning

`VERSION` is bumped on any harness change because staged releases are immutable. A
successfully adapted project records `.astraler/state/applied-version`; staging a newer
candidate never changes that receipt until the agent completes validation.

Every version must update `RELEASE-NOTES.md`. File diffs show structure; release notes
tell the adaptation agent why behavior changed, which migration decisions matter, and
which validation floors must survive the merge.
