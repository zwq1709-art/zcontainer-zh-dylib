#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static NSBundle *ZhBundle(void) {
    static NSBundle *b = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *path = [[NSBundle mainBundle] pathForResource:@"zh-Hans" ofType:@"lproj"];
        if (path) b = [NSBundle bundleWithPath:path];
    });
    return b;
}

static NSString *(*orig_localized)(id, SEL, NSString *, NSString *, NSString *);
static NSString *zh_localized(id self, SEL _cmd, NSString *key, NSString *value, NSString *table) {
    NSBundle *zh = ZhBundle();
    if (zh && self == [NSBundle mainBundle]) {
        NSString *s = [zh localizedStringForKey:key value:nil table:table];
        if (s && ![s isEqualToString:key]) return s;
    }
    return orig_localized(self, _cmd, key, value, table);
}

__attribute__((constructor))
static void ZContainerZhInit(void) {
    Method m = class_getInstanceMethod([NSBundle class], @selector(localizedStringForKey:value:table:));
    orig_localized = (void *)method_getImplementation(m);
    method_setImplementation(m, (IMP)zh_localized);
    NSLog(@"[zContainer汉化] 已加载，强制简体中文");
}
