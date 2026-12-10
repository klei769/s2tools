#include <stdint.h>
#include <string.h>
#include <mach-o/dyld.h>
// --- ЗАГЛУШКИ ДЛЯ КОМПИЛЯТОРА ---
typedef struct { float x, y; } CGPoint;
typedef struct { float x, y, width, height; } CGRect;
typedef void* CGColorRef;
typedef void* CGPathRef;
typedef void* CALayer;
@interface NSObject
(instancetype)alloc;
(instancetype)init;
@end
@interface NSString : NSObject @end
@interface UIWindow : NSObject
(UIWindow *)keyWindow;
@property (nonatomic) CGRect bounds;
@property (nonatomic) CALayer *layer;
@end
@interface UIApplication : NSObject
(UIApplication *)sharedApplication;
@property (nonatomic) UIWindow *keyWindow;
@end
@interface CAShapeLayer : NSObject
@property (nonatomic) CGRect frame;
@property (nonatomic) CGColorRef strokeColor;
@property (nonatomic) CGColorRef fillColor;
@property (nonatomic) double lineWidth;
@property (nonatomic) CGPathRef path;
(instancetype)layer;
@end
@interface CADisplayLink : NSObject
(CADisplayLink *)displayLinkWithTarget:(id)target selector:(SEL)sel;
(void)addToRunLoop:(NSRunLoop *)runloop forMode:(NSString *)mode;
@end
@interface NSRunLoop : NSObject
(NSRunLoop *)mainRunLoop;
@property (class, readonly) NSString *commonModes;
@end
@interface UIBezierPath : NSObject
(instancetype)bezierPath;
(void)moveToPoint:(CGPoint)point;
(void)addLineToPoint:(CGPoint)point;
(void)closePath;
@property (nonatomic) CGPathRef CGPath;
@end
@interface UIColor : NSObject
(UIColor *)greenColor;
(UIColor *)clearColor;
@property (nonatomic) CGColorRef CGColor;
@end
static CGPoint CGPointMake(float x, float y) {
CGPoint p; p.x = x; p.y = y; return p;
}
// --- ТВОЙ КОД ---
static uint64_t get_base(const char* mod) {
for (uint32_t i = 0; i < _dyld_image_count(); i++) {
const char* n = _dyld_get_image_name(i);
if (n && strstr(n, mod)) return _dyld_get_image_vmaddr_slide(i);
}
return 0;
}
template<typename T> static T rd(uint64_t a) { return (T)a; }
struct V3 { float x,y,z; };
struct V2 { float x,y; };
@interface ESPEngine : NSObject
@end
@implementation ESPEngine {
CADisplayLink* _link;
CAShapeLayer* _boxLayer;
uint64_t _base;
}
(void)boot {
_base = get_base("UnityFramework");
if (!_base) {
dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [self boot]; });
return;
}
UIWindow* w = [UIApplication sharedApplication].keyWindow;
_boxLayer = [CAShapeLayer layer];
_boxLayer.frame = w.bounds;
_boxLayer.strokeColor = [UIColor greenColor].CGColor;
_boxLayer.fillColor = [UIColor clearColor].CGColor;
_boxLayer.lineWidth = 1.5;
[w.layer addSublayer:(id)_boxLayer];
_link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
[_link addToRunLoop:[NSRunLoop mainRunLoop] forMode:(NSString*)@"NSRunLoopCommonModes"];
}
(void)tick:(CADisplayLink*)l {
@autoreleasepool {
UIBezierPath* path = [UIBezierPath bezierPath];
uint64_t _world = rd<uint64_t>(_base + 0x8F2A10);
if (!_world) { _boxLayer.path = path.CGPath; return; }
  uint64_t _ents = rd<uint64_t>(_world + 0x1D8);
  uint64_t local = rd<uint64_t>(_world + 0x1A0);

  for (int i = 0; i < 64; i++) {
      uint64_t e = rd<uint64_t>(_ents + i*8);
      if (!e || e == local) continue;
      int hp = rd<int>(e + 0x90);
      if (hp <= 0 || hp > 100) continue;
      
      V3 o = rd<V3>(e + 0x120);
      V3 h = o; h.y += 70.f;
      
      V2 so = [self w2s:o], sh = [self w2s:h];
      if (so.x < 0 || sh.x < 0) continue;
      
      float bh = so.y - sh.y, bw = bh*0.5f;
      [path moveToPoint:CGPointMake(sh.x-bw/2, sh.y)];
      [path addLineToPoint:CGPointMake(sh.x+bw/2, sh.y)];
      [path addLineToPoint:CGPointMake(sh.x+bw/2, so.y)];
      [path addLineToPoint:CGPointMake(sh.x-bw/2, so.y)];
      [path closePath];
  }
  _boxLayer.path = path.CGPath;
}
}
(V2)w2s:(V3)w {
UIWindow* win = [UIApplication sharedApplication].keyWindow;
float W = win.bounds.size.width, H = win.bounds.size.height;
float cx = w.x, cy = w.y, cz = w.z + 0.01f;
if (cz < 0.1f) { V2 r = {-1,-1}; return r; }
V2 r = { (cx/cz)W0.5f + W0.5f, H0.5f - (cy/cz)H0.5f };
return r;
}
@end
attribute((constructor)) static void init() {

dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2*NSEC_PER_SEC), dispatch_get_main_queue(), ^{
[[ESPEngine new] boot];
});
}
