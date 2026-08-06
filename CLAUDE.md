# CLAUDE.md — astraler-harness-vibe-coding (the harness PACKAGE repo)

This repo is NOT a product codebase — it is the **package** that ships the vibe-coding
operating framework (three personas Thomas/Dan/Rin, worktree isolation, gates, governance
docs) into other projects. Read `README.md` first for what the harness is; this file is
how to WORK ON the package itself.

## What lives where (single owners)

| Path | Owns |
|---|---|
| `harness/` | The PAYLOAD — everything `install.sh` stages verbatim. Runtime-neutral roles + shared skills under `.agents/`, Claude adapters under `.claude/`, Codex agents/profile templates under `.codex/`, opencode role adapters under `.opencode/agents/`, governance, scripts, and distilled context |
| `templates/` | Bootstrap shapes the adaptation agent may use when project-owned `CLAUDE.md`, `AGENTS.md`, `docs/SYSTEM.md`, or `docs/INDEX.md` is missing |
| `install.sh` | Mechanical staging only: copy one immutable release under `.astraler/releases/<version>/`, set `CANDIDATE`, and print the agent adaptation instruction; never edit project files |
| `RELEASE-NOTES.md` | Semantic intent for the current immutable release; adaptation reads it before structural diffs |
| `check-requirements.sh` | Machine doctor — 8 surfaces: **Claude CLI (hard-required, NOT degradable — it is the only runtime that can host Rin's gate loop, so a Codex-only machine gets a MISS: it can run Dan and James but cannot gate)**, git worktree, Herdr 0.8.0 floor (version comparison AND API probe — the probe alone cannot establish a floor) + skill, canonical watcher path (hard-required), plus the Codex side (CLI, Claude plugin, role profiles thomas-leader/dan-senior/james-dev/rin-reviewer) which degrades to single-provider mode with a WARN when CODEX is absent — that loses only the cross-vendor arm, recorded `NOT RUN`; opencode is an optional third provider (OK when present, never gates) |
| `VERSION` | Package version; installed targets carry it as `.claude/harness-version` |

## Invariants when editing this repo

1. **Payload stays generic.** No project/product nouns (Etsy, Gelato, shop names, real
   ports, session names, machine paths) anywhere in `harness/` or `templates/` —
   placeholders (`<session-name>`, `<port>`) or neutral examples only. Origin-project
   incident narratives are the ONE exception and must be marked
   "(incident from the origin project)". Gate before commit:
   `grep -ri 'etsy\|gelato\|nizzy\|thien-auto\|49222\|alafriday\|8787\|5174' harness/ templates/` → zero hits.
2. **Staging is idempotent and project-blind by design.** `install.sh` may write only
   under target `.astraler/`; it must never edit project files. Same-version staged
   content is immutable: identical reruns succeed, changed content requires a `VERSION`
   bump. Semantic install/upgrade belongs to `prompts/ADAPT-HARNESS.md` and the agent.
3. **Bump `VERSION` on ANY payload/installer/template change** and update
   `RELEASE-NOTES.md` in the same commit. `bash -n install.sh check-requirements.sh`
   before committing.
4. **README stays in sync** — the "What you get" table, Requirements table, and "The
   installer:" step list must match reality in the same commit that changes them.
5. **Two-way sync with live projects.** The harness also runs (as installed copies) in
   real projects. A fix made in a project's copy of an agent/rule/skill/governance doc
   must be ported back HERE and `VERSION`-bumped; a fix made here reaches projects by
   staging a new release and running the adaptation agent. Neither side is allowed to
   silently drift. The origin project
   (`etsy-fulfillment-thanh`) predates the package and is the most likely drift source.
6. **The harness's own discipline applies to its source.** The payload preaches
   branch → PR → review for product repos; for THIS small doc/script package, direct
   commits to `main` by the owner's root session are accepted — but keep commits small,
   one concern each, with honest messages. Never commit secrets (rule
   `harness/.claude/rules/no-secrets-in-exports.md` binds here too).

## Editing guidance

- **Persona/rule/skill contracts** (`harness/.claude/**`): these are load-bearing prompt
  documents. Preserve their structure and FW-xxx references; edit surgically. If a change
  alters the METHOD (gates, isolation, roles), update `harness/docs/governance/` in the
  same commit (docs-sync applies inside the payload too).
- **`harness/docs/governance/memory/recurring-failure-modes.md`** is an append-mostly
  ledger — never rewrite or shorten existing FW entries.
- **Scripts** (`harness/scripts/`): `herdr-watch-terminal.sh` may also exist at the
  canonical machine path `~/.claude/scripts/`; adaptation compares and syncs it rather
  than package development mutating machine-local state.
- **Templates**: keep `{{PROJECT_NAME}}` as the only substitution token so the adaptation
  agent can render missing project-owned bootstrap docs consistently.

## Testing an installer/payload change

```bash
bash -n install.sh check-requirements.sh
./check-requirements.sh --optional-too
D=$(mktemp -d)/demo && mkdir -p "$D" && git -C "$D" init -q -b main
./install.sh "$D" --project-name "Demo App"   # stage candidate
./install.sh "$D"                              # identical rerun
git -C "$D" status --short                     # only .astraler/ is new
```

## Known deployments

Installed targets (check their `.claude/harness-version` when debugging): the origin
project `etsy-fulfillment-thanh` (v0.9.0 applied 2026-08-02, upgraded from v0.6.0; as the
pre-package origin it remains the most likely drift source — its local edits predate the
package), and `Doodle Dream` at `~/Documents/1.DATA/5.Web2app/Research PWA` (v0.2.0).
