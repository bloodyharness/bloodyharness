#import <AppKit/AppKit.h>
#import <CoreText/CoreText.h>
#import <Security/Security.h>
#include "system.h"

int32_t bloodyharness_system_dark(void) {
    if (!NSApp) return -1;
    @autoreleasepool {
        // The app's own, not a window's: `ui` sets that one to the theme it draws. AppKit keeps this
        // up to date when the user changes the system's setting, or when it changes by itself at night.
        NSAppearanceName best = [NSApp.effectiveAppearance bestMatchFromAppearancesWithNames:@[ NSAppearanceNameAqua, NSAppearanceNameDarkAqua ]];
        return [best isEqualToString:NSAppearanceNameDarkAqua] ? 1 : 0;
    }
}

static size_t put(NSData *data, uint8_t *out, size_t cap) {
    if (data.length <= cap && data.length > 0) memcpy(out, data.bytes, data.length);
    return data.length;
}

size_t bloodyharness_system_fonts(uint8_t *out, size_t cap) {
    @autoreleasepool {
        // Core Text, because it is several times faster at this than NSFontManager.
        NSMutableSet<NSString *> *fixed = [NSMutableSet set];
        CTFontCollectionRef every = CTFontCollectionCreateFromAvailableFonts(NULL);
        NSArray *fonts = every ? CFBridgingRelease(CTFontCollectionCreateMatchingFontDescriptors(every)) : nil;
        if (every) CFRelease(every);
        for (id font in fonts) {
            CTFontDescriptorRef d = (__bridge CTFontDescriptorRef)font;
            NSDictionary *traits = CFBridgingRelease(CTFontDescriptorCopyAttribute(d, kCTFontTraitsAttribute));
            if (!([traits[(__bridge id)kCTFontSymbolicTrait] unsignedIntValue] & kCTFontTraitMonoSpace)) continue;
            NSString *family = CFBridgingRelease(CTFontDescriptorCopyAttribute(d, kCTFontFamilyNameAttribute));
            if (family) [fixed addObject:family];
        }
        NSMutableString *all = [NSMutableString string];
        for (NSString *family in (NSArray *)CFBridgingRelease(CTFontManagerCopyAvailableFontFamilyNames())) {
            // Names with a dot are the system's private ones.
            if ([family hasPrefix:@"."] || [family containsString:@"\n"]) continue;
            [all appendFormat:@"%d%@\n", [fixed containsObject:family], family];
        }
        return put([all dataUsingEncoding:NSUTF8StringEncoding], out, cap);
    }
}

size_t bloodyharness_system_italic(const uint8_t *family, size_t family_len, int32_t bold, uint8_t *out, size_t cap) {
    @autoreleasepool {
        NSString *name = [[NSString alloc] initWithBytes:family length:family_len encoding:NSUTF8StringEncoding];
        if (!name) return 0;
        NSFontTraitMask want = NSItalicFontMask | (bold ? NSBoldFontMask : 0);
        NSFont *font = [NSFontManager.sharedFontManager fontWithFamily:name traits:want weight:bold ? 9 : 5 size:12];
        if (!font) return 0;
        // The nearest font counts as an answer to AppKit. Only a real italic does here.
        CTFontSymbolicTraits has = CTFontGetSymbolicTraits((__bridge CTFontRef)font);
        if (!(has & kCTFontTraitItalic) || (bold && !(has & kCTFontTraitBold)) || ![font.familyName isEqualToString:name]) return 0;
        size_t len = put([font.fontName dataUsingEncoding:NSUTF8StringEncoding], out, cap);
        return len <= cap ? len : 0;
    }
}

size_t bloodyharness_system_letters(const uint8_t *family, size_t family_len, const uint8_t *letters, size_t letters_len, const uint8_t *lang, size_t lang_len,
                                    int32_t bold, int32_t only, uint8_t *out, size_t cap) {
    (void)family; (void)family_len; (void)letters; (void)letters_len; (void)lang; (void)lang_len; (void)bold; (void)only; (void)out; (void)cap;
    return 0;
}

// ------------------------------------------------------------------ the keychain

static NSString *text(const uint8_t *bytes, size_t len) { return [[NSString alloc] initWithBytes:bytes length:len encoding:NSUTF8StringEncoding]; }

static NSMutableDictionary *entry(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len) {
    NSString *s = text(service, service_len), *a = text(account, account_len);
    if (!s.length || !a.length) return nil;
    return [@{ (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword, (__bridge id)kSecAttrService: s, (__bridge id)kSecAttrAccount: a } mutableCopy];
}

int64_t bloodyharness_system_key_find(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len, int32_t asks, uint8_t *out, size_t cap) {
    @autoreleasepool {
        NSMutableDictionary *query = entry(service, service_len, account, account_len);
        if (!query) return BLOODYHARNESS_KEY_NONE;
        query[(__bridge id)kSecReturnData] = @YES;
        query[(__bridge id)kSecMatchLimit] = (__bridge id)kSecMatchLimitOne;
        CFTypeRef found = NULL;
        // Without this, macOS would ask by itself after an update of the app, while nobody waits for a connection.
        // The newer way to say it counts only for signed apps.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        if (!asks && SecKeychainSetUserInteractionAllowed(false) != errSecSuccess) return BLOODYHARNESS_KEY_CLOSED;
        OSStatus status = SecItemCopyMatching((__bridge CFDictionaryRef)query, &found);
        if (!asks) SecKeychainSetUserInteractionAllowed(true);
#pragma clang diagnostic pop
        if (status == errSecItemNotFound) return BLOODYHARNESS_KEY_NONE;
        NSData *data = CFBridgingRelease(found);
        if (status != errSecSuccess || ![data isKindOfClass:NSData.class] || data.length > cap) return BLOODYHARNESS_KEY_CLOSED;
        if (data.length) memcpy(out, data.bytes, data.length);
        return (int64_t)data.length;
    }
}

int32_t bloodyharness_system_key_forget(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len) {
    @autoreleasepool {
        NSMutableDictionary *query = entry(service, service_len, account, account_len);
        if (!query) return 0;
        OSStatus status = SecItemDelete((__bridge CFDictionaryRef)query);
        return status == errSecSuccess || status == errSecItemNotFound;
    }
}

int32_t bloodyharness_system_key_keep(const uint8_t *service, size_t service_len, const uint8_t *account, size_t account_len, const uint8_t *label, size_t label_len, const uint8_t *secret, size_t secret_len) {
    @autoreleasepool {
        NSMutableDictionary *query = entry(service, service_len, account, account_len);
        if (!query) return 0;
        // A new entry belongs to this version of the app. Changing one of an older version would ask the user.
        if (!bloodyharness_system_key_forget(service, service_len, account, account_len)) return 0;
        query[(__bridge id)kSecValueData] = [NSData dataWithBytes:secret length:secret_len];
        query[(__bridge id)kSecAttrLabel] = text(label, label_len) ?: @"BloodyHarness";
        return SecItemAdd((__bridge CFDictionaryRef)query, NULL) == errSecSuccess;
    }
}
