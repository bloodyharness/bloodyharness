// Watches the process that reads a PDF. For macOS and Linux.
#ifdef __linux__
#define _GNU_SOURCE
#endif
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <stdatomic.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#ifdef __APPLE__
#include <libproc.h>
#endif
#include "pdf.h"

static _Atomic uint32_t cancelled;

void bloodyharness_system_pdf_cancel(uint32_t job) { atomic_store(&cancelled, job); }

uint64_t bloodyharness_pdf_now_ms(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (uint64_t)t.tv_sec * 1000 + (uint64_t)t.tv_nsec / 1000000;
}

static bool is_too_large(pid_t id, uint32_t most_mb) {
#ifdef __APPLE__
    struct rusage_info_v2 used;
    return proc_pid_rusage(id, RUSAGE_INFO_V2, (rusage_info_t *)&used) == 0 && used.ri_phys_footprint / 1000000 > most_mb;
#else
    // There the system itself keeps it to its limit. See pdf_tools.c.
    (void)id;
    (void)most_mb;
    return false;
#endif
}

static void shut(int *file) { if (*file >= 0) close(*file); *file = -1; }

bool bloodyharness_pdf_pipe(int ends[2]) {
#ifdef __linux__
    // In one step, so that a program which another thread starts right now doesn't get them.
    if (pipe2(ends, O_CLOEXEC)) { ends[0] = ends[1] = -1; return false; }
#else
    if (pipe(ends)) { ends[0] = ends[1] = -1; return false; }
    for (int i = 0; i < 2; i++) fcntl(ends[i], F_SETFD, FD_CLOEXEC);
#endif
    return true;
}

bool bloodyharness_pdf_input(int ends[2]) {
#ifdef __APPLE__
    if (!bloodyharness_pdf_pipe(ends)) return false;
    fcntl(ends[1], F_SETNOSIGPIPE, 1);
    return true;
#else
    // Linux can do without the signal only on a socket.
    if (socketpair(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0, ends)) { ends[0] = ends[1] = -1; return false; }
    return true;
#endif
}

static ssize_t give(int to, const uint8_t *data, size_t len) {
#ifdef __APPLE__
    return write(to, data, len);
#else
    return send(to, data, len, MSG_NOSIGNAL);
#endif
}

int64_t bloodyharness_pdf_watch(struct pdf_child *c, const uint8_t *data, size_t len, uint32_t most_ms, uint32_t most_mb, uint32_t job, uint8_t *out, size_t cap) {
    fcntl(c->in, F_SETFL, O_NONBLOCK);
    fcntl(c->from, F_SETFL, O_NONBLOCK);
    if (c->said >= 0) fcntl(c->said, F_SETFL, O_NONBLOCK);
    memset(c->words, 0, sizeof c->words);
    c->status = 0;
    uint64_t begun = bloodyharness_pdf_now_ms();
    size_t given = 0, got = 0, words = 0;
    int32_t why = 0;
    bool ended = false;
    while (!ended && !why) {
        // What it can't read any more isn't an error by itself. Its status says what happened.
        struct pollfd at[3] = {{c->from, POLLIN, 0}, {c->in, POLLOUT, 0}, {c->said, POLLIN, 0}};
        if (c->from < 0 && c->said < 0) usleep(1000);
        else poll(at, 3, 5);
        if (c->in >= 0 && at[1].revents) {
            ssize_t n = given < len ? give(c->in, data + given, len - given) : 0;
            if (n > 0) given += (size_t)n;
            if (given == len || (n < 0 && errno != EAGAIN && errno != EINTR)) shut(&c->in);
        }
        if (c->from >= 0 && at[0].revents) {
            // One byte more than there may be, to notice that there is more.
            uint8_t extra;
            ssize_t n = got < cap ? read(c->from, out + got, cap - got) : read(c->from, &extra, 1);
            if (n > 0 && got == cap) why = PDF_FAILED;
            else if (n > 0) got += (size_t)n;
            else if (n == 0 || (errno != EAGAIN && errno != EINTR)) shut(&c->from);
        }
        if (c->said >= 0 && at[2].revents) {
            char rest[512];
            ssize_t n = read(c->said, rest, sizeof rest);
            // Always with a 0 at the end.
            for (ssize_t i = 0; i < n && words + 1 < sizeof c->words; i++) c->words[words++] = rest[i];
            if (n == 0 || (n < 0 && errno != EAGAIN && errno != EINTR)) shut(&c->said);
        }
        if (c->from < 0) {
            pid_t it = waitpid(c->id, &c->status, WNOHANG);
            if (it == c->id) ended = true;
            else if (it < 0 && errno != EINTR) { why = PDF_FAILED; ended = true; }
        }
        if (ended || why) break;
        if (atomic_load(&cancelled) == job) why = PDF_STOPPED;
        else if (bloodyharness_pdf_now_ms() - begun > most_ms) why = PDF_TIME;
        else if (is_too_large(c->id, most_mb)) why = PDF_MEMORY;
    }
    if (ended && c->said >= 0) {
        // Its last words may still be there.
        ssize_t n = read(c->said, c->words + words, sizeof c->words - 1 - words);
        (void)n;
    }
    shut(&c->in);
    shut(&c->from);
    shut(&c->said);
    if (!ended) {
        kill(c->id, SIGKILL);
        while (waitpid(c->id, &c->status, 0) < 0 && errno == EINTR) {}
    }
    return why ? -why : (int64_t)got;
}
