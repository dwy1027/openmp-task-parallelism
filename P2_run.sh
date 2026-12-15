#!/usr/bin/env bash
set -euo pipefail

# ==== P2 runner: sections vs sections nowait ====
# Requires: Prg.c present in current directory (for VectF1..F5 implementations).

if command -v module >/dev/null 2>&1; then
  module purge || true
  module add gcc/13.2.1 >/dev/null 2>&1 || module add gcc/12.2.1 >/dev/null 2>&1 || true
fi

if [ ! -f Prg.c ]; then
  echo "[ERROR] Prg.c not found in $(pwd). Please copy it here (used for VectF1..F5)."
  exit 1
fi

echo "== Tool versions =="
gcc --version || true
echo

echo "== Building =="



make PrgPAR_sections PrgPAR_sections_nowait
mkdir -p P2_results

echo "== Demo 1: sections (with barrier), non-determinism =="
for i in 1 2 3; do
  echo "---- Run $i ----" | tee -a P2_results/demo1_sections.log
  OMP_NUM_THREADS=3 ./PrgPAR_sections 20000 1 | tee -a P2_results/demo1_sections.log
done

echo "== Demo 2: barrier visualization =="
OMP_NUM_THREADS=2 ./PrgPAR_sections 20000 1 | egrep 'F4 start|F4 end|AFTER sections|F[1-3] end|F5 end' \
  | tee P2_results/demo2_barrier.log

echo "== Demo 3: nowait (no barrier) =="
OMP_NUM_THREADS=2 ./PrgPAR_sections_nowait 20000 1 | egrep 'F4 start|F4 end|AFTER sections|F[1-3] end|F5 end' \
  | tee P2_results/demo3_nowait.log

echo "== Done. See ./P2_results =="
ls -lh P2_results
