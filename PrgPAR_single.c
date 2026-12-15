// PrgPAR_single.c — P3 demo: OpenMP single (implicit barrier)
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
            printf("BEFORE single (tid=%d)\n", tid); fflush(stdout);

            #pragma omp single
            {
                printf("SINGLE start by T%d\n", tid); fflush(stdout);
                sleep(1); // make single noticeably slow
                printf("SINGLE end   by T%d\n", tid); fflush(stdout);
            } // implicit barrier here

            printf("AFTER single (tid=%d)\n", tid); fflush(stdout);
        }
    }
    return 0;
}
