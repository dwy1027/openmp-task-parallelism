// PrgPAR_sections.c — P2 demo: OpenMP sections (with implicit barrier)
#include <stdio.h>
#include <stdlib.h>
#include <omp.h>
#include <unistd.h> // sleep for barrier visualization

// Prototypes from Prg.c (linked at build)
void VectF1(double *A, double *B, int N);
void VectF2(double *B, double *C, double v, int N);
void VectF3(double *C, double *A, int N);
void VectF4(double *B, double *D, int N);
double VectF5(double *D, int N);

static void init_arrays(double **A, double **B, double **C, double **D, long N, double *v){
    *A = (double*) malloc(sizeof(double)*N);
    *B = (double*) malloc(sizeof(double)*N);
    *C = (double*) malloc(sizeof(double)*N);
    *D = (double*) malloc(sizeof(double)*N);
    if(!*A || !*B || !*C || !*D){
        fprintf(stderr, "Malloc failed\n");
        exit(1);
    }
    for(long i=0;i<N;i++){ (*A)[i] = (double)i; (*B)[i]=0; (*C)[i]=0; (*D)[i]=0; }
    *v = 10.0; // initial v as in sequential baseline
}

int main(int argc, char** argv){
    if(argc<3){ fprintf(stderr,"usage: %s N REP\n", argv[0]); return 1; }
    long N = atol(argv[1]);
    long REP = atol(argv[2]);
    if (N < 1 || REP < 1) {
        fprintf(stderr, "N and REP must be positive\n");
        return 1;
    }

    double *A,*B,*C,*D, v;
    init_arrays(&A,&B,&C,&D,N,&v);

    #pragma omp parallel
    {
        int tid = omp_get_thread_num();
        #pragma omp single
        { printf("BEGIN (tid=%d)\n", tid); fflush(stdout); }

        printf("BEFORE sections (tid=%d)\n", tid); fflush(stdout);

        #pragma omp sections
        {
            #pragma omp section
            { printf("F1 start by T%d\n", tid); fflush(stdout);
              VectF1(A,B,N);
              printf("F1 end   by T%d\n", tid); fflush(stdout);
            }
            #pragma omp section
            { printf("F2 start by T%d\n", tid); fflush(stdout);
              VectF2(B,C,v,N);
              printf("F2 end   by T%d\n", tid); fflush(stdout);
            }
            #pragma omp section
            { printf("F3 start by T%d\n", tid); fflush(stdout);
              VectF3(C,A,N);
              printf("F3 end   by T%d\n", tid); fflush(stdout);
            }
            #pragma omp section
            { printf("F4 start by T%d (slow)\n", tid); fflush(stdout);
              VectF4(B,D,N);
              sleep(1); // deliberately slow to show the barrier
              printf("F4 end   by T%d\n", tid); fflush(stdout);
            }
            #pragma omp section
            { printf("F5 start by T%d\n", tid); fflush(stdout);
              v = VectF5(D,N);
              printf("F5 end   by T%d\n", tid); fflush(stdout);
            }
        } // implicit barrier at end of sections

        printf("AFTER sections (tid=%d)\n", tid); fflush(stdout);
    }

    // print a tiny checksum so output isn't empty
    printf("CHECK: v=%0.6e, A[N-1]=%0.6e\n", v, A[N-1]);
    free(A); free(B); free(C); free(D);
    return 0;
}
