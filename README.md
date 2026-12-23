# OpenMP static task parallelism

Coursework experiments for Advanced Computer Architectures at UAB. The programs apply OpenMP `sections`, `single`, `master`, and task splitting to a sequential pipeline of vector kernels (`VectF1` through `VectF5`).

This is unfinished laboratory code, not a production library. Several parallel variants still have data races or incomplete reductions, and numerical results are not claimed to match the sequential baseline.

## English summary

The repository contains a sequential C baseline, OpenMP demonstration programs, and runner scripts for five laboratory stages. `make all` builds the default targets. `make experimental` builds the P5 split-work variant. Small smoke tests are listed below. The original benchmarking scripts use large workloads and can run for a long time.

## Layout

- `Prg.c`: sequential baseline and the `VectF*` kernels.
- `PrgPAR.c`: early parallel version that runs the five kernels as OpenMP sections in one loop. The kernels have loop-carried dependencies, so this version is not a correct parallelization.
- `PrgPAR_sections.c` / `PrgPAR_sections_nowait.c`: P2 scheduling demos for `sections` with and without the implicit barrier.
- `PrgPAR_single.c` / `PrgPAR_single_nowait.c` / `PrgPAR_master.c`: P3 demos for `single`, `single nowait`, and `master`.
- `PrgPAR_p4.c`: P4 attempt at the dependency order F1, then F2→F3 in parallel with F4→F5.
- `PrgPAR_p5.c`: P5 attempt to split F1 and F2 across threads and optionally reduce F5 in parallel.
- `P1_run.sh` … `P5_run.sh`: original lab runners. P1, P4, and P5 use the large `(N, REP)` pairs from the lab.
- `reference-metrics.csv`: sequential measurements transcribed from a supplied `LAB_OUT.txt`. These may be course reference numbers rather than personal benchmarks.
- `validation.txt`: local compile and smoke-test log from this tree.

## Requirements

- Linux
- GCC with OpenMP (`-fopenmp`)
- GNU Make
- Bash, for the runner scripts
- `perf` and `/usr/bin/time`, only if you run `P1_run.sh` or the timing loops in `P4_run.sh` / `P5_run.sh`

## Build

```bash
make all
make experimental
```

`make all` builds `Prg`, `PrgPAR`, and the P2–P4 demos. `make experimental` builds `PrgPAR_p5`. `make clean` removes binaries and `Prg_vecs.o`.

## Run

Use small inputs for a smoke test:

```bash
./Prg 100 2
./PrgPAR 100 1
OMP_NUM_THREADS=2 ./PrgPAR_single 1
OMP_NUM_THREADS=2 ./PrgPAR_single_nowait 1
OMP_NUM_THREADS=2 ./PrgPAR_master 1
OMP_NUM_THREADS=2 ./PrgPAR_sections 100 1
OMP_NUM_THREADS=2 ./PrgPAR_sections_nowait 100 1
OMP_NUM_THREADS=2 ./PrgPAR_p4 100 2
OMP_NUM_THREADS=2 ./PrgPAR_p5 100 2
P5_FAST_REDUCE=1 OMP_NUM_THREADS=2 ./PrgPAR_p5 100 2
```

P2 requires both `N` and `REP` on the command line. The P2 demos run the sections once; `REP` is checked and then unused because those programs demonstrate scheduling, not the repeated pipeline.

Do not run `P1_run.sh`, `P4_run.sh`, or `P5_run.sh` unless you intend to execute the large lab workloads (`N=20000` with `REP=250000`, and the two larger pairs).

## Status and limitations

- The sequential baseline leaves `D[0]` and `D[N-1]` uninitialized. `VectF4` writes only the interior elements, and `VectF5` then sums the whole array.
- `PrgPAR.c` runs dependent kernels in the same `sections` region, so later kernels can read arrays before earlier kernels finish.
- P2 intentionally shows scheduling and barriers. The printed checksum is not a correctness check.
- P4 follows the F1 / {F2→F3, F4→F5} outline, but it still uses a different initialization from the sequential baseline. Numerical equivalence with `Prg` is not established.
- P5 now compiles. It splits F1 and F2 with `taskloop`, keeps F3 sequential, and can reduce F5 when `P5_FAST_REDUCE` is set. Like the sequential baseline, `VectF4` still leaves the `D` boundary elements uninitialized, so the reduction can include leftover values. P5 has not been validated as a correct or faster replacement for `Prg`.
- `reference-metrics.csv` records sequential times from 10.72 s to 19.96 s as `N` grows at fixed `N*REP`. No speedup is claimed.

## Historical notes

School-specific absolute paths were removed from the P4 and P5 scripts during earlier cleanup. Linking for the P2 demos uses `Prg_vecs.o`, built from `Prg.c` with `-Dmain=prg_seq_main`.
