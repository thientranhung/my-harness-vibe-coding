---
name: codex-plan-gate
description: ARM ONLY — the Claude cross-vendor pass a Codex root fires at plan END, after Rin's adversarial gate loop has already converged elsewhere. This skill never hosts Rin's loop; a Codex root cannot gate (see review-with-rin).
---

# Codex Plan Gate — the ARM at plan END, never the loop

**Scope: this skill owns ONE thing — the cross-vendor `claude -p` pass a Codex root fires
after the plan gate's loop has converged.** It does NOT dispatch Rin and does not host the
gate. **A Codex root cannot run Rin's loop at all**: the gate is a Herdr pane on the root
provider's runtime and no Codex adapter can host it, so a `rin-reviewer` row naming Codex
is a misconfigured row to raise with the owner (`review-with-rin` owns that rule). The loop
runs on a Claude root; this pass is what Codex contributes.

The arm always calls the OTHER vendor: on a Codex root that is a Claude
pass at plan END, opening only AFTER the gate loop converges, at most twice — the
second only if the first produced BLOCKING findings, and it re-reviews the FULL artifact.

**The ROOT LEADER fires this pass, never the reviewer** — the reviewer is dispatched per
round and would run it inside the loop. `claude -p` is a FULL agent with Edit and Bash, so
it NEVER runs in the shared checkout — isolation is unconditional and explicitly binds
read-only reviewers with shell access (FW-016). Commit the plan FIRST, then run the arm in
its OWN detached worktree — `gate-arm-<artifact-key>`, distinct from the reviewer's own
gate worktree so the two can never collide:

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
silently counting a same-vendor lens as the arm is not. Record which vendor actually ran in the
gate outcome.

## When to fire this

1. **Precondition — Rin's adversarial loop has already CONVERGED** (a round with no
   blocking finding), on the Claude root that hosts it, with each round recorded under
   `## Plan gate` in the plan artifact. The loop, the reviewer's dispatch and its report
   are owned by `review-with-rin`; **do not reproduce any of it here, and never dispatch a
   reviewer from this skill.** If the loop has not converged, this pass is premature —
   firing it early burns one of the two permitted passes on an artifact still in motion.
2. Confirm the plan file is COMMITTED, then run the `claude -p` pass above in its own
   `gate-arm-<artifact-key>` worktree. `<artifact-key>` is the PLAN's slug (a plan has no
   slice key).
3. Fold the arm's findings the same way the loop's were folded — **you classify which are
   real**, the arm advises. A second pass is legal ONLY if the first produced BLOCKING
   findings, and it re-reviews the FULL artifact.
4. **Record the arm ONCE in the converged outcome** — the vendor that ran, or
   `cross-vendor arm: NOT RUN — <reason>`. It is not a per-round field: the arm fires only
   after the loop ends, so no round's record can name it.
5. Dispatch implementation only after blocking findings are resolved.
