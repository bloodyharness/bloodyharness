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

// How many seconds the local time is ahead of UTC at a moment, in seconds since 1970. Follows a change
// of the time zone while the program runs.
int32_t bloodyharness_system_utc_offset(int64_t at);

#endif
