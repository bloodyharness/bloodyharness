// draw-icon <icon.svg> <size in pixels> <out.png>
#import <AppKit/AppKit.h>

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc != 4) return 2;
        NSImage *image = [[NSImage alloc] initWithContentsOfFile:@(argv[1])];
        NSInteger size = atoi(argv[2]);
        if (!image || size < 1) return 1;
        NSBitmapImageRep *dots = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:size pixelsHigh:size bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
        NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithBitmapImageRep:dots];
        [image drawInRect:NSMakeRect(0, 0, size, size)];
        [NSGraphicsContext.currentContext flushGraphics];
        return [[dots representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:@(argv[3]) atomically:YES] ? 0 : 1;
    }
}
