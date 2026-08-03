# Astraler Harness 0.11.4

## Release intent

Dan may now REACH FOR the runtime's own simplify tooling instead of applying the lens
from memory. The simplify pass was already mandatory before PR (working-method §3), but
no contract said whether Dan could invoke the tool that does it — and the obvious tool
(Claude Code's built-in `/simplify`) applies fixes by default, which would make the
read-only slice lead a second writer. This release grants the tool and names the guard.

## Behavioral changes

- **Dan may run simplify/review tooling — REPORT-ONLY, enforced at the invocation.** The
  runtime's own tooling may SOURCE Dan's findings; a tool that would APPLY fixes is
  James's to run, never Dan's (one writer, FW-026). The guard is written as an action,
  not a caution: Dan suppresses the apply step IN the invocation (`/simplify` on Claude
  is invoked with "findings only, edit no files"), because a loaded skill's own text
  pushes toward applying and restraint alone is a weak guard. Where a runtime has no
  such tool, Dan applies the lens by reading — the outcome is the contract, the tool is
  not.
- **Lens timing made explicit:** code-review lens on each increment's diff; simplify lens
  on the WHOLE slice diff before PR (matching the working-method §3 table, which already
  made that pass mandatory for product-code slices).
- **Claude adapter names the tool:** `/simplify` is a Claude Code built-in — the package
  does not ship it and cannot guarantee it on other runtimes. Codex ships `codex review`
  (a review action, not a simplify action); opencode ships neither. Keeping Dan on the
  Claude runtime is therefore what keeps the simplify lens available to a slice whose
  James runs on Codex or opencode.

## Migration guidance

- Doc-only diff, two files: `.agents/roles/dan-senior.md` step 4 and the Claude
  `dan-senior` adapter. No new skill, no new file — the simplify step itself is
  unchanged and was already mandatory.

## Validation floors

- No contract permits Dan to write product files; the simplify grant is explicitly
  report-only in both the neutral role and the Claude adapter.
- A slice whose James runs on Codex/opencode still gets a simplify pass, sourced by Dan.
- All 0.11.3 floors unchanged.
