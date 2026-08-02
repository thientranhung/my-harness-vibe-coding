# Build loop + gates (always-on invariant · FW-019 → FW-026)

Full method: `docs/governance/working-method.md` (§3–§4, §7) + `docs/governance/rules.md`
§3. Role contracts: `.claude/agents/thomas-leader.md` / `dan-implementor.md` /
`rin-pr-reviewer.md` (single owners — resolve WHICH you are via
`.claude/rules/role-thomas.md` FIRST). This is the always-loaded core so no session drifts:

- **Three personas, one harness.** **Thomas** (root) aligns → plans → gates the plan →
  dispatches → verifies BY ARTIFACT (diff/test/screenshot, never self-report) → owns merge
  + Herdr/Git cleanup; he does NOT hand-write product slices. **Dan** (one fresh
  `dan:<slice-key>` Herdr session/tab + own worktree/branch per slice, using the selected
  Claude or Codex adapter) builds and runs its OWN runtime-native full loop — tdd +
  simplify + Standards/Spec author self-review → fixes to green → pushes. **Rin** (Agent-tool subagent
  `subagent_type:"rin-pr-reviewer"` + `isolation:"worktree"`) independently re-reviews the
  explicit `<base>...<branch>` diff + the PR checklist and reports; the fix loop is
  Thomas-orchestrated (Rin reviews in fresh Claude context → Dan fixes in its selected
  runtime → fresh Rin re-gates the new SHA). Reviewer ≠ author holds because Rin is a
  separate isolated agent AND the final
  Codex pass is a different vendor. Dispatch is **always worktree-isolated** —
  unconditional (FW-016; `.claude/rules/agent-worktree-isolation.md`). Non-product work
  (reads/searches/advisory, light governance/ops/doc edits) stays with Thomas.
- **Codex = end-of-phase only, ONE pass, never inside an iteration loop** (owner
  2026-07-16). At most 2× per slice: (1) **plan END** — ONE adversarial pass on the
  committed plan (`--base <ref>`; focus text advisory, not scope; findings resolved once
  under `## Plan gate` in the plan file — no plan goes to build ungated, no re-gate loop);
  (2) **review END** — ONE `codex review --base <ref>` by Thomas on the final SHA after
  Rin converges (re-gate only for a structural fix — judgment, not a loop). Invocation
  mechanics → the `/codex-gate` project skill; raw `codex exec` fallback-only; review ≠
  rescue.
- **Branch → PR → Review, always.** Slice branch off `main` → build (repo-root
  full typecheck + tests green, e.g. `pnpm -r typecheck` + `pnpm -r test`) → `/simplify` → docs-sync → PR →
  `/code-review` (Dan self-gate) → Rin independent review → ONE end-of-review codex →
  merge when clean. **Never commit product code straight to `main`.** Doc-only governance
  diffs: ONE Codex pass + human accept (rules §7).
- **Long-running work:** epic `STATUS.md` in `.scratch/<slug>/` is the resume contract
  (Now/Done/Next/Blockers/Decisions); re-ground from it + `git log` after any session
  break or manual/automatic compaction. Before manual `/compact`, record branch/SHA,
  acceptance progress, exact checks, blockers, and next action. `/clear` never continues or
  crosses a slice boundary; dispatch a fresh Dan session. Merged small PRs are the
  checkpoints.
