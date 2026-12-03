

#import "FFTheme.h"
#import "FFAppDelegate.h"
#import "../Auth/KAVisualStyle.h"

@interface FFAtmosphereView : UIView
@end
@implementation FFAtmosphereView
- (void)drawRect:(CGRect)rect { KADrawAtmosphere(self.bounds); }

@end

@implementation FFTheme

+ (UIColor *)colorWithHex:(UInt32)hex {
    return [UIColor colorWithRed:((hex >> 16) & 0xFF) / 255.0
                           green:((hex >> 8) & 0xFF) / 255.0
                            blue:(hex & 0xFF) / 255.0
                           alpha:1.0];
}

+ (UIColor *)background  { return [self colorWithHex:0x08080D]; }
+ (UIColor *)card        { return [self colorWithHex:0x12131B]; }
+ (UIColor *)cardElevated{ return [self colorWithHex:0x1A1B25]; }
+ (UIColor *)separator   { return [[self colorWithHex:0x353641] colorWithAlphaComponent:0.6]; }
+ (UIColor *)primaryText { return [UIColor whiteColor]; }
+ (UIColor *)secondaryText { return [self colorWithHex:0x9394A5]; }
+ (UIColor *)accent      { return [self colorWithHex:0xF51A96]; }
+ (UIColor *)success     { return [self colorWithHex:0xF51A96]; }
+ (UIColor *)failure     { return [self colorWithHex:0xFF6E93]; }

+ (UIFont *)titleFont {
    UIFont *base = [UIFont monospacedSystemFontOfSize:18 weight:UIFontWeightBold];
    if (@available(iOS 13.0, *)) {
        return [[UIFontMetrics metricsForTextStyle:UIFontTextStyleTitle2] scaledFontForFont:base];
    }
    return base;
}

+ (UIFont *)sectionFont {
    UIFont *base = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightSemibold];
    if (@available(iOS 13.0, *)) {
        return [[UIFontMetrics metricsForTextStyle:UIFontTextStyleCaption1] scaledFontForFont:base];
    }
    return base;
}

+ (UIFont *)rowTitleFont {
    UIFont *base = [UIFont monospacedSystemFontOfSize:14 weight:UIFontWeightMedium];
    if (@available(iOS 13.0, *)) {
        return [[UIFontMetrics metricsForTextStyle:UIFontTextStyleBody] scaledFontForFont:base];
    }
    return base;
}

+ (UIFont *)rowSubtitleFont {
    UIFont *base = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    if (@available(iOS 13.0, *)) {
        return [[UIFontMetrics metricsForTextStyle:UIFontTextStyleFootnote] scaledFontForFont:base];
    }
    return base;
}

+ (UIFont *)cardLabelFont {
    UIFont *base = [UIFont monospacedSystemFontOfSize:14 weight:UIFontWeightMedium];
    if (@available(iOS 13.0, *)) {
        return [[UIFontMetrics metricsForTextStyle:UIFontTextStyleSubheadline] scaledFontForFont:base];
    }
    return base;
}

+ (UIFont *)monoFont {
    return [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightMedium];
}

+ (void)installBackgroundInView:(UIView *)view {
    FFAtmosphereView *background = [[FFAtmosphereView alloc] initWithFrame:view.bounds];
    background.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    background.contentMode = UIViewContentModeRedraw;
    background.userInteractionEnabled = NO;
    background.accessibilityElementsHidden = YES;
    [view insertSubview:background atIndex:0];
}

+ (void)animateEntrance:(UIView *)view {
    if (UIAccessibilityIsReduceMotionEnabled()) return;
    view.alpha = 0;
    view.transform = CGAffineTransformMakeTranslation(0, 8);
    [UIView animateWithDuration:0.24 delay:0 options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionCurveEaseOut animations:^{
        view.alpha = 1;
        view.transform = CGAffineTransformIdentity;
    } completion:nil];
}

+ (UIWindow *)presentingWindow {
    id delegate = [UIApplication sharedApplication].delegate;
    if (![delegate isKindOfClass:[FFAppDelegate class]]) return nil;
    return [(FFAppDelegate *)delegate window];
}

+ (BOOL)attachOverlay:(UIView *)overlay {
    id delegate = [UIApplication sharedApplication].delegate;
    if (![delegate isKindOfClass:[FFAppDelegate class]]) return NO;
    UIView *container = [(FFAppDelegate *)delegate overlayContainerView];
    if (container == nil || container.window == nil) return NO;

    overlay.translatesAutoresizingMaskIntoConstraints = NO;
    [container addSubview:overlay];
    [NSLayoutConstraint activateConstraints:@[
        [overlay.topAnchor constraintEqualToAnchor:container.topAnchor],
        [overlay.bottomAnchor constraintEqualToAnchor:container.bottomAnchor],
        [overlay.leadingAnchor constraintEqualToAnchor:container.leadingAnchor],
        [overlay.trailingAnchor constraintEqualToAnchor:container.trailingAnchor],
    ]];
    return YES;
}

@end
