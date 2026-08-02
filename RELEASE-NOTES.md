# Astraler Harness 0.11.2

## Release intent

Two port-backs from the first 0.11.1 deployment run (the PORT-BACK ritual working as
designed): a sharper override law the project wrote locally, and a validation fix for an
opencode CLI behavior observed live.

## Behavioral changes

- **`runtime=` override re-resolves the WHOLE row (FW-030):** the overridden role uses
  the orchestrator.md row that already targets that runtime — runtime + model + effort
  together. Never carry the active row's model/effort under a different runtime; no row
  targeting the overridden runtime → STOP and ask, never invent one.
  (`dispatch-slice`.)
- **opencode agent validation uses `--pure`:** external opencode plugins can filter
  project agents out of `opencode agent list`; `--pure` lists them reliably. Updated in
  `dispatch-slice` and the ADAPT validation floor (observed live: without `--pure` the
  four adapters appeared missing while being perfectly staged).

## Migration guidance

- Doc-only merge into `dispatch-slice`; projects that already carry the local override
  law (the origin project) converge.

## Validation floors

- An overridden dispatch prints a launcher whose model/effort come from the row matching
  the override runtime, never a hybrid.
- `.opencode/agents/` validation passes on machines with opencode plugins installed.
- All 0.11.1 floors unchanged.
