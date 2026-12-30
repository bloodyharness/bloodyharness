// The desktop portal over D-Bus says whether the desktop is dark, and tells about changes.
// Fontconfig knows the fonts. Both libraries keep these calls and numbers stable; they are declared
// here because their headers are often missing where the app is built.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "system.h"

// ------------------------------------------------------------------ dark

typedef struct DBusConnection DBusConnection;
typedef struct DBusMessage DBusMessage;
// Larger than the real one, which is 72 bytes on 64-bit computers.
typedef struct { _Alignas(16) unsigned char room[256]; } DBusMessageIter;

enum { SESSION_BUS = 0, TYPE_STRING = 's', TYPE_VARIANT = 'v', TYPE_UINT32 = 'u', METHOD_RETURN = 2 };

static const char PORTAL[] = "org.freedesktop.portal.Desktop";
static const char PORTAL_PATH[] = "/org/freedesktop/portal/desktop";
static const char SETTINGS[] = "org.freedesktop.portal.Settings";
static const char NAMESPACE[] = "org.freedesktop.appearance";
static const char KEY[] = "color-scheme";

static struct {
    bool tried;
    DBusConnection *link;
    uint32_t asked;
    int32_t dark;
    DBusConnection *(*bus_get_private)(int, void *);
    void (*set_exit_on_disconnect)(DBusConnection *, uint32_t);
    void (*add_match)(DBusConnection *, const char *, void *);
    DBusMessage *(*new_call)(const char *, const char *, const char *, const char *);
    void (*iter_init_append)(DBusMessage *, DBusMessageIter *);
    uint32_t (*iter_append)(DBusMessageIter *, int, const void *);
    uint32_t (*send)(DBusConnection *, DBusMessage *, uint32_t *);
    uint32_t (*read_write)(DBusConnection *, int);
    DBusMessage *(*pop)(DBusConnection *);
    void (*message_unref)(DBusMessage *);
    void (*close)(DBusConnection *);
    void (*connection_unref)(DBusConnection *);
    int (*message_type)(DBusMessage *);
    uint32_t (*reply_serial)(DBusMessage *);
    uint32_t (*is_signal)(DBusMessage *, const char *, const char *);
    uint32_t (*iter_init)(DBusMessage *, DBusMessageIter *);
    int (*iter_type)(DBusMessageIter *);
    void (*iter_recurse)(DBusMessageIter *, DBusMessageIter *);
    void (*iter_get)(DBusMessageIter *, void *);
    uint32_t (*iter_next)(DBusMessageIter *);
} bus = { .dark = -1 };

#define FIND(lib, to, name) ((*(void **)&(to) = dlsym((lib), (name))) != NULL)

static bool find_dbus(void) {
    void *lib = dlopen("libdbus-1.so.3", RTLD_NOW | RTLD_LOCAL);
    if (!lib) return false;
    return FIND(lib, bus.bus_get_private, "dbus_bus_get_private")
        && FIND(lib, bus.set_exit_on_disconnect, "dbus_connection_set_exit_on_disconnect")
        && FIND(lib, bus.add_match, "dbus_bus_add_match")
        && FIND(lib, bus.new_call, "dbus_message_new_method_call")
        && FIND(lib, bus.iter_init_append, "dbus_message_iter_init_append")
        && FIND(lib, bus.iter_append, "dbus_message_iter_append_basic")
        && FIND(lib, bus.send, "dbus_connection_send")
        && FIND(lib, bus.read_write, "dbus_connection_read_write")
        && FIND(lib, bus.pop, "dbus_connection_pop_message")
        && FIND(lib, bus.message_unref, "dbus_message_unref")
        && FIND(lib, bus.close, "dbus_connection_close")
        && FIND(lib, bus.connection_unref, "dbus_connection_unref")
        && FIND(lib, bus.message_type, "dbus_message_get_type")
        && FIND(lib, bus.reply_serial, "dbus_message_get_reply_serial")
        && FIND(lib, bus.is_signal, "dbus_message_is_signal")
        && FIND(lib, bus.iter_init, "dbus_message_iter_init")
        && FIND(lib, bus.iter_type, "dbus_message_iter_get_arg_type")
        && FIND(lib, bus.iter_recurse, "dbus_message_iter_recurse")
        && FIND(lib, bus.iter_get, "dbus_message_iter_get_basic")
        && FIND(lib, bus.iter_next, "dbus_message_iter_next");
}

// Asks for the setting once, and to be told about changes. The answers come in read_news.
static void open_bus(void) {
    // Without an address libdbus may start a bus of its own, which nobody asked for.
    const char *address = getenv("DBUS_SESSION_BUS_ADDRESS");
    if (!address || !*address || !find_dbus()) return;
    bus.link = bus.bus_get_private(SESSION_BUS, NULL);
    if (!bus.link) return;
    bus.set_exit_on_disconnect(bus.link, 0);
    // Without room for an error it doesn't wait for the answer.
    bus.add_match(bus.link, "type='signal',interface='org.freedesktop.portal.Settings',member='SettingChanged',arg0='org.freedesktop.appearance'", NULL);
    // `Read` is older than `ReadOne`, and every portal still has it.
    DBusMessage *call = bus.new_call(PORTAL, PORTAL_PATH, SETTINGS, "Read");
    if (!call) return;
    const char *space = NAMESPACE, *key = KEY;
    DBusMessageIter args;
    bus.iter_init_append(call, &args);
    if (bus.iter_append(&args, TYPE_STRING, &space) && bus.iter_append(&args, TYPE_STRING, &key)) bus.send(bus.link, call, &bus.asked);
    bus.message_unref(call);
}

// The number in a value, which may be wrapped more than once.
static void take_value(DBusMessageIter *at) {
    DBusMessageIter here = *at;
    for (int depth = 0; depth < 4 && bus.iter_type(&here) == TYPE_VARIANT; depth++) {
        DBusMessageIter inner;
        bus.iter_recurse(&here, &inner);
        here = inner;
    }
    if (bus.iter_type(&here) != TYPE_UINT32) return;
    uint32_t scheme = 0;
    bus.iter_get(&here, &scheme);
    // 1 is dark, 2 is light, and 0 is no wish, which desktops show as light.
    bus.dark = scheme == 1 ? 1 : 0;
}

static bool next_is(DBusMessageIter *at, const char *want) {
    if (bus.iter_type(at) != TYPE_STRING) return false;
    const char *got = NULL;
    bus.iter_get(at, &got);
    return got && strcmp(got, want) == 0 && bus.iter_next(at);
}

static void read_news(void) {
    bool open = bus.read_write(bus.link, 0) != 0;
    for (DBusMessage *m; (m = bus.pop(bus.link)) != NULL; bus.message_unref(m)) {
        DBusMessageIter at;
        if (!bus.iter_init(m, &at)) continue;
        if (bus.is_signal(m, SETTINGS, "SettingChanged")) {
            if (next_is(&at, NAMESPACE) && next_is(&at, KEY)) take_value(&at);
        } else if (bus.asked && bus.message_type(m) == METHOD_RETURN && bus.reply_serial(m) == bus.asked) {
            take_value(&at);
        }
    }
    if (open) return;
    bus.close(bus.link);
    bus.connection_unref(bus.link);
    bus.link = NULL;
}

int32_t bloodyharness_system_dark(void) {
    if (!bus.tried) { bus.tried = true; open_bus(); }
    if (bus.link) read_news();
    return bus.dark;
}

// ----------------------------------------------------------------- fonts

typedef struct FcPattern FcPattern;
typedef struct FcObjectSet FcObjectSet;
typedef struct FcCharSet FcCharSet;
typedef struct { int count; int room; FcPattern **fonts; } FcFontSet;

enum { FC_MATCH = 0, FC_MATCH_PATTERN = 0, FC_ITALIC = 100, FC_OBLIQUE = 110, FC_REGULAR = 80, FC_DEMIBOLD = 180, FC_BOLD = 200, FC_DUAL = 90 };

static struct {
    bool tried, found;
    int (*init)(void);
    FcPattern *(*pattern_create)(void);
    void (*pattern_destroy)(FcPattern *);
    int (*add_string)(FcPattern *, const char *, const unsigned char *);
    int (*add_integer)(FcPattern *, const char *, int);
    int (*get_string)(const FcPattern *, const char *, int, unsigned char **);
    int (*get_integer)(const FcPattern *, const char *, int, int *);
    FcObjectSet *(*objects)(const char *, ...);
    void (*objects_destroy)(FcObjectSet *);
    FcFontSet *(*list)(void *, FcPattern *, FcObjectSet *);
    void (*set_destroy)(FcFontSet *);
    int (*substitute)(void *, FcPattern *, int);
    void (*defaults)(FcPattern *);
    FcPattern *(*match)(void *, FcPattern *, int *);
    FcFontSet *(*sort)(void *, FcPattern *, int, FcCharSet **, int *);
    int (*get_charset)(const FcPattern *, const char *, int, FcCharSet **);
    int (*get_bool)(const FcPattern *, const char *, int, int *);
    int (*has_char)(const FcCharSet *, uint32_t);
} fc;

static bool has_fontconfig(void) {
    if (fc.tried) return fc.found;
    fc.tried = true;
    void *lib = dlopen("libfontconfig.so.1", RTLD_NOW | RTLD_LOCAL);
    fc.found = lib
        && FIND(lib, fc.init, "FcInit")
        && FIND(lib, fc.pattern_create, "FcPatternCreate")
        && FIND(lib, fc.pattern_destroy, "FcPatternDestroy")
        && FIND(lib, fc.add_string, "FcPatternAddString")
        && FIND(lib, fc.add_integer, "FcPatternAddInteger")
        && FIND(lib, fc.get_string, "FcPatternGetString")
        && FIND(lib, fc.get_integer, "FcPatternGetInteger")
        && FIND(lib, fc.objects, "FcObjectSetBuild")
        && FIND(lib, fc.objects_destroy, "FcObjectSetDestroy")
        && FIND(lib, fc.list, "FcFontList")
        && FIND(lib, fc.set_destroy, "FcFontSetDestroy")
        && FIND(lib, fc.substitute, "FcConfigSubstitute")
        && FIND(lib, fc.defaults, "FcDefaultSubstitute")
        && FIND(lib, fc.match, "FcFontMatch")
        && FIND(lib, fc.sort, "FcFontSort")
        && FIND(lib, fc.get_charset, "FcPatternGetCharSet")
        && FIND(lib, fc.get_bool, "FcPatternGetBool")
        && FIND(lib, fc.has_char, "FcCharSetHasChar")
        && fc.init();
    return fc.found;
}

size_t bloodyharness_system_fonts(uint8_t *out, size_t cap) {
    if (!has_fontconfig()) return 0;
    FcPattern *any = fc.pattern_create();
    FcObjectSet *want = fc.objects("family", "spacing", (char *)NULL);
    FcFontSet *all = any && want ? fc.list(NULL, any, want) : NULL;
    size_t used = 0;
    for (int pass = 0; all && pass < 2; pass++) {
        if (pass == 1 && used > cap) break;
        size_t at = 0;
        for (int i = 0; i < all->count; i++) {
            unsigned char *name = NULL;
            // The first name is the one in the font's main language.
            if (fc.get_string(all->fonts[i], "family", 0, &name) != FC_MATCH || !name || !*name || strchr((char *)name, '\n')) continue;
            int spacing = 0;
            if (fc.get_integer(all->fonts[i], "spacing", 0, &spacing) != FC_MATCH) spacing = 0;
            size_t len = strlen((char *)name);
            if (pass == 1) {
                out[at] = spacing >= FC_DUAL ? '1' : '0';
                memcpy(out + at + 1, name, len);
                out[at + 1 + len] = '\n';
            }
            at += len + 2;
        }
        used = at;
    }
    if (all) fc.set_destroy(all);
    if (want) fc.objects_destroy(want);
    if (any) fc.pattern_destroy(any);
    return used;
}

size_t bloodyharness_system_italic(const uint8_t *family, size_t family_len, int32_t bold, uint8_t *out, size_t cap) {
    char name[512];
    if (family_len == 0 || family_len >= sizeof(name) || !has_fontconfig()) return 0;
    memcpy(name, family, family_len);
    name[family_len] = 0;
    FcPattern *want = fc.pattern_create();
    if (!want) return 0;
    fc.add_string(want, "family", (const unsigned char *)name);
    fc.add_integer(want, "slant", FC_ITALIC);
    fc.add_integer(want, "weight", bold ? FC_BOLD : FC_REGULAR);
    fc.substitute(NULL, want, FC_MATCH_PATTERN);
    fc.defaults(want);
    int result = 0;
    FcPattern *got = fc.match(NULL, want, &result);
    size_t len = 0;
    if (got) {
        // Fontconfig always answers something. It has to be this family, and italic.
        bool same = false;
        unsigned char *text = NULL;
        for (int i = 0; !same && fc.get_string(got, "family", i, &text) == FC_MATCH; i++) same = text && strcasecmp((char *)text, name) == 0;
        int slant = 0, weight = 0;
        if (same && fc.get_integer(got, "slant", 0, &slant) == FC_MATCH && slant >= FC_ITALIC
            && (!bold || (fc.get_integer(got, "weight", 0, &weight) == FC_MATCH && weight >= FC_DEMIBOLD))
            && fc.get_string(got, "postscriptname", 0, &text) == FC_MATCH && text) {
            size_t have = strlen((char *)text);
            if (have <= cap) { memcpy(out, text, have); len = have; }
        }
        fc.pattern_destroy(got);
    }
    fc.pattern_destroy(want);
    return len;
}

// Every character of 'letters', in outlines: coloured pictures can't be drawn.
static bool has_letters(const FcPattern *font, const uint8_t *letters, size_t len) {
    int is = 0;
    FcCharSet *has = NULL;
    if (fc.get_bool(font, "outline", 0, &is) != FC_MATCH || !is) return false;
    if (fc.get_bool(font, "color", 0, &is) == FC_MATCH && is) return false;
    // A font of many weights is listed once more for each of them.
    if (fc.get_bool(font, "variable", 0, &is) == FC_MATCH && is) return false;
    if (fc.get_charset(font, "charset", 0, &has) != FC_MATCH || !has) return false;
    for (size_t i = 0; i < len;) {
        uint32_t c = letters[i];
        size_t more = c < 0x80 ? 0 : c < 0xE0 ? 1 : c < 0xF0 ? 2 : 3;
        c = more == 0 ? c : c & (0x3Fu >> more);
        if (i + more >= len) return false;
        for (size_t k = 1; k <= more; k++) c = c << 6 | (letters[i + k] & 0x3Fu);
        if (!fc.has_char(has, c)) return false;
        i += more + 1;
    }
    return true;
}

// A file, when that is enough to find the font.
static size_t put_font(const FcPattern *font, uint8_t *out, size_t cap) {
    int index = 0;
    unsigned char *text = NULL;
    if (fc.get_integer(font, "index", 0, &index) != FC_MATCH) index = 0;
    if (fc.get_string(font, index == 0 ? "file" : "postscriptname", 0, &text) != FC_MATCH || !text) return 0;
    size_t len = strlen((char *)text);
    if (len > cap) return 0;
    memcpy(out, text, len);
    return len;
}

size_t bloodyharness_system_letters(const uint8_t *family, size_t family_len, const uint8_t *letters, size_t letters_len, const uint8_t *lang, size_t lang_len,
                                    int32_t bold, int32_t only, uint8_t *out, size_t cap) {
    // All fonts, the most suitable first. Asked for many scripts in a row.
    static FcFontSet *all = NULL;
    static char all_for[600];
    char name[512], locale[16], now[600];
    if (letters_len == 0) {
        if (all) fc.set_destroy(all);
        all = NULL;
        return 0;
    }
    if (family_len >= sizeof(name) || lang_len >= sizeof(locale) || !has_fontconfig()) return 0;
    memcpy(name, family, family_len);
    name[family_len] = 0;
    memcpy(locale, lang, lang_len);
    locale[lang_len] = 0;
    const char *own = only ? "monospace" : "sans-serif";
    snprintf(now, sizeof(now), "%s\n%s\n%s\n%d", name, own, locale, bold != 0);
    if (!all || strcmp(now, all_for) != 0) {
        if (all) fc.set_destroy(all);
        all = NULL;
        FcPattern *want = fc.pattern_create();
        if (!want) return 0;
        if (family_len > 0) fc.add_string(want, "family", (const unsigned char *)name);
        fc.add_string(want, "family", (const unsigned char *)own);
        if (lang_len > 0) fc.add_string(want, "lang", (const unsigned char *)locale);
        fc.add_integer(want, "weight", bold ? FC_BOLD : FC_REGULAR);
        fc.substitute(NULL, want, FC_MATCH_PATTERN);
        fc.defaults(want);
        int result = 0;
        all = fc.sort(NULL, want, 0, NULL, &result);
        fc.pattern_destroy(want);
        snprintf(all_for, sizeof(all_for), "%s", now);
    }
    if (!all || all->count == 0) return 0;
    if (has_letters(all->fonts[0], letters, letters_len)) return put_font(all->fonts[0], out, cap);
    if (only) return 0;
    // Noto has a font for each script, in one style. Others with many scripts often have rough letters for some.
    const FcPattern *best = NULL;
    for (int i = 0; i < all->count; i++) {
        const FcPattern *font = all->fonts[i];
        unsigned char *text = NULL;
        int slant = 0;
        if (fc.get_string(font, "family", 0, &text) != FC_MATCH || !text) continue;
        bool noto = strncmp((char *)text, "Noto Sans", 9) == 0;
        if (best && !noto) continue;
        if (fc.get_integer(font, "slant", 0, &slant) == FC_MATCH && slant != 0) continue;
        if (!has_letters(font, letters, letters_len)) continue;
        best = font;
        if (noto) break;
    }
    return best ? put_font(best, out, cap) : 0;
}

// Only a system's own folders, so that nobody can put another program in the way.
static const char TOOL_FOLDERS[] = "/usr/bin:/bin:/usr/local/bin:/run/current-system/sw/bin";

int64_t bloodyharness_system_pdf_run(const uint8_t *program, size_t program_len, const uint8_t *data, size_t len, int32_t number, int32_t w, int32_t h,
                                     uint32_t most_ms, uint32_t most_mb, uint32_t job, uint8_t *out, size_t cap) {
    (void)program;
    (void)program_len;
    return bloodyharness_system_pdf_tools((const uint8_t *)TOOL_FOLDERS, sizeof TOOL_FOLDERS - 1, data, len, number, w, h, most_ms, most_mb, job, out, cap);
}

// Nothing here reads a PDF in our own process or with our own code.
int64_t bloodyharness_system_pdf_sizes(const uint8_t *data, size_t len, uint8_t *out, size_t cap) { (void)data; (void)len; (void)out; (void)cap; return -PDF_NOBODY; }
int64_t bloodyharness_system_pdf_draw(const uint8_t *data, size_t len, int32_t number, int32_t w, int32_t h, uint8_t *out, size_t cap) {
    (void)data; (void)len; (void)number; (void)w; (void)h; (void)out; (void)cap;
    return -PDF_NOBODY;
}
int32_t bloodyharness_system_pdf_helper(int32_t number, int32_t w, int32_t h) { (void)number; (void)w; (void)h; return PDF_NOBODY; }

// ------------------------------------------------------------------ the keychain

// `client` asks the program `secret-tool` instead.
int64_t bloodyharness_system_key_find(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len, int32_t asks, uint8_t *out, size_t cap) {
    (void)service, (void)service_len, (void)account, (void)account_len, (void)asks, (void)out, (void)cap;
    return BLOODYHARNESS_KEY_NONE;
}
int32_t bloodyharness_system_key_keep(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len, const uint8_t *label, size_t label_len, const uint8_t *secret, size_t secret_len) {
    (void)service, (void)service_len, (void)account, (void)account_len, (void)label, (void)label_len, (void)secret, (void)secret_len;
    return 0;
}
int32_t bloodyharness_system_key_forget(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len) {
    (void)service, (void)service_len, (void)account, (void)account_len;
    return 0;
}
