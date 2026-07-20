# CLAUDE.md — astraler-harness-vibe-coding (the harness PACKAGE repo)

This repo is NOT a product codebase — it is the **package** that ships the vibe-coding
operating framework (three personas Thomas/Dan/Rin, worktree isolation, gates, governance
docs) into other projects. Read `README.md` first for what the harness is; this file is
how to WORK ON the package itself.

## What lives where (single owners)

| Path | Owns |
|---|---|
| `harness/` | The PAYLOAD — everything `install.sh` copies into a target project verbatim. `.claude/agents|rules|skills`, `.agents/skills` (bundled Matt Pocock method pack), `docs/governance/`, `scripts/`, `.claude/settings.json` |
| `templates/` | The four entry docs rendered per-project with `{{PROJECT_NAME}}`: `CLAUDE.md`, `AGENTS.md`, `docs/SYSTEM.md`, `docs/INDEX.md` |
| `install.sh` | Requirements gate → payload copy (skip-if-exists; `--force` to overwrite) → skill-pack symlinks → template render → version stamp + watcher sync |
| `check-requirements.sh` | Machine doctor — the 7 REQUIRED items (claude CLI, git worktree, herdr binary + skill, codex CLI + Claude plugin, canonical watcher path) |
| `VERSION` | Package version; installed targets carry it as `.claude/harness-version` |

## Invariants when editing this repo

1. **Payload stays generic.** No project/product nouns (Etsy, Gelato, shop names, real
   ports, session names, machine paths) anywhere in `harness/` or `templates/` —
   placeholders (`<session-name>`, `<port>`) or neutral examples only. Origin-project
   incident narratives are the ONE exception and must be marked
   "(incident from the origin project)". Gate before commit:
   `grep -ri 'etsy\|gelato\|nizzy\|thien-auto\|49222\|alafriday\|8787\|5174' harness/ templates/` → zero hits.
2. **Installer is idempotent and non-destructive.** Re-running against an installed
   target must never clobber existing files without `--force`, and must report
   installed/overwritten/skipped honestly. Any installer change gets a smoke test:
   install into a scratch git repo, re-run to confirm skips, check symlinks resolve
   (`find .claude/skills -type l ! -exec test -e {} \; -print` → empty).
3. **Bump `VERSION` on ANY payload/installer/template change**, in the same commit.
   `bash -n install.sh check-requirements.sh` before committing.
4. **README stays in sync** — the "What you get" table, Requirements table, and "The
   installer:" step list must match reality in the same commit that changes them.
5. **Two-way sync with live projects.** The harness also runs (as installed copies) in
   real projects. A fix made in a project's copy of an agent/rule/skill/governance doc
   must be ported back HERE and `VERSION`-bumped; a fix made here reaches projects via
   `install.sh --force`. Neither side is allowed to silently drift. The origin project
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
- **Scripts** (`harness/scripts/`): `herdr-watch-terminal.sh` also exists at the
  canonical machine path `~/.claude/scripts/`; keep both in sync in the same change.
- **Templates**: keep `{{PROJECT_NAME}}` as the only substitution token (install.sh `sed`
  depends on it).

## Testing an installer/payload change

```bash
bash -n install.sh check-requirements.sh
./check-requirements.sh --optional-too
D=$(mktemp -d)/demo && mkdir -p "$D" && git -C "$D" init -q -b main
./install.sh "$D" --project-name "Demo App"   # fresh install
./install.sh "$D"                              # re-run → all skips
grep -rn "{{PROJECT_NAME}}" "$D" || echo clean # no unrendered tokens
```

## Known deployments

Installed targets (check their `.claude/harness-version` when debugging): the origin
project `etsy-fulfillment-thanh` (pre-package, files predate v0.1.0 — treat as drift
source, not a clean install), and `Doodle Dream` at
`~/Documents/1.DATA/5.Web2app/Research PWA` (v0.2.0).
