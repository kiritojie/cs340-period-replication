# PERIOD: CS340 Replication Artifact

## Project Overview

This CS340 Operating Systems project reproduces selected results from PERIOD,
a controlled concurrency testing system that explores thread schedules through
periodical scheduling. It contains source analysis, reproducible drivers,
formal results and original evidence. Overall verdict: **partial reproduction**.

[Formal RQ1 report](docs/table2-rq1-finalization-20261125/FINAL_REPORT.md) ·
[Results and evidence](#results-and-evidence) ·
[Submission and audit](docs/table2-rq1-finalization-20261125/SUBMISSION.md)

## Original Paper and Research Questions

Cheng Wen et al. *Controlled Concurrency Testing via Periodical Scheduling*.
ICSE 2022. [Paper](https://wcventure.github.io/pdf/ICSE2022_PERIOD.pdf) ·
[DOI](https://doi.org/10.1145/3510003.3510178) · [Official source](https://github.com/wcventure/PERIOD).

- **RQ1, parallel scheduling:** compare Table 2 `CS.reorder` variants with
  3/4/5/10 threads using Parallel and Serial, depth 3 and a 10,000-schedule budget.
  Serial is PERIOD equipped with its serialized scheduler.
- **Bug detection:** evaluate ten Table 1 CVE workloads at depth 5 with ten
  repetitions; distinguish ASan categories from unique bugs.
- **Extension:** study CPU affinity admission and WSL2 root-domain CPU counts,
  changing one factor at a time.

## Key Results

The formal RQ1 cohort has **24 valid rounds**: four variants × two modes ×
three repetitions. Values below are mean first-error ordinal / total schedules /
error schedules. All defined count sample SDs are zero in this cohort.

| Variant | Parallel | Serial | Detected rounds P / S |
| --- | --- | --- | --- |
| `reorder_3` | 6 / 27 / 6 | 10 / 30 / 10 | 3/3 / 3/3 |
| `reorder_4` | 9 / 100 / 12 | 47 / 384 / 90 | 3/3 / 3/3 |
| `reorder_5` | 12 / 225 / 20 | 283 / 5040 / 816 | 3/3 / 3/3 |
| `reorder_10` | 27 / 2350 / 90 | ND / 10000 / 0 | 3/3 / 0/3 |

ND is nondetection at the observed budget; its first-error mean is undefined.
Ten-thread Serial is budget-censored, not a complete search space. Two paper
differences remain: `reorder_4` Serial first error **47 vs. 37** (+27.03%) and
`reorder_10` Parallel error schedules **90 vs. 89** (+1.12%). RQ1 is supported
within this four-variant cohort, without establishing the full paper's claims.

Other studies are **separate cohorts**:

| Study | Observation | Evidence |
| --- | --- | --- |
| Historical Table 2 scaling, 40 runs | Totals 27 / 100 / 225 / 2350 in every run; ten-thread errors vary | [Scaling report](docs/table2-segment1-reorder.md) |
| Table 1 CVEs, 100 runs | Ten programs located in every repetition; ASan category-sum median 15 (13–15), a proxy for unique bugs | [CVE report](docs/table1-cve-reproduction.md) |
| CPU affinity / fail-fast patch | Subset masks cause admission failure and silent false negatives; seven patch configurations validated | [Extension report](docs/results/extension-cpu-affinity-merged/stats-summary.md) |
| WSL2 CPU-count study, 36 runs | Four/eight CPU results are similar; two CPUs reduce observed error schedules. Exact two-sided Mann–Whitney p=0.00575 (`reorder_5`), p=0.00794 (`reorder_10`) | [Report with December 2 supplement](docs/results/extension-wsl-cores/stats-summary.md) |
| Independent clean-container check | Rebuilt `reorder_3_bad`; Parallel 6/27/6 and Serial 10/30/10; permission/ABI gates passed | [December 2 evidence](docs/results/readme-e2e-verification/README.md) |

## Quick Start

Use Bash on an **x86_64 Linux or WSL2 Docker host**. The pinned official image
supplies the source, workloads and toolchain. This builds and runs the small
independent `reorder_3_bad` check; it does not restart the frozen 24-round cohort.

```bash
git clone https://github.com/kiritojie/cs340-period-replication.git
cd cs340-period-replication
PERIOD_IMAGE=wcventure/period@sha256:8f47d8b9148f2db579627842026e722d0f205ddeab13e70ee41a8df3dbd59fbc
docker pull "$PERIOD_IMAGE"
docker run --rm --platform linux/amd64 \
  --cap-drop=ALL --cap-add=SYS_NICE --security-opt=no-new-privileges:true \
  -v "$(pwd):/repo" "$PERIOD_IMAGE" \
  bash /repo/scripts/verify_readme_rq1_e2e.sh
```

For an existing checkout, start at `PERIOD_IMAGE=...`. PowerShell users can run
the block through WSL2. Outputs go to a new ignored
`results/readme-e2e-<UTC>-<random>/` directory, printed by the script.
Existing output paths are refused; the committed December 2 evidence is preserved.
Return code 0 requires successful drivers and expected counts. Permission,
ABI or count failures return nonzero. Outputs include the aggregate exit status
and a generated `SHA256SUMS`.

## Environment Requirements

| Component | Recorded / required environment |
| --- | --- |
| Platform | x86_64 Linux; successful Windows WSL2 runs. Native macOS/ARM execution unverified |
| Kernel | Formal and independent runs: `6.18.58.1-microsoft-standard-WSL2`; the image does not pin the host kernel |
| Container userland | Ubuntu 18.04.5 LTS |
| Image toolchain | LLVM/Clang 10.0.0, GCC/G++ 7.5.0, Python 3.6.9, Make 4.1, CMake 3.10.2, NumPy and `sysv_ipc` |
| Engine | Formal: rootful Podman; independent host: Docker Desktop (engine 29.9.2 in cross-host inventory) |
| Permissions | UID 0, `SYS_NICE`, no-new-privileges; quick check does not require `--privileged` |
| Scheduling | Successful `SCHED_DEADLINE` admission; affinity covers the complete root domain, verified by the permission gate |
| Formal cohort | i9-14900HX, CPUs 0–31, target timeout 5 s, round timeout 3600 s; immutable [protocol](config/table2-rq1-protocol.json) |
| Independent check | i7-10510U host, eight logical CPUs; same source/toolchain, independently recorded results |
| Offline review | Python 3.12 verified for unit tests; image-side tools retain Python 3.6.9. Python 3.14 is unsupported by the frozen preflight code |

The registry digest above matches the [existing cross-host provenance](docs/week3-cross-host-reorder3.md#2-host-and-container-identity)
and was resolved again on December 2 without pulling layers or executing targets.
It is distinct from formal Podman's image ID `dfd654d5ebf1…`; registry digests
and engine image IDs are not interchangeable.

## Build and Run

The [quick-check script](scripts/verify_readme_rq1_e2e.sh) performs the official
clean → LLVM bitcode → static analysis → instrumentation pipeline inside the
disposable container, then runs the common driver in Parallel/Serial modes.
Permission and measured DWARF ABI gates precede exploration. Build products
remain inside the disposable container; the new evidence directory persists.

Full-study commands and offline restoration are in the
[reproduction guide](docs/table2-rq1-finalization-20261125/REPRODUCTION_COMMANDS.md)
and [formal protocol](docs/table2-rq1-protocol.md). Historical resume commands
depend on original machine/container state; archive restoration enables offline
review and does not reconstruct that live environment.

Existing offline unit tests, from the repository root with Python 3.12:

```bash
python3.12 -B -m unittest discover -s tests
python3.12 -B -m unittest discover -s orchestration/tests
```

### Recalculate archived Table 1 statistics

Use the directory containing the extracted `cve-runs-d5-*` and
`cve-rep-d5-*` batch directories:

```bash
python3 scripts/cve_stats.py --evidence-root "/path/to/extracted-evidence"
```

The directory must contain the original per-program logs, summary footers,
exit codes and `raw-output.tar.gz` records. See the
[Table 1 evidence map](docs/table1-cve-reproduction.md#6-verification).
The input directory can also be set with `PERIOD_CVE_EVIDENCE_ROOT`;
`--evidence-root` takes precedence. Existing container usage defaults to
`/lab/evidence`. Missing directories or zero complete batches produce a clear
error. This command recalculates statistics from archived records.

## Expected Outputs and Runtimes

| Operation | Expected output | Recorded runtime |
| --- | --- | --- |
| Independent check | Environment/build/ABI/permission records; per-mode command, stdout/stderr and metadata; `summary.tsv`, exit status and `SHA256SUMS` | About 5 s excluding pull/startup; original mode wall times 1.836 / 1.861 s |
| Formal 24 rounds | Eight groups of three valid observations, `MINIMUM_24_PASSED`; three budget-censored Serial observations | Per-round P/S mean wall time: 1.77/2.51 s (3 threads), 4.16/24.96 s (4), 9.17/345.51 s (5), 108.76/524.94 s (10); variable, not a runtime guarantee |
| Offline review | Original hashes and 24 valid observations | File-only work; no new benchmark timings claimed |

## Results and Evidence

| Material | Entry |
| --- | --- |
| Formal RQ1 report, statistics, five plots and archive map | [Results index](docs/table2-rq1-finalization-20261125/README.md) |
| Formal observations / Mean ± sample SD | [24 rows](docs/results/table2-rq1-batch-20261124T185640Z-re9h7z8a/statistics/per-round.csv) / [statistics](docs/results/table2-rq1-batch-20261124T185640Z-re9h7z8a/statistics/report.md) |
| Historical scaling Paper vs. Ours | [English table and figure](docs/results/table2-comparison/table2-paper-vs-ours.md) |
| Independent three-run rebuild | [Cross-host report](docs/week3-cross-host-reorder3.md) |
| Actual worker scheduling syscalls | [strace report](docs/worker-thread-syscall-evidence.md) |
| Affinity / WSL2 true CPU counts | [Affinity](docs/results/extension-cpu-affinity-merged/stats-summary.md) / [WSL2 with R4–R5 supplement](docs/results/extension-wsl-cores/stats-summary.md) |
| Clean-container verification | [Original records and SHA256SUMS](docs/results/readme-e2e-verification/README.md) |
| Tool smoke test / independent log statistics | [doubleFree](docs/week2-doublefree.md) / [log workflow](docs/log-statistics.md) |
| Historical progress | [Week 1](docs/history/week1-results.md), [Week 2 audit](docs/history/week2-reproducibility.md), [Week 3](docs/week3-independent-reproduction.md); Git history is authoritative |

## Repository Structure

```text
config/                  Frozen formal protocol
docs/
  history/               Early plans and weekly status/audit notes
  results/               Separate datasets, raw logs, checksums and plots
  evidence/              Tracked text evidence; ignored history-ZIP download cache
  frozen/                Original FREEZE identities; snapshots restored from archives
  table2-rq1-finalization-20261125/  Formal report, guide and submission audit
  *.md                   Scientific reports, algorithm and source analysis
orchestration/           Existing batch/recovery and offline integrity utilities
patches/                 Optional fail-fast patch and verification map
scripts/                 Build/run, compatibility, collection and analysis scripts
  vendor/period_b6f72a7/  Unchanged upstream inspection snapshots and MIT LICENSE
tests/                   Offline tests and fixtures
```

Root `results/` is ignored output for new checks. Committed results, evidence
and frozen records live under `docs/`; there are no parallel top-level
`evidence/` or `frozen/` datasets.

## Limitations

Only four Table 2 variants have formal Parallel/Serial measurements. Other
techniques and full benchmark/performance claims remain outside the measured
scope. Hardware, host kernel, sample size and trace overhead limit timing
comparisons; three-run zero SD does not imply universal determinism. Table 1
ASan categories are not the paper's unique-bug count.

The quick check was independently demonstrated on one eight-CPU host, not as a
clean-machine reproduction of all 24 frozen rounds. Historical recovery retains
original-machine dependencies. Earlier doubleFree source/build provenance gaps
remain in its report.

Offline preflight tests use the legacy AST API removed in Python 3.14; use
Python 3.12 for the commands above. This documentation pass preserves the
hash-bound preflight implementation and does not claim Python 3.14 support.

The history ZIP contains hash-bound binaries/intermediates and is preserved as
an unchanged [evidence Release asset](https://github.com/kiritojie/cs340-period-replication/releases/download/evidence-rq1-20261125/table2-rq1-history-20261125.zip).
Its local copy is ignored; the [restoration guide](docs/table2-rq1-finalization-20261125/REPRODUCTION_COMMANDS.md#restore-evidence-without-overwriting)
downloads and verifies missing evidence. Earlier Git commits still contain the
ZIP. The [submission record](docs/table2-rq1-finalization-20261125/SUBMISSION.md)
retains weekly-history and version-tag limitations.

## Upstream Attribution and License

Experimental starting commit:
[`b6f72a7b06d01ffa7114b640312873ec2578a5ea`](https://github.com/wcventure/PERIOD/tree/b6f72a7b06d01ffa7114b640312873ec2578a5ea).
Week 1 reading used `cb8deb9a176e5bb292d70d46557dd61dc0e98069`,
recorded with blob identities in [official-source.json](docs/official-source.json).
The original [MIT LICENSE](scripts/vendor/period_b6f72a7/LICENSE) is included
unchanged (Cheng Wen, 2022). The [vendor manifest](scripts/vendor/period_b6f72a7/SOURCE_MANIFEST.json)
maps unchanged snapshots to upstream paths.

Modified upstream behavior and its location:

| Upstream file | Local change / reason |
| --- | --- |
| `tool/DBDS/run_PDS.py` | Adapted in memory by [run_abi_parallel_reference.py](scripts/run_abi_parallel_reference.py) and [run_scheduler_comparison.py](scripts/run_scheduler_comparison.py); [period_shared_memory.py](scripts/period_shared_memory.py) matches the measured 3964-entry ABI and verifies bounded access. The common driver selects existing Parallel/Serial generators, records evidence and supports verified root-direct execution |
| `tool/staticAnalysis/DBDS-INSTRU/llvm-mode/sched.h` | Optional [fail-fast patch](patches/period-sched-deadline-failfast.patch): `_exit(125)` on deadline admission failure avoids unsafe shutdown |
| `tool/DBDS/run_PDS.py` (optional patch) | Same patch recognizes admission failure and returns status 2 instead of a silent false negative |

Benchmark sources and core schedule generators are unchanged by the adapters.
The optional patch belongs to its separate extension and is not applied to the
formal cohort or quick check. Other `scripts/`, `orchestration/`, `config/` and
`tests/` files are project harness/analysis additions; their exact identities are
in the [source inventory](docs/table2-rq1-finalization-20261125/source-identities.json)
and Git history. Archived review diffs are historical snapshots, not further
patches to apply.

## Team Contributions

| Student | Substantive contributions |
| --- | --- |
| **1240011062 叶浩铭 (Haoming Ye)** | Initialization, algorithm/source analysis, collection scripts; original three-run reorder_3; ABI correction/common driver, A1/B regression, formal 24-round RQ1, evidence recovery and [report](docs/table2-rq1-finalization-20261125/FINAL_REPORT.md) |
| **1240010243 查舒翔 (Shuxiang Zha)** | Independent cross-host build, ten CVEs × ten runs, worker syscalls, 40-run scaling, affinity forensics, fail-fast patch/seven configurations, 36-run WSL2 extension including December 2 supplement, and [clean-container verification](docs/results/readme-e2e-verification/README.md) |
| **1240011385 李志杰 (Zhijie Li)** | Homepage/evidence navigation, independent doubleFree log statistics, 40-run data verification and [English comparison/visualization](docs/results/table2-comparison/table2-paper-vs-ours.md); configurable [Table 1 evidence input](scripts/cve_stats.py), usage guidance and release-status documentation |
| **1240010368 罗韬 (Tao Luo)** | doubleFree environment setup, exploration/ASan replay and [rerun evidence package](docs/week2-doublefree.md) |

Authorship and dates are preserved in Git history. AI assistance in this final
organization covered documentation, script safety and offline checks; it did
not generate scientific observations. The separate final report must contain
the team's full contribution and AI usage statements.

## Version Information

The published [v1.2 release](https://github.com/kiritojie/cs340-period-replication/releases/tag/v1.2)
identifies delivery commit
[`344865766b154948467eb6f562005189bfb86315`](https://github.com/kiritojie/cs340-period-replication/commit/344865766b154948467eb6f562005189bfb86315)
(December 2, 2026). It builds on organization commit
`d20125f7faf657161ad2f70b91f36263f8b3e2a0` and includes the historical archive
migration and evidence navigation. The independent
[Table 2 RQ1 Historical Evidence release](https://github.com/kiritojie/cs340-period-replication/releases/tag/evidence-rq1-20261125)
preserves the original archive and its checksum.

Subsequent maintenance on `main` adds configurable Table 1 evidence paths and
updates usage and publication status. The [submission record](docs/table2-rq1-finalization-20261125/SUBMISSION.md#v12-final-release-after-manual-commit-and-push)
documents the delivery procedure and preserved limitations. Existing `v1.0`
and `v1.1` identify earlier snapshots; aligning the course's final `v1.0`
requirement with the final submission remains pending.

