#!/usr/bin/env bash
set -euo pipefail

# ==== P5 runner: split inside chains to increase parallelism ====

if command -v module >/dev/null 2>&1; then
  module purge || true
  module add gcc/13.2.1 >/dev/null 2>&1 || module add gcc/12.2.1 >/dev/null 2>&1 || true
fi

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
gcc -c -Dmain=prg_seq_main -fno-inline -Ofast -march=native "${PRG_SRC}" -o Prg_vecs.o
gcc -fopenmp -fno-inline -Ofast -march=native PrgPAR_p5.c Prg_vecs.o -lm -o PrgPAR_p5

mkdir -p P5_results

declare -a Ns=(20000 200000 2000000)
declare -a REPs=(250000 25000 2500)

echo "N,REP,threads,elapsed_s,cpu_percent,maxRSS_KB,mode" > P5_results/times.csv
for idx in ${!Ns[@]}; do
  N=${Ns[$idx]}; REP=${REPs[$idx]}
  for t in 1 2 3 4 5 6; do
    echo "== Run: N=$N REP=$REP OMP_NUM_THREADS=$t =="
    OMP_NUM_THREADS=$t OMP_PROC_BIND=close OMP_PLACES=cores \
      /usr/bin/time -f "%e,%P,%M" ./PrgPAR_p5 "$N" "$REP" \
      > "P5_results/out_${N}_t${t}.txt" 2> "P5_results/time_${N}_t${t}.txt"
    echo -n "$N,$REP,$t," >> P5_results/times.csv
    cat "P5_results/time_${N}_t${t}.txt" | sed 's/$/,strict/' >> P5_results/times.csv

    OMP_NUM_THREADS=$t OMP_PROC_BIND=close OMP_PLACES=cores P5_FAST_REDUCE=1 \
      /usr/bin/time -f "%e,%P,%M" ./PrgPAR_p5 "$N" "$REP" \
      > "P5_results/out_fast_${N}_t${t}.txt" 2> "P5_results/time_fast_${N}_t${t}.txt"
    echo -n "$N,$REP,$t," >> P5_results/times.csv
    cat "P5_results/time_fast_${N}_t${t}.txt" | sed 's/$/,fast/' >> P5_results/times.csv
  done
done

echo "== Done. See ./P5_results =="
ls -lh P5_results
