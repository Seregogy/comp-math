#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <math.h>

typedef struct {
    int start_row;
    int end_row;
    int thread_id;
} thread_args;

double **matrix;
int M, N;
double shared_sum = 0.0;
pthread_mutex_t sum_mutex = PTHREAD_MUTEX_INITIALIZER;

double f(int x, int y) {
    return (sin(x) + sin(y)) * 0.67;
}

void print_matr(double **matr, int n, int m) {
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < m; ++j) {
            printf("%.2f\t", matr[i][j]);
        }
        printf("\n\n\n");
    }
    
}

void *sum_diagonal_part(void *arg) {
    thread_args *t = (thread_args *)arg;
    double partial_sum = 0.0;

    for (int i = t->start_row; i < t->end_row; i++) {
        if (i < N) {
            partial_sum += matrix[i][i];
        }
    }
    
    pthread_mutex_lock(&sum_mutex);
    shared_sum += partial_sum;
    pthread_mutex_unlock(&sum_mutex);

    printf("Thread %d: rows [%d, %d), partial_sum = %.6f\n",
        t->thread_id, t->start_row, t->end_row, partial_sum
    );
}

int main(int argc, char *argv[]) {
    if (argc < 3) {
        printf("Usage: <threads in 4..6> <N> <M>");
        exit(-1);
    }

    int threads_amount = atoi(argv[1]);
    if (threads_amount > 6 || threads_amount < 4) {
        printf("Threads amount should be in range: 4..6");
        exit(-1);
    }
    
    N = atoi(argv[2]);
    M = atoi(argv[3]);

    pthread_t threads[threads_amount];
    thread_args args[threads_amount];

    int rows_per_thread = N / threads_amount;
    int remainder = N % threads_amount;
    int threaded_rows = threads_amount * rows_per_thread;
    
    printf("Matrix: %d x %d, threads: %d, rows_per_thread: %d, rem: %d\n\n", 
        N, M, threads_amount, rows_per_thread, remainder
    );

    matrix = (double **)malloc(M * sizeof(double*));
    for (int i = 0; i < N; ++i) {
        matrix[i] = (double *)malloc(M * sizeof(double));
    }

    for (int i = 0; i < N; i++) {
        for (int j = 0; j < M; j++) {
            matrix[i][j] = f(i, j);
        }
    }

    print_matr(matrix, N, M);

    for (int i = 0; i < threads_amount; i++) {
        args[i].thread_id = i;

        args[i].start_row = i * rows_per_thread;
        args[i].end_row = (i + 1) * rows_per_thread;

        pthread_create(&threads[i], NULL, sum_diagonal_part, &args[i]);
    }

    for (int i = 0; i < threads_amount; i++) {
        pthread_join(threads[i], NULL);
    }

    if (remainder > 0) {
        double rem_sum = 0.0;

        for (int i = threaded_rows; i < M; ++i) {
            if (i < N) {
                rem_sum += matrix[i][i];
            }
        }

        pthread_mutex_lock(&sum_mutex);
        shared_sum += rem_sum;
        pthread_mutex_unlock(&sum_mutex);

        printf("Thread M: rows [%d, %d), partial_sum = %.6f\n",
            threaded_rows, M, rem_sum
        );
    }

    printf("Total sum: %f\n\n", shared_sum);

    for (int i = 0; i < M; i++) 
        free(matrix[i]);

    free(matrix);
    pthread_mutex_destroy(&sum_mutex);

    return 0;
}