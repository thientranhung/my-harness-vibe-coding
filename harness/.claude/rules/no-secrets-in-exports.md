# Never commit secrets or PII (esp. in export/evidence/snapshot steps)

Always-on invariant (FW-015, `docs/governance/memory/recurring-failure-modes.md`; a
pre-wipe evidence export once committed a live webhook secret + customer PII — incident
from the origin project).

- Export / snapshot / evidence / seed steps emit **sanitized or synthetic** data ONLY.
- Gitignore raw dump/export directories; keep only a sanitized counts-only summary.
- Any diff adding data files gets an explicit secret/PII check before commit; a value
  that touched a tracked file is burned — rotate it.
- Applies to `.scratch/**`, seed/export scripts, any `*-export*` / `*dump*` artifact.
