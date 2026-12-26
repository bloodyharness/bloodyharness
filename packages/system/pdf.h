// Shared by the files that draw a PDF. Not called from Blood.
#ifndef BLOODYHARNESS_PDF_H
#define BLOODYHARNESS_PDF_H

#include <stdbool.h>
#include <sys/types.h>
#include "system.h"

// A process that gets a PDF through its input and answers through its output. `said` is what it prints as
// errors, or -1. Whoever watches it closes all three.
struct pdf_child {
    pid_t id;
    int in, from, said;
    // The beginning of its errors, and how the process ended.
    char words[512];
    int status;
};

// Gives it `data` and takes what it answers, until it has ended. Ends it when it takes more time or memory
// than it may, answers more than `cap` bytes, or `job` is cancelled. Returns the bytes, or a problem below 0.
// Then it is gone in any case.
int64_t bloodyharness_pdf_watch(struct pdf_child *c, const uint8_t *data, size_t len, uint32_t most_ms, uint32_t most_mb, uint32_t job, uint8_t *out, size_t cap);

// Both ends of its input, the reading one first. Writing to it after it has ended is only an error.
bool bloodyharness_pdf_input(int ends[2]);
bool bloodyharness_pdf_pipe(int ends[2]);

uint64_t bloodyharness_pdf_now_ms(void);

#endif
