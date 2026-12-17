#include "monitor.h"
#include "workers.h"

#include <stdio.h>

int main(void) {
    monitor_t monitor;
    pthread_t provider_thread;
    pthread_t consumer_thread;

    setbuf(stdout, NULL);
    monitor_init(&monitor);

    check_pthread(pthread_create(&provider_thread, NULL, provider_worker, &monitor));
    check_pthread(pthread_create(&consumer_thread, NULL, consumer_worker, &monitor));

    check_pthread(pthread_join(provider_thread, NULL));
    check_pthread(pthread_join(consumer_thread, NULL));

    monitor_destroy(&monitor);
    return 0;
}
