// What system.blood calls. Only from the thread that runs the window.
#ifndef BLOODYHARNESS_SYSTEM_H
#define BLOODYHARNESS_SYSTEM_H

#include <stddef.h>
#include <stdint.h>

// 1 when the desktop is set to dark, 0 when not, -1 when it doesn't say. Cheap, and never waits
// after the first call.
int32_t bloodyharness_system_dark(void);

// Writes a line per font family into 'out': '1' for fixed width or '0', then its name in UTF-8.
// Returns how many bytes all lines take, and writes nothing if 'cap' is less.
size_t bloodyharness_system_fonts(uint8_t *out, size_t cap);

// Writes the PostScript name of the family's italic, or bold italic, into 'out'.
// Returns its length, or 0 when the family has none.
size_t bloodyharness_system_italic(const uint8_t *family, size_t family_len, int32_t bold, uint8_t *out, size_t cap);

// Finds an installed font that has every character of 'letters', for text in 'family', which may be empty for the
// system's own: that family itself if it can, else the most suitable. With 'only', nothing but the family counts, or
// the system's font for code. 'lang' is a language that the font should be made for, and may be empty. Writes the
// font's file or its PostScript name into 'out', and returns its length, or 0 when there is none. Remembers what it
// read about all fonts until it is called without 'letters'. A Mac needs no such font, so there it finds none.
size_t bloodyharness_system_letters(const uint8_t *family, size_t family_len, const uint8_t *letters, size_t letters_len, const uint8_t *lang, size_t lang_len,
                                    int32_t bold, int32_t only, uint8_t *out, size_t cap);

// How many seconds the local time is ahead of UTC at a moment, in seconds since 1970. Follows a change
// of the time zone while the program runs.
int32_t bloodyharness_system_utc_offset(int64_t at);

// Empties WAYLAND_DISPLAY in this program's environment, or puts back what was there.
void bloodyharness_system_hide_wayland(int32_t hide);

// The system's keychain. 'service' and 'account' name an entry. These may wait for the user, so never call them from
// the thread that runs the window, nor two at once.

enum { BLOODYHARNESS_KEY_NONE = -1, BLOODYHARNESS_KEY_CLOSED = -2 };

// Writes the secret into 'out' and returns its length, or one of the numbers above. Only with 'asks' may the system
// ask the user.
int64_t bloodyharness_system_key_find(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len, int32_t asks, uint8_t *out, size_t cap);

// 1 if it was kept, also in place of another one.
int32_t bloodyharness_system_key_keep(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len, const uint8_t *label, size_t label_len, const uint8_t *secret, size_t secret_len);

// 1 if there is none any more.
int32_t bloodyharness_system_key_forget(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len);

// Why a page of a PDF couldn't be drawn. The functions below return these as negative numbers, and the helper
// as its status. The same numbers are in pdf.blood.
enum {
    PDF_DAMAGED = 1,
    // It needs a password.
    PDF_LOCKED = 2,
    // The helper couldn't lock itself in, and so drew nothing.
    PDF_NO_LOCK = 3,
    PDF_TOO_LARGE = 4,
    PDF_MEMORY = 5,
    PDF_TIME = 6,
    PDF_STOPPED = 7,
    PDF_FAILED = 8,
    // This system has nothing that draws one.
    PDF_NOBODY = 9,
    // The helper's own statuses are below this.
    PDF_LAST = 10,
    // On Linux: `pdftoppm`, `bwrap` or both aren't installed.
    PDF_NO_DRAWER = 10,
    PDF_NO_BWRAP = 11,
    PDF_NEITHER = 12,
    // The most pages that are looked at, and the longest side of one, in points of colour.
    PDF_PAGES = 10000,
    PDF_SIDE = 4096,
    // The longest side of a photo.
    PHOTO_SIDE = 8000,
    // In place of the number of a page: the size of a photo, the photo itself, and the text of a PDF.
    PHOTO_SIZE = -1,
    PHOTO_DRAW = -2,
    PDF_TEXT = -3,
    // The longest text of a PDF, in bytes.
    PDF_TEXT_ROOM = 4194304,
};

// These may be called from any thread. The first two work in this process, so only for a PDF that is
// known to be harmless, as in tests.

// Writes width and height of each page, as two 32-bit numbers. Returns how many bytes.
int64_t bloodyharness_system_pdf_sizes(const uint8_t *data, size_t len, uint8_t *out, size_t cap);

// Draws page `number`, counted from 1, as `w` by `h` points of 4 bytes: red, green, blue and 255.
int64_t bloodyharness_system_pdf_draw(const uint8_t *data, size_t len, int32_t number, int32_t w, int32_t h, uint8_t *out, size_t cap);

#ifdef __APPLE__
// The same for a photo that only macOS can read, such as HEIC: its size the way it is looked at, and its points.
int64_t bloodyharness_system_photo_size(const uint8_t *data, size_t len, uint8_t *out, size_t cap);
int64_t bloodyharness_system_photo_draw(const uint8_t *data, size_t len, int32_t w, int32_t h, uint8_t *out, size_t cap);

// The text of each page in UTF-8, with a form feed after each.
int64_t bloodyharness_system_pdf_text(const uint8_t *data, size_t len, uint8_t *out, size_t cap);
#endif

// Does one of these, for page 0 the sizes, in a new process of `program` that calls the helper below. It is ended
// when it takes more time or memory than given, or when `job` is cancelled.
int64_t bloodyharness_system_pdf_run(const uint8_t *program, size_t program_len, const uint8_t *data, size_t len, int32_t number, int32_t w, int32_t h,
                                     uint32_t most_ms, uint32_t most_mb, uint32_t job, uint8_t *out, size_t cap);

// The same for Linux, but no photos: there `pdfinfo`, `pdftoppm` and `pdftotext` do it, locked in by `bwrap`. They are looked for only in
// `folders`, which have a colon between them, and aren't started without `bwrap`.
int64_t bloodyharness_system_pdf_tools(const uint8_t *folders, size_t folders_len, const uint8_t *data, size_t len, int32_t number, int32_t w, int32_t h,
                                       uint32_t most_ms, uint32_t most_mb, uint32_t job, uint8_t *out, size_t cap);
void bloodyharness_system_pdf_cancel(uint32_t job);

// All that the helper's process does. Returns its status.
int32_t bloodyharness_system_pdf_helper(int32_t number, int32_t w, int32_t h);

#endif
