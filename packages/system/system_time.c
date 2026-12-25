#define _DEFAULT_SOURCE
#include <time.h>
#include "system.h"

int32_t bloodyharness_system_utc_offset(int64_t at) {
    time_t moment = (time_t)at;
    struct tm local;
    tzset();
    return localtime_r(&moment, &local) ? (int32_t)local.tm_gmtoff : 0;
}
