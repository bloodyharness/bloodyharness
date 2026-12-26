// musl 1.2.5, which our static programs use, has no function for this system call.
#define _GNU_SOURCE
#include <sys/syscall.h>
#include <unistd.h>

int bloodyharness_renameat2(int from_folder, const char *from, int to_folder, const char *to, unsigned flags) {
    return (int)syscall(SYS_renameat2, from_folder, from, to_folder, to, flags);
}
