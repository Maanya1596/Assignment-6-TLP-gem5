#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>

#define N 32768

double x[N], y[N];
double a = 2.5;
int threads;

void *worker(void *arg) {
    long id = (long)arg;
    long start = id * N / threads;
    long end = (id + 1) * N / threads;

    for (long i = start; i < end; i++) {
        y[i] = a * x[i] + y[i];
    }
    return NULL;
}

int main(int argc, char *argv[]) {
    threads = argc > 1 ? atoi(argv[1]) : 1;
    if (threads < 1 || threads > 8) return 1;

    pthread_t tid[8];

    for (int i = 0; i < N; i++) {
        x[i] = 1.0;
        y[i] = 2.0;
    }

    for (long i = 1; i < threads; i++) {
        if (pthread_create(&tid[i], NULL, worker, (void *)i))
            return 2;
    }

    worker((void *)0);
    for (int i = 1; i < threads; i++) {
        pthread_join(tid[i], NULL);
    }

    double checksum = 0;
    for (int i = 0; i < N; i++) {
        checksum += y[i];
    }

    printf("DAXPY completed\n");
    printf("Threads: %d\n", threads);
    printf("Vector size: %d\n", N);
    printf("Checksum: %.2f\n", checksum);
    return 0;
}
