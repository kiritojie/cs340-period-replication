# Final Repository Submission and Acceptance

Status: repository organization completed; third-party verdict **PASS WITH LIMITATIONS**.
The December 2 organization pass used baseline `origin/main`
`9efef2b52257fe496e81e985fcd901c89668dc54` on December 2, 2026.
The organization audit records the state observed during that pass; repository
history is authoritative for subsequent publication. History and existing tags
are preserved.
Scientific results, original evidence, vendor sources and frozen configuration are preserved.

## Current delivery

The [root README](../../README.md) is the English artifact homepage and portable
quick-start entry. The [formal report](FINAL_REPORT.md) covers the 24-round RQ1
cohort; [reproduction commands](REPRODUCTION_COMMANDS.md) cover offline restoration,
environment deviations and historical full-study prerequisites.
Other cohorts and four members' contributions remain separately attributed.

The former GIT_SYNC.md is merged into this document. The 121-file submission
inventory and staging allowlist described a November 25 proposal; they are
removed as obsolete intermediate submission aids. Repository history and the
recorded baseline identify the submitted changes. Historical audits remain
dated records, not claims about later working trees.

## Organization changes

The following inventory describes the December 2 organization snapshot, before
publication-only edits. Counts include existing tracked files plus nonignored
new files, excluding deleted paths, .git, caches and empty local draft directories:

| Area | Before | After |
| --- | ---: | ---: |
| Total files | 1,394 | 1,392 |
| docs/ files | 1,297 | 1,295 |
| scripts / orchestration / tests / config / patches | 51 / 18 / 22 / 1 / 2 | unchanged |
| README size | 33,128 bytes | 15,316 bytes (53.77% smaller) |

Three historical documents move into docs/history/; three obsolete submission
aids are removed and one machine-readable audit is added. All other directory
counts remain unchanged. The audit includes the full modified-path list.

| Before | After / reason |
| --- | --- |
| Long README with repeated results, weekly progress and update history | English artifact homepage with one result summary and direct study links |
| docs/week1-results.md | [docs/history/week1-results.md](../history/week1-results.md): dated weekly status |
| docs/week2-reproducibility.md | [docs/history/week2-reproducibility.md](../history/week2-reproducibility.md): historical evidence audit and commands |
| docs/reproduction-plan.md | [docs/history/reproduction-plan.md](../history/reproduction-plan.md): initial plan, explicitly historical |
| Separate GIT_SYNC.md | Current integration instructions below; obsolete remote hashes removed |
| submission-files.csv and staging-paths.txt | Removed obsolete proposed-staging lists; use actual working-tree diff |
| Quick check deletes its default evidence path | Atomic fresh output, existing-path refusal, aggregate failure status, sealed evidence |
| Mutable image tag in root Quick Start | Exact existing registry manifest digest |
| Duplicate .gitattributes CVE rule | One rule; independent December 2 evidence additionally protected with -text |

Scientific reports remain directly under docs/, final RQ1 reports in this
directory, and raw data under docs/results/. No scientific cohort is merged,
relabelled or relocated. Ignored local presentation directories are not part of
the submitted file inventory.

## Course requirements

Source actually read: `2609_CS340_Research_Paper_Replication.pdf`, five pages,
from the teacher's course folder. Page 3 defines weekly Sunday 23:59 checks and
ID/full-name commit subjects; page 4 defines the following repository rubric.
The PDF itself is not copied into the public repository.

| Criterion | Weight | Evidence and remaining limits |
| --- | ---: | --- |
| Weekly Commits | 30% | Existing meaningful commits span November 8–December 2. Earliest commit is November 8; the assignment begins checks at team formation (October 25). Earlier weekly progress is absent from this history. Local author/committer dates do not prove push deadlines; missing weeks cannot be recovered |
| Reproducibility and Environment | 25% | README-only small Parallel/Serial build/run was independently demonstrated on December 2; official registry digest, source and tool versions are recorded. The full frozen 24-round study still depends on original machine/container state. Kernel comes from host, not image |
| README and Code Quality | 25% | English overview, build script, commands, outputs/runtimes, source/modified-file map, original MIT license, environment deviations and evidence links. No framework or scheduling algorithm refactor |
| Individual Contributions | 10% | Four substantive author accounts and student IDs retained; README links their reports and datasets. This does not independently prove GitHub account ownership |
| Commit Quality and Repository Management | 10% | Ignore/EOL rules, current size/credential/artifact checks and preserved history. Historical ZIP build artifacts now reside in the independent evidence Release and remain in earlier Git commits; some old subjects omit required ID/full name or useful descriptions. v1.0 is an earlier snapshot |

The written report and presentation are separately graded deliverables.
The teacher also requires the report as an English PDF, with contribution and AI
usage statements. This repository-only pass does not claim those separate
deliverables are submitted.

## Evidence integrity

The December 2 clean-container evidence (including its README and SHA256SUMS),
WSL2 supplement, all experiment logs/results, frozen configuration, FREEZE
descriptors and original archives retain their baseline bytes. Only the editable
submission-document manifest in this directory is refreshed to match updated
documentation and removed obsolete entries. Its previous Git version and hashes
remain available in history and the [audit record](../repository-audit.json);
experiment manifests are not resealed.

A normal checkout has 39 final-batch launcher/preflight entries stored in the
history ZIP, rather than expanded on disk. Therefore a direct
`sha256sum -c docs/results/.../SHA256SUMS` from the wrong directory or without
restoration is not an acceptance check. The complete original manifest is
preserved. The [safe restore procedure](REPRODUCTION_COMMANDS.md#restore-evidence-without-overwriting)
restores missing bytes without overwriting; the statistics/chart manifests are
directly checkable from their own directories.

The organization audit restored only archived evidence into an isolated temporary
directory, with no second Git checkout and no target execution. Those checks
verify all 63 restored formal/freeze manifests (16,688 entries), regenerate the
24-row/eight-group report, and compare numeric values with committed statistics.
This is offline data verification, not a new experiment or clean-machine run.

## Historical archive: completed Release migration

The unchanged [Table 2 RQ1 Historical Evidence release](https://github.com/kiritojie/cs340-period-replication/releases/tag/evidence-rq1-20261125)
hosts [table2-rq1-history-20261125.zip](https://github.com/kiritojie/cs340-period-replication/releases/download/evidence-rq1-20261125/table2-rq1-history-20261125.zip):

- Size: 4,962,185 bytes.
- SHA256: 5ffce594291b2cbcc3bce0ff1ae1117ca1bc2cf87c135cc6bf709b7d9618da0d.
- Original payload: 220 manifest-listed members, including the 49 identified
  ELF/bitcode/NumPy artifacts required by original evidence contracts.

The original ZIP was uploaded without recompression, then actually downloaded
through its public Release URL. Size, SHA256, CRC and member hashes were checked
before git rm --cached removed tracking. The original local file remains at
docs/evidence/table2-rq1-history-20261125.zip and is ignored. The other evidence
archives remain tracked and unchanged.

The [restoration procedure](REPRODUCTION_COMMANDS.md#restore-evidence-without-overwriting)
downloads the history ZIP when absent, verifies its original size/SHA256, then
restores both packages without overwriting different existing files. It restores
the original paths and experiment manifests, including frozen-pilot artifacts.

**Earlier Git commits still contain this ZIP.** This migration removes it from
the next source-tree revision only; no history is rewritten and v1.0/v1.1 are
not moved. The independent evidence Release is separate from the final v1.2
delivery. The evidence is verified offline; no benchmark or scientific experiment
is repeated for migration.

## Verification record

Actual commands, exit codes, outputs, inventories and protected identities are
in [repository-audit.json](../repository-audit.json). Scientific experiments were
not run. Existing unit tests use synthetic data/mocked processes. Skipped tests
are reported as skipped, not passed. Script safety checks use mocks and original
archived stdout, without compiling or executing a benchmark.

The independent Antigravity review is recorded there and summarized in the
final handoff. No new clean-container execution is claimed for the safety-edited
script; its existing December 2 evidence describes the earlier script version.
Offline tests are verified with Python 3.12. Independent review found that
Python 3.14 fails the frozen preflight tests because it removes the legacy AST
API; documentation now selects Python 3.12, with no change to protected code.

## Git provenance and preserved limitations

Fetch was actually performed on December 2 before editing. Local main and
origin/main were identical at `9efef2b`; no merge was required, and the original
working tree was clean. Teammates' latest E2E checksums and CPU-count supplement
were therefore already included.

Existing v1.0 points to `c682f2c`; v1.1 points to `00df91c`. Both are preserved
and identify earlier snapshots. Neither includes `198d50f`, `9efef2b` or the
organization revision. The course requests final-version v1.0; this remains a
disclosed limitation requiring an owner/teaching-team decision. Authors, dates
and historical subjects retain their original values.

Organization commit subject convention:

```text
1240011062 叶浩铭: finalize repository organization, documentation, and evidence navigation
```

## v1.2 Final Release after manual Commit and Push

The migration work starts from d20125f7faf657161ad2f70b91f36263f8b3e2a0.
Fetch confirmed local main and origin/main were identical. The evidence Release
is already published; the final v1.2 tag and Release are reserved for the final
commit that the owner reviews, commits and pushes.

1. In GitHub Desktop, review all local changes, including the staged removal of
   ZIP tracking. The ignored local ZIP must remain on disk.
2. Commit and Push the final changes manually. Suggested subject:
   `1240011062 叶浩铭: migrate historical artifacts to release and finalize v1.2`
3. Confirm the selected final commit is present on origin/main. Create a new
   annotated v1.2 tag pointing to that exact uploaded commit, then publish the
   tag. Do not move or overwrite any existing tag.
4. Publish the v1.2 Release with title **PERIOD Replication v1.2 — Final Delivery**.
   No final-version tag or Release is created during the migration task.

Release Notes to use after that final commit is uploaded:

- Final repository organization: English artifact homepage, classified history
  and traceable reports, preserving all four members' contributions.
- Historical artifact migration: original 4,962,185-byte ZIP preserved in the
  evidence-rq1-20261125 Release with its unchanged SHA256; earlier Git history
  still contains the ZIP.
- Consolidated reproduction documentation: pinned image, environment deviations,
  Release download and nonoverwriting evidence restoration.
- Previously completed benchmark verification: retain December 2 clean-container
  reorder_3 Parallel/Serial verification and existing formal/extension results.
  These are prior results, not new v1.2 benchmark runs.
- Evidence integrity validation: downloaded archive and restored manifests
  verified; original experiment checksums and scientific results unchanged.
- Known limitations: partial Table 2 coverage, original-machine dependencies for
  the full frozen cohort, Python 3.14 preflight incompatibility, historical
  weekly/commit-format issues, and preserved v1.0/v1.1 snapshots.
