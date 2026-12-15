#!/usr/bin/env bash
set -euo pipefail

# ==== P4 runner: correct parallel framework (single + sections) ====
# Compiles Prg.c as a library of VectF* by renaming its main to prg_seq_main,
# then links it with PrgPAR_p4.c which contains the parallel main.

if command -v module >/dev/null 2>&1; then
  module purge || true
  module add gcc/13.2.1 >/dev/null 2>&1 || module add gcc/12.2.1 >/dev/null 2>&1 || true
fi

# Locate Prg.c
PRG_SRC=""
for CAND in "./Prg.c" "../Prg.c" "../../Prg.c"; do
  if [ -f "$CAND" ]; then PRG_SRC="$CAND"; break; fi
done
if [ -z "${PRG_SRC}" ]; then
  echo "[ERROR] Prg.c not found nearby. Place it in ./ or ../ or ../../"
  exit 1
fi
echo "== Using Prg.c from: ${PRG_SRC}"

echo "== Tool versions =="
gcc --version || true
echo

echo "== Building =="
# Build Prg.c into an object but rename its 'main' to avoid conflict
gcc -c -Dmain=prg_seq_main -fno-inline -Ofast -march=native "${PRG_SRC}" -o Prg_vecs.o
gcc -fopenmp -fno-inline -Ofast -march=native PrgPAR_p4.c Prg_vecs.o -lm -o PrgPAR_p4

mkdir -p P4_results

# Default sizes (same triplet as P1)
declare -a Ns=(20000 200000 2000000)
declare -a REPs=(250000 25000 2500)

# Run for threads=1..6; collect /usr/bin/time stats into CSV
echo "N,REP,threads,elapsed_s,cpu_percent,maxRSS_KB" > P4_results/times.csv
for idx in ${!Ns[@]}; do
  N=${Ns[$idx]}; REP=${REPs[$idx]}
  for t in 1 2 3 4 5 6; do
    echo "== Run: N=$N REP=$REP OMP_NUM_THREADS=$t =="
    OMP_NUM_THREADS=$t OMP_PROC_BIND=close OMP_PLACES=cores \
      /usr/bin/time -f "%e,%P,%M" ./PrgPAR_p4 "$N" "$REP" \
      > "P4_results/out_${N}_t${t}.txt" 2> "P4_results/time_${N}_t${t}.txt"
    echo -n "$N,$REP,$t," >> P4_results/times.csv
    cat "P4_results/time_${N}_t${t}.txt" >> P4_results/times.csv
  done
done

echo "== Done. Outputs in ./P4_results =="
ls -lh P4_results
