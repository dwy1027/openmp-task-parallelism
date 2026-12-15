
// PrgPAR_p5.c — P5: Increase parallelism by splitting work inside chains
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <omp.h>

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

static int env_fast_reduce(void){
    const char* e = getenv("P5_FAST_REDUCE");
    return (e && (*e=='1' || *e=='y' || *e=='Y' || *e=='t' || *e=='T'));
}

int main(int argc, char** argv){
    if(argc<3){ fprintf(stderr,"usage: %s N REP\n", argv[0]); return 1; }
    int N   = atoi(argv[1]);
    int REP = atoi(argv[2]);

    double *A,*B,*C,*D; init_arrays(&A,&B,&C,&D,N);
    double v = 10.0;
    const int fast_reduce = env_fast_reduce();

    #pragma omp parallel
    for (int it=0; it<REP; ++it) {

        // F1: split over slices using tasks
        #pragma omp single
        {
            int T = omp_get_num_threads();
            int chunk = (N + T - 1) / T;
            #pragma omp taskloop grainsize(1) shared(A,B) nogroup
            for(int t=0; t<T; ++t){
                int s = t * chunk;
                int e = s + chunk; if(e > N) e = N;
                int len = e - s;
                if(len > 0){
                    VectF1(A + s, B + s, len);
                }
            }
        }

        // Two parallel chains
        #pragma omp sections
        {
            #pragma omp section // Chain 1: F2 -> F3
            {
                // F2 split with omp for over slices
                #pragma omp for schedule(static)
                for(int t=0; t<omp_get_num_threads(); ++t){
                    int T = omp_get_num_threads();
                    int chunk = (N + T - 1) / T;
                    int s = t * chunk;
                    int e = s + chunk; if(e > N) e = N;
                    int len = e - s;
                    if(len > 0){
                        VectF2(B + s, C + s, v, len);
                    }
                }
                // F3 kept sequential to preserve prefix-like dependence
                #pragma omp single
                {
                    VectF3(C, A, N);
                }
            }

            #pragma omp section // Chain 2: F4 -> F5
            {
                VectF4(B, D, N);
                if(fast_reduce){
                    double vsum = 0.0;
                    #pragma omp for reduction(+:vsum) schedule(static)
                    for(int i=0;i<N;i++) vsum += D[i];
                    #pragma omp single
                    { v = vsum; }
                }else{
                    #pragma omp single
                    { v = VectF5(D, N); }
                }
            }
        } // sections barrier
    }

    printf("Outputs: v= %0.12e, A[%d]= %0.12e\n", v, N-1, A[N-1]);
    free(A); free(B); free(C); free(D);
    return 0;
}
