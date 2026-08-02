---
doc: truth-model
status: stable
owner: workspace-maintainers
last-reviewed: 2026-06-28
applies-to: workspace
lang: en
---

# Truth Model — who owns which truth

Defines, once, which doc type owns which kind of truth, and how to resolve
conflicts. The routers ([`docs/INDEX.md`](../INDEX.md), [`docs/SYSTEM.md`](../SYSTEM.md),
[`AGENTS.md`](../../AGENTS.md)) only decide *what to load*; this file decides *what
is authoritative*. Operating technique → [`working-method.md`](working-method.md);
project rules → [`rules.md`](rules.md).

## 1. The one invariant

**Code is the ultimate behavior truth. Docs are the design target.** Current
behavior must trace back to code + evidence. Docs say what the system *should*
do; when a doc and the running code disagree, that is a GAP to close
([`rules.md`](rules.md) §3), not a fact to cite.

Do **not** treat tracking notes, plans, or `.scratch/` history as behavior truth.
They explain what happened; they do not define current behavior.

## 2. Owning source of truth (per claim type)

| Claim about… | Owner doc | Notes |
| :--- | :--- | :--- |
| System architecture, components, non-negotiable rules, status enums, doc routing | `docs/SYSTEM.md` | Read first; single system source of truth |
| Locked architecture decisions + rejected alternatives | `docs/adr/01-architecture-decisions.md` | Don't re-litigate; supersede only via a new ADR |
| API HTTP endpoints, request/response shapes | `docs/api-contract.md` | |
| DB schema, entity status FSMs, idempotency, retry | `docs/state-machine.md` | |
| Core domain resolution logic | the owning domain doc under `docs/` (per `docs/INDEX.md`) | |
| External provider APIs, webhooks | the provider's external-API doc under `docs/` | External-API truth |
| Client/surface architecture and behavior | the owning surface-design doc under `docs/` | |
| System redesigns (system design, schema, tech stack) | `docs/architecture/` + `docs/architecture/decisions/` | **Target design** — not shipped |
| UI/UX design system, visual tokens, screen wireframes | `docs/stakeholder/design-guidelines/` (`DESIGN.md`, palette css, `wireframes/*.md`) | **Target design** — authoritative for UI/UX; one design language only, archived variants never win |
| Env vars / secrets | `.env.example` (names) + `docs/env-setup.md` | Values never in tracked files |
| Deploy / infra provisioning | `docs/deploy.md` | |
| Stakeholder intent / raw input | `docs/stakeholder/` **except `design-guidelines/`** | Immutable input; not implementation truth |
| Operating technique / workflow | `docs/governance/working-method.md` | |
| Project rules / docs-sync / framework changes | `docs/governance/rules.md` | |
| Persona role contracts (Thomas/Dan/James/Rin) | `.claude/agents/thomas-leader.md` / `.agents/roles/dan-senior.md` / `.agents/roles/james-dev.md` / `.claude/agents/rin-reviewer.md` | Dan and James are runtime-neutral; Claude/Codex launch files are adapters; role → runtime/model/effort in the owner-editable `.agents/orchestrator.md`. Single owners — governance docs point, never restate |

## 3. Authority order (highest wins)

1. **Running code + a real-run artifact** — what the system actually does now.
2. **ADR** (`docs/adr/`) — a locked decision; overrides prose docs on the decided point.
3. **Owning root doc** (`docs/*.md` from the table above) — the design target.
4. **`docs/architecture/` redesign docs + `docs/stakeholder/design-guidelines/`** — authoritative only for the *target* design work (architecture/data vs UI/UX), not current behavior.
5. **`docs/references/`, `docs/archive/`, `.scratch/`** — historical / temporary; never wins.

`docs/stakeholder/` **except `design-guidelines/`** sits outside this ladder: it
is **input**, not a behavior claim. It can require a change to docs 2–4 but never
directly states current truth. `design-guidelines/` is the exception: it is
authoritative target design (level 4), not raw input.

## 4. Resolving a conflict

1. Identify the claim type → its owner doc (§2).
2. Is there a newer ADR or service doc that supersedes it (§3)?
3. Check code + a real-run artifact — does the system actually behave that way?
4. If doc ≠ code: code is current truth; the doc is a GAP → update the owner doc in
   the same slice ([`rules.md`](rules.md) §2–3).
5. If two docs at the same level conflict: the more specific owner wins; if still
   unclear, **stop and report the ambiguity** instead of guessing.

## 5. Self-correction checks (before changing code or docs)

1. What is the owning source of truth for this claim?
2. Is there a newer ADR or doc that supersedes it?
3. Which invariant could this violate?
4. Which test or real-run artifact would prove the claim after the change?
5. Am I reading a plan/history/`.scratch/` document as if it were current runtime truth?

If answers are unclear, stop and report — do not guess.
