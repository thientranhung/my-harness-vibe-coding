# Never commit secrets or PII (esp. in export/evidence/snapshot steps)

Always-on invariant (FW-015, `docs/governance/memory/recurring-failure-modes.md`). A real
incident (from the origin project): a "pre-wipe export as evidence" step committed a live
`whsec_…` provider webhook secret + customer PII (names/emails/addresses) into git.

- An export / snapshot / evidence / seed step MUST emit **sanitized or synthetic** data only —
  never raw credentials, tokens, API keys, webhook secrets, or customer PII.
- Gitignore any raw database dump / data export directory; keep only a sanitized counts-only summary
  as the evidence trail.
- Any diff that adds data files gets an explicit "does this commit a secret or PII?" check
  before commit. A value that has touched a tracked file is burned — rotate it.
- This applies to `.scratch/**`, seed/export scripts, and any `*-export*` / `*dump*` artifact.
