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
  Codex TOML agents and `$skills` stay Codex-native; opencode role adapters
  (`.opencode/agents/*.md`) stay opencode-native. Do not translate mechanics by analogy.
- **Persistent behavior by runtime:** Codex and opencode load behavioral operating
  invariants through project-owned `AGENTS.md` (routed to `.astraler/AGENTS.harness.md`
  — opencode reads `AGENTS.md` natively, `CLAUDE.md` fallback) and reusable workflows
  through `.agents/skills/`; Claude loads `.claude/rules/*.md` plus its adapters. Codex
  `.rules` files are command execution policy, not a behavioral substitute. When a shared
  invariant changes, update the runtime-neutral role/skill and every always-on route.
  opencode role adapters need no machine provisioning — `.opencode/agents/` files are
  project-tracked and staged by install.
- **Shared roles, runtime adapters:** `.agents/roles/dan-senior.md` (slice lead) and
  `.agents/roles/james-dev.md` (executor) are the slice-team role contracts; role →
  runtime/model/effort lives in the owner-editable `.agents/orchestrator.md` (the single
  owner — role contracts never hardcode models; Thomas reads it at session start and asks
  + scaffolds when missing; per-role runtime mixing within one slice is legal). The
  Claude wrappers and Codex profile templates adapt those contracts to their runtimes; do
  not fork their behavior or route the visible slice through a hidden subagent. Preserve
  an existing project's tuned orchestrator.md values on upgrade — merge new rows/columns,
  never reset owner tuning. **Structure follows the template:** on upgrade, rewrite the
  project's orchestrator.md to the candidate's slim shape carrying the tuned row values
  over; a local note whose law now has an upstream owner (ledger/skill/template header)
  is superseded — remove it and record that in the receipt; a local note with NO upstream
  owner becomes a PORT-BACK candidate (kept or ported, never silently dropped).
- **0.9.0 rename map (upgrades from ≤0.8.1):** role `dan-implementor` split into
  `dan-senior` (lead, formerly the whole build role) + new `james-dev` (executor);
  agent `rin-pr-reviewer` → `rin-reviewer`; skill `dispatch-dan` → `dispatch-slice`; tab convention `dan:<slice-key>` →
  `slice:<slice-key>` with panes `dan:<slice-key>` + `james:<slice-key>`. Migrate live
  references semantically; remove superseded harness-owned files only after confirming no
  unique project value and no remaining references. The standalone end-of-phase Codex
  gates are absorbed into Rin's milestone gates (`mode=adversarial` / `mode=code-review`
  with a cross-vendor arm + vendor recording); do not keep a second independent Codex
  gate layer.
- **0.11.0 token diet:** the always-on rules (`.claude/rules/*.md`), the Thomas/Rin
  persona files, and `AGENTS.harness.md` were compressed with zero semantic change.
  On upgrade, replace these harness-owned bodies wholesale; REPORT any project-local
  additions found in them and carry the additions over rather than silently dropping
  them. Do not re-expand them: `docs-staleness-audit.sh` AXIS 4 enforces their word
  budgets.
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

### Codex role profiles — explicit machine-local provisioning

The candidate owns `.codex/profiles/thomas-leader.config.toml`,
`.codex/profiles/dan-senior.config.toml`, `.codex/profiles/james-dev.config.toml`, and
`.codex/profiles/rin-reviewer.config.toml` (new in 0.12.0 — the gate's pane launcher);
the machine-local destinations are the matching
`${CODEX_HOME:-$HOME/.codex}/<name>.config.toml` files. A machine-local
`dan-implementor.config.toml` from ≤0.8.1 is superseded — report it and ask the owner
whether to remove it.

1. Compare each tracked template with its destination. Report missing or drifted state.
2. Do **not** create or overwrite a destination without explicit owner confirmation in
   this adaptation session.
3. After confirmation, provision exactly (repeat per profile):

   ```bash
   mkdir -p "${CODEX_HOME:-$HOME/.codex}"
   cp .codex/profiles/dan-senior.config.toml \
     "${CODEX_HOME:-$HOME/.codex}/dan-senior.config.toml"
   cmp -s .codex/profiles/dan-senior.config.toml \
     "${CODEX_HOME:-$HOME/.codex}/dan-senior.config.toml"
   codex --profile dan-senior features list
   cp .codex/profiles/james-dev.config.toml \
     "${CODEX_HOME:-$HOME/.codex}/james-dev.config.toml"
   cmp -s .codex/profiles/james-dev.config.toml \
     "${CODEX_HOME:-$HOME/.codex}/james-dev.config.toml"
   codex --profile james-dev features list
   cp .codex/profiles/rin-reviewer.config.toml \
     "${CODEX_HOME:-$HOME/.codex}/rin-reviewer.config.toml"
   cmp -s .codex/profiles/rin-reviewer.config.toml \
     "${CODEX_HOME:-$HOME/.codex}/rin-reviewer.config.toml"
   codex --profile rin-reviewer features list
   ```

4. Provision `thomas-leader.config.toml` the same way (it mirrors the thomas fallback
   codex fallback row) so a Codex root can carry the leader contract explicitly.
5. The profiles mirror `model` and `model_reasoning_effort` from the matching codex
   row in `.agents/orchestrator.md` (the single owner of role → runtime/model/effort — a
   profile that drifts from its row is drift to report). A declined or missing
   confirmation leaves the Codex side unprovisioned and must be recorded as `PENDING`
   for that runtime, without blocking an installation that enables only the Claude
   adapter (single-provider mode).

## 4. Validate by artifact

Run checks proportional to what changed:

- inspect `git diff` and ensure unrelated project work remains untouched;
- parse shell scripts and Codex TOML;
- compare all four Codex role profile templates (thomas-leader, dan-senior, james-dev, rin-reviewer)
  with their machine-local destinations, verify they match their
  `.agents/orchestrator.md` codex rows, and record provisioned, drifted, missing, or
  declined status;
- confirm `.agents/orchestrator.md` exists with a resolvable ACTIVE row for thomas,
  dan-senior, james-dev and rin-reviewer, and resolvable FALLBACK rows for thomas,
  dan-senior and james-dev (Thomas asks the owner and scaffolds when missing); that a
  mixed-runtime slice (per-role runtimes differing) dispatches correctly; and that
  single-provider mode resolves the roles that HAVE a fallback from that table, with the
  degradation reported, never silent;
- **`rin-reviewer` must have NO fallback row — an absent row is the CORRECT state, and
  adaptation must PRESERVE it, never regenerate it.** The gate is a Herdr pane on the root
  provider's runtime and no Codex or opencode adapter can host it, so any fallback would
  name a runtime that cannot gate. Claude unavailable → STOP and ask the owner. A project
  that has re-added the row has REGRESSED; report it. (This exempts the fallback ROW only.
  `.codex/profiles/rin-reviewer.config.toml` is still a shipped template that adaptation
  compares like the other three — it is the pane launcher for the day the trade is
  revisited, and its absence from the machine is a normal declined/missing status, not a
  defect.)
- confirm every row is executable through its role's real dispatch path on this root
  (FW-030): Rin's Runtime matches the root runtime, and a rin row mismatching it — or
  naming a runtime that cannot host the gate — is refused at dispatch with an FW-030
  report, never silently substituted;
- confirm the upgrade receipt contains the `## PORT-BACK candidates` section (possibly
  empty);
- **conformance gate (upgrade is not APPLIED without it):** diff every harness-owned
  file in the project against its candidate template in `.astraler/releases/<version>/`;
  every difference must be explained in the receipt (carried local addition, recorded
  PORT-BACK candidate, or owner-approved deviation). An unexplained difference fails the
  upgrade — report it instead of declaring APPLIED. (`orchestrator.md` row VALUES are
  owner-owned and exempt; its structure is not);
- verify the installed project against the runtime parity map (package README /
  `AGENTS.harness.md`): every role reaches its outcome on every configured runtime
  through the mapped surfaces — including the opencode column — and report any asymmetry
  the map does not name as a defect rather than normalizing it;
- when the project uses opencode (CLI present or orchestrator.md assigns roles to it):
  confirm the four `.opencode/agents/` adapters are staged and appear in
  `opencode agent list --pure` run from the project root (`--pure` skips external
  plugins that can filter project agents out of the listing), and that an opencode row derives a
  valid launcher (`opencode --agent <role> -m <provider/model> --auto` — the persistent
  TUI form; `run` cannot host a message-less executor and `--variant` is unreachable, so
  every opencode Effort cell MUST be blank and a non-blank one is a misconfigured row →
  STOP and ask the owner); a missing opencode CLI is not a failure — the runtime is optional;
- confirm Claude skill links resolve and runtime-specific Codex skills are not exposed as
  Claude slash skills;
- confirm both runtime routes preserve the slice lifecycle: one active slice → one fresh
  slice tab `slice:<slice-key>` (Dan pane `dan:<slice-key>` + James pane
  `james:<slice-key>`, James the only writer) over one worktree/branch; `/compact` only
  inside a slice after a durable checkpoint (both sessions); `/clear` never cross-slice
  reuse; the root leader (Thomas on Claude Code) closes the exact returned slice tab
  (retiring both panes) when another tab remains or closes the exact root-managed
  workspace when the slice tab is last (Herdr cannot close a last tab), before Git cleanup
  after verified merge/approved abandonment; workspace ownership is durable and inherited
  by every parallel slice that reuses it;
- validate dispatch topology for a new workspace (reuse its initial tab/pane, no redundant
  shell), Dan's James-pane creation in the same tab, an additional parallel slice in the
  same project/epic workspace, a long slice across compaction, sequential slices, and
  terminal cleanup with no unexplained Herdr or Git survivors;
- confirm Rin's milestone gates are wired on every configured runtime (adversarial plan gate,
  code-review PR/epic gate) with the cross-vendor arm always calling the OTHER vendor, an
  unavailable vendor recorded as `cross-vendor arm: NOT RUN — <reason>` and closed only on
  explicit owner acceptance (never a same-vendor lens standing in), and the vendor that
  actually ran recorded in gate reports — and that no standalone end-of-phase Codex gate layer
  survives as an independent requirement;
- confirm the gate laws survived adaptation on EVERY runtime, since a project can
  pass every check above while still gating once per milestone: **both gates LOOP** to real-
  findings-exhausted (no project text says a plan gate resolves findings once), **the root
  leader — never Rin — fires the arm** after the loop converges and fills its vendor field.
  A local adapter still telling Rin the arm is his is a live defect, not drift: it fires the
  arm every round and burns the ≤2 cap;
- confirm the 0.12.1 gate FORM, which supersedes 0.12.0's lookup: **Rin is ALWAYS a Herdr
  gate pane** in its own `gate:<artifact-key>` tab + detached worktree, the Agent-tool
  subagent is **not a legal gate form anywhere**, and no pane possible is a STOP rather
  than a substitution. A project still carrying the lookup gates its PLANS invisibly —
  the lookup's question has no referent before a slice exists, so it always chose the
  subagent (FW-033). Confirm too that **Rin writes its report to one path OUTSIDE every
  git checkout** (`${TMPDIR:-/tmp}/…`, never bare `/tmp`) and prints only the headline to
  the pane; that the report path carries a **random per-dispatch token**, so the leader's
  check is existence + non-empty at a path only this dispatch knows (there is NO mtime or
  `stat` comparison — the token IS the freshness proof, and a project still doing an mtime
  check has an older mechanism); that setup is fail-closed and the temp root is verified
  absolute and outside the repo root; and that collection **refuses to overwrite an
  existing destination** rather than clobbering it;
- confirm no ACTIVE gate guidance or GATE adapter still says Rin "never writes a file".
  Scope that scan the way the floors are scoped: **non-gate adapters and append-only
  historical material are exempt as categories** — a reviewer that closes no milestone
  correctly returns inline, and ledger entries record what was true when promoted;
- confirm `.codex/profiles/rin-reviewer.config.toml` is present, no
  `plan-challenger` survives, and
  every Rin report carries the required GREEN-mutation section;
- confirm the Codex-runtime skills are **ARM-ONLY** — neither `codex-plan-gate` nor
  `codex-review-with-rin` dispatches a reviewer, since a Codex root cannot host the loop;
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
   - a **`## PORT-BACK candidates`** section — REQUIRED on every upgrade, possibly
     empty: for each live project file found semantically AHEAD of the candidate
     template (a local law, constraint, or fix upstream lacks), name the file, the
     improvement, and why upstream lacks it. The final report must tell the owner to
     carry these to the package repo (two-way sync: neither side may silently drift);
   - validation commands and outcomes;
   - unresolved conflicts or follow-up work.
4. Update `.claude/harness-version` as a compatibility stamp when `.claude/` is part of
   the applied runtime.

If validation or a real ownership conflict remains unresolved, do not advance
`applied-version`. Record the blocker in the report and return a clear `PENDING` verdict.

Finish with `APPLIED` or `PENDING`, the candidate version, the most important integration
decisions, and exact artifact paths.
