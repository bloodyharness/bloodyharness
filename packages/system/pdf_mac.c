// Draws pages of a PDF. A PDF may be made to attack whoever reads it, so that is done by a program of its own,
// which gives up everything but the system's own files before it reads the first byte. It gets the PDF through
// its input, gives points back through its output, and ends.
//
// `bloodyharness_system_pdf_helper` is that program, `bloodyharness_system_pdf_run` starts and watches it.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <errno.h>
#include <fcntl.h>
#include <libproc.h>
#include <math.h>
#include <poll.h>
#include <signal.h>
#include <spawn.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#include "system.h"

// In every macOS, though marked as deprecated and no longer in its headers for this kind of use.
extern int sandbox_init(const char *profile, uint64_t flags, char **error);

// Nothing but the system's own files, for its fonts and libraries, and what it says about the processor.
static const char LOCK[] =
    "(version 1)(deny default)(allow sysctl-read)"
    "(allow file-read* (subpath \"/System\") (subpath \"/usr/lib\") (subpath \"/usr/share\") (subpath \"/Library/Fonts\")"
    " (literal \"/\") (literal \"/dev/urandom\") (literal \"/dev/null\"))"
    "(allow file-map-executable (subpath \"/System\") (subpath \"/usr/lib\"))";

// ---------------------------------------------------------------- drawing

// How long to look at the sizes of pages. Finding each takes longer the further down it is.
static const uint64_t LOOKING_MS = 2000;

static uint64_t now_ms(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (uint64_t)t.tv_sec * 1000 + (uint64_t)t.tv_nsec / 1000000;
}

static CGPDFDocumentRef open_pdf(const uint8_t *data, size_t len, int32_t *why) {
    CGDataProviderRef from = CGDataProviderCreateWithData(NULL, data, len, NULL);
    CGPDFDocumentRef pdf = from ? CGPDFDocumentCreateWithProvider(from) : NULL;
    CGDataProviderRelease(from);
    *why = 0;
    // Many have a password that is empty, which only forbids changes.
    if (!pdf) *why = PDF_DAMAGED;
    else if (!CGPDFDocumentIsUnlocked(pdf) && !CGPDFDocumentUnlockWithPassword(pdf, "")) *why = PDF_LOCKED;
    if (*why) { CGPDFDocumentRelease(pdf); return NULL; }
    return pdf;
}

// The page's size the way it is turned. False if it has none that makes sense.
static bool size_of(CGPDFPageRef page, double *w, double *h) {
    CGRect box = CGPDFPageGetBoxRect(page, kCGPDFCropBox);
    bool turned = CGPDFPageGetRotationAngle(page) % 180 != 0;
    *w = turned ? box.size.height : box.size.width;
    *h = turned ? box.size.width : box.size.height;
    return isfinite(*w) && isfinite(*h) && *w > 0 && *h > 0;
}

static void put(uint8_t *out, double n) {
    uint32_t x = n < 1 ? 1 : n > 1e9 ? 1000000000 : (uint32_t)n;
    memcpy(out, &x, 4);
}

int64_t bloodyharness_system_pdf_sizes(const uint8_t *data, size_t len, uint8_t *out, size_t cap) {
    int32_t why;
    CGPDFDocumentRef pdf = open_pdf(data, len, &why);
    if (!pdf) return -why;
    size_t all = CGPDFDocumentGetNumberOfPages(pdf), used = 0;
    uint64_t begun = now_ms();
    double w = 612, h = 792;
    for (size_t i = 1; i <= all && used + 8 <= cap; i++) {
        // After a while the others are taken to be like the last one. A page that isn't is fitted into that.
        if (now_ms() - begun <= LOOKING_MS) {
            CGPDFPageRef page = CGPDFDocumentGetPage(pdf, i);
            // One that is broken keeps its place, so that the others keep their numbers.
            if (!page || !size_of(page, &w, &h)) { w = 612; h = 792; }
        }
        put(out + used, w);
        put(out + used + 4, h);
        used += 8;
    }
    CGPDFDocumentRelease(pdf);
    return used ? (int64_t)used : -PDF_DAMAGED;
}

int64_t bloodyharness_system_pdf_draw(const uint8_t *data, size_t len, int32_t number, int32_t w, int32_t h, uint8_t *out, size_t cap) {
    if (number < 1 || w < 1 || h < 1 || w > PDF_SIDE || h > PDF_SIDE || cap < (size_t)w * (size_t)h * 4) return -PDF_TOO_LARGE;
    int32_t why;
    CGPDFDocumentRef pdf = open_pdf(data, len, &why);
    if (!pdf) return -why;
    int64_t result = -PDF_DAMAGED;
    double pw, ph;
    CGPDFPageRef page = CGPDFDocumentGetPage(pdf, (size_t)number);
    if (page && size_of(page, &pw, &ph)) {
        CGColorSpaceRef colours = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        CGContextRef on = CGBitmapContextCreate(out, (size_t)w, (size_t)h, 8, (size_t)w * 4, colours, (uint32_t)kCGImageAlphaPremultipliedLast);
        CGColorSpaceRelease(colours);
        if (on) {
            CGContextSetRGBFillColor(on, 1, 1, 1, 1);
            CGContextFillRect(on, CGRectMake(0, 0, w, h));
            double by = fmin(w / pw, h / ph);
            CGContextTranslateCTM(on, (w - pw * by) / 2, (h - ph * by) / 2);
            CGContextScaleCTM(on, by, by);
            CGContextConcatCTM(on, CGPDFPageGetDrawingTransform(page, kCGPDFCropBox, CGRectMake(0, 0, pw, ph), 0, true));
            CGContextClipToRect(on, CGPDFPageGetBoxRect(page, kCGPDFCropBox));
            CGContextDrawPDFPage(on, page);
            CGContextFlush(on);
            CGContextRelease(on);
            result = (int64_t)w * h * 4;
        }
    }
    CGPDFDocumentRelease(pdf);
    return result;
}

// ------------------------------------------------------------- the helper

int32_t bloodyharness_system_pdf_helper(int32_t number, int32_t w, int32_t h) {
    char *error = NULL;
    if (sandbox_init(LOCK, 0, &error)) return PDF_NO_LOCK;
    // Only to be sure that the lock is one. Everyone may read this file.
    int other = open("/etc/hosts", O_RDONLY);
    if (other >= 0) return PDF_NO_LOCK;
    struct rlimit none = {0, 0};
    setrlimit(RLIMIT_CORE, &none);
    size_t cap = 1 << 20, len = 0;
    uint8_t *data = malloc(cap);
    for (;;) {
        if (!data) return PDF_MEMORY;
        ssize_t n = read(STDIN_FILENO, data + len, cap - len);
        if (n < 0 && errno == EINTR) continue;
        if (n < 0) return PDF_FAILED;
        if (n == 0) break;
        len += (size_t)n;
        if (len < cap) continue;
        if (cap >= (size_t)1 << 28) return PDF_TOO_LARGE;
        uint8_t *more = realloc(data, cap * 2);
        if (!more) return PDF_MEMORY;
        data = more;
        cap *= 2;
    }
    if (number > 0 && (w < 1 || h < 1 || w > PDF_SIDE || h > PDF_SIDE)) return PDF_TOO_LARGE;
    size_t room = number > 0 ? (size_t)w * (size_t)h * 4 : PDF_PAGES * 8;
    uint8_t *out = calloc(1, room);
    if (!out) return PDF_MEMORY;
    int64_t used = number > 0 ? bloodyharness_system_pdf_draw(data, len, number, w, h, out, room) : bloodyharness_system_pdf_sizes(data, len, out, room);
    if (used < 0) return (int32_t)-used;
    for (size_t done = 0; done < (size_t)used;) {
        ssize_t n = write(STDOUT_FILENO, out + done, (size_t)used - done);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) return PDF_FAILED;
        done += (size_t)n;
    }
    return 0;
}

// ------------------------------------------------------------ watching it

static _Atomic uint32_t cancelled;

void bloodyharness_system_pdf_cancel(uint32_t job) { atomic_store(&cancelled, job); }

static bool is_too_large(pid_t id, uint32_t most_mb) {
    struct rusage_info_v2 used;
    return proc_pid_rusage(id, RUSAGE_INFO_V2, (rusage_info_t *)&used) == 0 && used.ri_phys_footprint / 1000000 > most_mb;
}

static void shut(int *file) { if (*file >= 0) close(*file); *file = -1; }

static bool make_pipe(int ends[2]) {
    if (pipe(ends)) return false;
    for (int i = 0; i < 2; i++) fcntl(ends[i], F_SETFD, FD_CLOEXEC);
    return true;
}

int64_t bloodyharness_system_pdf_run(const uint8_t *program, size_t program_len, const uint8_t *data, size_t len, int32_t number, int32_t w, int32_t h,
                                     uint32_t most_ms, uint32_t most_mb, uint32_t job, uint8_t *out, size_t cap) {
    char path[4096], numbers[3][16];
    if (program_len == 0 || program_len >= sizeof path) return -PDF_FAILED;
    memcpy(path, program, program_len);
    path[program_len] = 0;
    snprintf(numbers[0], 16, "%d", number);
    snprintf(numbers[1], 16, "%d", w);
    snprintf(numbers[2], 16, "%d", h);
    char *args[] = {path, "--draw-pdf", numbers[0], numbers[1], numbers[2], NULL}, *nothing[] = {NULL};
    int in[2] = {-1, -1}, from[2] = {-1, -1};
    if (!make_pipe(in) || !make_pipe(from)) { shut(&in[0]); shut(&in[1]); shut(&from[0]); shut(&from[1]); return -PDF_FAILED; }
    posix_spawn_file_actions_t files;
    posix_spawnattr_t how;
    posix_spawn_file_actions_init(&files);
    posix_spawnattr_init(&how);
    posix_spawn_file_actions_adddup2(&files, in[0], 0);
    posix_spawn_file_actions_adddup2(&files, from[1], 1);
    posix_spawn_file_actions_addopen(&files, 2, "/dev/null", O_WRONLY, 0);
    sigset_t all, none;
    sigfillset(&all);
    sigemptyset(&none);
    posix_spawnattr_setsigdefault(&how, &all);
    posix_spawnattr_setsigmask(&how, &none);
    // It gets these three files, none of the app's other ones, and none of its variables.
    posix_spawnattr_setflags(&how, POSIX_SPAWN_CLOEXEC_DEFAULT | POSIX_SPAWN_SETSIGDEF | POSIX_SPAWN_SETSIGMASK);
    pid_t id = 0;
    int failed = posix_spawn(&id, path, &files, &how, args, nothing);
    posix_spawn_file_actions_destroy(&files);
    posix_spawnattr_destroy(&how);
    shut(&in[0]);
    shut(&from[1]);
    if (failed) { shut(&in[1]); shut(&from[0]); return -PDF_FAILED; }
    fcntl(in[1], F_SETFL, O_NONBLOCK);
    fcntl(in[1], F_SETNOSIGPIPE, 1);
    fcntl(from[0], F_SETFL, O_NONBLOCK);
    uint64_t begun = now_ms();
    size_t given = 0, got = 0;
    int32_t why = 0;
    int status = 0;
    bool ended = false;
    while (!ended && !why) {
        // What it can't read any more isn't an error by itself. Its status says what happened.
        struct pollfd at[2] = {{from[0], POLLIN, 0}, {in[1], POLLOUT, 0}};
        if (from[0] < 0) usleep(1000);
        else poll(at, 2, 5);
        if (in[1] >= 0 && at[1].revents) {
            ssize_t n = given < len ? write(in[1], data + given, len - given) : 0;
            if (n > 0) given += (size_t)n;
            if (given == len || (n < 0 && errno != EAGAIN && errno != EINTR)) shut(&in[1]);
        }
        if (from[0] >= 0 && at[0].revents) {
            // One byte more than there may be, to notice that there is more.
            uint8_t extra;
            ssize_t n = got < cap ? read(from[0], out + got, cap - got) : read(from[0], &extra, 1);
            if (n > 0 && got == cap) why = PDF_FAILED;
            else if (n > 0) got += (size_t)n;
            else if (n == 0 || (errno != EAGAIN && errno != EINTR)) shut(&from[0]);
        }
        if (from[0] < 0) {
            pid_t it = waitpid(id, &status, WNOHANG);
            if (it == id) ended = true;
            else if (it < 0 && errno != EINTR) { why = PDF_FAILED; ended = true; }
        }
        if (ended || why) break;
        if (atomic_load(&cancelled) == job) why = PDF_STOPPED;
        else if (now_ms() - begun > most_ms) why = PDF_TIME;
        else if (is_too_large(id, most_mb)) why = PDF_MEMORY;
    }
    shut(&in[1]);
    shut(&from[0]);
    if (!ended) {
        kill(id, SIGKILL);
        while (waitpid(id, &status, 0) < 0 && errno == EINTR) {}
    }
    if (why) return -why;
    if (!WIFEXITED(status)) return -PDF_DAMAGED;
    int code = WEXITSTATUS(status);
    if (code) return code < PDF_LAST ? -code : -PDF_FAILED;
    return (int64_t)got;
}
