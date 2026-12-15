// PrgPAR_master.c — P3 demo: OpenMP master (no implicit barrier)
#include <stdio.h>
#include <stdlib.h>
#include <omp.h>
#include <unistd.h>

int main(int argc, char** argv){
    long REP = 1;
    if(argc>=2) REP = atol(argv[1]);

    #pragma omp parallel
    {
        int tid = omp_get_thread_num();
        #pragma omp single
        { printf("BEGIN (tid=%d)\n", tid); fflush(stdout); }

        for(long it=0; it<REP; ++it){
            printf("BEFORE master (tid=%d)\n", tid); fflush(stdout);

            #pragma omp master
            {
                printf("MASTER start by T%d\n", tid); fflush(stdout);
                sleep(1); // slow to highlight absence of barrier
                printf("MASTER end   by T%d\n", tid); fflush(stdout);
            } // no barrier here

            // Other threads can continue immediately
            printf("AFTER master (tid=%d)\n", tid); fflush(stdout);

            // Optional: synchronize before next rep/end to keep output tidy
            #pragma omp barrier
        }
    }
    return 0;
}
