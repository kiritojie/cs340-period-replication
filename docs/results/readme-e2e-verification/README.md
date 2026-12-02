# Clean-Container README End-to-End Verification (Table 2 RQ1)

- **验证人**：查舒翔（`1240010243`），独立于原 Table 2 RQ1 32 核 Podman 宿主机
- **验证时间**：2026-12-02 13:54:56 UTC（21:54:56 UTC+8）
- **验证环境**：全新 `--rm` 最小权限 Docker 容器（`wcventure/period:stable`，`--cap-drop=ALL --cap-add=SYS_NICE --security-opt=no-new-privileges:true`，无需 `--privileged`），x86_64 WSL2 kernel `6.18.58.1`，8 逻辑核（亲和性 `0-7`），Clang 10.0.0，Python 3.6.9，零本机硬编码路径

## 端到端复现命令（仓库根目录执行）

```bash
docker pull wcventure/period:stable
docker run --rm \
  --cap-drop=ALL --cap-add=SYS_NICE --security-opt=no-new-privileges:true \
  -v "$(pwd):/repo" \
  wcventure/period:stable \
  bash /repo/scripts/verify_readme_rq1_e2e.sh
```

> Windows PowerShell 下将 `$(pwd)` 替换为 `${PWD}`，如脚本为 CRLF 可用 `bash -c "tr -d '\r' < /repo/scripts/verify_readme_rq1_e2e.sh > /tmp/verify_e2e.sh && bash /tmp/verify_e2e.sh"`。

## 实测结果（与正式 RQ1 及论文 Table 2 逐项一致）

| 项目 | 本次干净容器实测 | 正式 RQ1 / 论文对照 | 校验状态 |
| --- | :---: | :---: | :---: |
| 最小权限门禁 `permission-proof.json` | `CapEff=SYS_NICE`, `NoNewPrivs=1`, `SCHED_DEADLINE` 探针通过 | 同策略 | **PASS** |
| 从零重建 `reorder_3_bad` SHA-256 | `ed2d13809b87a00eaaba76ac0f1faf4871a489a0960993e5963dc89b4bb13db9` | 与冻结二进制逐字节全等 | **PASS** |
| DWARF ABI 门禁 `abi-proof.json` | `--abi-profile runtime-dwarf` | 全部检查通过 | **PASS** |
| **Parallel**（`-d 3`，预算 10000） | 首次 **6** / 总调度 **27** / 错误 **6** / 超时 **0**（`1.836 s`） | `6 / 27 / 6` | **EXACT MATCH** |
| **Serial**（`-d 3`，预算 10000） | 首次 **10** / 总调度 **30** / 错误 **10** / 超时 **0**（`1.861 s`） | `10 / 30 / 10` | **EXACT MATCH** |

## 证据清单

- 环境指纹：[environment.txt](environment.txt) · 汇总表：[summary.tsv](summary.tsv)
- 权限门禁：[permission-proof.json](permission-proof.json)
- `reorder_3_bad` 构建与 ABI 门禁：[build.log](reorder_3_bad/build.log) · [abi-proof.json](reorder_3_bad/abi-proof.json)
- Parallel 原始日志：[command.txt](reorder_3_bad/parallel/command.txt) · [stdout.log](reorder_3_bad/parallel/stdout.log) · [metadata.json](reorder_3_bad/parallel/metadata.json)
- Serial 原始日志：[command.txt](reorder_3_bad/serial/command.txt) · [stdout.log](reorder_3_bad/serial/stdout.log) · [metadata.json](reorder_3_bad/serial/metadata.json)
- 完整校验和：[SHA256SUMS](SHA256SUMS)
