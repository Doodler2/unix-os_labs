#define _POSIX_C_SOURCE 200809L

#include "workers.h"
#include "monitor.h"

#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

enum { CNT_MAX = 42 };

static void wait_one_second(void) {
    struct timespec remaining = { .tv_sec = 1 };
    while (nanosleep(&remaining, &remaining) == -1) {
        if (errno != EINTR) {
            perror("nanosleep");
            exit(EXIT_FAILURE);
        }
    }
}

void* provider_worker(void* arg) {
    monitor_t* monitor = arg;

    for (int id = 1; id <= CNT_MAX; ++id) {
        wait_one_second();
        const event_t event = { .id = id };
        monitor_send(monitor, &event);
    }

    return NULL;
}

void* consumer_worker(void* arg) {
    monitor_t* monitor = arg;

    for (int i = 0; i < CNT_MAX; ++i)
        monitor_process(monitor);

    return NULL;
}
