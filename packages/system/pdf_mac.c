// Draws pages of a PDF. A PDF may be made to attack whoever reads it, so that is done by a program of its own,
// which gives up everything but the system's own files before it reads the first byte. It gets the PDF through
// its input, gives points back through its output, and ends.
//
// `bloodyharness_system_pdf_helper` is that program, `bloodyharness_system_pdf_run` starts and watches it.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <errno.h>
#include <fcntl.h>
#include <math.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>
#include "pdf.h"

// In every macOS, though marked as deprecated and no longer in its headers for this kind of use.
extern int sandbox_init(const char *profile, uint64_t flags, char **error);

// Nothing but the system's own files, for its fonts and libraries, and what it says about the processor.
#define LOCK \
    "(version 1)(deny default)(allow sysctl-read)" \
    "(allow file-read* (subpath \"/System\") (subpath \"/usr/lib\") (subpath \"/usr/share\") (subpath \"/Library/Fonts\")" \
    " (literal \"/\") (literal \"/dev/urandom\") (literal \"/dev/null\"))" \
    "(allow file-map-executable (subpath \"/System\") (subpath \"/usr/lib\"))"

// A photo is decoded by a service of the system, which has a lock of its own, and comes back in memory that both
// share. Without these two the picture is just empty.
#define PHOTO_LOCK \
    LOCK "(allow mach-lookup (global-name \"com.apple.coremedia.videodecoder\"))" \
    "(allow iokit-open (iokit-user-client-class \"IOSurfaceRootUserClient\"))"

// ---------------------------------------------------------------- drawing

// How long to look at the sizes of pages. Finding each takes longer the further down it is.
static const uint64_t LOOKING_MS = 2000;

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
    uint64_t begun = bloodyharness_pdf_now_ms();
    double w = 612, h = 792;
    for (size_t i = 1; i <= all && used + 8 <= cap; i++) {
        // After a while the others are taken to be like the last one. A page that isn't is fitted into that.
        if (bloodyharness_pdf_now_ms() - begun <= LOOKING_MS) {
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
    bool photo = number == PHOTO_SIZE || number == PHOTO_DRAW;
    // The system looks into the app's own bundle to read a photo or a text, and couldn't any more.
    if (number < 0) CFBundleGetInfoDictionary(CFBundleGetMainBundle());
    if (sandbox_init(photo ? PHOTO_LOCK : LOCK, 0, &error)) return PDF_NO_LOCK;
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
    int32_t side = photo ? PHOTO_SIDE : PDF_SIDE;
    bool draws = number > 0 || number == PHOTO_DRAW;
    if (number < PDF_TEXT || (draws && (w < 1 || h < 1 || w > side || h > side))) return PDF_TOO_LARGE;
    size_t room = draws ? (size_t)w * (size_t)h * 4 : number == PDF_TEXT ? PDF_TEXT_ROOM : PDF_PAGES * 8;
    uint8_t *out = calloc(1, room);
    if (!out) return PDF_MEMORY;
    int64_t used;
    switch (number) {
        case 0: used = bloodyharness_system_pdf_sizes(data, len, out, room); break;
        case PHOTO_SIZE: used = bloodyharness_system_photo_size(data, len, out, room); break;
        case PHOTO_DRAW: used = bloodyharness_system_photo_draw(data, len, w, h, out, room); break;
        case PDF_TEXT: used = bloodyharness_system_pdf_text(data, len, out, room); break;
        default: used = bloodyharness_system_pdf_draw(data, len, number, w, h, out, room);
    }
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
    int in[2], from[2];
    if (!bloodyharness_pdf_input(in)) return -PDF_FAILED;
    if (!bloodyharness_pdf_pipe(from)) { close(in[0]); close(in[1]); return -PDF_FAILED; }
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
    close(in[0]);
    close(from[1]);
    if (failed) { close(in[1]); close(from[0]); return -PDF_FAILED; }
    struct pdf_child child = {.id = id, .in = in[1], .from = from[0], .said = -1};
    int64_t got = bloodyharness_pdf_watch(&child, data, len, most_ms, most_mb, job, out, cap);
    if (got < 0) return got;
    if (!WIFEXITED(child.status)) return -PDF_DAMAGED;
    int code = WEXITSTATUS(child.status);
    if (code) return code < PDF_LAST ? -code : -PDF_FAILED;
    return got;
}
