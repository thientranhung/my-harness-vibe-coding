# Astraler Harness — Vibe-Coding Operating Framework

A reusable, installable operating framework ("harness") for running serious product work
with Claude Code, Codex, or opencode: specialized roles on one harness, isolated dispatch,
independent PR review, end-of-phase gates, and a governance/doc discipline that keeps a
long-running project coherent across sessions.

Extracted from a production project where it ran the full build → review → deploy cycle.

## What you get

| Layer | Contents |
|---|---|
| `harness/.agents/roles/` | Runtime-neutral role contracts: **Dan** (senior slice lead) + **James** (executor) sharing one visible Herdr slice tab + isolated worktree |
| `harness/.agents/orchestrator.md` | Owner-editable orchestrator model (role → runtime/model/effort) — the single owner of who runs on what; Thomas reads it at session start and asks + scaffolds when missing; retune cost vs performance here, not in role contracts |
| `harness/.claude/agents/` | Claude adapters/personas: **Thomas**, Dan's and James's thin adapters, **Rin**, plus `code-scout`, `governance-advisor`, `qa-walker` |
| `harness/.claude/rules/` | Always-on invariants auto-loaded by Claude Code: role self-check, build loop + gates, agent/worktree isolation, no secrets/PII in exports |
| `harness/.claude/skills/` | Claude Code-native recipes: `/review-with-rin`, `/codex-gate`, `/code-scout`, `/distilled-team` |
| `harness/docs/governance/` | `working-method.md` (how to operate), `rules.md` (project rules + gates), `truth-model.md` (doc authority), `memory/` (lessons ledger — FW-xxx failure modes learned the hard way) |
| `harness/scripts/` | `herdr-watch-terminal.sh` (watch a dispatched pane for terminal state), `docs-staleness-audit.sh`, `gen-code-map.sh` |
| `harness/.agents/skills/` | Shared methods and orchestration, including runtime-neutral `/dispatch-slice`; the installer exposes applicable shared skills to each runtime |
| `harness/.claude/settings.json` | Per-repo plugin enablement (Codex plugin on) — installed only if the target has none |
| `harness/.codex/` | Codex project config, explicit headless custom agents, and the tracked role profile templates under `.codex/profiles/` (Thomas, Dan, James + **Rin**, the gate's pane launcher) |
| `harness/.opencode/` | opencode role adapters (`.opencode/agents/{thomas-leader,dan-senior,james-dev,rin-reviewer}.md`) — project-tracked, staged by install, no machine provisioning |
| `harness/.agents/skills/codex-*` | Codex-native plan/review/team recipes plus the explicitly named headless implementation exception |
| `harness/docs/governance/distilled/` | Self-contained BMAD department roster and capability library, loaded selectively as spawn/team context |
| `harness/.astraler/` | Harness-owned runtime guidance the adaptation agent can wire into project entry docs |
| `templates/` | Project-owned bootstrap shapes used intelligently by the adaptation agent only when files are missing |
| `prompts/ADAPT-HARNESS.md` | Master agent contract for both fresh installation and semantic three-way upgrades |
| `RELEASE-NOTES.md` | Required semantic intent, breaking changes, migration guidance, and validation floors for the current immutable release |

## Core ideas

- **Four personas, one harness.** Thomas aligns with the owner, plans, gates the plan via
  Rin, dispatches builds, verifies BY ARTIFACT, owns merges. Dan — the senior slice lead —
  orchestrates the slice read-only: he directs James, the executor and only writer in the
  slice's git worktree, and reviews every increment formatively (simplify + code-review
  lenses as findings James applies). Rin is the sole independent gate, at milestones only:
  an adversarial gate on every finalized plan and a code-review gate on every slice/PR and
  epic close; Thomas then fires the gate's cross-vendor arm and records which vendor ran.
  Identity is resolved
  from HOW a session was spawned, never from prompt text.
- **One slice team, per-role runtimes, swappable models.** The default on every runtime
  is an isolated worktree plus one fresh visible slice tab `slice:<slice-key>` (Dan pane
  `dan:<slice-key>` + James pane `james:<slice-key>`) per active slice. Parallel slices
  share no session, worktree, or branch; sequential slices may share only their
  project/epic workspace. Runtime/model/effort per role live in the owner-editable
  `.agents/orchestrator.md` — mixing runtimes inside one slice is supported (e.g. Dan on
  Claude + James on Codex or opencode). Claude roles launch
  `claude --dangerously-skip-permissions --agent dan-senior|james-dev --model <row Model>`
  (plus `--effort <row Effort>` when set); Codex roles launch
  `codex --profile dan-senior|james-dev --yolo` with the profiles mirroring their rows
  (model + `model_reasoning_effort`); opencode roles launch
  `opencode --agent <role> -m <row Model> --auto` (persistent TUI form; opencode Effort
  is unreachable, so those rows carry a blank Effort).
  opencode itself is the proof of the adapter architecture: adding it was orchestrator
  rows + a launcher mapping + thin project-tracked adapters — zero role-contract changes,
  and the same holds for the next provider. Hidden Codex implementation is an
  owner-requested `visibility=headless` exception, never a slice alias.
- **Unconditional worktree isolation.** No spawned agent ever operates in the shared main
  checkout.
- **Terminal-state hygiene.** `/compact` continues one long slice only after a durable
  checkpoint (both slice sessions); `/clear` is not cross-slice reuse. After verified
  merge or approved abandonment, the root leader (Thomas on Claude Code) closes the exact
  slice tab (retiring both panes) when another tab remains, or its root-managed workspace
  when the slice tab is last, before retiring the worktree/branch. Workspace ownership
  persists across parallel slices.
- **Branch → PR → review, always.** Slice branch → build green → findings applied →
  **simplify** → docs-sync → PR → gate → merge. Never commit product code straight to
  `main`. The simplify pass is mandatory for every product-code slice and runs ONCE on the
  whole slice diff **before the first gate round**, so the gate reviews the tree that
  actually merges; James also runs the lens per increment on his own green, committed work,
  as a separate behaviour-preserving commit Dan reviews as its own diff.
- **Rin's gates LOOP; the cross-vendor arm does not.** Both gates — adversarial at plan
  end, code-review at review end — re-run on each revision until real findings are
  exhausted (a recorded wontfix is a legal exit). The arm then runs at that phase end
  only, never inside the loop, at most twice per end and only twice if the first pass
  produced blocking findings. **Thomas fires it, never Rin** — Rin is dispatched fresh per
  round and would put it inside the loop. On a Claude root Thomas prefers the codex plugin;
  when the other vendor is unavailable the arm is recorded `NOT RUN` and only the owner may
  accept closing without it.
- **Findings route `Rin → Thomas → Dan → James`.** Rin and Dan never talk directly. Rin is
  read-only and RETURNS its report; Thomas persists it to a path he owns — panes truncate,
  context compacts, and the reviewer's own worktree gets deleted at cleanup.
- **Single source of truth per fact.** `SYSTEM.md` is the map, `INDEX.md` is the router,
  each module doc owns its module, governance docs own the method. Docs-sync happens in
  the same slice as the code change.
- **Institutional memory.** The `memory/` ledger records real failure modes (FW-xxx) so
  they are engineered away, not repeated.

## Runtime parity map

The runtime folders are **thin adapters over one shared truth** — comparing their
file lists will always show asymmetry, and that is by design. **Parity is measured at
role outcomes, not file lists; any asymmetry NOT in this map is a defect.**

| Role / capability | Claude surface | Codex surface | opencode surface | Shared truth |
|---|---|---|---|---|
| Thomas (root leader) | `.claude/agents/thomas-leader.md` | `~/.codex/thomas-leader.config.toml` (template `.codex/profiles/`) | `.opencode/agents/thomas-leader.md` | `AGENTS.harness.md` invariants + `.agents/orchestrator.md` |
| Dan (slice lead) | `.claude/agents/dan-senior.md` | `~/.codex/dan-senior.config.toml` (template `.codex/profiles/`) | `.opencode/agents/dan-senior.md` | `.agents/roles/dan-senior.md` |
| James (executor) | `.claude/agents/james-dev.md` | `~/.codex/james-dev.config.toml` (template `.codex/profiles/`) | `.opencode/agents/james-dev.md` | `.agents/roles/james-dev.md` |
| Rin (independent gate — always a pane) | `.claude/agents/rin-reviewer.md` | `~/.codex/rin-reviewer.config.toml` (pane; template `.codex/profiles/`) — not dispatchable as a gate today, see `/review-with-rin`; `.codex/agents/rin-reviewer.toml` is superseded as a gate form | `.opencode/agents/rin-reviewer.md` — not dispatchable as a gate today (`edit: deny`) | gate contract inside the adapters + `/review-with-rin` |
| Cross-vendor arm | codex plugin invocations (`/codex-gate` mechanics) | isolated read-only `claude -p` gate (native Codex is the SAME vendor, never the arm) | — (no second vendor: arm recorded `NOT RUN`) | Rin's gate rules |
| Headless implementation | — (unsupported) | `codex-headless-implementor` (**explicit exception**) | — (unsupported) | `codex-dispatch-headless` skill |
| Scout / advisor / QA | `.claude/agents/{code-scout,governance-advisor,qa-walker}.md` | `.codex/agents/*.toml` (same three) | — (**not ported**; use a Claude/Codex root) | task briefs |
| Always-on behavior | `.claude/rules/*.md` (auto-loaded) | `AGENTS.md` → `.astraler/AGENTS.harness.md` | native `AGENTS.md` read (docs-confirmed; CLAUDE.md fallback) → same route | `docs/governance/` |
| Dispatch / models | `/dispatch-slice` | `$dispatch-slice` | same shared skill | `.agents/skills/dispatch-slice/` + `.agents/orchestrator.md` |

The cross-vendor arm is symmetric — Claude roots call Codex, Codex roots call an
isolated read-only `claude -p` gate, and an opencode root records the arm `NOT RUN`.
Intentional one-sided entries: headless implementation is an explicit owner-requested
exception; Claude launchers are
per-repo agent files, Codex launchers are machine-local profiles, and opencode launchers
are project-tracked `.opencode/agents/` files (no machine provisioning) — different
native mechanisms, same role contracts; the auxiliary scout/advisor/QA agents are not
ported to opencode.

## Requirements (check before installing — Claude required, Codex side degradable)

The harness method leans on real tooling. Staging does not inspect the machine; the
adaptation agent runs `./check-requirements.sh` while validating the applied runtime:

| # | Requirement | Why the harness needs it |
|---|---|---|
| 1 | **Claude Code CLI** (`claude`) — **REQUIRED, not degradable** | Claude root and the Claude slice-team runtime — and the ONLY runtime that can host Rin's gate loop. `rin-reviewer` has no fallback row by design, so no Claude means no gate: `check-requirements.sh` fails rather than warning |
| 2 | **git ≥ 2.5** (worktree support) | Unconditional worktree isolation for the slice team/Rin |
| 3 | **herdr 0.8.0+** on PATH | Named visible slice tabs (Dan + James panes); modern prompt/wait/read/start API. The floor is the 0.8.0 prompt-submission fix — a behaviour change no `--help` probe can detect, so `check-requirements.sh` compares the version as well as the command surface |
| 4 | **herdr skill** (`~/.agents/skills/herdr`) | Agents control herdr through this skill |
| 5 | **Codex CLI** (`codex`) — *degradable* | The preferred cross-vendor arm of Rin's milestone gates. Absent → single-provider mode: the arm is recorded `NOT RUN` (the same-vendor lens is advisory, owner accepts closing without it), Codex-assigned roles use fallback rows |
| 6 | **Codex plugin in Claude Code** (`codex@…`) — *degradable* | Provides `/codex:review`, `/codex:adversarial-review` — the cross-vendor arm invocations Thomas uses on a Claude root (Rin never fires the arm). Install via `/plugin` in an interactive `claude` session |
| 7 | **Codex role profiles** — *degradable* | Adaptation compares `.codex/profiles/thomas-leader.config.toml` + `dan-senior.config.toml` + `james-dev.config.toml` + `rin-reviewer.config.toml` with their `${CODEX_HOME:-~/.codex}/` counterparts; it asks before creating/overwriting |
| 8 | `~/.claude/scripts/herdr-watch-terminal.sh` | Canonical watcher path; adaptation verifies or syncs it |
| 9 | **opencode CLI** (`opencode`) — *optional* | Third provider; needed only when `orchestrator.md` assigns roles to opencode. Role adapters are project files — no machine provisioning |

**Row 1 is not degradable and the degradation is not symmetric.** The Codex rows (5–7)
degrade to **single-provider mode** with a `[WARN]`: Rin's loop is unaffected, and what is
lost is the cross-vendor ARM, recorded `NOT RUN` for the owner to accept. Missing CLAUDE
does not mirror that — Rin's gate is a Herdr pane on the root provider's runtime and no
Codex or opencode adapter can host it, so a Codex-only machine can run Dan and James but
**cannot gate anything**. `check-requirements.sh` reports that as a `[MISS]`, not a
warning. opencode (row 9) is purely additive and never gates the check.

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
nothing else in the project. Then give the root Claude Code, Codex, or opencode agent
the printed instruction:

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
discovers shared skills under `.agents/skills/`. Ask it to use `$dispatch-slice` for the
default visible slice topology (Dan lead + James executor), or `$codex-plan-gate`,
`$codex-review-with-rin`, and
`$codex-distilled-team` for their named workflows. `$codex-dispatch-headless` is an
explicit exception and requires `visibility=headless` in the owner request.

Codex receives persistent behavioral invariants through `AGENTS.md`, which the adaptation
routes to `.astraler/AGENTS.harness.md`; `.agents/skills/` supplies the reusable workflow
detail. Codex `.rules` files control command execution policy and are not the equivalent of
Claude's behavioral `.claude/rules/*.md`.

The adaptation agent checks both tracked slice profile templates against the
machine-local profiles. It prints the exact provision and validation commands and must
receive explicit confirmation before creating or overwriting those machine-local files.
The profiles mirror model and reasoning effort from the matching codex rows in
`.agents/orchestrator.md`.

### Use with opencode

After installation, opencode reads `AGENTS.md` natively (project `AGENTS.md` primary,
`CLAUDE.md` fallback — per the opencode docs), which routes to
`.astraler/AGENTS.harness.md`, and discovers the four role adapters in
`.opencode/agents/`. Launch a root leader with
`opencode --agent thomas-leader -m <provider/model> --auto` (Effort stays blank — the
opencode variant flag is not reachable in the form herdr can see). Models must be full `provider/model`
IDs as listed by `opencode providers list`; `opencode providers login` manages
credentials. No machine-local provisioning is needed — the adapters travel with the
project.

Claude Code uses `/distilled-team` for the department library through Claude-native
mechanics. It favors a focused subagent for bounded work. It uses agent teams only when
teammates need direct coordination and the experimental feature has already been enabled
with owner approval.

If the target already has `CLAUDE.md`, `AGENTS.md`, `SYSTEM.md`, or `INDEX.md`, staging
does not touch them. The adaptation agent decides whether a small runtime reference is
needed and preserves existing project truth.

## First session in the target (adapt the harness to the project)

The same agent contract handles greenfield projects, existing projects, legacy Astraler
installs, and later upgrades. Open a root Claude Code, Codex, or opencode session in the
target and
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
