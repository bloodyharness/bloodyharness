#import <AppKit/AppKit.h>
#import <CoreText/CoreText.h>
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
