---
doc: working-method
status: stable
owner: workspace-maintainers
last-reviewed: 2026-07-16
applies-to: workspace
lang: en
---

# Working Method — how an AI agent operates here

The operating playbook: communication, build discipline, the product workflow, the review
gates, delegation, long-running work. Technique only — project rules live in
[`rules.md`](rules.md); doc authority in [`truth-model.md`](truth-model.md). **Role
contracts (who does what) live in the agent files — neutral Dan in
`.agents/roles/dan-implementor.md`, Thomas and Rin in `.claude/agents/` — this doc points
at them and does not restate them.**

## 1. Communication — concise, substance verbatim

- Agent↔agent payloads (briefs/results, Codex handoffs) **terse** — pure context cost.
- **Every technical fact, code block, command, path, error string stays verbatim** —
  compress style, never substance.
- Write normally (full sentences) for: owner-facing reports (Vietnamese, plain language,
  conclusion first), security warnings, irreversible-action confirmations, multi-step
  sequences where terseness risks misread.

## 2. Build & command discipline

- **Smallest working build.** YAGNI → stdlib → native platform → already-installed dep →
  one line → minimum code. No speculative abstraction; deletion over addition. A deliberate
  shortcut names its ceiling in a normal comment.
- **Command output narrow.** Specific build/test/git/diff commands; `rg` for exact search.
- **Navigation freshness (FW-005).** Rewriting an always-loaded entry-doc (`CLAUDE.md`,
  `AGENTS.md`) shorter → diff old vs new and re-home any unique line not covered by the
  imported targets. New canonical doc → register it in `docs/INDEX.md`. Both *before* the
  PR gates.
- **Branch → PR → Review, always.** One slice → one short-lived branch off `main` → one PR
  → gates (§4, rules §3) → merge when clean. **Never commit product code straight to
  `main`** (discipline rule, no local hook — owner 2026-07-12; the machine tier if ever
  needed is GitHub branch protection). Keep each PR diff small enough to converge in one
  (or few) review passes — a gate that won't converge is usually a too-big-diff signal,
  split the branch (FW-007).
- **Design tokens are law.** Never re-hardcode a size/spacing/color/variant a sibling
  already parametrizes; missing token → add it to the one owner and point callers at
  intent. Enforced projection: `docs/stakeholder/design-guidelines/frontend-gate-rubric.md`.
  `/simplify` (§3) is the safety net.

## 3. Product cycle — issue-driven, one vertical slice at a time

Bare-name skills (the shared `.agents/skills/` set) drive product work from the tracker
(local markdown under `.scratch/<feature-slug>/`; config → [`docs/agents/`](../agents/)).

| Phase | Skill / owner | When |
| :--- | :--- | :--- |
| **Align** | `grilling` (agent-operated, §3a) | fuzzy intent / high risk — interrogate till every branch resolves |
| **Investigate** | `research` | facts missing before Align/Specify |
| **Specify** | `to-spec` → `to-tickets` (agent-operated, §3a; `request-refactor-plan` for refactors) | feature-scale work → spec → tracer-bullet tickets under `.scratch/<slug>/issues/` |
| **Plan gate** | ONE Codex adversarial pass at plan END (§4), run by Thomas | **EVERY plan/spec/design before build — no plan goes to build ungated; resolve findings once, no re-gate loop** |
| **Triage** | `triage` | label state machine (`docs/agents/triage-labels.md`) |
| **Prototype (customer UI)** | party-mode · `design-an-interface` · `prototype` | customer-facing surfaces, between to-tickets and Build; review with stakeholder before Build |
| **Build** | **Dan** — contract in `.agents/roles/dan-implementor.md` | Thomas dispatches one fresh visible `dan:<slice-key>` Herdr session/tab + isolated worktree/branch per slice through the current runtime adapter; Dan owns the full loop: tdd at agreed seams → repo-root full typecheck + tests green (e.g. `pnpm -r typecheck` + `pnpm -r test`; per-package green ≠ enough, FW-017) → runtime-native simplify → docs-sync → Standards/Spec author self-review → push artifact |
| | `diagnosing-bugs` · `qa` | reproduce→minimize→fix / conversational bug report → issues |
| **Design** | `domain-modeling` · `ubiquitous-language` · `codebase-design` | language + domain model (`docs/agents/domain.md`) |
| **Simplify** | `/simplify` on the slice diff | after Build, before PR. Behavior-preserving clean pass; **mandatory for every product-code slice** (doc-only/test-only may skip, named in the PR) |
| **Review** | **Rin** (contract in `.claude/agents/rin-pr-reviewer.md`) + Thomas | Rin reviews independently from the author on the explicit `<base>...<branch>` diff + PR checklist; Dan fixes findings without approving its own work; when it converges, Thomas runs **ONE cross-runtime/cross-vendor final review on the final SHA** (end-of-review, §4), verifies by artifact, owns merge |
| **Browser-verify (UI slices)** | `agent-browser` on the dev server | **MANDATORY before declaring a UI slice done.** Green tests don't prove rendering — open the actual page in the `<profile>` session, exercise the changed surface, screenshot/measure (`getBoundingClientRect`) before merge |

Skills own the generic process; `rules.md` owns only project-specific rules.

### 3a. Workflow operation — agent-operated, agent as owner-proxy (owner 2026-07-13)

`grilling`, `to-spec`, `to-tickets`, `wayfinder` are **run by the agent, not typed by the
owner**: the agent follows the skill's SKILL.md recipe by hand (their
`disable-model-invocation: true` stays — they're not Skill-tool callable) and answers each
question **as owner-proxy** from packaged intent (persona, memory, recorded decisions),
then digests the output for the owner. **Escalate genuine owner decisions** — irreversible
forks, product-vision/customer calls, money/external risk — compressed, with a
recommendation. A skill's own "this decision is mine" marker is a strong escalate signal.
Every proxied/escalated decision is recorded in the issue/ADR the workflow produces (owner
can veto after the fact). Where a vendored skill's text mandates human-in-the-loop answers,
this decision supersedes it as default posture; do not edit the vendored files.

**Entry ladder — pick the lowest rung that fits:**

| Rung | Use when |
| :--- | :--- |
| Straight-to-issue + Build | small, well-understood, ≤1 slice |
| `grilling` | fuzzy intent or high risk |
| `to-spec` | feature-scale, multiple slices |
| `to-tickets` | slices need explicit ordering/blocking edges |
| `wayfinder` | epic whose shape is genuinely unknown (rare) |

The review gates (§4) stay unweakened regardless of who ran the upstream workflow.

## 4. Review gates — Codex (cross-vendor) + fresh-context Claude review

Reviewer ≠ author because review runs **outside the authoring context**: Codex is a
different vendor; the Claude lens is a fresh context that never sees the author's
self-report. **Codex frequency rule (owner 2026-07-16): ONE independent Codex pass at the
END of a phase, never inside an iteration loop** — continuous cross-vendor Codex gates
stalled delivery; Dan's selected author runtime plus Rin's fresh Claude context carry the
in-loop work. Per slice pipeline Codex runs at most 2×:

1. **Plan gate (end of plan, every plan).** Hand the finalized plan/spec/design to Codex
   for ONE **adversarial** pass — attack it: wrong assumptions, missing cases, simpler
   design, hidden coupling. Deterministic scoping: **commit the plan file first**
   (`.scratch` state commits are gate-exempt, §7), run with `--base <ref>`; focus text is
   advisory, NOT a scope filter. Record the outcome **in the plan file** under
   `## Plan gate` (date, verdict, each finding fix/wontfix-with-reason) — resolve once,
   then build. No plan re-gate loop.
2. **PR gate (end of review, every slice).** Dan performs a runtime-native Standards/Spec
   author self-review, then Rin performs an independent fresh-context review (fix loop
   Rin↔Dan; author never approves its own work). When that converges, **ONE
   `/codex:review --base <ref>`** on the
   final SHA before merge. Fix findings → merge; re-gate only for a structural fix
   (Thomas's judgment, not a loop). Doc-only governance diffs: ONE Codex pass + human
   accept, `/code-review` not required (rules §5/§7).

| Command / tool | Does | Call when |
| :--- | :--- | :--- |
| `/codex:adversarial-review [--base] [focus]` | challenge review — attacks approach/assumptions; sees untracked files | every plan/spec/design before build; design-risk passes |
| `/codex:review [--base <ref>]` | Codex diff review vs local git state | every PR before merge; governance-change gate |
| `/code-review [PR#]` | Claude fresh-context review of the PR diff | every PR before merge, alongside Codex |
| `/codex:rescue` | investigation/fix handoff to Codex | stuck / deep root-cause — **never as the review gate** |
| `/codex:status` / `result` / `cancel` | job control for background runs | long reviews `--background` |
| `codex exec review --base <ref>` (raw CLI) | same review outside the plugin runtime | **fallback only** (raw exec has hung where the runtime succeeded) |

**Invocation mechanics (runtime path, argv/quoting gotchas, intent-loaded focus text,
outcome recording) → the `/codex-gate` project skill** — the single owner of the HOW;
don't gate from memory. **Review ≠ rescue** — never gate via `/codex:rescue`. Name note:
`/code-review` = the built-in PR-diff reviewer; the matt-pocock `code-review` skill is
deliberately not symlinked (its two-axes philosophy lives on as Dan's author self-check).

## 5. Delegation — personas + model ladder

**Role contracts live in the agent files** (single owners — do not restate elsewhere):

- **Thomas** (`.claude/agents/thomas-leader.md`) — root leader/PM: align → plan → plan gate
  → dispatch → watch/steer via herdr → verify by artifact → merge + Herdr/Git cleanup.
- **Dan** (`.agents/roles/dan-implementor.md`) — runtime-neutral dev-team role: builds the
  slice in one fresh visible **`dan:<slice-key>` Herdr tab/session** in its own
  worktree/branch; the Claude and Codex launchers are adapters of this one contract. Dan
  owns the build loop and author self-review, never the independent approval.
- **Rin** (`.claude/agents/rin-pr-reviewer.md`) — independent PR review: Agent-tool
  subagent, `subagent_type: "rin-pr-reviewer"` + always `isolation: "worktree"`.

**Dispatch mechanics live in the project skills** (single owners of the HOW):
`/dispatch-dan` (one slice/session/worktree/branch; workspace = project/epic, tab =
`dan:<slice-key>`; watcher + explicit Herdr/Git cleanup), `/review-with-rin` (context brief +
fix loop), `/codex-gate` (§4). Ops recipes: `/run-local-dev` · `/browser-test` ·
`/deploy-prod` (never-wipe-prod-DB floor; runbook truth stays in `docs/local-dev.md` /
`docs/deploy.md`).

**Worktree isolation is UNCONDITIONAL** for every spawned agent that can run
state-changing git (`.claude/rules/agent-worktree-isolation.md`, FW-016) — never the
shared main checkout.

Thomas's own subagents stay limited to **reads/searches/advisory**: a fork subagent keeps
context; `general-purpose`/`Explore` start clean for fan-out — but for mapping THIS
repo's code, **`code-scout` beats the generic `Explore`** (it loads the area's
`CODE-MAP.md` first, so it's cheaper and terrain-aware; `Explore` is for searches that
aren't plan-terrain mapping); **`governance-advisor`**
(read-only, haiku) is the standing drift-check — consult before acting when unsure which
skill/doc/invariant owns a thing.

**Plan from the codemap first, then scout the terrain (owner 2026-07-17 — token thrift):**
never plan from memory, and never re-map from raw code what the codemap already owns.
The codemap has two layers: **WHY** — `docs/SYSTEM.md` module table + `docs/modules/*.md`
(behavioral prose); **WHERE** — per-app **`apps/<app>/CODE-MAP.md`** (files · seams ·
flow · gotchas, ≤1 page, "code>map · map points, grep confirms"; skeleton
`scripts/gen-code-map.sh`, prose curated, kept honest by docs-sync rules §2).
Sequence: (1) load the owning module doc(s) via `docs/INDEX.md` → `docs/SYSTEM.md` module
table → `docs/modules/*.md` (near-zero cost, no subagent); (2) dispatch the NARROW
**`code-scout`** via the **`/code-scout`** skill (haiku; brief + report contract live
there) to MAP the current state of the exact area the plan touches — files, seams, flow —
cross-checking the codemap's claims in passing; (3) write the plan from both, citing them.
A plan from the codemap alone inherits doc drift (truth-model §1: code is behavior truth);
a broad from-scratch survey re-buys what the module docs already paid for.

**Model per dispatch — set explicitly, don't inherit Opus:**

| Work | Model |
| :--- | :--- |
| Dan — dev-team build | Claude adapter: **Sonnet**; Codex adapter: inherit configured default |
| Rin — PR review | **Sonnet** |
| General delegated tasks (search+synthesis, doc edits) | **Sonnet** |
| Light read/locate/mechanical | **Haiku** |
| Brainstorming, planning, hard debugging | **Opus** (reserve) |
| Review / second-pass defect lens | **Codex** (§4, its own runtime) |

**Deploy** runs from the local checkout via the project's deploy tooling (`/deploy-prod`
skill → [`docs/deploy.md`](../deploy.md)), on owner instruction, from merged `main` only.
(Lesson kept: a "deploy agent on the production server" paragraph once survived as a relic
ported from a sibling project whose infra didn't even have a server to ssh into — audit
ported runbooks against the actual infra; removed 2026-07-17.)

## 6. Framework self-improvement

The frame fixes the frame: capture friction in the ledger → propose the smallest change →
ONE Codex pass + human accept → promote to a binding surface. Full rule (incl. stop
conditions): **`rules.md` §7**. Ledger:
[`memory/recurring-failure-modes.md`](memory/recurring-failure-modes.md).

## 7. Long-running work — surviving sessions and compaction

1. **The epic state file is the resume contract.** Every epic:
   `.scratch/<feature-slug>/` with `PRD.md`, `issues/`, and a current **`STATUS.md`** —
   sections, terse: **Now** (slice in flight, branch/PR, next action) / **Done** (merged
   slices, one line each) / **Next** (ordered queue) / **Blockers** / **Decisions**.
   Update at every slice boundary and before ending a session. A new session re-grounds
   from `STATUS.md` + `git log` FIRST — never from conversation memory. `STATUS.md` edits
   are gate-exempt and commit directly on the epic branch (never `main`).
2. **Slices are the checkpoints.** A long task is a chain of small branch→PR→merge
   slices; merged PRs are the durable progress. Stopping mid-slice → commit WIP to the
   slice branch + record the exact resume point in `STATUS.md` → Now.
3. **Context is slice-scoped.** One Dan session handles one slice. Before manual
   `/compact`, record branch/SHA, acceptance progress, exact checks, blockers, and next
   action in the configured issue/`STATUS.md`/handoff artifact; after manual or automatic
   compaction, re-ground from that artifact + `git log` + the current diff. `/clear`
   starts a fresh chat and is never continuation, worktree rebinding, or cross-slice reuse;
   Thomas dispatches a fresh Dan session/tab/worktree for the next slice.
4. **Terminal cleanup is a checkpoint too.** After artifact verification and verified
   merge or explicit owner-approved abandonment, Thomas inspects the exact returned
   workspace/tab IDs. Herdr cannot close the last tab: close the Dan tab when another tab
   remains; when Dan is last, close the exact root-managed workspace only if no owner
   resource remains; otherwise STOP for an owner decision. Workspace ownership is a durable
   project/epic record inherited by every parallel slice, not a property of whichever slice
   finishes last. Verify the Dan pane is gone, then retire the worktree and branch.
   Sequential slices may share a project/epic workspace, never a Dan session. Any retained
   Herdr or Git resource records its owner, reason, and next action.

Epic whose SHAPE is unknown → `wayfinder` (agent-operated, §3a): map the unknown as
investigation tickets, resolve until clear, then the normal to-spec → to-tickets → build
loop. Background/scheduled autonomous runs are not part of this protocol — work advances
by explicit sessions against the state file.
