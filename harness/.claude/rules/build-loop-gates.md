# Build loop + gates (always-on invariant · FW-019 → FW-026)

Full method: `docs/governance/working-method.md` (§3–§4, §7) + `docs/governance/rules.md`
§3. Role contracts: `.claude/agents/thomas-leader.md` / `dan-senior.md` / `james-dev.md` /
`rin-reviewer.md` (single owners — resolve WHICH you are via
`.claude/rules/role-thomas.md` FIRST). This is the always-loaded core so no session drifts:

- **Four personas, one harness.** **Thomas** (root) aligns → plans → gates the plan via Rin
  → dispatches → verifies BY ARTIFACT (diff/test/screenshot, never self-report) → owns merge
  + Herdr/Git cleanup; he does NOT hand-write product slices. **Dan** (senior slice lead,
  pane `dan:<slice-key>` of the slice tab `slice:<slice-key>`, using the Claude or
  Codex adapter his `.agents/orchestrator.md` row names — per-role, so Dan's and James's
  runtimes may differ) orchestrates the slice: he starts **James**
  (executor, sibling pane `james:<slice-key>`, same worktree — the ONLY writer), feeds
  micro-briefs, verifies each increment by artifact, and delivers simplify + code-review
  lenses as findings only — James applies every fix. Dan's approval is formative team
  confidence, never independent approval. **Rin** (Agent-tool subagent
  `subagent_type:"rin-reviewer"` + `isolation:"worktree"`) is the SOLE independent gate,
  at milestones only: `mode=adversarial` on every finalized plan, `mode=code-review` on the
  explicit `<base>...<branch>` diff + PR checklist for every slice/PR and epic close; the
  fix loop is Thomas-orchestrated (Rin reports → Dan directs James to fix → fresh Rin
  re-gates the new SHA). Reviewer ≠ author holds because Rin is a separate isolated agent
  AND its cross-vendor arm prefers the other vendor's runtime. Dispatch is **always
  worktree-isolated** — unconditional (FW-016; `.claude/rules/agent-worktree-isolation.md`).
  Non-product work (reads/searches/advisory, light governance/ops/doc edits) stays with
  Thomas.
- **Cross-vendor arm = end-of-phase only, ONE pass, never inside an iteration loop** (owner
  2026-07-16). It lives INSIDE Rin's gates now, at most 2× per slice: (1) **plan END** —
  Rin `mode=adversarial` on the committed plan (`--base <ref>`; focus text advisory, not
  scope; findings resolved once under `## Plan gate` in the plan file — no plan goes to
  build ungated, no re-gate loop); (2) **review END** — Rin `mode=code-review` on the final
  SHA after the slice converges (re-gate only for a structural fix — judgment, not a loop).
  On a Claude root Rin PREFERS the codex-in-Claude plugin for this arm and fails over to
  the Claude lens when Codex is unavailable — always recording which vendor ran. Invocation
  mechanics → the `/codex-gate` project skill; raw `codex exec` fallback-only; review ≠
  rescue.
- **Branch → PR → Review, always.** Slice branch off `main` → build (James under Dan's
  direction; repo-root full typecheck + tests green, e.g. `pnpm -r typecheck` +
  `pnpm -r test`) → Dan's simplify/code-review findings applied → docs-sync → PR →
  Rin independent milestone gate → merge when clean. **Never commit product code straight
  to `main`.** Doc-only governance diffs: ONE cross-vendor pass + human accept (rules §7).
- **Long-running work:** epic `STATUS.md` in `.scratch/<slug>/` is the resume contract
  (Now/Done/Next/Blockers/Decisions); re-ground from it + `git log` after any session
  break or manual/automatic compaction. Before manual `/compact`, record branch/SHA,
  acceptance progress, exact checks, blockers, and next action — this binds BOTH the Dan
  and James sessions. `/clear` never continues or crosses a slice boundary; dispatch a
  fresh slice tab. Merged small PRs are the checkpoints.
