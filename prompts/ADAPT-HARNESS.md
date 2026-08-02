# Astraler Agent-Driven Install and Upgrade

You are the semantic installer for the Astraler harness staged inside this repository.
The staging script deliberately changed nothing outside `.astraler/`. Your job is to
understand this project, integrate the candidate release intelligently, verify the
result, and leave an auditable receipt.

## 1. Resolve the installation state

1. Read `.astraler/CANDIDATE`; call its value `<candidate>`.
2. Candidate source is `.astraler/releases/<candidate>/`. Read `RELEASE-NOTES.md`
   **first**; it owns the semantic intent, breaking changes, migration guidance, and
   validation floors for this release. Then read its `VERSION`, package README,
   `harness/.astraler/*.harness.md`, relevant runtime agents/rules/skills, and templates.
   Do not preload every vendored skill or every distilled capability.
3. Read `.astraler/state/applied-version` if present. If it names `<previous>`, read that
   release's notes and use `.astraler/releases/<previous>/` as the upstream baseline for
   a semantic three-way comparison. No applied version means a fresh install.
4. Read the live project before planning: root instructions, existing agent/runtime
   configuration, dependency manifests, build/test commands, docs, Git status, and any
   existing Astraler-derived files. Treat live project truth as evidence, not as
   disposable output.

## 2. Build an integration map

Classify candidate material before editing:

- **Reusable harness runtime:** agents, rules, generic skills, governance method,
  scripts, Codex config. Add or upgrade these where applicable.
- **Project-owned truth:** `AGENTS.md`, `CLAUDE.md`, `docs/SYSTEM.md`,
  `docs/INDEX.md`, domain docs, ops skills, environment and deployment instructions.
  Templates are scaffolds for missing files, never authority over existing project truth.
- **Runtime-specific:** Claude Code Markdown/YAML agents and `/skills` stay Claude-native;
  Codex TOML agents and `$skills` stay Codex-native. Do not translate mechanics by analogy.
- **Persistent behavior by runtime:** Codex loads behavioral operating invariants through
  project-owned `AGENTS.md` (routed to `.astraler/AGENTS.harness.md`) and reusable workflows
  through `.agents/skills/`; Claude loads `.claude/rules/*.md` plus its adapters. Codex
  `.rules` files are command execution policy, not a behavioral substitute. When a shared
  invariant changes, update the runtime-neutral role/skill and both always-on routes.
- **Shared role, runtime adapters:** `.agents/roles/dan-implementor.md` is Dan's role
  contract. The Claude wrapper and Codex profile template adapt that contract to their
  runtimes; do not fork their behavior or route visible Dan through a hidden subagent.
- **Optional context:** `docs/governance/distilled/` is a selective role/capability
  library. Preserve it as reference material; do not inject the whole folder into
  always-loaded context.

For upgrades, compare previous upstream → live project → candidate upstream:

- Live matches previous upstream: safe to replace with candidate.
- Live diverged for project-specific reasons: preserve intent and semantically merge the
  candidate's new behavior.
- Candidate removes or supersedes a harness-owned file: remove it only after confirming
  the live file has no unique project value and no references remain.
- Ownership or intent is genuinely ambiguous: record the conflict and ask the owner;
  never resolve uncertainty with blind overwrite.

Before editing, produce a concise map of: files to add, update, merge, preserve, remove,
and questions that truly block safe integration. Continue autonomously when evidence is
sufficient.

## 3. Apply the adaptation

Integrate the smallest coherent result:

1. Keep project instructions and system truth intact. Wire them to harness-owned context
   with a small, clearly marked reference only when needed; do not replace mature project
   docs with templates.
2. On a fresh project with missing `SYSTEM.md` or `INDEX.md`, use the templates only as
   starting shapes, then derive their content from actual code and configuration.
3. Adapt generic placeholders to this project's real commands and boundaries only in
   project-owned files. Keep reusable harness payload generic.
4. Preserve runtime separation and existing project custom agents/skills. Merge useful
   upstream changes rather than multiplying near-duplicate files.
5. Do not touch product behavior. This run installs/adapts the operating harness only.
6. Do not commit, push, merge, change external services, or enable experimental features
   unless the owner explicitly requested that action.

### Codex Dan profile — explicit machine-local provisioning

The candidate owns `.codex/profiles/dan-implementor.config.toml`; the machine-local
destination is `${CODEX_HOME:-$HOME/.codex}/dan-implementor.config.toml`.

1. Compare the tracked template with the destination. Report missing or drifted state.
2. Do **not** create or overwrite the destination without explicit owner confirmation in
   this adaptation session.
3. After confirmation, provision exactly:

   ```bash
   mkdir -p "${CODEX_HOME:-$HOME/.codex}"
   cp .codex/profiles/dan-implementor.config.toml \
     "${CODEX_HOME:-$HOME/.codex}/dan-implementor.config.toml"
   cmp -s .codex/profiles/dan-implementor.config.toml \
     "${CODEX_HOME:-$HOME/.codex}/dan-implementor.config.toml"
   codex --profile dan-implementor features list
   ```

4. The profile must not pin `model` or `model_reasoning_effort`; it inherits the user's
   Codex defaults. A declined or missing confirmation leaves Codex Dan unprovisioned and
   must be recorded as `PENDING` for that runtime, without blocking an installation that
   enables only the Claude adapter.

## 4. Validate by artifact

Run checks proportional to what changed:

- inspect `git diff` and ensure unrelated project work remains untouched;
- parse shell scripts and Codex TOML;
- compare the Codex Dan profile template with its machine-local destination and record
  provisioned, drifted, missing, or declined status;
- confirm Claude skill links resolve and runtime-specific Codex skills are not exposed as
  Claude slash skills;
- confirm both runtime routes preserve the Dan lifecycle: one active slice → one fresh
  `dan:<slice-key>` session/tab/worktree/branch; `/compact` only inside a slice after a
  durable checkpoint; `/clear` never cross-slice reuse; the root leader (Thomas on Claude
  Code) closes the exact returned tab when another tab remains or closes the exact
  root-managed workspace when Dan is last (Herdr cannot close a last tab), before Git
  cleanup after verified merge/approved abandonment; workspace ownership is durable and
  inherited by every parallel slice that reuses it;
- validate dispatch topology for a new workspace (reuse its initial tab/pane, no redundant
  shell), an additional parallel slice in the same project/epic workspace, a long slice
  across compaction, sequential slices, and terminal cleanup with no unexplained Herdr or
  Git survivors;
- verify all referenced files exist and no `{{PROJECT_NAME}}` or generic runtime
  placeholders remain in project-owned entry/truth docs;
- run `check-requirements.sh` and relevant harness smoke checks when available;
- confirm `AGENTS.md`, `CLAUDE.md`, `SYSTEM.md`, and `INDEX.md` still express this
  project's truth rather than package defaults.

## 5. Record the receipt

Only after validation succeeds:

1. Create `.astraler/state/` if needed.
2. Write `<candidate>` to `.astraler/state/applied-version`.
3. Write `.astraler/state/ADAPTATION-REPORT.md` containing:
   - fresh install or upgrade and previous → candidate versions;
   - release-note requirements applied, superseded, or judged not applicable;
   - files added, replaced, semantically merged, preserved, and removed;
   - project-specific decisions and why;
   - validation commands and outcomes;
   - unresolved conflicts or follow-up work.
4. Update `.claude/harness-version` as a compatibility stamp when `.claude/` is part of
   the applied runtime.

If validation or a real ownership conflict remains unresolved, do not advance
`applied-version`. Record the blocker in the report and return a clear `PENDING` verdict.

Finish with `APPLIED` or `PENDING`, the candidate version, the most important integration
decisions, and exact artifact paths.
