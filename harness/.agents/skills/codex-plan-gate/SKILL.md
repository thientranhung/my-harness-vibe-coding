---
name: codex-plan-gate
description: Codex-runtime arm of Rin's adversarial plan gate — an independent read-only review by a fresh Rin in a Herdr gate pane (the only legal gate form) before a non-trivial plan is sent to implementation.
---

# Codex Plan Gate (Rin's adversarial mode on the Codex runtime)

This is the Codex-runtime workflow for Rin's `mode=adversarial` milestone gate. The
gate's cross-vendor arm always calls the OTHER vendor: on a Codex root that is a Claude
pass at plan END, opening only AFTER Rin's own gate loop converges, at most twice — the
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

1. Finish the plan and make its scope, acceptance criteria, dependencies, validation, and
   safety floors explicit.
2. Dispatch **Rin in `mode=adversarial`** — the same single gate identity every runtime
   uses — as a Herdr GATE PANE, the only legal gate form (`review-with-rin` owns the form,
   the lifecycle and the report path; a runtime that cannot write the report file is a
   misconfigured row to raise with the owner, not a form to work around). Send the plan
   path, owner intent, relevant system-doc paths, and safety floors. Rin attacks
   assumptions, missing cases, unnecessary complexity, hidden coupling, rollback, and
   whether the plan serves the stated intent; it reports to the schema owned by
   `docs/governance/working-method.md` §4 and **labels every finding blocking /
   non-blocking** — the label the loop below terminates on. It is read-only and
   RETURNS its report; YOU persist it, creating the directory and verifying the write
   landed before any cleanup:

   ```bash
   mkdir -p .scratch/<epic>/gates
   # write the returned report to the path below
   test -s .scratch/<epic>/gates/<artifact-key>-<short-sha>.md   # MUST pass before cleanup
   ```

   `<artifact-key>` is resolved at dispatch and names everything the gate creates: the
   PLAN's slug here (a plan has no slice key), the slice key for a code-review gate.

3. **You — not the reviewer — classify which findings are real.** Resolve each as fixed or
   `wontfix` with a reason, then **re-gate the revised plan and repeat until REAL findings
   are exhausted** — a plan gate is not one pass; nothing else verifies that the fixes
   closed the findings. A round with no BLOCKING finding closes the loop; a recorded
   wontfix is a legal exit; rounds that stop converging go to the OWNER, not to a counter.
   The CROSS-VENDOR pass is what stays capped — it runs once the loop has converged, at
   most twice, the second only after BLOCKING findings and over the FULL artifact.
4. Record under `## Plan gate` in the plan artifact, **one section per ROUND**, only what
   that round can know: date, verdict, reviewed plan path, and each finding's resolution.
   The vendor that ran — or `cross-vendor arm: NOT RUN — <reason>` — is recorded ONCE in
   the converged outcome, because the arm fires only after the loop ends.
5. Dispatch implementation only after blocking findings are resolved.
