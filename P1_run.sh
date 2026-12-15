#!/usr/bin/env bash
set -euo pipefail

# ==== PRAC1B — P1 runner (secuencial + perf) ====
# Usage: bash P1_run.sh
# It will:
#  1) load recommended GCC module if available
#  2) compile Prg.c with -fno-inline -Ofast -march=native
#  3) run and record reference outputs
#  4) run perf stat and perf record/report for 3 input sizes
#
# Notes:
#  - OMP variables are set to a consistent baseline (1 thread) — harmless for sequential.
#  - Call-graph may be limited without extra debug flags (course constraints keep only -fno-inline).

# --- Optional: try to load gcc/13.2.1 if module system exists ---
if command -v module >/dev/null 2>&1; then
  module purge || true
  if module avail gcc/13.2.1 >/dev/null 2>&1; then
    module add gcc/13.2.1
  elif module avail gcc/12.2.1 >/dev/null 2>&1; then
    module add gcc/12.2.1
  fi
fi

echo "== Tool versions =="
gcc --version || true
perf --version || true
echo

# --- Env for reproducibility ---
export OMP_NUM_THREADS=1
export OMP_PROC_BIND=close
export OMP_PLACES=cores

# --- Compile (sequential) ---
echo "== Building sequential =="
gcc -fno-inline -Ofast -march=native Prg.c -o Prg

# --- Inputs (N, REP) ---
declare -a Ns=(20000 200000 2000000)
declare -a REPs=(250000 25000 2500)

mkdir -p P1_results
echo "== Running reference executions =="
for idx in ${!Ns[@]}; do
  N=${Ns[$idx]}
  REP=${REPs[$idx]}
  echo "-- Running ./Prg $N $REP"
  /usr/bin/time -f "elapsed=%E cpu=%P maxRSS(KB)=%M" ./Prg "$N" "$REP" > "P1_results/out_${N}.txt"
done

echo "== Running perf stat (3 repeats) =="
for idx in ${!Ns[@]}; do
  N=${Ns[$idx]}
  REP=${REPs[$idx]}
  echo "-- perf stat -r 3 ./Prg $N $REP"
  perf stat -r 3 ./Prg "$N" "$REP" 2> "P1_results/perf_stat_${N}.txt" 1>/dev/null || true
done

echo "== Running perf record/report =="
for idx in ${!Ns[@]}; do
  N=${Ns[$idx]}
  REP=${REPs[$idx]}
  echo "-- perf record for N=$N"
  perf record -g --output="P1_results/perf_${N}.data" -- ./Prg "$N" "$REP" >/dev/null 2>&1 || true
  perf report --stdio --input="P1_results/perf_${N}.data" > "P1_results/perf_report_${N}.txt" || true
done

echo "== Done. Files in ./P1_results =="
ls -lh P1_results
