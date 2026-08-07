---
name: dispatch-slice
description: Shared recipe for dispatching one product slice as a visible Herdr slice tab on any supported runtime (Claude Code, Codex, opencode) — Dan (senior slice lead) in the root pane orchestrating James (executor) in a sibling pane over one isolated worktree. Runtime/model/effort resolve PER ROLE from .agents/orchestrator.md (mixed-runtime slices are legal); runtime=claude|codex|opencode is an explicit per-dispatch override. Supports visibility=herdr|headless; defaults to visibility=herdr and fails closed when neither orchestrator.md nor an override resolves a role.
---

# Dispatch Slice — Dan Leads, James Executes

Role sources of truth: `.agents/roles/dan-senior.md` (lead) and `.agents/roles/james-dev.md`
(executor). Runtime, model, and effort per role: `.agents/orchestrator.md` (owner-editable;
Thomas reads it at session start; edits take effect at the next dispatch). Runtime changes
the executables, never the roles, worktree, visible Herdr topology, review floor, or
artifact contract.

## Inputs and resolution

- per-role runtime/model/effort from `.agents/orchestrator.md` (the default source)
- `runtime=claude|codex|opencode` (optional explicit per-dispatch override; never
  written back to the file). **An override re-resolves the WHOLE row, not just the
  Runtime cell (FW-030):** the named role uses the orchestrator.md row that already
  targets that runtime (its Fallback or another-provider row) — runtime + model + effort
  together. Never keep the active row's model/effort under a different runtime, and if
  no row targets the overridden runtime for that role, STOP and ask — don't invent one.
- `visibility=herdr|headless` (default `herdr`)
- workspace label (project/epic), stable slice key, slice branch, base, worktree path,
  spec/issue path, owner intent, acceptance criteria, validation commands, and expected
  artifact

**Runtime is per role, and mixing runtimes inside one slice is explicitly legal** (e.g.
Dan on Claude + James on Codex, or any combination) — each pane has its own launcher. If
`.agents/orchestrator.md` is missing, or a needed role row is absent/ambiguous, and no
explicit override covers that role, STOP and ask the owner for the orchestrator model
(role → runtime/model/effort); Thomas scaffolds the file from the answer before
dispatching. Never infer a role's runtime from installed files, available binaries, prose,
or the requested task.

**Resolution order per role:** active-assignment row → if that runtime is genuinely
unavailable (CLI missing, auth failed, quota exhausted), the role's **Fallback provider**
row — and the dispatch REPORTS the degradation (which roles re-routed, why) to the owner.
Never fall back silently, and never write the degradation back to the file; it is
per-session (single-provider mode).

**Row resolution is by TABLE and by dispatch path (FW-030).** Each role has exactly one
real dispatch path per root, and a row is executable only through it:

```text
dan-senior / james-dev → the pane launchers below (claude | codex | opencode)
rin-reviewer           → ARGV ONLY — Claude: `--agent rin-reviewer`.
                         TODAY THAT IS THE ONLY DISPATCHABLE ROW: a Codex or opencode
                         `rin-reviewer` row cannot host the gate and is a MISCONFIGURED
                         row to raise with the owner (`review-with-rin`). The role has NO
                         fallback row, so no Claude = no gate = STOP.
                         (For the day that changes, the argv would be Codex:
                         `codex --profile rin-reviewer` · opencode: `--kind opencode`.
                         CAUTION on opencode: `idle` is fabricated there (fact 4), so a
                         gate verdict must come from the collected report file, never
                         from a terminal-state signal.)
                         Rin's Runtime matches the ROOT runtime; its cross-vendor
                         coverage is the gate arm, never this cell.
                         **The FORM, the tab/worktree lifecycle, the report path and the
                         misconfigured-row rule live in `review-with-rin` — do not
                         restate them here.** This row carries argv the same way the
                         tables below carry runtime/model/effort: one owner per fact.
thomas                 → launched by the owner (row records the intended root model)
```

A row — Active or Fallback — naming a runtime with no dispatch path for its role, or a
fallback duplicating the active runtime, is not a choice: that role has NO fallback.
STOP and ask the owner; never invent a model ID or silently substitute. Moving a role to
another runtime is a role-contract change (new dispatch path + adapter/profile), not a
row tune.

**An ABSENT fallback row is the same answer reached deliberately**, not an omission to
fill in: that role has no fallback, so its Active runtime being unavailable is a STOP.
`rin-reviewer` is intentionally fallback-less — the gate is a Herdr pane on the root
provider's runtime and no Codex or opencode adapter can host it, so **no Claude means no
gate**, not a degraded gate. Never synthesize a row to keep a dispatch moving.

`visibility=headless` is legal only when explicitly requested and James's resolved
runtime is codex; route to `codex-dispatch-headless`. Claude headless implementation is
unsupported. There is no implicit headless fallback.

Launcher matrix — runtime/model/effort come from the role's `.agents/orchestrator.md`
row, never from memory:

```text
claude lead       → claude --dangerously-skip-permissions --agent dan-senior --model <dan-senior row: Model> --effort <dan-senior row: Effort>
claude executor   → claude --dangerously-skip-permissions --agent james-dev --model <james-dev row: Model> --effort <james-dev row: Effort>
codex lead        → codex --profile dan-senior --yolo
codex executor    → codex --profile james-dev --yolo
opencode lead     → opencode --agent dan-senior -m <dan-senior row: Model> --auto   (TUI form; NO --variant)
opencode executor → opencode --agent james-dev  -m <james-dev row: Model> --auto   (TUI form; NO --variant)
```

Append `--effort <row: Effort>` on Claude launches only when the role's row sets Effort
(Claude Code accepts low|medium|high|xhigh|max); blank = runtime default. **opencode rows
carry NO Effort** — it is unreachable (measured facts below), so a non-blank opencode
Effort row is misconfigured: STOP and ask the owner. Codex effort is not a CLI flag here:
the machine profile TOML pins `model_reasoning_effort`
(none|minimal|low|medium|high|xhigh|max|ultra).

**Measured opencode/herdr facts.** Items 1–2 and 5 come from a consuming project's
four-arm executor bake-off (opencode 1.18.11); items 3–4 were re-measured on **herdr
0.8.0** and REPLACE the 0.7.5-era claims that shipped before:

1. `opencode run` requires a positional message, so it cannot start a persistent,
   message-less executor at all. The persistent form is the TUI — no `run`
   subcommand, and no `--variant`.
2. `run -i --variant …` is NOT herdr-visible (no `agent_status`; `agent read` and
   `agent prompt` both fail against it); the TUI form IS visible. Effort and orchestration
   visibility are mutually exclusive on opencode — visibility wins, so opencode Effort is
   unreachable (this is why a non-blank opencode Effort row is misconfigured).
3. **`herdr agent start --kind opencode` WORKS on 0.8.0** — measured: exit 0, the agent
   detected as `opencode`, and the process confirmed genuinely alive with `pgrep` rather
   than by trusting `interactive_ready`. This supersedes the 0.7.5 finding that it failed
   with "agent no longer owns the target terminal"; `agent start` is now the launch for
   every runtime, opencode included. No opencode-specific `send-text` launcher is needed —
   if `agent start` fails readiness, use the same fail-closed fallback as any other kind.
4. **opencode's `idle` is FABRICATED, and this bounds what you may conclude from any
   opencode pane.** Measured on 0.8.0: `herdr agent explain <opencode-pane>` reports
   `state: idle · rule: none · fallback_reason: default_known_agent_idle_fallback`, and
   `agent wait <untouched-pane> --until idle` returned rc=0 in **8 ms** on a pane nobody
   had touched. The opencode manifest carries **3 rules** (claude 12, codex 7) and they
   cover only `blocked` (a permission prompt) and `working` (the "esc to interrupt" hint).
   **No rule establishes idle** — idle is simply what is left when nothing matches. So on
   an opencode pane `working` and `blocked` are OBSERVED while `idle`/done is ASSUMED.
   Consequences, all of them binding: the watcher's start guard (`--until working`) still
   works because `working` has a rule; **terminal-state detection does NOT**;
   `--wait --until idle` against an opencode pane is meaningless. This is also the
   mechanism behind the older observation that a DEAD opencode process still reported
   `interactive_ready: true` — that status was never measured in the first place.
   **For an opencode executor, verify-by-artifact is not best practice; it is the only
   thing that works** (FW-032).
5. Reading an opencode TUI transcript via `herdr agent read` is unreliable (only the input
   box and footer render). Tolerable under verify-by-artifact, but the lead reviews
   DIFFS, never pane narration.

For every role whose resolved runtime is codex, verify
`${CODEX_HOME:-$HOME/.codex}/<role>.config.toml` exists, matches the tracked template
(`.codex/profiles/<role>.config.toml`), and agrees with that role's
`.agents/orchestrator.md` Model/Effort values. If absent or drifted, do not provision or
overwrite silently; provide the exact copy/diff/validation actions and request explicit
owner confirmation. opencode roles need no machine profile — the MODEL travels on the
launch command (Effort does not: it is unreachable, see the measured facts above), and
the role adapters are project-tracked `.opencode/agents/<role>.md`
files; verify they list via `opencode agent list --pure` from the worktree — `--pure`
skips external plugins, which can otherwise filter the project agents out of the
listing (opencode resolves
project agents FROM the cwd, so the mandatory cwd gate below applies identically).

## One slice, one session set

The binding identity is:

```text
slice → slice tab (Dan pane + James pane) → worktree → branch → PR
```

One active slice gets one fresh slice tab labelled `slice:<slice-key>` holding exactly two
sessions: the lead pane `dan:<slice-key>` and the executor pane `james:<slice-key>`, over
one worktree and one branch. Herdr is the visible control surface; the branch/worktree is
the actual isolation boundary. **James is the only writer in the worktree; Dan is
read-only.** Parallel slices never share a pane, session, worktree, or branch. Sequential
slices may reuse an existing project/epic workspace, but they still get fresh
tabs/sessions; `/clear` does not turn an old pane into a new isolated slice.

Record a durable workspace-level entry in the project/epic `STATUS.md` or configured
dispatch ledger: workspace ID/label, repo/epic identity, and
`workspace_managed_by_root=true|false`. A workspace created by the root leader is managed
until it is closed; that ownership transfers to every later slice that reuses it and does
not disappear when the creating slice finishes. A pre-existing owner workspace is false.
Missing or ambiguous ownership fails closed to false. Copy this workspace entry plus the
returned tab and pane IDs into every slice handoff. Treat IDs as opaque; use them for watch,
steering, and cleanup, never labels, display order, or examples.

## Worktree and named tab (root leader)

`<worktree-path>` is NOT free-form (FW-028):
it is the ABSOLUTE path `<repo-parent>/<repo-dir-name>.worktrees/<branch-slug>`
(branch name with `/` → `-`), never a relative path (a stale shell cwd once resolved
`../…` INSIDE the repo), never inside the repo checkout, never system tmp. Check
`git worktree list` first (reuse/repair strays), and verify it again after `add` before
anything else uses the path.

```bash
git worktree list
git worktree add -b <slice-branch> <worktree-path> <base>   # <worktree-path> ABSOLUTE
git worktree list   # verify the new entry is exactly <worktree-path>
herdr workspace list
```

Resolve the project/epic workspace from `herdr workspace list`. Reuse an exact existing
workspace only when it represents the same project/epic and its durable workspace entry
matches the returned ID. Otherwise create one with the repo-root cwd and immediately record
`workspace_managed_by_root=true` at workspace level. The workspace is project/epic-scoped
and outlives any one slice, while a slice's worktree is removed at that slice's cleanup —
so the workspace's default cwd must stay durable, not bound to the first slice's worktree:

```bash
herdr workspace create --label "<workspace-label>" --cwd <repo-root> --no-focus
```

A new workspace already owns an initial tab and root pane. Read the create response, then
`herdr tab list --workspace <workspace-id>` and `herdr pane list --workspace
<workspace-id>`; rename and use that initial tab/pane for the first slice instead of
creating a redundant shell, then direct that pane into the first slice's worktree
explicitly (the workspace cwd above is repo-root, not the worktree):

```bash
herdr tab rename <returned-initial-tab-id> "slice:<slice-key>"
herdr pane rename <returned-root-pane-id> "dan:<slice-key>"
herdr pane send-text <returned-root-pane-id> "cd <worktree-path>"
herdr pane send-keys <returned-root-pane-id> Enter
```

When the exact project/epic workspace already exists, never repurpose one of its existing
tabs (it may be owner-owned or another active slice). Create exactly one additional tab for
the new slice and read its returned pane ID:

```bash
herdr tab create --workspace <workspace-id> --label "slice:<slice-key>" \
  --cwd <worktree-path> --no-focus
herdr pane rename <returned-root-pane-id> "dan:<slice-key>"
```

**Mandatory cwd gate before launch:** `--cwd` on tab/workspace create is not guaranteed
to stick, and `claude --agent <name>` resolves the agent definition FROM the cwd
(launched from `$HOME` it errors "agent not found" — or runs an unintended default).
Verify the pane's `foreground_cwd` equals `<worktree-path>` via
`herdr pane get <pane-id>`; a mismatch is STOP (fix the cwd, e.g.
`herdr pane run <pane-id> "cd <worktree-path>"`, and re-verify) — never launch or send a
brief into an unverified pane.

Before launch, print:

```text
role=dan-senior (lead) + james-dev (executor)
lead_runtime=<claude|codex|opencode from orchestrator.md (or explicit override)>
executor_runtime=<claude|codex|opencode from orchestrator.md (or explicit override)>
topology=herdr
lead_executable=<exact Dan launcher command>
executor_executable=<exact James launcher command — started later by Dan>
worktree=<absolute path>
branch=<slice branch>
workspace=<returned workspace id>
workspace_managed_by_root=<true|false inherited from durable workspace record>
tab=<returned tab id>
dan_pane=<root pane id>
james_pane=<pending — recorded after Dan creates it>
```

**AGENT names and PANE labels are not the same string.** `herdr agent start` accepts only
lowercase letters, digits, `-` and `_` in the agent name — **no `:`** — while pane labels
do take `:`. So the agent is `dan-<slice-key>` / `james-<slice-key>` while the pane stays
`dan:<slice-key>` / `james:<slice-key>`. Passing the pane label as the agent name fails the
dispatch (measured in a consuming project).

Launch Dan in the tab's root pane:

```bash
herdr agent start "dan-<slice-key>" --kind claude --pane <dan-pane-id> --timeout 60000 \
  -- --dangerously-skip-permissions --agent dan-senior --model <dan-senior row: Model> \
  --effort <dan-senior row: Effort>

herdr agent start "dan-<slice-key>" --kind codex --pane <dan-pane-id> --timeout 60000 \
  -- --profile dan-senior --yolo

herdr agent start "dan-<slice-key>" --kind opencode --pane <dan-pane-id> --timeout 60000 \
  -- --agent dan-senior -m <dan-senior row: Model> --auto
```

Live smoke verified Codex `agent start` preserves the single-pane topology,
PATH/CODEX_HOME, and exact argv, and `--kind opencode` was re-measured working on 0.8.0
(fact 3 above), so `agent start` is the launch for all three runtimes. If `agent start`
fails readiness, inspect with `herdr agent read`; the fail-closed fallback is:

```bash
herdr pane run <pane-id> "<exact launcher command>"
```

Never launch into the owner's active tab and never substitute a hidden subagent.

## James pane (Dan's sub-recipe)

Dan — not the root leader — creates the executor pane, in the SAME tab, cwd = the SAME
worktree, then launches James from its `.agents/orchestrator.md` row (James's runtime may
differ from Dan's — mixed-runtime slices are legal):

```bash
herdr pane split <dan-pane-id> --cwd <worktree-path> --no-focus
# read the new pane ID from the split response; cross-check with
herdr pane list --workspace <workspace-id>
herdr pane rename <returned-james-pane-id> "james:<slice-key>"
```

The mandatory cwd gate applies to this pane too: verify `foreground_cwd` equals
`<worktree-path>` via `herdr pane get <returned-james-pane-id>` before launching
(`herdr pane run <returned-james-pane-id> "cd <worktree-path>"` to fix). Then:

```bash
herdr agent start "james-<slice-key>" --kind claude --pane <returned-james-pane-id> \
  --timeout 60000 \
  -- --dangerously-skip-permissions --agent james-dev --model <james-dev row: Model> \
  --effort <james-dev row: Effort>

herdr agent start "james-<slice-key>" --kind codex --pane <returned-james-pane-id> \
  --timeout 60000 -- --profile james-dev --yolo

herdr agent start "james-<slice-key>" --kind opencode --pane <returned-james-pane-id> \
  --timeout 60000 -- --agent james-dev -m <james-dev row: Model> --auto
```

Dan records the returned James pane ID into the slice handoff (completing the
`james_pane=` field) and reports it upward — cleanup needs the exact ID. Exactly one James
pane per slice; Dan never starts any other agent.

## Brief, watch, and steer

The root leader briefs and steers Dan; Dan briefs and steers James with the same
mechanics. Submit a complete brief:

```bash
herdr agent prompt <pane-id> "<brief>" --wait --until working --timeout 30000
```

**`--wait` collapses submit + start-guard + settle into ONE call — and it is legal ONLY on
a pane whose turn YOU just opened.** Verified on the 0.8.0 floor: `--wait`, repeatable
`--until`, and `--timeout` all exist, with a documented 5000 ms start guard that returns
`agent_prompt_stalled`. Use it where the same process prompts and then waits — a lead
driving its own executor, which is the common case here. You may repeat `--until` for OR
semantics and settle in the same call:

```bash
herdr agent prompt <james-pane> "<micro-brief>" \
  --wait --until done --until blocked --until idle --timeout <ms>
```

**The limit is not cosmetic, and the mechanism is worse than the warning sounds.** Herdr's
help says it *"does not track turns: if the agent is already working, that active turn's
completion may match"*. Underneath that: `--until idle` is satisfied by whatever the
detection rules call idle, and those rules differ by runtime. On CLAUDE, `prompt_box_body`
(priority 950) matches on the evidence `"❯\n"` — **an empty composer**. Measured on 0.8.0:
`agent prompt --wait --until idle` returned SUCCESS on a Claude pane whose prompt had not
run, because an empty composer looks finished. On OPENCODE it is worse still — no rule
establishes idle at all, so `--until idle` there is meaningless (fact 4). Either way you
get a signal incapable of failing (FW-032). Therefore: for any pane you did not prompt in
that same call — watching another role's pane, resuming after a break, waiting on an
artifact — **the hand-rolled start guard (`scripts/herdr-watch-terminal.sh`) stays
MANDATORY**, because it observes `working` for THIS turn before it will bless anything, and
`working` is a rule-backed state on all three runtimes.

If it returns `agent_prompt_stalled` or the TUI is blocked by a modal, inspect first:

```bash
herdr agent read <pane-id> --source recent-unwrapped --lines 80
```

After resolving any auth/permission modal, use the low-level submission fallback
(last resort — split `send-text` + `send-keys` can drop input; prefer `agent prompt`,
and for shell commands always `pane run`):

```bash
herdr pane send-text <pane-id> "<brief>"
herdr pane send-keys <pane-id> Enter
```

If a documented `herdr` subcommand appears to be missing, check `herdr --version`
against the required 0.8.0 before diagnosing the app: an outdated local CLI has
already burned an hour of misdirected debugging in a deployed project.

Wait for any settled state with OR semantics:

```bash
herdr agent wait <pane-id> \
  --until done --until blocked --until idle --timeout <milliseconds>
```

Read progress/result:

```bash
herdr agent read <pane-id> --source recent-unwrapped --lines <N>
```

**A pane is for OBSERVATION, never for artifact transfer.** A pane read returns only what
is ON SCREEN — the pane's visible ROW COUNT, whatever that pane happens to be — and no
`--lines` value or `--source` gets past it (measured: `--lines 200` and `--lines 1000` both
returned 78 rows on a 78-row pane; a socket `pane.read lines:5000` returned
`truncated:false` and still only the screen). That last detail is the real trap: the read
reports SUCCESS, so anything longer than the viewport — a gate report, three witnessed-RED
proofs, a findings list — comes back silently cut with no error to notice. Evidence goes to
FILES, and the pane says only
that the file is ready. **Who writes it follows the role:** an agent that may write (James,
or Dan for validation output) writes into the worktree it owns and replies with the path;
a READ-ONLY agent (Rin, `code-scout`) RETURNS its report and the DISPATCHER persists it —
never instruct a read-only agent to write a file, and never leave an artifact inside a
disposable gate worktree that cleanup is about to delete (FW-031, FW-032).

**herdr fails LOUDLY, so branching on its EXIT STATUS is legitimate — unlike its status
FIELD, which is the thing that lies.** Measured on 0.8.0, each exits 1 with a JSON `error`:
`agent read --lines N` above the viewport on a WORKING pane → `agent_not_idle`, with a
message naming the fix; a bad target → `agent_not_found`; `agent prompt --wait` with no
state change → `timeout`. Treat a non-zero herdr exit as a real failure worth reading, and
keep your scepticism for the `agent_status` value it returns on success.

**Truncation is mechanically DETECTABLE — check it, don't eyeball it.** `herdr tab create`
and `agent get` expose `scroll.viewport_rows` (60 on the machine this was measured on). A
read that returns exactly `viewport_rows` lines is the truncation signal: compare the
returned line count against that number rather than judging by eye. Hitting it means you
are looking at a screen, not at the whole artifact.

**Runtime detection quality is NOT uniform, and it decides what a signal is worth
(measured on 0.8.0).** Codex's two highest-priority rules are `osc_title` (1100, 1050) —
the terminal title the agent sets about ITSELF, which beats scraping. Claude also tops out
at `osc_title` 1100 but then falls to text regions 975–900, including `prompt_box_body` at
950 whose evidence is literally `"❯\n"` — so **an empty Claude composer reads as idle**.
opencode has 3 rules total and none of them establishes idle at all (fact 4). Read that as
a ladder: on opencode a terminal state proves nothing, on Claude it can be an empty box, on
Codex it is the agent's own title. **Verify by artifact everywhere; on opencode there is no
alternative.**

**Watching.** `scripts/herdr-watch-terminal.sh` is a watcher for a
NEWLY SUBMITTED turn: it first waits to observe `working`, so pointing it at an already-idle
pane returns `NO_START` — truthful output, not a fault. Point it at the pane whose turn you
just opened; when you are waiting on an artifact instead of a turn, watch the pane that
PRODUCES it. Observation is unrestricted — any role may read or watch any pane, and
concurrent watchers on one pane are fine (measured: three simultaneous waits on the same
pane ran independently and timed out cleanly). Its exit status
IS the signal (`0`+`TERMINAL:<state>` / `1`+`TIMEOUT` / `2`+`NO_START`) — call it by
absolute path, ALONE on its own line, and branch on `$?`. Measured, these discard it:

| shape | status |
| :--- | :--- |
| `watch.sh … \| tail -3` | **always lost** — the pipeline reports the last command |
| `watch.sh … \|\| true` / `\|\| echo "failed"` | **lost exactly when the watcher FAILS**, since that is when the right side runs; both failure codes are non-zero, so a real TIMEOUT or NO_START becomes 0 |
| `echo "$(watch.sh …)"`, `export v=$(…)`, `local v=$(…)` | lost |
| `v=$(watch.sh …)` (bare assignment) | preserved |
| `watch.sh … && rhs` | preserved on FAILURE (right side skipped); a success is overwritten by `rhs` |

`||` is the one to watch for: it is the shape people reach for when they are trying to be
careful, and it converts precisely the failures you needed to hear about into silence
(FW-032).

**Stopping a watch takes the process GROUP.** On macOS the watcher re-execs itself under
`caffeinate` to hold an idle-sleep assertion, so `caffeinate` is the visible PID and
killing it leaves the wrapped shell orphaned and still polling (verified). Signal the
group, then confirm nothing survived:

```bash
pgid=$(ps -o pgid= -p <watch-pid> | tr -d ' ')   # inspect it first — see caveat below
kill -TERM -"$pgid"                              # leading '-' targets the GROUP
pgrep -g "$pgid" >/dev/null && echo SURVIVORS || echo clean
```

Verify with `pgrep`, never `ps | grep herdr-watch-terminal`: that grep matches its OWN
command line, so it can never return empty — a check incapable of passing, which is the
mirror of a signal incapable of failing (FW-032). `grep '[h]erdr-watch-terminal'` works too;
the brackets are what stop the pattern matching itself, so don't "simplify" them away. And
read the PGID before you kill it: a watch launched inline from your own shell may share
that shell's group, so a watch you intend to group-kill should be started in its own.

Steering uses the same `agent prompt` first, inspect-on-stall, then low-level fallback.
Status is a bell, never the verdict; verify branch movement, diff, tests, final SHA, and
reported artifact directly. **Observing is unrestricted — reading or watching ANY pane is
always legal, and verify-by-artifact requires it; only TASKING is restricted.** The root
leader steers the slice through Dan; direct root `agent prompt` to the James pane is
reserved for a stalled/orphaned executor, and Dan is told.

## Long slice context

Keep one slice in its assigned Dan and James sessions. When either conversation grows
long, create a durable checkpoint before `/compact`: current branch and SHA, clean or
intentional WIP state, completed acceptance criteria, exact validation results, blockers,
and next action in the configured issue/`STATUS.md`/handoff artifact. Then `/compact` and
re-ground from that artifact plus `git log`/the current diff. Runtime auto-compaction has
the same re-grounding requirement.

Do not use `/clear` mid-slice: it starts a fresh chat and discards the working thread. Do
not use it to cross slice boundaries either; a new slice gets a fresh slice tab (both
sessions) and worktree. `/clear` is not cwd, branch, worktree, process, or lifecycle
cleanup.

## Before the first gate round — the SIMPLIFY pass (mandatory, easy to skip)

**Every product-code slice runs ONE simplify pass on the WHOLE slice diff, AFTER the build is
green and BEFORE the first gate round.** Doc-only or test-only slices may skip it, and the skip
is NAMED in the PR.

Order matters: run it BEFORE the gate, not after. Gate first and the pass either never happens
(measured: five rounds went by and nobody noticed until the owner asked) or it lands on a tree
the reviewer has already judged — so what merges is not what was gated.

- **The lead applies the lens READ-ONLY** (findings, file:line, suggested fix). **The executor
  runs any tool that WRITES**, and the lead reviews the resulting diff (FW-036). Serial, one
  worktree. Scar behind this: four parallel `/simplify` forks once shared the lead's real
  checkout, two `reset --hard`ed over his working tree and a third fabricated a handback SHA.
- **Behaviour-preserving ONLY.** Dead code and orphans left by fix rounds, duplication that
  appeared because two rounds touched one seam, wrong-altitude fixes written under gate
  pressure, and comments that no longer describe the code. Anything that would change
  behaviour is a finding for the orchestrator, never a change — and a cleanup that would touch
  a floor item's construction line is left alone and reported.

**The artifact is a `simplify(slice):` commit on the slice branch** — real cleanup, or
`git commit --allow-empty -m "simplify(slice): no findings on <base>..<head>"` when the pass
finds nothing. An empty pass is legitimate; an ABSENT marker is not, and the two are otherwise
indistinguishable in the tree. The orchestrator verifies BY ARTIFACT before dispatching the
gate — `git log --oneline <base>..<head> --grep '^simplify(slice):'` returns exactly one,
never by asking whether it ran — and the gate's PR checklist carries the same question, so a
skip becomes a finding instead of silence.

**Do not collapse this prefix with James's `simplify(increment):` markers** (`james-dev.md`
§4b). They are different passes with different scopes; under one shared prefix the first
increment marker would satisfy this check for a whole-slice pass that never ran — the same
false-green this whole section exists to prevent.

## Review and cleanup

James pushes on Dan's approval; Dan returns the artifact. The root leader (Thomas on
Claude Code) reads the real diff, dispatches Rin's independent milestone gate, and alone
decides merge. A settled Herdr status does not authorize cleanup. The root leader first
captures the final transcript/artifact and verifies the merge or an explicit
owner-approved abandonment. Inspect the exact workspace first. Herdr refuses to
close the last tab in a workspace, so cleanup must resolve the topology instead of blindly
calling `tab close`:

```bash
herdr tab list --workspace <returned-workspace-id>
herdr pane list --workspace <returned-workspace-id>
```

- If another tab remains, close the exact slice tab (this retires BOTH the Dan and James
  panes): `herdr tab close <returned-tab-id>`.
- If the slice tab is the last tab and the inherited durable
  `workspace_managed_by_root=true`, and no owner resource or active slice remains, close
  the exact workspace instead:
  `herdr workspace close <returned-workspace-id>`.
- If the slice tab is the last tab and workspace ownership is false, missing, or
  ambiguous, STOP: do not close an owner-owned workspace or pretend cleanup succeeded.
  Record the survivor and ask whether to close the workspace or retain it. Never create a
  dummy shell merely to hide an orphan.

Re-list the workspace (or all workspaces when it was closed) and verify BOTH the Dan and
James panes are absent before removing the checkout.

After verified merge:

```bash
git worktree remove <worktree-path>
git branch -d <slice-branch>
git worktree prune
```

Use `-D` only for an explicitly owner-approved abandonment. Never close a workspace, tab,
or pane the root leader did not create (the James pane, created by Dan inside the
root-created slice tab, is root-managed through that tab). Cleanup is complete only when
the Herdr slice tab (both panes) and Git worktree/branch are all retired, or an exact
retained-state reason is recorded for each survivor.
