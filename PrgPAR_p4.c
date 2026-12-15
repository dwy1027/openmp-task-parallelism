// PrgPAR_p4.c — P4: Correct parallel framework using single + sections
// Goal: identical computation order per-iteration DAG: F1 -> { F2->F3 , F4->F5 }
#include <stdio.h>
#include <stdlib.h>
#include <omp.h>

// External functions from Prg.c (we link Prg.c compiled with -Dmain=prg_seq_main)
void VectF1 ( double *IN, double *OUT, int n);
void VectF2 ( double *IN, double *OUT, double v, int n);
void VectF3 ( double *IN, double *OUT, int n);
void VectF4 ( double *IN, double *OUT, int n);
double VectF5 ( double *IN, int n);

static void init_arrays(double **A, double **B, double **C, double **D, int N){
    *A = (double*) malloc(sizeof(double)*N);
    *B = (double*) malloc(sizeof(double)*N);
    *C = (double*) malloc(sizeof(double)*N);
    *D = (double*) malloc(sizeof(double)*N);
    if(!*A || !*B || !*C || !*D){
        fprintf(stderr, "Malloc failed\n"); exit(1);
    }
    for(int i=0;i<N;i++){ (*A)[i] = (double)i; (*B)[i]=0; (*C)[i]=0; (*D)[i]=0; }
}

int main(int argc, char** argv){
    if(argc<3){ fprintf(stderr,"usage: %s N REP\n", argv[0]); return 1; }
    int N   = atoi(argv[1]);
    int REP = atoi(argv[2]);

    double *A,*B,*C,*D; init_arrays(&A,&B,&C,&D,N);
    double v = 10.0;

    #pragma omp parallel
    for (int it=0; it<REP; ++it) {

        // F1 must complete before both branches (produces B from A)
        #pragma omp single
        {
            VectF1(A,B,N);
        }

        // Two dependent chains in parallel:
        // Section 1: F2 -> F3 (uses B, v) then produces A
        // Section 2: F4 -> F5 (uses B) then produces v
        #pragma omp sections
        {
            #pragma omp section
            {
                VectF2(B,C,v,N);
                VectF3(C,A,N);
            }
            #pragma omp section
            {
                VectF4(B,D,N);
                v = VectF5(D,N);
            }
        } // implicit barrier: ensures A and v are ready for next iter
    }

    printf("Outputs: v= %0.12e, A[%d]= %0.12e\n", v, N-1, A[N-1]);
    free(A); free(B); free(C); free(D);
    return 0;
}
