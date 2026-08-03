---
name: code-scout
description: Thomas recipe for the codebase-scout dispatch in the plan-from-codemap rule — map the CURRENT state of the exact area a plan will touch (files, seams, flow), cross-checking codemap claims in passing, so plans are written from reality, not memory. Use at the START of planning any slice that touches code (step 2 of plan-from-codemap, working-method §5), when the owner says "map hiện trạng / khảo sát vùng X", or when the staleness audit flags an old doc whose area a plan enters.
---

# Code-scout (narrow, sonnet 4.6 — eyes on the ground before every plan)

Policy owner: working-method §5 "Plan from the codemap first". This skill is the dispatch
mechanics. The sequence is always: **codemap load (no subagent) → THIS dispatch → plan**.

## When it fires (triggers)
1. **Every plan that touches code** — after you load the owning module doc(s) via
   `docs/INDEX.md`, before you write the plan. Skip ONLY for doc-only slices.
2. Owner says "map hiện trạng" / "khảo sát vùng X trước khi plan".
3. The staleness audit (`scripts/docs-staleness-audit.sh`) flagged an old doc covering the
   area a plan enters → widen this dispatch's scope for that area (old map = weak map).

## The brief — the scout knows ONLY what you pack (same discipline as Rin/Codex)
Dispatch: Agent tool, **`subagent_type: "code-scout"`** (`.claude/agents/code-scout.md` —
read-only, sonnet 4.6 pinned, report shape baked into the executor; the two-sided
pattern: this skill owns YOUR side, the agent file owns ITS side — a read-and-conclude
role, not a checklist role: owner 2026-08-03). The brief MUST carry:
- (a) **Scope**: the exact files/dirs the plan will touch — narrow; never "map the app".
  (The scout itself loads the app's `CODE-MAP.md` first — the WHERE layer — so you don't
  need to paste structure into the brief; only paste claims you need cross-checked.)
- (b) **What the change is** (one paragraph) — so the scout knows which seams matter.
- (c) **Codemap claims to cross-check, QUOTED** (optional): the module-doc/CODE-MAP lines
  whose truth the plan depends on.
- (d) **The questions** the plan needs answered where the docs are silent.

## After the report
- The **AREA MAP + answers** feed the plan directly; the plan file cites which docs were
  read and what the scout mapped — a plan with no citations is a plan from memory.
- **BLAST RADIUS hits are scope corrections, not FYI**: every out-of-scope consumer the
  scout named either enters the plan (impact section / test target) or gets an explicit
  "unaffected because …" line. Ignoring one is how a narrow scope becomes a Codex P1
  (real incident from the origin project: `MappingPanel` missed by a narrow scope, caught
  only at end-of-review).
- **NEGATIVE CLAIMS (UNPROVEN) are hypotheses, not facts**: before any plan milestone
  depends on an absence the scout reported, re-run and EXTEND the searches it listed —
  a scout's "missing" proves only that its patterns missed.
- **DRIFTED** cross-checks are docs-sync debt (`rules.md` §2): fold the doc correction into
  the slice (or file it) — this applies to module docs AND `apps/<app>/CODE-MAP.md` lines.
  This loop keeps both codemap layers trustworthy enough to plan from.
