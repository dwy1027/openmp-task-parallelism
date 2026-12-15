CC = gcc
CFLAGS = -O2 -Wall -fopenmp
DEMOS = PrgPAR_sections PrgPAR_sections_nowait PrgPAR_single PrgPAR_single_nowait PrgPAR_master PrgPAR_p4
all: Prg PrgPAR $(DEMOS)
Prg: Prg.c
	$(CC) $(CFLAGS) $< -lm -o $@
PrgPAR: PrgPAR.c
	$(CC) $(CFLAGS) $< -lm -o $@
Prg_vecs.o: Prg.c
	$(CC) $(CFLAGS) -Dmain=prg_seq_main -c $< -o $@
PrgPAR_sections PrgPAR_sections_nowait PrgPAR_p4: %: %.c Prg_vecs.o
	$(CC) $(CFLAGS) $^ -lm -o $@
PrgPAR_single PrgPAR_single_nowait PrgPAR_master: %: %.c
	$(CC) $(CFLAGS) $< -o $@
experimental: Prg_vecs.o
	$(CC) $(CFLAGS) PrgPAR_p5.c Prg_vecs.o -lm -o PrgPAR_p5
clean:
	rm -f Prg PrgPAR $(DEMOS) PrgPAR_p5 Prg_vecs.o
.PHONY: all clean experimental
