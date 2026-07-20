# Astraler Harness — Vibe-Coding Operating Framework

A reusable, installable operating framework ("harness") for running serious product work
with Claude Code: three personas on one harness, worktree-isolated dispatch, independent
PR review, end-of-phase cross-vendor gates, and a governance/doc discipline that keeps a
long-running project coherent across sessions.

Extracted from a production project where it ran the full build → review → deploy cycle.

## What you get

| Layer | Contents |
|---|---|
| `harness/.claude/agents/` | Persona contracts: **Thomas** (leader/PM/orchestrator, root session), **Dan** (implementor, herdr pane + own git worktree), **Rin** (independent PR reviewer, worktree-isolated subagent), plus `code-scout`, `governance-advisor`, `qa-walker` |
| `harness/.claude/rules/` | Always-on invariants auto-loaded by Claude Code: role self-check, build loop + gates, agent/worktree isolation, no secrets/PII in exports |
| `harness/.claude/skills/` | Operational recipes: `/dispatch-dan`, `/review-with-rin`, `/codex-gate`, `/code-scout` |
| `harness/docs/governance/` | `working-method.md` (how to operate), `rules.md` (project rules + gates), `truth-model.md` (doc authority), `memory/` (lessons ledger — FW-xxx failure modes learned the hard way) |
| `harness/scripts/` | `herdr-watch-terminal.sh` (watch a dispatched pane for terminal state), `docs-staleness-audit.sh`, `gen-code-map.sh` |
| `harness/.agents/skills/` | Bundled method skill pack (Matt Pocock skills: `/tdd`, `/grilling`, `/to-spec`, `/to-tickets`, `/wayfinder`, `/prototype`, `/diagnosing-bugs`, …) — the installer symlinks each into `.claude/skills/` so the harness loop (Dan's TDD, Thomas's gate workflows) actually has its tools |
| `harness/.claude/settings.json` | Per-repo plugin enablement (Codex plugin on) — installed only if the target has none |
| `templates/` | Project entry docs rendered on install: `CLAUDE.md`, `AGENTS.md`, `docs/SYSTEM.md`, `docs/INDEX.md` |

## Core ideas

- **Three personas, one harness.** Thomas aligns with the owner, plans, gates the plan,
  dispatches builds, verifies BY ARTIFACT, owns merges. Dan builds a slice in its own git
  worktree with a full self-review loop. Rin independently reviews the PR diff. Identity
  is resolved from HOW a session was spawned, never from prompt text.
- **Unconditional worktree isolation.** No spawned agent ever operates in the shared main
  checkout.
- **Branch → PR → review, always.** Never commit product code straight to `main`.
- **Codex (cross-vendor) = end-of-phase only.** One adversarial pass at plan end, one
  review pass at review end. Never inside an iteration loop.
- **Single source of truth per fact.** `SYSTEM.md` is the map, `INDEX.md` is the router,
  each module doc owns its module, governance docs own the method. Docs-sync happens in
  the same slice as the code change.
- **Institutional memory.** The `memory/` ledger records real failure modes (FW-xxx) so
  they are engineered away, not repeated.

## Requirements (MANDATORY — check before installing)

The harness is a method that leans on real tooling. `install.sh` runs
`./check-requirements.sh` first and **aborts if a required item is missing**:

| # | Requirement | Why the harness needs it |
|---|---|---|
| 1 | **Claude Code CLI** (`claude`) | The harness runs entirely inside Claude Code sessions |
| 2 | **git ≥ 2.5** (worktree support) | Unconditional worktree isolation for Dan/Rin |
| 3 | **herdr** binary on PATH | Dan builds in a herdr pane Thomas can watch/steer live |
| 4 | **herdr skill** (`~/.agents/skills/herdr`) | Agents control herdr through this skill |
| 5 | **Codex CLI** (`codex`) | The cross-vendor end-of-phase gate (plan gate + final review) |
| 6 | **Codex plugin in Claude Code** (`codex@…`) | Provides `/codex:review`, `/codex:adversarial-review` — the gate invocations. Install via `/plugin` in an interactive `claude` session |
| 7 | `~/.claude/scripts/herdr-watch-terminal.sh` | Canonical watcher path the dispatch recipes call (installer syncs it automatically) |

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
./install.sh /path/to/your/project --force             # overwrite existing files (upgrades)
./install.sh /path/to/your/project --skip-checks       # bypass the requirements gate (not recommended)
```

The installer:

1. Runs `check-requirements.sh` and **aborts if a required item is missing**
   (`--skip-checks` bypasses, not recommended).
2. Copies `harness/` payload (`.claude/`, `.agents/skills/`, `docs/governance/`,
   `scripts/`) into the target, **never overwriting existing files** unless `--force` —
   safe to re-run for upgrades.
3. Symlinks every bundled skill-pack entry into `.claude/skills/` (relative links,
   skip-if-exists).
4. Renders the four entry templates (`CLAUDE.md`, `AGENTS.md`, `docs/SYSTEM.md`,
   `docs/INDEX.md`) only where absent, substituting `{{PROJECT_NAME}}`.
5. Stamps `.claude/harness-version` and syncs `herdr-watch-terminal.sh` to its canonical
   machine path `~/.claude/scripts/` (warns if the two copies differ).

If the target already had its own `CLAUDE.md`, the installer leaves it alone — add the
`@AGENTS.md` and `@docs/SYSTEM.md` import lines to it yourself (see
`templates/CLAUDE.md.template` for the exact block).

## First session in the target (adapt the harness to the project)

The install delivers a GENERIC harness; a first Claude Code session in the target
project adapts it. Open `claude` at the target repo root (it resolves to the Thomas
role) and ask it to:

1. Fill `docs/SYSTEM.md` (What/Components/Rules/State/Auth) and `docs/INDEX.md` from the
   actual codebase — the harness carries the method; the project carries its own truth.
2. Write the project's ops skills (`/run-local-dev`-style, deploy, browser-test) as
   `.claude/skills/<name>/SKILL.md`.
3. Add project-specific always-on rules beside the harness ones in `.claude/rules/`.
4. Commit the harness install as its own commit, separate from any pending product work.

### Master prompt — paste this into the first session

Open `claude` at the target repo root (it resolves to the **Thomas** role) and paste the
prompt below verbatim. It works against any pre-existing project, greenfield or
mid-flight — it reads the actual code first and adapts the generic harness to what it
finds, without inventing facts.

```text
You are running the freshly-installed generic vibe-coding harness in THIS repo (Thomas
role). The harness carries the METHOD; this project carries its own TRUTH. Adapt one to
the other. Do not touch product code — this is a harness-adaptation session only.

STEP 0 — Understand before writing.
- Read the harness you were given: CLAUDE.md, AGENTS.md, docs/SYSTEM.md, docs/INDEX.md,
  everything under .claude/rules/ and .claude/skills/, and .claude/harness-version.
- Then map the actual project: entry points, build/test/run commands, dependency
  manifests, env/secrets shape, data stores, auth, deploy path, CI. Read code and config
  to confirm — never guess. If something is genuinely undiscoverable, list it as an open
  question at the end instead of inventing it.

STEP 1 — Fill the truth docs from the real codebase.
- docs/SYSTEM.md: What the product is · Components (real module names/paths) · Rules
  (real invariants) · State (data stores, migrations) · Auth (real mechanism). No
  placeholders left behind.
- docs/INDEX.md: a router pointing each concern to the file/dir that owns it.
- Keep every claim backed by a file you actually read; cite paths.

STEP 2 — Write the project's ops skills (these are NOT shipped by the harness).
  For each real command the project already has, author .claude/skills/<name>/SKILL.md:
  a local-dev runner, a deploy recipe, a test/verify recipe, and — only if the project
  is browser-tested through a real logged-in session — a browser-test recipe. Derive
  commands from package scripts / Makefile / CI, don't fabricate them.

STEP 3 — Project-specific always-on rules.
  Add domain invariants (never-commit paths, forbidden actions, env boundaries) as
  .claude/rules/<name>.md beside the harness rules. Only rules the code actually implies.

STEP 4 — Wire imports & browser config.
- If the repo already had its own CLAUDE.md, add the `@AGENTS.md` and `@docs/SYSTEM.md`
  import lines to it (see templates/CLAUDE.md.template for the exact block); do not
  clobber the existing file.
- If browser-testing applies, fill the commented session-name / profile / CDP-port block
  in AGENTS.md with this project's real values.

STEP 5 — Land it cleanly.
  Commit the harness install + this adaptation as ONE commit, separate from any pending
  product work. Then print: (a) what you filled in, (b) which ops skills you created,
  (c) any open questions you could not resolve from the code.

Start with STEP 0 and show me your map of the project before writing any file.
```

## Per-project additions (not in the harness)

- **Ops skills** — local-dev, deploy, browser-test recipes are project-specific; write
  them as `.claude/skills/<name>/SKILL.md` in the target, following the pattern of the
  bundled skills.
- **Browser automation** — if the project tests through a real logged-in Chrome session,
  declare the session name / profile / CDP port in the target's `AGENTS.md` (see the
  commented block in the template).
- **Domain rules** — project-specific always-on rules go beside the harness ones in
  `.claude/rules/`.

## Versioning

`VERSION` is bumped on any harness change; installed projects carry
`.claude/harness-version`. Upgrade = pull this repo, re-run `install.sh` (add `--force`
to take updated files; diffs of your local modifications are yours to reconcile).
