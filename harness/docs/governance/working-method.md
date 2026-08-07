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
contracts (who does what) live in the agent files — neutral Dan and James in
`.agents/roles/dan-senior.md` / `.agents/roles/james-dev.md`, Thomas and Rin in
`.claude/agents/` — this doc points at them and does not restate them. Role →
runtime/model/effort lives in the owner-editable `.agents/orchestrator.md`.**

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
  needed is GitHub branch protection). Keep each PR diff small enough to REVIEW WELL —
  guidance about DIFF SIZE, not a cap on review rounds, which are uncapped. A gate that
  won't converge (different pre-existing findings each round) is a too-big-diff signal:
  split the branch, and take persistent non-convergence to the owner (FW-007).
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
| **Plan gate** | Rin `mode=adversarial` at plan END (§4), dispatched by Thomas, re-gating each revision | **EVERY plan/spec/design before build — no plan goes to build ungated; loop until REAL findings are exhausted, then the cross-vendor arm, then build** |
| **Triage** | `triage` | label state machine (`docs/agents/triage-labels.md`) |
| **Prototype (customer UI)** | party-mode · `design-an-interface` · `prototype` | customer-facing surfaces, between to-tickets and Build; review with stakeholder before Build |
| **Build** | **Dan + James** — contracts in `.agents/roles/dan-senior.md` / `james-dev.md` | Thomas dispatches one fresh visible slice tab `slice:<slice-key>` (Dan lead pane + James executor pane) + isolated worktree/branch per slice, each role on the runtime/model/effort its `.agents/orchestrator.md` row names (mixing legal); Dan orchestrates: micro-briefs to James (the only writer) → tdd at agreed seams → repo-root full typecheck + tests green (e.g. `pnpm -r typecheck` + `pnpm -r test`; per-package green ≠ enough, FW-017) → Dan's simplify + code-review findings applied by James → docs-sync → push on Dan's approval |
| | `diagnosing-bugs` · `qa` | reproduce→minimize→fix / conversational bug report → issues |
| **Design** | `domain-modeling` · `ubiquitous-language` · `codebase-design` | language + domain model (`docs/agents/domain.md`) |
| **Simplify** | Dan's simplify lens on the slice diff — findings James applies; where the lens IS a writing tool (Claude Code's `/simplify`), James RUNS it on Dan's direction and Dan reviews the diff (FW-031) | inside Build, before PR. Behavior-preserving clean pass; **mandatory for every product-code slice** (doc-only/test-only may skip, named in the PR) |
| **Review** | **Rin** (contract in `.claude/agents/rin-reviewer.md`) + Thomas | Rin gates independently from the slice team on the explicit `<base>...<branch>` diff + PR checklist (`mode=code-review`), looping per SHA; **Thomas** fires the cross-vendor arm on the final SHA once the loop converges (end-of-review, §4) and records which vendor ran; Dan directs James to fix findings without approving their own work; Thomas verifies by artifact, owns merge |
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

## 4. Review gates — Rin-owned milestones, cross-vendor by preference

Reviewer ≠ author because the gate runs **outside the authoring context**: Rin is a fresh
isolated context that never sees the slice team's self-report, and the gate's cross-vendor arm
prefers the other vendor's runtime. **Formative vs summative:** Dan's in-loop senior
review of James's increments is author-side quality control and never counts as a gate;
Rin fires at milestones only. **Frequency rule (owner 2026-07-16): the cross-vendor arm
runs at the END of a phase, never inside an iteration loop** — continuous cross-vendor
gates stalled delivery; Dan's formative loop carries the in-loop work. The arm has two
legal points, and at each one it runs at most twice: the first pass always, a second ONLY
when the first produced BLOCKING findings, re-reviewing the **FULL artifact** rather than
just those findings, because a fix can introduce defects of its own (owner 2026-08-05).

**Rin's own gate, by contrast, LOOPS at both points**, and the arm opens only after that
loop converges. Rin re-gates each revision until findings are exhausted; **the loop
terminates on REAL FINDINGS EXHAUSTED, not on the gate being satisfied** — a reviewer can
always produce one more finding, so "loop until the gate is happy" has no natural stop and
hands the merge decision to the gate. Rin ADVISES and labels each finding blocking /
non-blocking; **THOMAS classifies which are real** and DECIDES; Dan DIRECTS. **A round
yielding no blocking finding closes the loop**, and **wontfix-with-a-recorded-reason is a
legitimate exit** — the self-check is that *the reason must survive being written down*.
There is NO round cap: rounds are cheap and were measured productive seven deep. But
rounds that stop CONVERGING (a finding returning after its fix, or each round opening more
than it closes) mean the artifact or the brief is wrong.

**Non-convergence triage — measure the ARTIFACT before you split the WORK.** The
too-big-diff rule (FW-007) points at the slice, and applied blindly to a plan gate it
splits the wrong thing. First ask whether the artifact is GROWING: **a growing artifact
with a flat finding count means the fixes are ADDITIVE, and the remedy is to CUT, not to
split** — move the argument out of the decisions and into the gate record, where "the
earlier version said X and that was wrong" belongs. Measured in a consuming project:
7 → 9 → 9 blocking findings while the plan grew 272 → 497 lines (+83%) in one round,
because every finding was answered by adding text; the next revision folded all nine and
came out 103 lines SHORTER. A slice split was tried first and the owner reversed it — the
slice was one slice, the PLAN was the oversized artifact. Only if cutting also fails to
converge is the work itself too big. Then **escalate to the OWNER, never to a counter**.

**Relay detector.** "Rin ADVISES, the dispatcher classifies" has an observable failure:
**a dispatcher who has not rejected or deferred a single finding across multiple rounds is
not classifying, they are relaying** — the same defect as an unclassified gate, wearing
diligence. Measured: 35 findings accepted and 0 overruled across three rounds before
anyone noticed. Count overrules per gate; a run of zero is a prompt to re-read as a judge.

Findings route `Rin → Thomas → Dan → James` and answers return the same
way — **Rin and Dan never communicate directly** (owner): one link per hop, and the middle
link is a judgement, not a relay (a raw findings list is not a work order, and a reviewer
that can direct the build steers what it later judges).

### The gate report — this section owns the schema

Every Rin adapter on every runtime points HERE rather than restating a shorter version.

**No Rin writes inside ANY git checkout. On the pane path — the only gate path — Rin
writes exactly ONE file, outside every checkout, at the absolute path the dispatch brief
names.** The reason is MECHANICAL and independent of permissions: Rin runs in a detached
gate worktree the dispatcher deletes at cleanup, so a file written THERE is untracked,
makes `git worktree remove` refuse, and is destroyed with the tree; and the dispatcher's
own checkout is not Rin's to touch. A path outside both violates neither, which is what
makes the transfer possible at all.

The path lives under **`${TMPDIR:-/tmp}/astraler-gates/`, never bare `/tmp`**: `/tmp` is
`1777` and directories created under it are world-readable, while `$TMPDIR` is per-user
`0700`. Gate reports quote production measurements and code, so they are **evidence
artifacts** and `no-secrets-in-exports` (FW-015) binds them; the dispatcher creates the
directory with an explicit `chmod 700` rather than trusting inheritance, and every setup
step is fail-closed — setup that "ran" but did not land is the same defect the collection
check exists to catch. The dispatcher also verifies the path is ABSOLUTE and does not lie
under the repo root, since a repo-internal temp dir would put the report where cleanup
deletes it. (Symlinked temp dirs and sibling worktree roots are knowingly unhandled.)

**The TEMP filename carries a random per-dispatch token**, which is what makes the
collection check honest: the path cannot pre-exist, so **existence at it proves this
dispatch produced it** — no mtime comparison, and so no dependency on `stat -f` (BSD)
versus `stat -c` (GNU). It also makes concurrent dispatchers safe: two roots gating the
same SHA get different paths and cannot delete or collect each other's reports. Generating
it needs `pipefail`, not just `set -e`: a mid-pipeline failure otherwise yields an EMPTY
token and collapses the path back to the deterministic form the token exists to prevent —
validate its length before use.

**The DURABLE destination is deliberately NOT tokenized**, because that directory is the
human-readable gate history; collection therefore **refuses to overwrite** an existing
destination and takes the collision to the owner rather than disambiguating it.

**To the PANE, Rin prints only the headline** — verdict line, blocking / non-blocking
counts, one line per blocking finding. A pane cannot hand back more than its VISIBLE ROW
COUNT — whatever that pane's height happens to be, with no `--lines` value or `--source`
exceeding it, and the read reporting success either way. That is why the artifact travels
as a file and the pane carries the headline: the pane makes the gate OBSERVABLE, it does
not transport the verdict.

Permissions still matter, in one direction: a runtime whose permissions deny ALL writes
cannot write even outside a checkout, so it **cannot serve a pane gate** — such a
`rin-reviewer` row is a MISCONFIGURED ROW to report to the owner (FW-030), not a form to
work around. opencode's adapter sets `edit: deny` and is denied outright; Codex's SUBAGENT
adapter is `sandbox_mode="read-only"` and is no longer a gate form, while its PANE profile
sets no `sandbox_mode` at all, leaving that posture UNVERIFIED — measure it before relying
on it either way. Sandboxes are not widened
for this (owner 2026-08-06): the enforced read-only posture is what makes those reviewers
worth having, and Codex's role in this method is the cross-vendor ARM, which the dispatcher
fires and which needs no write from Rin. In practice the Rin LOOP therefore requires a
Claude root today. On Claude, Rin's restraint is CONTRACT, not enforcement — its `tools:`
grant Bash, and Bash writes — so never let a guarantee rest on the Claude case (FW-031).

The dispatcher then copies that file to `.scratch/<epic>/gates/<artifact-key>-<short-sha>.md`
in the checkout IT owns, BEFORE cleanup: **verify it exists and is non-empty, copy, verify
the copy, then delete only the file this dispatch created.** Missing or empty → FAILED
gate, re-dispatch with a fresh token; never reconstruct a partial report from the pane.
Whether `.scratch/<epic>/gates/` is committed is the project's call (`.scratch/` is commonly
gitignored; tracking it deliberately means applying `no-secrets-in-exports`).

Required fields: (a) mode + reviewed head SHA + base (or plan path + base); (b) the
independent verdict; (c) for `mode=code-review`, the 8-item PR checklist — Spec/AC,
Correctness, Tests, Reuse/simplify, frontend, doc, codemap, Safety floors — every item
ticked or N/A, silence is not a tick. **"Reuse/simplify" asks TWO things and both must be
answered: did the mandatory simplify pass actually RUN on this slice (check the ARTIFACT, not
the record), and is the diff clean by the lens.** The ARTIFACT is named and mechanical:
`git log --oneline <base>..<head> --grep '^simplify(slice):'` returns **exactly one** commit.
The prefix is `simplify(slice):` and not a bare `simplify:` because James's per-increment
passes leave `simplify(increment):` markers — with one shared prefix, an increment marker
would satisfy this check for a whole-slice pass that never ran. A pass that found nothing
still lands its marker via `--allow-empty`, because a clean tree and an unrun pass are
indistinguishable otherwise — that gap is how the skip stayed silent. No marker = the pass
did not run, regardless of what the PR says. Zero is a FINDING; more than one means the pass
ran more than once, which is worth a question but is not itself blocking.
An unrun pass is a FINDING; in a consuming
project it was skipped through five gate rounds and surfaced only because the owner asked, so
the reviewer is the backstop that makes a skip audible; (d) **which vendor ran the cross-vendor arm** — the
ONE field that is not a round's to fill: the arm fires only after the loop converges, so it
is **blank in every round's report** and recorded ONCE by the dispatcher in the converged
outcome. A reviewer never fills it and never claims a pass. Its converged value is a vendor
name or
`cross-vendor arm: NOT RUN — <reason>`; (e) findings ranked most-severe-first, each with
file:line + concrete failure scenario + suggested fix + a blocking / non-blocking label;
(f) **GREEN-MUTATION** — a REQUIRED section for `mode=code-review`, never omitted and never
"N/A": for the tests this diff adds or leans on, answer *could this test stay GREEN while
the guarantee it names is deleted?* Name each test examined and the answer; a test that
would stay green is a finding. A consuming project found ~10 such tests across two slices
with this one question — a mutation that wrote a byte-identical row under RLS, an RLS
visibility test that seeded no row, a "positive control" that passed on a 500, a redaction
test masked because Go consults `fmt.Formatter` before `Stringer` (so deleting `String()`
stayed green), and a floor item asserting an empty fixture set. Every one passed its suite;
(g) a clear CLEAN / NEEDS-ATTENTION bottom line. A verdict is valid ONLY for its SHA.

**Both gates run the same sequence: Rin loop → convergence → cross-vendor arm (≤2) → go.**

1. **Plan gate (end of plan, every plan) — Rin `mode=adversarial`.** Hand the finalized
   plan/spec/design to Rin for an **adversarial** gate — attack it: wrong assumptions,
   missing cases, simpler design, hidden coupling. Deterministic scoping: **commit the
   plan file first** (`.scratch` state commits are gate-exempt, §7). Record the outcome
   **in the plan file** under `## Plan gate`, **appending a section per ROUND** — each
   round records only what that round can know: date, Rin's verdict, and each finding's
   fix or wontfix-with-reason. Re-gate the revised plan until findings are exhausted.
   ONLY THEN the cross-vendor arm with `--base <ref>` (focus text is advisory, NOT a scope
   filter), and the CONVERGED OUTCOME records it once — the vendor that ran, or
   `cross-vendor arm: NOT RUN — <reason>` → build.
2. **PR gate (end of review, every slice) — Rin `mode=code-review`.** Dan converges the
   slice formatively (findings loop with James), then Rin gates the explicit
   `<base>...<branch>` diff + PR checklist, looping on each new SHA until findings are
   exhausted (fix loop Rin → Thomas → Dan → James; authors never approve their own work).
   ONLY THEN the cross-vendor arm on the final SHA → merge. Doc-only governance diffs: ONE
   cross-vendor pass + human accept, no full Rin gate (rules §5/§7).

**Thin plan + hard gate beats thick plan.** Measured across two slices in a consuming
project: 13 findings on one plan, 21 across seven rounds on the next, each round 2–6
minutes of wall time, and nearly every finding a one-to-three-line fix. Three separate
cross-vendor passes CUT scope rather than adding it. Worth stating explicitly because the
instinct under delivery pressure is the opposite — to thicken the plan and thin the gate.

**Vendor resolution (the gate's arm, fired by Thomas) — it always calls the OTHER vendor.** On a Claude
Code root, PREFER the codex-in-Claude plugin runtime; on a Codex root, an isolated
`claude -p` pass in a detached gate worktree (`.agents/skills/codex-review-with-rin/`),
subject to the same ≤2-per-point cap above —
native Codex on a Codex root is the SAME vendor and is never the arm. Preferred vendor
unavailable/out of quota → **the arm DID NOT RUN**: the native lens is ADVISORY and
never completes it. Record `cross-vendor arm: NOT RUN — <reason>` plus which vendor
actually ran, and close the milestone only on explicit OWNER acceptance. Single-provider
mode stays legal; silently counting a same-vendor lens as the arm does not.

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
`/code-review` = the built-in PR-diff reviewer whose method Rin applies directly; the
matt-pocock `code-review` skill is deliberately not symlinked (its two-axes philosophy
lives on in Dan's formative senior review).

## 5. Delegation — personas + model ladder

**Role contracts live in the agent files** (single owners — do not restate elsewhere):

- **Thomas** (`.claude/agents/thomas-leader.md`) — root leader/PM: align → plan → plan gate
  (via Rin, LOOPING a fresh Rin per revision, then Thomas fires the arm) → dispatch →
  watch/steer via herdr → review gate (looping likewise, then the arm) → verify by
  artifact → merge + Herdr/Git cleanup. Neither gate is a single pass, and the arm is
  Thomas's to fire, never Rin's.
- **Dan** (`.agents/roles/dan-senior.md`) — runtime-neutral senior slice lead: leads one
  slice from the pane `dan:<slice-key>` of the visible slice tab **`slice:<slice-key>`**,
  orchestrating James over one worktree/branch; read-only, delivers simplify/code-review
  lenses as findings; his approval is formative team confidence, never independent.
- **James** (`.agents/roles/james-dev.md`) — runtime-neutral executor: the only writer in
  the slice worktree, pane `james:<slice-key>`; builds micro-briefs, applies Dan's
  findings, pushes on Dan's approval. Claude and Codex launchers are adapters of these
  contracts; role → runtime/model/effort in `.agents/orchestrator.md`.
- **Rin** (`.claude/agents/rin-reviewer.md`) — the sole independent milestone gate:
  ALWAYS a Herdr gate pane in its own `gate:<artifact-key>` tab + detached worktree, the
  only legal gate form (no pane possible = STOP, never a substitute);
  `mode=adversarial` for plans, `mode=code-review` for slices/PRs
  and epic closes.

**Dispatch mechanics live in the project skills** (single owners of the HOW):
`/dispatch-slice` (one slice/tab/worktree/branch; workspace = project/epic, tab =
`slice:<slice-key>` with Dan + James panes; per-role runtime/model/effort from
`.agents/orchestrator.md`; watcher +
explicit Herdr/Git cleanup), `/review-with-rin` (both gate modes: context brief +
fix loop), `/codex-gate` (§4 — cross-vendor arm mechanics). Ops recipes: `/run-local-dev`
· `/browser-test` · `/deploy-prod` (never-wipe-prod-DB floor; runbook truth stays in
`docs/local-dev.md` / `docs/deploy.md`).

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
**`code-scout`** via the **`/code-scout`** skill (sonnet 4.6 — read-and-conclude, not
checklist: owner 2026-08-03; brief + report contract live there) to MAP the current
state of the exact area the plan touches — files, seams, flow —
cross-checking the codemap's claims in passing; (3) write the plan from both, citing them.
A plan from the codemap alone inherits doc drift (truth-model §1: code is behavior truth);
a broad from-scratch survey re-buys what the module docs already paid for.

**Model per dispatch — set explicitly, don't inherit Opus. Orchestrated roles come from
the owner-editable `.agents/orchestrator.md` (the single owner of role →
runtime/model/effort — Thomas reads it at session start, asks + scaffolds when missing;
per-role runtime mixing is legal; swap providers there, not in role contracts):**

| Work | Model |
| :--- | :--- |
| Dan — senior slice lead | `orchestrator.md` dan-senior row (runtime/model/effort) |
| James — executor build | `orchestrator.md` james-dev row (runtime/model/effort) |
| Rin — milestone gates | `orchestrator.md` rin row, applied by Thomas at dispatch. The gate's cross-vendor arm is NOT part of this dispatch: Thomas fires it separately on the other vendor's runtime after the loop converges (§4) |
| General delegated tasks (search+synthesis, doc edits) | **Sonnet** |
| Light read/locate/mechanical | **Haiku** |
| Brainstorming, planning, hard debugging | **Opus** (reserve) |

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
3. **Context is slice-scoped.** One slice team handles one slice. Before manual
   `/compact` in either session: durable checkpoint (branch/SHA, acceptance progress,
   exact checks, blockers, next action) in the configured issue/`STATUS.md`/handoff
   artifact; re-ground from it + `git log` + the current diff after any compaction.
   `/clear` never continues, rebinds, or crosses slices — the next slice gets a fresh
   tab/worktree.
4. **Terminal cleanup is a checkpoint too.** Binding rule: rules §3 (Slice lifecycle);
   exact decision tree and commands: `dispatch-slice`. Retire the slice tab
   (both panes, by returned IDs) before Git cleanup; ambiguous workspace ownership →
   STOP for the owner; any survivor records owner, reason, next action.

Epic whose SHAPE is unknown → `wayfinder` (agent-operated, §3a): map the unknown as
investigation tickets, resolve until clear, then the normal to-spec → to-tickets → build
loop. Background/scheduled autonomous runs are not part of this protocol — work advances
by explicit sessions against the state file.
