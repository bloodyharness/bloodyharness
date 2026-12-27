// The rest of what the locked-in helper of `pdf_mac.c` can do: read a photo that only the system can decode, and
// the text of a PDF. Called only by it, and by tests with harmless files.
#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>
#import <PDFKit/PDFKit.h>
#include "pdf.h"

static CGImageSourceRef open_photo(const uint8_t *data, size_t len, uint32_t *w, uint32_t *h) {
    CFDataRef from = CFDataCreateWithBytesNoCopy(NULL, data, (CFIndex)len, kCFAllocatorNull);
    CGImageSourceRef photo = from ? CGImageSourceCreateWithData(from, NULL) : NULL;
    if (from) CFRelease(from);
    if (!photo) return NULL;
    NSDictionary *about = (__bridge_transfer NSDictionary *)CGImageSourceCopyPropertiesAtIndex(photo, 0, NULL);
    id wide = about[(id)kCGImagePropertyPixelWidth], high = about[(id)kCGImagePropertyPixelHeight], turn = about[(id)kCGImagePropertyOrientation];
    int64_t pw = [wide isKindOfClass:NSNumber.class] ? [wide longLongValue] : 0, ph = [high isKindOfClass:NSNumber.class] ? [high longLongValue] : 0;
    if (pw < 1 || ph < 1 || pw > 100000 || ph > 100000) { CFRelease(photo); return NULL; }
    // The way it is looked at, which is how it is drawn too.
    bool turned = [turn isKindOfClass:NSNumber.class] && [turn intValue] >= 5 && [turn intValue] <= 8;
    *w = (uint32_t)(turned ? ph : pw);
    *h = (uint32_t)(turned ? pw : ph);
    return photo;
}

int64_t bloodyharness_system_photo_size(const uint8_t *data, size_t len, uint8_t *out, size_t cap) {
    uint32_t size[2];
    if (cap < sizeof size) return -PDF_TOO_LARGE;
    CGImageSourceRef photo = open_photo(data, len, &size[0], &size[1]);
    if (!photo) return -PDF_DAMAGED;
    CFRelease(photo);
    memcpy(out, size, sizeof size);
    return sizeof size;
}

int64_t bloodyharness_system_photo_draw(const uint8_t *data, size_t len, int32_t w, int32_t h, uint8_t *out, size_t cap) {
    if (w < 1 || h < 1 || w > PHOTO_SIDE || h > PHOTO_SIDE || cap < (size_t)w * (size_t)h * 4) return -PDF_TOO_LARGE;
    uint32_t real_w, real_h;
    CGImageSourceRef photo = open_photo(data, len, &real_w, &real_h);
    if (!photo) return -PDF_DAMAGED;
    // Never the small copy that a camera puts in, which can be another picture.
    NSDictionary *how = @{(id)kCGImageSourceCreateThumbnailFromImageAlways : @YES, (id)kCGImageSourceCreateThumbnailWithTransform : @YES,
                          (id)kCGImageSourceThumbnailMaxPixelSize : @(w > h ? w : h), (id)kCGImageSourceShouldCache : @NO};
    CGImageRef image = CGImageSourceCreateThumbnailAtIndex(photo, 0, (__bridge CFDictionaryRef)how);
    CFRelease(photo);
    if (!image) return -PDF_DAMAGED;
    size_t room = (size_t)w * (size_t)h * 4;
    memset(out, 0, room);
    // Phones take photos with more colours than every model and window knows.
    CGColorSpaceRef colours = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef on = CGBitmapContextCreate(out, (size_t)w, (size_t)h, 8, (size_t)w * 4, colours, (uint32_t)kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(colours);
    if (!on) { CGImageRelease(image); return -PDF_MEMORY; }
    CGContextSetInterpolationQuality(on, kCGInterpolationHigh);
    CGContextDrawImage(on, CGRectMake(0, 0, w, h), image);
    CGContextFlush(on);
    CGContextRelease(on);
    CGImageRelease(image);
    // When the system's decoder fails, or isn't allowed to work, it says nothing and there is just nothing here.
    bool blank = true;
    for (size_t at = 0; at < room; at += 4) {
        uint8_t gap = (uint8_t)(255 - out[at + 3]);
        if (gap != 255) blank = false;
        for (int k = 0; k < 4; k++) out[at + (size_t)k] = (uint8_t)(out[at + (size_t)k] + gap);
    }
    return blank ? -PDF_DAMAGED : (int64_t)room;
}

int64_t bloodyharness_system_pdf_text(const uint8_t *data, size_t len, uint8_t *out, size_t cap) {
    @autoreleasepool {
        PDFDocument *pdf = [[PDFDocument alloc] initWithData:[NSData dataWithBytesNoCopy:(void *)data length:len freeWhenDone:NO]];
        if (!pdf) return -PDF_DAMAGED;
        if (pdf.isLocked && ![pdf unlockWithPassword:@""]) return -PDF_LOCKED;
        size_t used = 0;
        NSUInteger all = pdf.pageCount;
        if (all > PDF_PAGES) return -PDF_TOO_LARGE;
        for (NSUInteger i = 0; i < all; i++) {
            @autoreleasepool {
                NSData *text = [[pdf pageAtIndex:i].string dataUsingEncoding:NSUTF8StringEncoding allowLossyConversion:YES];
                if (text.length + 1 > cap - used) return -PDF_TOO_LARGE;
                memcpy(out + used, text.bytes, text.length);
                // It ends each page, so none may be inside of one.
                for (size_t at = used; at < used + text.length; at++) if (out[at] == '\f') out[at] = '\n';
                used += text.length;
                out[used++] = '\f';
            }
        }
        return used ? (int64_t)used : -PDF_DAMAGED;
    }
}
