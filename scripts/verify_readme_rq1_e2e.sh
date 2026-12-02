#!/usr/bin/env bash
# Clean-container end-to-end README verification for Table 2 RQ1 (Parallel vs. Serial).
# Runs inside a fresh least-privilege `wcventure/period:stable` container with zero host-specific paths.
# Usage from repository root:
#   docker run --rm --cap-drop=ALL --cap-add=SYS_NICE --security-opt=no-new-privileges:true \
#     -v "$(pwd):/repo" wcventure/period:stable bash /repo/scripts/verify_readme_rq1_e2e.sh
set -euo pipefail

export ROOT_DIR="${PERIOD_ROOT:-/workdir/PERIOD}"
export PATH="$ROOT_DIR/clang+llvm/bin:$PATH"
export LD_LIBRARY_PATH="$ROOT_DIR/clang+llvm/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

OUT_DIR="${OUT_DIR:-/repo/docs/results/readme-e2e-verification}"
rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"

{
  echo "utc_started        : $(date -u +%FT%TZ)"
  echo "uname              : $(uname -a)"
  echo "arch               : $(uname -m)"
  echo "nproc              : $(nproc)"
  echo "default_affinity   : $(taskset -pc $$ | sed 's/.*: //')"
  echo "deadline_probe_rc  : $(chrt -d --sched-period 20000000 --sched-runtime 10000000 --sched-deadline 20000000 0 sleep 0.1 >/dev/null 2>&1; echo $?)"
  echo "period_root        : $ROOT_DIR"
  echo "period_git_head    : $(git -C "$ROOT_DIR" rev-parse HEAD 2>/dev/null || echo unknown)"
  echo "clang_version      : $(clang --version | head -n 1)"
  echo "python3_version    : $(python3 --version)"
} > "$OUT_DIR/environment.txt"

echo "===== Clean-Container Environment ====="
cat "$OUT_DIR/environment.txt"

echo "===== Generating Permission Proof ====="
python3 /repo/scripts/table2_scheduler_permissions.py --output "$OUT_DIR/permission-proof.json"

RUNTIME_OBJ="$(find "$ROOT_DIR/tool/staticAnalysis/DBDS-INSTRU" -name DBDSFunction.o | head -n 1)"
echo "runtime_object=$RUNTIME_OBJ" >> "$OUT_DIR/environment.txt"

SUMMARY="$OUT_DIR/summary.tsv"
printf 'program\tscheduler\trc\tschedules\terror_interleavings\ttimeouts\tfirst_error\twall_s\tbinary_sha256\n' > "$SUMMARY"

run_one() {
  local bench_sub="$1"
  local prog="$2"
  local bench_dir="$ROOT_DIR/evaluation/CS/$bench_sub"
  local prog_out="$OUT_DIR/$prog"
  mkdir -p "$prog_out"

  echo "===== Building $prog from clean source ====="
  cd "$bench_dir"
  {
    ./cleanDIR.sh
    clang -g -emit-llvm -c "./${prog}.c" -o "${prog}.bc"
    "$ROOT_DIR/tool/staticAnalysis/staticAnalysis.sh" "$prog"
    export Con_PATH="$bench_dir/ConConfig.$prog"
    "$ROOT_DIR/tool/staticAnalysis/DBDS-INSTRU/dbds-clang-fast++" -g "./${prog}.bc" -o "$prog" -lpthread -ldl
  } > "$prog_out/build.log" 2>&1
  export Con_PATH="$bench_dir/ConConfig.$prog"

  local bin_sha
  bin_sha="$(sha256sum "./$prog" | cut -d' ' -f1)"
  echo "binary_sha256=$bin_sha" > "$prog_out/binary-identity.txt"
  echo "  built $prog (sha256=$bin_sha)"

  python3 /repo/scripts/table2_scheduler_preflight.py \
    --binary "$bench_dir/$prog" \
    --config "$bench_dir/ConConfig.$prog" \
    --runtime-object "$RUNTIME_OBJ" \
    --runtime-source "$ROOT_DIR/tool/staticAnalysis/DBDS-INSTRU/llvm-mode/DBDSFunction.cpp" \
    --upstream "$ROOT_DIR" \
    --driver /repo/scripts/run_scheduler_comparison.py \
    --abi-profile runtime-dwarf \
    --output "$prog_out/abi-proof.json"

  for sched in parallel serial; do
    local run_dir="$prog_out/$sched"
    mkdir -p "$run_dir"
    rm -rf "$bench_dir"/out_"$prog"_* "$bench_dir"/Errors "$bench_dir"/Timeouts "$bench_dir"/DiffResult 2>/dev/null || true

    local cmd="python3 -u /repo/scripts/run_scheduler_comparison.py --scheduler $sched --period-root $ROOT_DIR --depth 3 --budget 10000 --abi-proof $prog_out/abi-proof.json --permission-proof $OUT_DIR/permission-proof.json --metadata $run_dir/metadata.json -- ./$prog"
    echo "$cmd" > "$run_dir/command.txt"

    local t0 t1 rc wall_s clean_out scheds errs tos first_er
    t0="$(date +%s%N)"
    set +e
    python3 -u /repo/scripts/run_scheduler_comparison.py \
      --scheduler "$sched" \
      --period-root "$ROOT_DIR" \
      --depth 3 \
      --budget 10000 \
      --abi-proof "$prog_out/abi-proof.json" \
      --permission-proof "$OUT_DIR/permission-proof.json" \
      --metadata "$run_dir/metadata.json" \
      -- "./$prog" \
      > "$run_dir/stdout.log" 2> "$run_dir/stderr.log"
    rc=$?
    set -e
    t1="$(date +%s%N)"
    wall_s="$(awk -v d=$((t1 - t0)) 'BEGIN{printf "%.3f", d/1e9}')"
    echo "$rc" > "$run_dir/exit-code.txt"
    echo "wall_s=$wall_s" > "$run_dir/walltime.txt"

    clean_out="$(sed 's/\x1b\[[0-9;]*m//g' "$run_dir/stdout.log")"
    scheds="$(echo "$clean_out" | grep -oE '^test [0-9]+' | tail -1 | grep -oE '[0-9]+' || true)"
    errs="$(echo "$clean_out" | grep -m1 -oE 'Total Error Interleavings: [0-9]+' | grep -oE '[0-9]+$' || true)"
    tos="$(echo "$clean_out" | grep -m1 -oE 'Total Timeouts Interleavings: [0-9]+' | grep -oE '[0-9]+$' || true)"
    first_err="$(echo "$clean_out" | grep -m1 -oE 'Errors/000001_[0-9]+' | sed -E 's/.*000001_0*([0-9]+)/\1/' || true)"

    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
      "$prog" "$sched" "$rc" "${scheds:-NA}" "${errs:-NA}" "${tos:-NA}" "${first_err:-NA}" "$wall_s" "$bin_sha" >> "$SUMMARY"
    echo "  [$prog $sched] rc=$rc first=${first_err:-NA} scheds=${scheds:-NA} errs=${errs:-NA} to=${tos:-NA} wall=${wall_s}s"
  done
}

run_one "reorder_3" "reorder_3_bad"

echo "===== Summary ====="
cat "$SUMMARY"
