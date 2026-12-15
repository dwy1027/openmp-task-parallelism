# OpenMP static task parallelism

Academic coursework, Advanced Computer Architectures, UAB (2025–26). Historical student/course materials; individual authorship and redistribution rights require confirmation. Not a production-ready library.

## Experiments
- P1: sequential baseline and Linux perf profiling.
- P2: sections versus sections nowait; demonstrations intentionally expose unsafe dependencies.
- P3: single, single nowait and master synchronization.
- P4: two task chains following F1; experimental dependency scheduling.
- P5: attempted task splitting and reduction; excluded from default build.

## Build and safe demonstrations
Requires Linux, GCC, GNU Make and OpenMP. `make all` builds the non-P5 targets. Run `OMP_NUM_THREADS=2 ./PrgPAR_single 1` or the corresponding single_nowait/master demo. Original benchmarking scripts use large workloads; do not run them blindly. `validation.txt` records actual local compilation and P3 smoke tests, not performance validation.

## Known limitations
- Original sequential baseline leaves D boundary elements uninitialized before reduction; the original parallel version has unsynchronized dependencies.
- P2 intentionally demonstrates scheduling and barriers, not numerical correctness. Its REP argument is not used to repeat the computation.
- P4 reads and writes v concurrently across sections and uses different initialization from the baseline. Numerical equivalence is not established.
- P5 nests worksharing constructs inside sections, which GCC rejects; task completion and numerical correctness also need review.
- P2 linking and prototype declarations were adjusted during portfolio preparation; school-specific absolute paths removed from P4/P5 scripts.

## Historical reference data
`reference-metrics.csv` transcribes the sequential measurements from the supplied LAB_OUT.txt. These may be course reference measurements rather than personal benchmarks. No speedup is claimed. At fixed N*REP, elapsed time increases from 10.72 to 19.96 seconds while IPC falls from 2.92 to 1.56.

## CV wording
Academic OpenMP coursework covering task scheduling, synchronization, dependency analysis, GCC compilation and Linux perf profiling; developed and examined C/Bash experiments across five laboratory stages.

Keep private until permission to redistribute course/team code is confirmed. No license is asserted.


Portfolio maintainer: Wenyu Dong

Publication note: Academic portfolio material; preserve original attribution and course provenance. Confirm redistribution permission and review personal data before public release.
