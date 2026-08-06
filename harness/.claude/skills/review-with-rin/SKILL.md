---
name: review-with-rin
description: Thomas-only recipe to run Rin's independent milestone gates — mode=adversarial on a finalized plan/spec, mode=code-review on a product slice/PR or epic close. Pack the context brief (mode, refs, spec, owner intent, UI evidence), dispatch Rin as a Herdr GATE PANE (the only legal form — no subagent fallback; cannot create a pane → STOP), act on the report Rin writes outside every checkout, and loop a FRESH Rin per round to convergence — then Thomas, never Rin, fires the cross-vendor arm. MANDATORY for every plan and every product-code slice. Use when a plan is finalized, the owner says "Review PR với Rin …", or Dan hands back an artifact.
---

# Review with Rin (independent milestone gates — always an observable gate pane)

Preconditions: you are **Thomas**. Rin's contract: `.claude/agents/rin-reviewer.md`.
Rin is the SOLE independent gate and fires at milestones only: every finalized plan/spec
(`mode=adversarial`), every product-code slice/PR and epic close (`mode=code-review`).
Dan's in-loop senior review of James's work is formative and never substitutes. The only
exception: doc-only governance diffs → ONE cross-vendor pass + owner accept instead.

## 1. Pack the brief — Rin is isolated; it knows ONLY what you send
The dispatch prompt MUST carry (a context-starved Rin judges "clean", never "right"):
- (a) **Mode**: `adversarial` (finalized, COMMITTED plan/spec — pass the plan path + base
  ref) or `code-review` (slice/PR/epic — pass explicit base + branch; Rin reviews
  `git diff <base>...<branch>` — three-dot, so it works from the detached gate worktree
  whatever its HEAD; never rely on its HEAD).
- (b) **Spec/issue file path** + acceptance criteria (usually `.scratch/<slug>/issues/*.md`).
- (c) **Owner intent, one paragraph** — what the milestone is FOR + must-not-break floors
  (intent not packed = invisible to the reviewer).
- (d) UI slices: pointer to `docs/stakeholder/design-guidelines/frontend-gate-rubric.md` +
  the slice team's browser-verify evidence (screenshots).

## 2. Dispatch

**Define `<artifact-key>` first — it names everything this gate creates.** A gate is not
always about a slice: `mode=adversarial` reviews a finalized PLAN, which has no slice key.
So resolve one key at dispatch and use it for the tab, the worktree directory, the pane,
the agent name and the report filename:

| mode | `<artifact-key>` |
| :--- | :--- |
| `adversarial` | the plan's slug (e.g. the `.scratch/<epic>/` plan filename without extension) |
| `code-review` | the slice key |

Never leave it as a literal placeholder and never invent a slice key for a plan gate — the
report would land somewhere nobody looks.

**Rin ALWAYS runs as a Herdr GATE PANE. There is no other legal form (owner 2026-08-06).**
The Agent-tool subagent is no longer a gate form at all. Cannot create a pane — herdr
unreachable, the workspace not nameable, no launcher for the `rin-reviewer` row's runtime
→ **STOP and tell the owner. Never substitute, never proceed ungated.**

This replaces the 0.12.0 lookup, which asked "is there a live `slice:<slice-key>` tab?" —
a question with **no referent at a plan gate**, because a plan is gated BEFORE its slice is
dispatched (no plan builds ungated). It therefore answered "no" every time and made every
PLAN gate a subagent: invisible, at exactly the milestone where design decisions are
actually made. A consuming project measured three consecutive plan gates running unseen
while owner-scale calls were made inside them (FW-033).

Two reasons, and the second is the stronger one:

- **A subagent shares your session**, so it is not structurally an independent
  cross-review — and it does not feel like one either. A form that is "sometimes allowed"
  is the one a dispatcher reaches for under time pressure, which is exactly when
  independence matters most.
- **A gate nobody can observe is trusted on your word**, which is what the gate exists to
  remove. The pane is also the only form the tracked watcher can watch.

This adds no dependency: `check-requirements.sh` already treats herdr as HARD-REQUIRED,
not a warning. **Do not probe the session with `herdr tab list`** — a daemon answering
proves the daemon is up, not that you have a nameable workspace, and `HERDR_ENV` is absent
for the root leader by design (Thomas is a terminal session, not a pane). The only question
left is *can I name the workspace this gate belongs to*, and an ambiguous workspace is a
STOP, never a guess.

**Consequence for the `rin-reviewer` row.** The pane form requires Rin to write exactly one
file outside every checkout (§3). A runtime whose permissions deny ALL writes therefore
**cannot serve a pane gate**, and such a row is a MISCONFIGURED ROW: STOP and report it to
the owner (FW-030), never work around it.

**Today that means CLAUDE.** The owner has ruled (2026-08-06) that Rin's LOOP runs on the
root provider's runtime and that **Codex's role in this method is the cross-vendor ARM**
(§4) — which Thomas fires and which needs no write from Rin — so a `rin-reviewer` row
naming Codex or opencode is a row to raise, not to work around. Combined with "Rin's
Runtime matches the ROOT runtime", **the Rin loop in practice requires a Claude root
today.** opencode's adapter sets `edit: deny`, which denies the write outright. Be precise
about Codex: `.codex/agents/rin-reviewer.toml` is `sandbox_mode="read-only"` and is the
SUBAGENT adapter, no longer a gate form; the PANE profile
`.codex/profiles/rin-reviewer.config.toml` sets no `sandbox_mode` at all, so **its write
posture is UNVERIFIED and must be measured before anyone relies on it either way.**
Sandboxes are NOT widened for this — an enforced read-only posture is precisely what makes
such a reviewer worth having.

**Pane mechanics.** A pane Rin gets its OWN tab `gate:<artifact-key>` and its OWN **detached** worktree at the
reviewed SHA, in the same workspace — NEVER a third pane in the slice tab (that tab holds
exactly `dan:` + `james:`), NEVER the slice worktree (sharing it destroys reviewer
independence and puts a shell-capable reviewer inside the author's checkout):

```bash
# --- gate-file setup: FAIL-CLOSED, and the path is unique to THIS dispatch ---
set -euo pipefail            # pipefail is REQUIRED — see the token note below
GATE_ROOT="${TMPDIR:-/tmp}/astraler-gates"
case "$GATE_ROOT" in /*) ;; *) echo "STOP: TMPDIR is not absolute"; exit 1 ;; esac
REPO_ROOT="$(git rev-parse --show-toplevel)"
case "$GATE_ROOT/" in "$REPO_ROOT"/*)
  echo "STOP: TMPDIR lies under the repo — cleanup would delete the report"; exit 1 ;;
esac
mkdir -p "$GATE_ROOT"
chmod 700 "$GATE_ROOT"                             # explicit, not inherited — see §3
GATE_TOKEN="$(od -An -tx1 -N8 /dev/urandom | tr -d ' \n')"   # unique per dispatch
[ ${#GATE_TOKEN} -eq 16 ] || { echo "STOP: bad gate token"; exit 1; }
GATE_FILE="$GATE_ROOT/<artifact-key>-<short-sha>-$GATE_TOKEN.md"

git worktree add --detach \
  <repo-parent>/<repo-dir-name>.worktrees/gate-<artifact-key> <reviewed-sha>
git worktree list          # verify the exact path before anything uses it (FW-028)
herdr tab create --workspace <workspace-id> --label "gate:<artifact-key>" \
  --cwd <gate-worktree> --no-focus
herdr pane rename <returned-root-pane-id> "rin:<artifact-key>"
herdr pane get <returned-root-pane-id>    # foreground_cwd gate — mismatch is STOP (FW-028)
herdr agent start "rin-<artifact-key>" --pane <returned-root-pane-id> --timeout 60000 \
  --kind <rin-reviewer row: Runtime> -- <argv from the dispatch-slice launcher matrix>
```

**The brief MUST name `$GATE_FILE` as an absolute path.** Rin cannot create a nested
directory and cannot invent the path; you create the directory, you name the file.

**Every check in that block is fail-closed, and each one earns its place:**

- **Absolute, and not under the repo.** A relative or repo-internal `TMPDIR` would put the
  report inside a checkout — the gate worktree is deleted at cleanup, so the report would
  die with it and H2 would be defeated silently. Two cheap conditions catch the realistic
  case. *Known unhandled, deliberately:* a `TMPDIR` that is a SYMLINK into the repo, and
  repo roots other than this one (a sibling worktree). Resolving symlinks and enumerating
  every worktree root is a heavier mechanism than the risk earns, and this release exists
  partly because we shipped mechanisms nobody measured.
- **`mkdir`, `chmod` and the token are STOPs, not best-effort.** A tolerated failure here
  is exactly the class the collection check exists to prevent: setup that "ran" but did not
  land.
- **`pipefail` and the length check are not decoration — without them the token silently
  becomes EMPTY.** `set -e` alone does not catch a failure in the MIDDLE of a pipeline: if
  `od` fails, `tr` still exits 0, the assignment succeeds, and `$GATE_TOKEN` is the empty
  string — which collapses the path straight back to the deterministic form the token
  exists to prevent, with nothing reporting a problem. Verified: `set -e` yields
  `len=0` and survives; `set -euo pipefail` aborts. This is FW-032 inside the mechanism
  written to satisfy FW-032, so keep both guards.
- **`$GATE_TOKEN` is the whole freshness mechanism.** The path is unique to this dispatch,
  so it cannot pre-exist, no `rm -f` is needed before dispatch, and **existence at that
  path IS proof this dispatch produced it** — no mtime comparison, and therefore no
  dependency on `stat -f` (BSD) versus `stat -c` (GNU). It also makes concurrent
  dispatchers safe: two roots gating the same SHA get different paths, neither can delete
  the other's live report, and neither can collect the other's. Re-dispatch after a failed
  round simply takes a fresh token.

The argv comes from the launcher matrix in `.agents/skills/dispatch-slice/` (rows carry
runtime/model/effort, never argv). **Today the only dispatchable gate argv is Claude →
`--agent rin-reviewer`** — per the misconfigured-row rule above, a Codex or opencode
`rin-reviewer` row is raised with the owner rather than launched, and the role has no
fallback row, so no Claude means STOP. No adapter for the needed runtime → STOP and tell
the owner; never improvise a launcher or a permission flag.

NEVER `--dangerously-skip-permissions` on a gate. The brief carries everything §1 lists
PLUS an explicit "stay inside this worktree, never touch another agent's checkout" line
AND the `$GATE_FILE` path.
Cleanup is Thomas's, after the report: **collect and verify `$GATE_FILE` FIRST** (§3 —
copy, verify, then delete only that file) → `herdr tab close <gate-tab-id>` → verify the
pane is gone → `git worktree remove
<gate-worktree>` (never `--force`). Nothing is ever written INSIDE
the gate worktree by the reviewer — the one file Rin writes lives outside every checkout —
so the tree stays clean and the remove succeeds. A REFUSAL is a signal,
not an obstacle: git only refuses when the worktree holds modified or untracked files, so
a correctly-behaving Rin should never trigger it — inspect what was written before doing
anything else. Rin never removes its own worktree.

## 3. Collect the report (Rin's contract)

**The pane CANNOT carry the report, so it does not have to.** A pane read returns only the
pane's VISIBLE ROW COUNT — no `--lines` value or `--source` gets past it — and it reports
SUCCESS while doing so. A consuming project measured a gate pane at `viewport_rows: 60`
against gate reports that routinely run 300+ lines (342 that day). Re-dispatching is not a
remedy: the second attempt produces another report the pane cannot carry either.

**So the report travels as a FILE, and the pane carries only the headline.**

- **Rin writes the FULL report to `$GATE_FILE`** — the absolute path you created and named
  in the brief, in `${TMPDIR:-/tmp}/astraler-gates/`.
- **Rin prints to the pane ONLY**: the verdict line, the blocking / non-blocking counts,
  and one line per BLOCKING finding. That is what keeps the gate observable to the owner
  without asking the pane to carry the artifact.
- **You copy `$GATE_FILE` into `.scratch/<epic>/gates/` and verify it BEFORE cleanup.**

**Why outside every checkout, and why not `/tmp`.** The mechanical reason Rin must not
write into the gate worktree is that you delete that tree at cleanup — a file there is
untracked, makes `git worktree remove` refuse, and dies with the tree. A path outside every
git checkout violates neither that nor the ban on touching YOUR checkout. But it must be
`${TMPDIR:-/tmp}`, **never bare `/tmp`**: on macOS `/tmp` is `1777` and a directory created
under it is world-READABLE (`0755`), while `$TMPDIR` is per-user `0700`. **Gate reports are
evidence artifacts** — they routinely quote production measurements and code — so
`no-secrets-in-exports` (FW-015) binds them, which is why the `chmod 700` is explicit rather
than inherited. Do not "simplify" this back to `/tmp`.

```bash
# after the pane reports, BEFORE any cleanup — all fail-closed
set -euo pipefail
test -s "$GATE_FILE"                                          # exists and non-empty
mkdir -p .scratch/<epic>/gates
DEST=".scratch/<epic>/gates/<artifact-key>-<short-sha>.md"
[ -e "$DEST" ] && { echo "STOP: $DEST already exists — concurrent gate on the same
  artifact AND SHA; do not overwrite, take it to the owner"; exit 1; }
cp "$GATE_FILE" "$DEST"
test -s "$DEST"                                               # MUST pass before cleanup
rm -f "$GATE_FILE"                                            # only what THIS dispatch made
```

**Why there is no freshness check here: the token already is one.** Had the filename been
deterministic, a re-dispatch would reuse the same artifact-key and SHA, so a Rin that never
got as far as writing would leave the PREVIOUS round's file in place and `test -s` would
pass on it happily — a check that cannot fail (FW-032), blessing a stale verdict as this
round's. The per-dispatch token removes the failure mode instead of testing for it: nothing
but this dispatch knows that path.

**The DESTINATION is deliberately NOT tokenized, so it must refuse to overwrite.**
`.scratch/<epic>/gates/` is the durable, human-readable gate history — the thing that
answers "why did we merge this SHA" months later — and a random hex blob in every filename
would damage exactly the property that made it worth persisting. So the token stays in the
temp path only, and collection **stops rather than clobbering**: an existing destination
means two gates converged on the same artifact AND the same SHA, which is pathological and
deserves to be surfaced to the owner, not silently disambiguated.

**If the file is missing or empty — or you cannot establish that it is not — treat it as a
FAILED gate and re-dispatch** (a fresh dispatch takes a fresh token). Never reconstruct
a partial report from the pane and treat it as the verdict: a verdict you cannot read in
full is not a verdict. There is no subagent to fall back to, and that is deliberate.
(On an OPENCODE pane, also remember `idle` is fabricated — never let a terminal state stand
in for having collected the file.)

The rule generalizes: **evidence goes to files; panes and replies carry pointers and
headlines, never artifacts.** (Whether `.scratch/<epic>/gates/` is committed is the
project's call — many projects gitignore `.scratch/`; if you want gate history in git,
track that subpath deliberately and apply `no-secrets-in-exports`.) A verdict held only in
your context dies at the next compaction, which is the second reason the file exists.

**The report schema has ONE owner: `docs/governance/working-method.md` §4.** Check the
returned report against it there rather than against a copy here — a restatement drifts,
and this one already had (it omitted the blocking/non-blocking label the loop terminates
on). A verdict is valid ONLY for its SHA. Record a plan gate outcome under `## Plan gate`
in the plan file (date, verdict, per-finding resolution — appended per ROUND, see §4).

**Read the artifact, never the author's account of it.** A summary table saying a finding
was "folded" is not evidence the body changed: grep the body. Three times in one session a
consuming project recorded findings as folded while the text was untouched — all three
caught only because the reviewer refused to accept the summary as proof.

## 4. Fix loop — independent gate, author-side fixes
**BOTH gates loop.** A plan gate is not one pass: Rin re-gates each revision of the plan
until findings are exhausted, exactly as the code-review gate re-gates each new SHA. A
consuming project measured **7 rounds on a single plan, every round yielding real blocking
findings** — a false premise about imported data, an upsert that would have erased all
tracking, a mechanically wrong concurrency claim, a reaper predicate that could never fire,
six data-migration traps, and an interface shape that would have been unfixable one slice
later. Under a one-pass plan gate, rounds 2–7 do not exist. Nothing verified that the fixes
closed the findings; now something does.

**Routing: `Rin → Thomas → Dan → James`, and answers back the same way. Rin and Dan never
communicate directly** (owner, absolute) — the mirror of the existing ban on Thomas
instructing James. The middle link is a **JUDGEMENT, not a relay**: a raw findings list is
not a work order, and you triage it (in one round a consuming project rejected 5 of 16
proposals and deferred a 27-site refactor into the next slice's plan). Skipping the hop
costs both halves — your triage disappears, and a reviewer that can direct the build is
steering what it later judges.

Mechanics per round: findings → **your** work order to Dan via `herdr agent prompt
<dan-pane> "<guidance>"` (fallback: `herdr pane send-text` then `herdr pane send-keys
Enter`) → Dan directs **James** to fix in the slice worktree + push a new SHA → dispatch a
**fresh Rin** against the new SHA or revised plan (never re-bless a stale verdict). Dan's
senior review is formative, never independent approval.

**Terminate on REAL FINDINGS EXHAUSTED — not on "the gate is satisfied."** Rin ADVISES,
**YOU classify**, Dan DIRECTS: Rin labels each finding blocking / non-blocking, but that
label is advice and the decision to treat one as real is yours. A reviewer can always
produce one more finding, so "loop until the gate is happy" has no natural stop and quietly
hands the merge decision to the gate. **A round that yields no BLOCKING finding closes the
loop.** **wontfix-with-a-recorded-reason is a legitimate exit**, and the self-check that
keeps it honest is: *the reason must survive being written down.* Write it in the gate file.

**You are RELAYING, not classifying, if you have overruled nothing.** The observable
symptom is countable: **a dispatcher who has not rejected or deferred a single finding
across multiple rounds is not classifying, they are relaying** — the same defect as an
unclassified gate, wearing diligence. A consuming project ran three rounds at 35 findings
accepted and 0 overruled before noticing. Count your own overrules per gate; a run of zero
is a prompt to re-read the findings as a judge, not a badge.

**No round cap — rounds are cheap and productive** (7 productive rounds measured). But if
rounds stop CONVERGING — the same finding returning after a fix, or each round opening more
than it closes — that is not a longer loop, it is a signal the artifact or the brief is
wrong.

**Triage BEFORE you reach for a split: measure whether the ARTIFACT IS GROWING.** The
too-big-diff rule (FW-007) points at the SLICE, and applied blindly to a PLAN gate it
splits the wrong thing. **A growing artifact with a flat finding count means your fixes are
ADDITIVE, and the remedy is to CUT, not to split.** Move the argument out of the decisions
and into the gate record — the `## Plan gate` section is where "v2 said X and that was
wrong" belongs, not the decision rows. Measured in a consuming project: 7 → 9 → 9 blocking
findings while the plan grew 272 → 497 lines (+83%) in one round; the dispatcher was
answering every finding by adding text. The next revision folded all nine blockers and came
out **103 lines SHORTER**. A slice split was tried first and the owner reversed it
immediately — the slice was one slice; the PLAN was the oversized artifact. Only when
cutting does not converge it either is the work itself too big. **Escalate to the OWNER**,
never to a counter.

**Cross-vendor arm: YOURS to fire — never Rin's — end-of-phase, never inside this loop, and
only AFTER Rin passes.** (Rin is dispatched per round; a self-firing Rin would run the arm
every round.) Per gate (plan END, review END) at most TWO passes: the first always; a second
ONLY if the first produced BLOCKING findings, and that second pass reviews the **FULL
artifact, not just the earlier findings** — a fix can introduce defects of its own, so a
scoped re-check would be blind to exactly what the revision just created (owner
2026-08-05). Separating a real finding from noise is the human's call, not a reason to
skip the pass. Mechanics: `/codex-gate`.

## 5. After convergence
Verify by artifact (diff + gate transcripts, including the recorded vendor), then merge +
cleanup (`/dispatch-slice` "Review and cleanup").
