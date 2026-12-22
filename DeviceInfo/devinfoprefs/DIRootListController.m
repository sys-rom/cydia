#import <UIKit/UIKit.h>

// Minimal Preferences.framework declarations (works with old SDKs, iOS 6+)
typedef enum { PSGroupCell = 0, PSLinkCell = 1, PSTitleValueCell = 4 } PSCellType;

@interface PSSpecifier : NSObject
+ (instancetype)preferenceSpecifierNamed:(NSString *)name target:(id)target set:(SEL)set get:(SEL)get detail:(Class)detail cell:(PSCellType)cell edit:(Class)edit;
+ (instancetype)groupSpecifierWithName:(NSString *)name;
- (void)setProperty:(id)value forKey:(NSString *)key;
- (id)propertyForKey:(NSString *)key;
@end

@interface PSListController : UIViewController {
	NSArray *_specifiers;
}
@end
#import <sys/sysctl.h>
#import <dlfcn.h>
#import "DIDevices.h"

@interface DIRootListController : PSListController
@end

static NSString *DISysctl(const char *name) {
	size_t size = 0;
	if (sysctlbyname(name, NULL, &size, NULL, 0) != 0 || size == 0) return nil;
	char *buf = malloc(size);
	sysctlbyname(name, buf, &size, NULL, 0);
	NSString *s = [NSString stringWithUTF8String:buf];
	free(buf);
	return s;
}

// MobileGestalt (private) — loaded at runtime
static NSString *DIGestalt(NSString *key) {
	static CFTypeRef (*MGCopyAnswer)(CFStringRef);
	static dispatch_once_t once;
	dispatch_once(&once, ^{
		void *h = dlopen("/usr/lib/libMobileGestalt.dylib", RTLD_LAZY);
		if (h) MGCopyAnswer = dlsym(h, "MGCopyAnswer");
	});
	if (!MGCopyAnswer) return nil;
	CFTypeRef v = MGCopyAnswer((__bridge CFStringRef)key);
	if (!v) return nil;
	id obj = CFBridgingRelease(v);
	return [obj isKindOfClass:NSString.class] ? obj : [obj description];
}

@implementation DIRootListController

- (PSSpecifier *)row:(NSString *)label value:(NSString *)value {
	PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:label target:self set:nil get:@selector(valueFor:) detail:nil cell:PSTitleValueCell edit:nil];
	[s setProperty:value ?: @"—" forKey:@"di_value"];
	return s;
}

- (id)valueFor:(PSSpecifier *)s { return [s propertyForKey:@"di_value"]; }

- (NSArray *)specifiers {
	if (!_specifiers) {
		NSString *ident = DISysctl("hw.machine");          // e.g. iPhone14,2
		NSString *board = DISysctl("hw.model");            // e.g. D63AP
		NSArray *info = DIDevices()[ident];
		NSMutableArray *a = [NSMutableArray array];

		[a addObject:[PSSpecifier groupSpecifierWithName:@"Device"]];
		[a addObject:[self row:@"Model" value:info ? info[0] : @"Unknown"]];
		[a addObject:[self row:@"Board" value:board]];
		[a addObject:[self row:@"Identifier" value:ident]];
		[a addObject:[self row:@"Chip" value:info ? info[2] : nil]];
		[a addObject:[self row:@"Released" value:info ? info[3] : nil]];

		PSSpecifier *g = [PSSpecifier groupSpecifierWithName:@"Hardware"];
		[g setProperty:@"Data from sysctl and MobileGestalt. Not affiliated with Apple." forKey:@"footerText"];
		[a addObject:g];
		[a addObject:[self row:@"Model Number" value:DIGestalt(@"ModelNumber")]];
		[a addObject:[self row:@"Region" value:DIGestalt(@"RegionInfo")]];
		[a addObject:[self row:@"Serial Number" value:DIGestalt(@"SerialNumber")]];
		[a addObject:[self row:@"iOS" value:[NSString stringWithFormat:@"%@ (%@)", UIDevice.currentDevice.systemVersion, DISysctl("kern.osversion") ?: @"?"]]];

		_specifiers = a;
	}
	return _specifiers;
}

@end
