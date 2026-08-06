---
name: codex-review-with-rin
description: Codex-primary workflow for Rin's independent code-review milestone gate — a read-only review by Rin in a Herdr gate pane, the only legal gate form (review-with-rin owns the form and lifecycle) — against explicit Git refs.
---

# Review with Rin in Codex (mode=code-review)

Rin is the sole independent gate and fires at milestones only; Dan's in-loop senior
review of James's work is formative and never substitutes. **Rin's own gate LOOPS** —
re-gate each new SHA until REAL findings are exhausted (the root leader classifies which
are real; a round with no blocking finding closes the loop; non-convergence escalates to
the OWNER, never to a round counter). The gate's cross-vendor arm always calls the OTHER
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

1. Resolve and record the exact base ref and candidate head SHA.
2. Spawn `rin-reviewer` with: base and branch/head refs; spec path and acceptance
   criteria; one paragraph of owner intent; required validation evidence; and UI evidence
   when applicable.
3. **Rin writes the full report to the ONE path the brief names — outside every git
   checkout — and prints only the headline to its pane.** It reviews the explicit net diff
   and records the exact SHA reviewed, to the schema owned by
   `docs/governance/working-method.md` §4. A verdict for an older SHA cannot authorize a
   merge. No Rin writes INSIDE any checkout: the gate worktree is deleted at cleanup, and
   the primary agent's checkout is not Rin's to touch. The PRIMARY AGENT then COPIES that
   file into the checkout IT owns and verifies it BEFORE any cleanup runs:

   ```bash
   test -s "$GATE_FILE"                                   # exists and non-empty
   [ "$(stat -f %m "$GATE_FILE")" -ge "$DISPATCHED_AT" ]  # THIS round's file
   mkdir -p .scratch/<epic>/gates
   cp "$GATE_FILE" .scratch/<epic>/gates/<artifact-key>-<short-sha>.md
   test -s .scratch/<epic>/gates/<artifact-key>-<short-sha>.md   # MUST pass before cleanup
   ```

   `<artifact-key>` is resolved at dispatch and names everything the gate creates: the
   slice key here, a plan slug for an adversarial plan gate. `$GATE_FILE` lives under
   `${TMPDIR:-/tmp}/astraler-gates/` — never bare `/tmp`, which is world-readable, and gate
   reports are evidence artifacts (FW-015). Full mechanics: `review-with-rin`.

   On a fresh project that directory does not exist, and cleanup destroys the only other
   copy — a write that "ran" is not a write that landed (FW-032). The mtime check matters
   as much as the existence check: a re-dispatch reuses the same key and SHA, so an
   existence check alone passes on the PREVIOUS round's file.
4. **The primary agent — never Rin — judges the findings and directs Dan** (`dan-senior`),
   who directs James (`james-dev`) to fix in the slice worktree. **Rin and Dan never
   communicate directly** (owner, absolute): one link per hop, and the middle link is a
   JUDGEMENT, not a relay — a raw findings list is not a work order, and a reviewer that
   can direct the build steers what it later judges. After changes, request a fresh Rin
   review of the new SHA and repeat until real findings are exhausted.
5. The primary agent verifies the final artifact and runs the repository's required tests.
   Merge only when the final SHA is clean and all required evidence is present.
