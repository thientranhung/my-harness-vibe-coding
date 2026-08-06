---
name: codex-review-with-rin
description: ARM ONLY — the Claude cross-vendor pass a Codex root fires at review END, after Rin's code-review gate loop has already converged elsewhere. This skill never hosts Rin's loop; a Codex root cannot gate (see review-with-rin).
---

# Codex Review Arm — the ARM at review END, never the loop

**Scope: this skill owns ONE thing — the cross-vendor `claude -p` pass a Codex root fires
after the code-review gate's loop has converged.** It does NOT dispatch Rin and does not
host the gate. **A Codex root cannot run Rin's loop at all**: the gate is a Herdr pane on
the root provider's runtime and no Codex adapter can host it, so a `rin-reviewer` row
naming Codex is a misconfigured row to raise with the owner (`review-with-rin` owns that
rule, the reviewer's dispatch, and the report mechanics — none of it is restated here).

The arm always calls the OTHER
vendor: on a Codex root that is a Claude pass at review END, opening only AFTER the loop
converges, at most twice — the second only if the first produced BLOCKING findings, and it
re-reviews the FULL artifact.

**The ROOT LEADER fires this pass, never Rin** — Rin is dispatched per round and would run
it inside the loop. `claude -p` is a FULL agent with Edit and Bash, so it NEVER runs in the
shared checkout — isolation is unconditional and explicitly binds read-only reviewers with
shell access (FW-016). Commit first, then run the arm in its OWN detached worktree —
`gate-arm-<artifact-key>`, distinct from Rin's own `gate-<artifact-key>` so the two can
never collide:

```bash
git worktree add --detach <repo-parent>/<repo-dir-name>.worktrees/gate-arm-<artifact-key> <head-sha>
cd <that worktree>
git diff <base>...<head> > <gate-worktree>/GATE-DIFF.patch
git log --oneline <base>..<head> > <gate-worktree>/GATE-LOG.txt
claude -p "<intent-loaded focus; review GATE-DIFF.patch, the net <base>...<head> diff>" \
  --model claude-sonnet-4-6 --allowedTools "Read,Grep,Glob"
```

NEVER `--dangerously-skip-permissions` on a gate, and NEVER a raw `Bash(...)` prefix in
the allowlist: a prefix is not a read boundary (`git diff --output=<path>` writes, to any
absolute path). The DISPATCHER materializes the diff/log as files and grants only
Read/Grep/Glob — the gate cannot write anywhere. Cleanup is the dispatcher's and must
DELETE THE TWO EVIDENCE FILES FIRST — `git worktree remove` refuses a worktree holding
untracked files (verified), so keep any transcript you need OUTSIDE the gate checkout:

```bash
rm -f <gate-worktree>/GATE-DIFF.patch <gate-worktree>/GATE-LOG.txt
git worktree remove <gate-worktree>      # never --force; a refusal means real state to look at
```

The gate never removes its own worktree. Pin the model ID
explicitly (the bare `sonnet` alias resolves to a different model).

**Claude unavailable/out of quota → the cross-vendor arm DID NOT RUN.** The native lens
is advisory and NEVER completes the arm: record `cross-vendor arm: NOT RUN — <reason>`
and close the milestone only on explicit OWNER acceptance. Single-provider mode is legal;
silently counting a same-vendor lens as the arm is not; record which vendor actually ran.

## When to fire this

1. **Precondition — Rin's code-review loop has already CONVERGED** on the final SHA (a
   round with no blocking finding), on the Claude root that hosts it, with each round's
   report collected. **Do not dispatch a reviewer from this skill** and do not restate the
   loop, the report path or the collection checks — `review-with-rin` owns them. If the
   loop has not converged, this pass is premature: firing it early burns one of the two
   permitted passes on an artifact still in motion.
2. Resolve and record the exact base ref and the FINAL head SHA, then run the `claude -p`
   pass above in its own `gate-arm-<artifact-key>` worktree. A verdict for an older SHA
   cannot authorize a merge.
3. Fold the arm's findings as you folded the loop's — **you classify which are real**, the
   arm advises. Findings still route through you to Dan and then James; **Rin and Dan never
   communicate directly** (owner, absolute). A second pass is legal ONLY if the first
   produced BLOCKING findings, and it re-reviews the FULL artifact. Any fix means a new SHA
   and a fresh Rin round on the Claude root before the arm is considered again.
4. **Record the arm ONCE in the merge decision trail** — the vendor that ran, or
   `cross-vendor arm: NOT RUN — <reason>`.
5. Verify the final artifact and run the repository's required tests. Merge only when the
   final SHA is clean and all required evidence is present.
