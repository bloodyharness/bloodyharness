// Draws pages of a PDF with the programs of poppler, each start locked in by bubblewrap. For Linux. It also
// compiles on macOS, where the tests run it with programs that stand in for them.
#ifdef __linux__
#define _GNU_SOURCE
#include <sys/syscall.h>
#endif
#include <errno.h>
#include <fcntl.h>
#include <math.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>
#include "pdf.h"

enum { MOST_ARGS = 64, PATH_ROOM = 1024 };

static bool find_tool(const uint8_t *folders, size_t len, const char *name, char *out) {
    for (size_t from = 0; from < len;) {
        size_t to = from;
        while (to < len && folders[to] != ':') to++;
        int n = snprintf(out, PATH_ROOM, "%.*s/%s", (int)(to - from), (const char *)folders + from, name);
        // Where it really is: a link to it may be in a folder that it doesn't see itself.
        char *real = to > from && n < PATH_ROOM && access(out, X_OK) == 0 ? realpath(out, NULL) : NULL;
        bool fits = real && strlen(real) < PATH_ROOM;
        if (fits) strcpy(out, real);
        free(real);
        if (fits) return true;
        from = to + 1;
    }
    return false;
}

// The part of the file system that the programs see: the system's programs, libraries and fonts, for reading.
// Nothing of /home, /root, /etc or /run. Which of these there are depends on the distribution.
static const char *const SEEN[] = {"/usr", "/bin", "/lib", "/lib64", "/nix/store", "/etc/fonts", "/etc/ld.so.cache", "/etc/alternatives", "/var/cache/fontconfig"};

static int64_t start(char *const args[], struct pdf_child *c, uint32_t most_ms, uint32_t most_mb) {
    int in[2], from[2], said[2];
    if (!bloodyharness_pdf_input(in)) return -PDF_FAILED;
    if (!bloodyharness_pdf_pipe(from)) { close(in[0]); close(in[1]); return -PDF_FAILED; }
    if (!bloodyharness_pdf_pipe(said)) { close(in[0]); close(in[1]); close(from[0]); close(from[1]); return -PDF_FAILED; }
    char *variables[] = {"PATH=/usr/bin:/bin", "LC_ALL=C", "HOME=/tmp", NULL};
    // Everything the new process needs is ready by now, because until `execve` it may do almost nothing.
    struct rlimit none = {0, 0}, cpu = {most_ms / 1000 + 1, most_ms / 1000 + 2};
#ifdef __linux__
    // The libraries take room too, though hardly any memory.
    rlim_t bytes = ((rlim_t)most_mb + 300) * 1000000;
    struct rlimit memory = {bytes, bytes};
#else
    (void)most_mb;
#endif
    pid_t id = fork();
    if (id == 0) {
        signal(SIGPIPE, SIG_DFL);
        sigset_t nothing;
        sigemptyset(&nothing);
        sigprocmask(SIG_SETMASK, &nothing, NULL);
        // These are 3 or higher, since the app has its first three open. `dup2` makes copies that stay open.
        if (dup2(in[0], 0) < 0 || dup2(from[1], 1) < 0 || dup2(said[1], 2) < 0) _exit(127);
#ifdef __linux__
        // None of the app's other files, even if one of them was opened without thinking of this.
        bool closed = false;
#ifdef SYS_close_range
        closed = syscall(SYS_close_range, 3U, ~0U, 0U) == 0;
#endif
        if (!closed) for (int f = 3; f < 65536; f++) close(f);
        if (setrlimit(RLIMIT_AS, &memory)) _exit(127);
#endif
        setrlimit(RLIMIT_CORE, &none);
        setrlimit(RLIMIT_CPU, &cpu);
        execve(args[0], args, variables);
        _exit(127);
    }
    close(in[0]);
    close(from[1]);
    close(said[1]);
    if (id < 0) { close(in[1]); close(from[0]); close(said[0]); return -PDF_FAILED; }
    *c = (struct pdf_child){.id = id, .in = in[1], .from = from[0], .said = said[0]};
    return 0;
}

// What went wrong, by the status and the words of a program that didn't end well.
static int64_t problem_of(const struct pdf_child *c) {
    if (strstr(c->words, "bwrap: ")) return -PDF_NO_LOCK;
    if (strstr(c->words, "ncorrect password")) return -PDF_LOCKED;
    if (strstr(c->words, "emory") || strstr(c->words, "bad_alloc")) return -PDF_MEMORY;
    // `bwrap` gives the signal that ended the program as a status.
    int by = WIFSIGNALED(c->status) ? WTERMSIG(c->status) : WEXITSTATUS(c->status) - 128;
    if (by == SIGXCPU) return -PDF_TIME;
    if (WIFEXITED(c->status) && WEXITSTATUS(c->status) == 127) return -PDF_FAILED;
    return -PDF_DAMAGED;
}

static void put(uint8_t *out, double n) {
    uint32_t x = !(n >= 1) ? 1 : n > 1e9 ? 1000000000 : (uint32_t)n;
    memcpy(out, &x, 4);
}

// Reads what `pdfinfo` prints for each page:
//     Page    1 size:  612 x 792 pts (letter)
//     Page    1 rot:   90
// Titles in a PDF can look like that too. At worst some sizes are wrong then.
static int64_t read_sizes(char *text, uint8_t *out, size_t cap) {
    size_t used = 0;
    int next = 1;
    char *line = text;
    while (line && used + 8 <= cap) {
        // One line at a time, since `sscanf` looks for the end of its text each time.
        char *end = strchr(line, '\n');
        if (end) *end = 0;
        int page = 0, turned = 0;
        double w = 0, h = 0;
        if (sscanf(line, "Page %d size: %lf x %lf", &page, &w, &h) == 3 && page == next) {
            put(out + used, w);
            put(out + used + 4, h);
            used += 8;
            next++;
        } else if (used && sscanf(line, "Page %d rot: %d", &page, &turned) == 2 && page == next - 1 && turned % 180 != 0) {
            uint8_t was[4];
            memcpy(was, out + used - 8, 4);
            memcpy(out + used - 8, out + used - 4, 4);
            memcpy(out + used - 4, was, 4);
        }
        line = end ? end + 1 : NULL;
    }
    return used ? (int64_t)used : -PDF_DAMAGED;
}

// A picture as `pdftoppm` writes it, into the middle of `w` by `h`. Rounding can make it a point larger or smaller.
static int64_t read_picture(const uint8_t *from, size_t len, int32_t w, int32_t h, uint8_t *out) {
    int pw = 0, ph = 0, most = 0;
    size_t at = 0;
    if (len < 12 || from[0] != 'P' || from[1] != '6') return -PDF_FAILED;
    at = 2;
    int *const wanted[] = {&pw, &ph, &most};
    for (int i = 0; i < 3; i++) {
        while (at < len && (from[at] == ' ' || from[at] == '\n')) at++;
        while (at < len && from[at] >= '0' && from[at] <= '9' && *wanted[i] < 100000) *wanted[i] = *wanted[i] * 10 + (from[at++] - '0');
    }
    at++;
    if (pw < 1 || ph < 1 || pw > PDF_SIDE + 1 || ph > PDF_SIDE + 1 || most != 255 || at > len || len - at < (size_t)pw * (size_t)ph * 3) return -PDF_FAILED;
    int left = (w - pw) / 2, top = (h - ph) / 2;
    memset(out, 255, (size_t)w * (size_t)h * 4);
    for (int y = 0; y < ph; y++) {
        if (y + top < 0 || y + top >= h) continue;
        for (int x = 0; x < pw; x++) {
            if (x + left < 0 || x + left >= w) continue;
            memcpy(out + ((size_t)(y + top) * (size_t)w + (size_t)(x + left)) * 4, from + at + ((size_t)y * (size_t)pw + (size_t)x) * 3, 3);
        }
    }
    return (int64_t)w * h * 4;
}

int64_t bloodyharness_system_pdf_tools(const uint8_t *folders, size_t folders_len, const uint8_t *data, size_t len, int32_t number, int32_t w, int32_t h,
                                       uint32_t most_ms, uint32_t most_mb, uint32_t job, uint8_t *out, size_t cap) {
    if (number == PHOTO_SIZE || number == PHOTO_DRAW) return -PDF_NOBODY;
    if (number < PDF_TEXT || (number > 0 && (w < 1 || h < 1 || w > PDF_SIDE || h > PDF_SIDE || cap < (size_t)w * (size_t)h * 4))) return -PDF_TOO_LARGE;
    char lock[PATH_ROOM], tool[PATH_ROOM], page[16], side[16], last[16];
    bool has_lock = find_tool(folders, folders_len, "bwrap", lock);
    bool has_tool = find_tool(folders, folders_len, number > 0 ? "pdftoppm" : number == 0 ? "pdfinfo" : "pdftotext", tool);
    // Never one without the other.
    if (!has_lock || !has_tool) return has_tool ? -PDF_NO_BWRAP : has_lock ? -PDF_NO_DRAWER : -PDF_NEITHER;
    snprintf(page, sizeof page, "%d", number);
    snprintf(side, sizeof side, "%d", w > h ? w : h);
    snprintf(last, sizeof last, "%d", PDF_PAGES);
    char *args[MOST_ARGS];
    int n = 0;
#define ADD(x) args[n++] = (char *)(x)
    ADD(lock);
    // No network, no other processes to see, and gone when the app is.
    ADD("--unshare-all"); ADD("--die-with-parent"); ADD("--new-session");
    for (size_t i = 0; i < sizeof SEEN / sizeof SEEN[0]; i++) { ADD("--ro-bind-try"); ADD(SEEN[i]); ADD(SEEN[i]); }
    ADD("--dev"); ADD("/dev"); ADD("--tmpfs"); ADD("/tmp"); ADD("--chdir"); ADD("/tmp"); ADD("--");
    ADD(tool);
    // The longer side decides the size. Asking for both would mix them up on a page that is turned.
    if (number > 0) { ADD("-f"); ADD(page); ADD("-l"); ADD(page); ADD("-cropbox"); ADD("-scale-to"); ADD(side); ADD("-"); }
    // From its input to its output. It ends each page with a form feed.
    else if (number < 0) { ADD("-l"); ADD(last); ADD("-enc"); ADD("UTF-8"); ADD("-"); ADD("-"); }
    else { ADD("-f"); ADD("1"); ADD("-l"); ADD(last); ADD("-"); }
    args[n] = NULL;
#undef ADD
    size_t most_side = (size_t)(w > h ? w : h) + 1;
    size_t room = number > 0 ? most_side * most_side * 3 + 64 : number < 0 ? cap : (size_t)PDF_PAGES * 100 + 1000000;
    uint8_t *raw = malloc(room + 1);
    if (!raw) return -PDF_MEMORY;
    struct pdf_child child;
    int64_t got = start(args, &child, most_ms, most_mb);
    if (got == 0) got = bloodyharness_pdf_watch(&child, data, len, most_ms, most_mb, job, raw, room);
    if (got >= 0) {
        raw[got] = 0;
        if (!WIFEXITED(child.status) || WEXITSTATUS(child.status) != 0) got = problem_of(&child);
        else if (number > 0) got = read_picture(raw, (size_t)got, w, h, out);
        else if (number < 0) memcpy(out, raw, (size_t)got);
        else got = read_sizes((char *)raw, out, cap);
    }
    free(raw);
    return got;
}
