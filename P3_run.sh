#!/usr/bin/env bash
set -euo pipefail

# ==== P3 runner: single / single nowait / master ====

if command -v module >/dev/null 2>&1; then
  module purge || true
  module add gcc/13.2.1 >/dev/null 2>&1 || module add gcc/12.2.1 >/dev/null 2>&1 || true
fi

echo "== Tool versions =="
gcc --version || true
echo

echo "== Building =="
gcc -fopenmp -Ofast -march=native PrgPAR_single.c        -o PrgPAR_single
gcc -fopenmp -Ofast -march=native PrgPAR_single_nowait.c -o PrgPAR_single_nowait
gcc -fopenmp -Ofast -march=native PrgPAR_master.c        -o PrgPAR_master

mkdir -p P3_results

# Demo 1: single non-determinism (who executes single)
echo "== Demo 1: single (implicit barrier), non-determinism =="
for i in 1 2 3; do
  echo "---- Run $i ----" | tee -a P3_results/demo1_single.log
  OMP_NUM_THREADS=3 ./PrgPAR_single 1 | tee -a P3_results/demo1_single.log
done

# Demo 2: barrier with single
echo "== Demo 2: single has barrier =="
OMP_NUM_THREADS=2 ./PrgPAR_single 1 | tee P3_results/demo2_single_barrier_full.log
egrep -E 'SINGLE end|AFTER single|BEFORE single' P3_results/demo2_single_barrier_full.log \
  | tee P3_results/demo2_single_barrier.log || true

# Demo 3: nowait removes barrier for single
echo "== Demo 3: single nowait removes barrier =="
OMP_NUM_THREADS=2 ./PrgPAR_single_nowait 1 | tee P3_results/demo3_single_nowait_full.log
egrep -E 'SINGLE end|AFTER single|BEFORE single' P3_results/demo3_single_nowait_full.log \
  | tee P3_results/demo3_single_nowait.log || true

# Demo 4: master (no barrier, always thread 0)
echo "== Demo 4: master has no barrier and runs on master thread =="
OMP_NUM_THREADS=3 ./PrgPAR_master 1 | tee P3_results/demo4_master_full.log
egrep -E 'MASTER start|MASTER end|AFTER master|BEFORE master' P3_results/demo4_master_full.log \
  | tee P3_results/demo4_master.log || true

echo "== Done. See ./P3_results =="
ls -lh P3_results
