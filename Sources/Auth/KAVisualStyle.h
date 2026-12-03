#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>

static inline UIColor *KAVisualAccent(void) {
    return [UIColor colorWithRed:0.96 green:0.10 blue:0.59 alpha:1];
}

static inline void KADrawAtmosphere(CGRect bounds) {
    CGContextRef context = UIGraphicsGetCurrentContext();
    [[UIColor colorWithRed:0.027 green:0.027 blue:0.043 alpha:1] setFill];
    UIRectFill(bounds);
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGFloat colors[] = {0.64,0.03,0.32,0.18, 0.10,0.02,0.12,0.0};
    CGGradientRef glow = CGGradientCreateWithColorComponents(space,colors,NULL,2);
    CGPoint center = CGPointMake(bounds.size.width*.32,bounds.size.height*.3);
    CGContextDrawRadialGradient(context,glow,center,0,center,bounds.size.height*.65,0);
    CGGradientRelease(glow); CGColorSpaceRelease(space);
    CGContextSetFillColorWithColor(context,[UIColor colorWithWhite:1 alpha:.025].CGColor);
    for (CGFloat y=0;y<bounds.size.height;y+=4) CGContextFillRect(context,CGRectMake(0,y,bounds.size.width,.5));
    for (NSInteger i=0;i<32;i++) {
        CGFloat x=fmod(i*97.0+19,MAX(bounds.size.width,1));
        CGFloat y=fmod(i*163.0+41,MAX(bounds.size.height,1));
        CGContextSetFillColorWithColor(context,[KAVisualAccent() colorWithAlphaComponent:i%3==0?.22:.09].CGColor);
        CGContextFillEllipseInRect(context,CGRectMake(x,y,1.5,1.5));
    }
}
