#define _DEFAULT_SOURCE
#include <stdlib.h>
#include <time.h>
#include "system.h"

int32_t bloodyharness_system_utc_offset(int64_t at) {
    time_t moment = (time_t)at;
    struct tm local;
    tzset();
    return localtime_r(&moment, &local) ? (int32_t)local.tm_gmtoff : 0;
}

// Nothing in the environment moves, so another thread may read it meanwhile.
void bloodyharness_system_hide_wayland(int32_t hide) {
    static char *name = NULL;
    static char first = 0;
    if (hide && !name) {
        char *now = getenv("WAYLAND_DISPLAY");
        if (now && *now) { name = now; first = *now; *now = 0; }
    } else if (!hide && name) { *name = first; name = NULL; }
}
