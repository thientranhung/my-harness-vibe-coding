# Repository Guidelines

## Project Structure & Module Organization

This repository packages an installable AI-assisted development harness; it is not a
product application.

- `harness/` is the candidate payload staged for an adaptation agent. It contains
  `.claude/` agent, rule, and skill definitions; `.agents/skills/`; governance docs;
  and operational shell scripts.
- `templates/` contains bootstrap shapes the adaptation agent may use for missing
  project-owned entry/truth documents. Preserve `{{PROJECT_NAME}}` as the only token.
- `prompts/ADAPT-HARNESS.md` owns semantic fresh-install and upgrade behavior.
- `RELEASE-NOTES.md` owns semantic intent and migration guidance for the current release.
- `install.sh` only stages an immutable release under the target's `.astraler/`.
- `check-requirements.sh` validates required and optional machine tooling.
- `VERSION` is the source package version. Read `README.md` and `CLAUDE.md` before
  changing harness behavior.

## Build, Test, and Development Commands

There is no compilation step or dependency manifest. Validate shell and installer
changes with:

```bash
bash -n install.sh check-requirements.sh
./check-requirements.sh --optional-too
./install.sh /path/to/scratch/repo --project-name "Demo App"
```

For staging smoke tests, verify a fresh run writes only `.astraler/`, an identical rerun
is unchanged, and changed package content under the same version is rejected. Test the
agent adaptation contract separately against fresh, customized, and legacy projects;
verify runtime-specific skills remain separated and all generated links resolve.

## Coding Style & Naming Conventions

Shell scripts use Bash, two-space indentation, uppercase names for shared configuration,
lowercase names for counters and local state, and `set -euo pipefail` where appropriate.
Quote paths and variables. Keep Markdown concise, use repository-relative paths, and
preserve existing role contracts and `FW-xxx` references. Payload and templates must
remain generic: use placeholders such as `<port>` instead of project names, credentials,
or machine-specific values.

## Testing Guidelines

No automated test framework or coverage threshold exists. Every shell edit requires
`bash -n`; installer changes require immutable stage-only smoke tests, while payload,
prompt, or template changes require adaptation scenarios and runtime validation. Keep
`README.md` synchronized with actual behavior. Bump `VERSION` in the same commit for any
payload, installer, prompt, or template change, and update `RELEASE-NOTES.md`.

## Commit & Pull Request Guidelines

Recent history uses short, imperative subjects, often scoped (`docs:`, `harness:`), with
one concern per commit. Direct owner commits to `main` are accepted for this small
package, but branches and review are preferred for substantial changes. Pull requests
should explain the behavior changed, list validation commands and results, identify
documentation/version updates, and call out compatibility or migration effects. Never
commit secrets or personally identifying data.
