/*
 * =============================================================================
 * File: testbed.c
 * Purpose: C Testbed to verify correctness and measure high-resolution execution
 *          time of Normal Bubble Sort vs. Optimized Bubble Sort (32-bit AT&T)
 *
 * Compile (32-bit):
 *   gcc -m32 -O2 testbed.c normal_sort.s optimized_sort.s -o bubble_test.exe
 * =============================================================================
 */

#define _POSIX_C_SOURCE 199309L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
#include <windows.h>
#else
#include <time.h>
#endif

/* External 32-bit AT&T assembly functions */
extern void bubble_sort_normal(int *arr, int n);
extern void bubble_sort_optimized(int *arr, int n);

/* High-resolution timer helper: returns current time in milliseconds */
double get_time_ms(void) {
#ifdef _WIN32
    static LARGE_INTEGER freq;
    static int initialized = 0;
    LARGE_INTEGER counter;
    if (!initialized) {
        QueryPerformanceFrequency(&freq);
        initialized = 1;
    }
    QueryPerformanceCounter(&counter);
    return ((double)counter.QuadPart * 1000.0) / (double)freq.QuadPart;
#else
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec * 1000.0 + (double)ts.tv_nsec / 1000000.0;
#endif
}

/* Helper: Print an array in a clean single line */
void print_array(const char *label, const int *arr, int n) {
    printf("%s", label);
    for (int i = 0; i < n; i++) {
        printf("%d%s", arr[i], (i < n - 1) ? ", " : "");
    }
    printf("\n");
}

/* Helper: Verify that an array is sorted in ascending order */
int is_sorted(const int *arr, int n) {
    for (int i = 0; i < n - 1; i++) {
        if (arr[i] > arr[i + 1]) {
            return 0; /* Not sorted */
        }
    }
    return 1; /* Sorted */
}

/* Helper: Run and time a sorting function on a fresh copy of the test data */
double measure_sort(void (*sort_fn)(int *, int), const int *source, int *work, int n) {
    memcpy(work, source, (size_t)n * sizeof(int));

    double start_ms = get_time_ms();
    sort_fn(work, n);
    double end_ms = get_time_ms();

    if (!is_sorted(work, n)) {
        fprintf(stderr, "ERROR: Array was not sorted properly!\n");
        exit(1);
    }

    return end_ms - start_ms;
}

/* Fill array generators for the 3 benchmark scenarios */
void fill_already_sorted(int *arr, int n) {
    for (int i = 0; i < n; i++) arr[i] = i;
}

void fill_nearly_sorted(int *arr, int n) {
    for (int i = 0; i < n; i++) arr[i] = i;
    /* Swap a few nearby elements at the front so it finishes after a few passes */
    for (int i = 0; i < 20 && i + 5 < n; i += 2) {
        int tmp = arr[i];
        arr[i] = arr[i + 5];
        arr[i + 5] = tmp;
    }
}

void fill_reverse_sorted(int *arr, int n) {
    for (int i = 0; i < n; i++) arr[i] = n - i;
}

/* Helper: Print one clean row of the comparison table */
void print_row(const char *scenario, double t_norm, double t_opt) {
    double diff = t_norm - t_opt;
    double speedup = (t_opt > 0.00001) ? (t_norm / t_opt) : 0.0;

    printf("%-22s | %8.3f ms | %10.3f ms | %+8.3f ms | %7.2fx\n",
           scenario, t_norm, t_opt, diff, speedup);
}

int main(void) {
    printf("===========================================================================\n");
    printf("  COAL Assignment 4: 32-bit AT&T Bubble Sort Testbed (High-Res Timer)\n");
    printf("===========================================================================\n\n");

    /* -------------------------------------------------------------------------
     * PART 1: Small Sanity Check (Prove both assembly functions sort properly)
     * ------------------------------------------------------------------------- */
    int sample_data[] = {64, 34, 25, 12, 22, 11, 90, 5};
    int sample_size = (int)(sizeof(sample_data) / sizeof(sample_data[0]));
    int copy_normal[8], copy_opt[8];

    memcpy(copy_normal, sample_data, sizeof(sample_data));
    memcpy(copy_opt, sample_data, sizeof(sample_data));

    printf("[1] Correctness Verification (Small Array)\n");
    print_array("    Original : ", sample_data, sample_size);

    bubble_sort_normal(copy_normal, sample_size);
    print_array("    Normal   : ", copy_normal, sample_size);

    bubble_sort_optimized(copy_opt, sample_size);
    print_array("    Optimized: ", copy_opt, sample_size);
    printf("\n");

    /* -------------------------------------------------------------------------
     * PART 2: Performance Benchmark (Compare execution times on N = 20,000)
     * ------------------------------------------------------------------------- */
    const int N = 20000;
    int *source = (int *)malloc((size_t)N * sizeof(int));
    int *work   = (int *)malloc((size_t)N * sizeof(int));

    if (!source || !work) {
        fprintf(stderr, "Memory allocation failed!\n");
        return 1;
    }

    printf("[2] Execution Time Benchmark (Array Size N = %d integers)\n", N);
    printf("---------------------------------------------------------------------------\n");
    printf("%-22s | %-11s | %-13s | %-11s | %-8s\n",
           "Scenario", "Normal (ms)", "Optimized (ms)", "Time Saved", "Speedup");
    printf("---------------------------------------------------------------------------\n");

    /* Scenario 1: Already Sorted */
    fill_already_sorted(source, N);
    double t_norm_sorted = measure_sort(bubble_sort_normal, source, work, N);
    double t_opt_sorted  = measure_sort(bubble_sort_optimized, source, work, N);
    print_row("Already Sorted", t_norm_sorted, t_opt_sorted);

    /* Scenario 2: Nearly Sorted */
    fill_nearly_sorted(source, N);
    double t_norm_near = measure_sort(bubble_sort_normal, source, work, N);
    double t_opt_near  = measure_sort(bubble_sort_optimized, source, work, N);
    print_row("Nearly Sorted", t_norm_near, t_opt_near);

    /* Scenario 3: Reverse Sorted (Worst Case) */
    fill_reverse_sorted(source, N);
    double t_norm_rev = measure_sort(bubble_sort_normal, source, work, N);
    double t_opt_rev  = measure_sort(bubble_sort_optimized, source, work, N);
    print_row("Reverse Sorted (Worst)", t_norm_rev, t_opt_rev);

    printf("---------------------------------------------------------------------------\n");
    printf("Summary: All arrays sorted & verified!\n");
    printf("  - On Sorted/Nearly Sorted data, Optimized exits early (huge speedup).\n");
    printf("  - On Reverse Sorted (worst case), both do full passes (~similar speed).\n");

    free(source);
    free(work);
    return 0;
}
