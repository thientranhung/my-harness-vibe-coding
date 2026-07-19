---
name: dispatch-dan
description: Thomas-only recipe to dispatch a product-build slice to Dan — create the worktree, open a NAMED herdr pane, launch the Dan agent, send the spec, watch with the terminal watcher, steer mid-build, receive the artifact, and clean up after merge. Use when the owner says "Triển khai với Dan …" or a plan-gated spec is ready to build.
---

# Dispatch Dan (dev build in a named herdr pane + worktree)

Preconditions: you are **Thomas** (root; `.claude/rules/role-thomas.md`), the spec passed the
plan gate, and the base branch is committed. Dan's contract: `.claude/agents/dan-implementor.md`.

## 1. Worktree (isolation is unconditional — FW-016)
```bash
git worktree add -b <slice-branch> ../wt-<slice> <base>   # base = main or the epic branch
```
Never let Dan (or any agent) touch the shared main checkout.

## 2. Named workspace + TAB + agent — fully scripted, no manual terminal (naming is law)
Herdr hierarchy (what the sidebar shows): **workspace → tab → pane/terminal**; the grouped
sidebar renders `workspace · tab` on top and `status · agent-name` below. **Owner's display
convention (2026-07-17): the TAB carries the role (`dan-implementor`), the agent name stays
UNSET so the bottom line shows the tool (`claude`)** — like `<workspace-label> · dan-implementor` /
`working · claude`. **`<workspace-label>` is a DISPATCH PARAMETER** — the owner supplies it
(or you propose the project/epic name and confirm) — never hardcode one.
Parallel second Dan → tab `dan-implementor-2`. Verified live 2026-07-17:
```bash
herdr workspace list                                                    # reuse if it exists!
herdr workspace create --label "<workspace-label>" --cwd <repo-root>    # → <workspace_id>
herdr tab create --workspace <workspace_id> --label dan-implementor --cwd ../wt-<slice>
                                            # → note the tab's ROOT pane_id in the response
herdr pane run <root_pane_id> "claude --dangerously-skip-permissions --agent dan-implementor --model sonnet"
```
**Why `pane run` in the tab's ROOT pane, not `agent start` (live-verified 2026-07-17):**
(a) `agent start --tab` ADDS a second pane → unwanted split next to the tab's root shell;
(b) `agent start` spawns with a minimal PATH (`/usr/bin:/bin:…`) → `claude` not found unless
absolute-pathed, AND Claude's own hooks break (`node: command not found`). `pane run` types
the command into the existing shell → one full-width pane + the user's real PATH. The agent
auto-registers with detected name `claude` (exactly the owner's display convention — no
naming step). Target it in later herdr commands by `pane_id` from `herdr agent list`.
**`--model sonnet` is MANDATORY** (owner 2026-07-17): without it the CLI inherits the
previous session's default (often Opus — burns budget, violates the §5 ladder); the agent
file's `model:` frontmatter does NOT govern a CLI launch. `--model opus` only for a
genuinely hard/architectural slice, explicitly.
**Never launch into the currently-active tab** (live incident 2026-07-17: Dan landed inside
the owner's `harness` tab as a split) — always the dedicated, labeled tab above. Labels
drift → `herdr tab rename`. No anonymous tabs — you must read the room at a glance.
**Anti-self-escalation boundary (app-level, live-hit at the inception port 2026-07-17):** a
session that itself runs bypass-permissions CANNOT mint another bypass session — the spawn
(and any settings edit to self-grant) is hard-blocked by Claude Code, by design; a chat
"cho phép" does not lift it. If YOUR session is bypass-on: the ONE spawn line is
**owner-run** (hand him the exact command); everything else — brief via `agent send`,
watcher, steering, verify — stays yours. NEVER work around it via hidden subagents or
settings edits: that trades the owner's live visibility for a lie.

## 3. Send the brief — TWO commands: type, THEN submit (live bug 2026-07-17)
`herdr agent send <pane> <text>` only TYPES into the input box — it does NOT submit, and it has
NO `--key` flag. Submitting is a SEPARATE call: `herdr pane send-keys <pane> Enter`. (The bug:
`herdr agent send <pane> --key Enter` typed the literal string `--key Enter` into the box and the
brief sat unsent → Dan looked "stuck". Never use `--key` on `agent send`.)
```bash
herdr agent send   <pane_id> "<brief text>"   # types the brief (no submit)
herdr pane send-keys <pane_id> Enter          # submits it
```
The brief carries: spec/issue file path + AC, the slice branch name, the base, owner intent in
one paragraph (what it is FOR + must-not-break floors), and any pre-agreed TDD seams.

## 4. Watch — bell, not verdict (FW-022)
```bash
scripts/herdr-watch-terminal.sh <pane_id> [interval_s] [max_s] [start_max_s]
```
(canonical installed copy `~/.claude/scripts/herdr-watch-terminal.sh`; keep repo + machine copy
in sync in the same commit). Exit codes: `0 TERMINAL:<state>` / `1 TIMEOUT` / `2 NO_START`
(dispatch may have failed OR finished within one poll — look at the pane).
- `blocked` = Dan is asking YOU → answer via `agent send` + `pane send-keys Enter` (§3), re-arm the watcher.
- `done`/`idle` = go judge the ARTIFACT. Status `done` mis-fires while Dan runs sub-agents —
  the real end-signal is artifact progress: git tip past the known SHA, a report line, tests green.
- New slice to the same pane → `/clear` first; `/compact` only mid-slice.

## 5. Receive + verify BY ARTIFACT
Dan pushes the branch + reports (PR ref, diff, gate transcript, test output, screenshots).
Read the diff yourself; never accept self-report. Then dispatch Rin (`/review-with-rin`).

## 6. Cleanup — Thomas-only, AFTER verified merge/abandon
```bash
git worktree remove ../wt-<slice> && git branch -d <slice-branch>   # -D only on owner-approved abandon
git worktree prune                                                   # periodic hygiene
```
