#import <UIKit/UIKit.h>
#import <sys/sysctl.h>
#import <dlfcn.h>
#import "DIDevices.h"

static NSString *DISysctl(const char *name) {
	size_t size = 0;
	if (sysctlbyname(name, NULL, &size, NULL, 0) != 0 || size == 0) return nil;
	char *buf = malloc(size);
	sysctlbyname(name, buf, &size, NULL, 0);
	NSString *s = [NSString stringWithUTF8String:buf];
	free(buf);
	return s;
}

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

#pragma mark - Table

@interface DBController : UITableViewController <UISearchBarDelegate>
@property (nonatomic, strong) NSArray *info;      // @[@[label, value], ...]
@property (nonatomic, strong) NSArray *all;       // @[@[name, board, chip, year, identifier], ...]
@property (nonatomic, strong) NSArray *shown;
@property (nonatomic, strong) NSString *query;
@end

@implementation DBController

- (void)viewDidLoad {
	[super viewDidLoad];
	self.title = @"iPhone Database";

	NSString *ident = DISysctl("hw.machine");
	NSArray *d = DIDevices()[ident];
	NSString *ios = [NSString stringWithFormat:@"%@ (%@)", UIDevice.currentDevice.systemVersion, DISysctl("kern.osversion") ?: @"?"];
	NSArray *rows = @[
		@[@"Model", d ? d[0] : @"Unknown"],
		@[@"Board", DISysctl("hw.model") ?: @"—"],
		@[@"Identifier", ident ?: @"—"],
		@[@"Chip", d ? d[2] : @"—"],
		@[@"Released", d ? d[3] : @"—"],
		@[@"Model Number", DIGestalt(@"ModelNumber") ?: @"—"],
		@[@"Region", DIGestalt(@"RegionInfo") ?: @"—"],
		@[@"Serial Number", DIGestalt(@"SerialNumber") ?: @"—"],
		@[@"iOS", ios]
	];
	self.info = rows;

	NSMutableArray *all = [NSMutableArray array];
	[DIDevices() enumerateKeysAndObjectsUsingBlock:^(NSString *k, NSArray *v, BOOL *stop) {
		[all addObject:@[v[0], v[1], v[2], v[3], k]];
	}];
	[all sortUsingComparator:^NSComparisonResult(NSArray *a, NSArray *b) {
		NSComparisonResult r = [a[3] compare:b[3] options:NSNumericSearch];
		return r != NSOrderedSame ? r : [a[4] compare:b[4] options:NSNumericSearch];
	}];
	self.all = all;
	self.shown = all;

	UISearchBar *bar = [[UISearchBar alloc] initWithFrame:CGRectMake(0, 0, 320, 44)];
	bar.placeholder = @"Board (N78, D63), identifier or name";
	bar.autocapitalizationType = UITextAutocapitalizationTypeNone;
	bar.autocorrectionType = UITextAutocorrectionTypeNo;
	bar.delegate = self;
	self.tableView.tableHeaderView = bar;
}

- (void)searchBar:(UISearchBar *)bar textDidChange:(NSString *)text {
	self.query = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
	if (!self.query.length) {
		self.shown = self.all;
	} else {
		NSMutableArray *m = [NSMutableArray array];
		for (NSArray *r in self.all) {
			for (NSString *f in r) {
				if ([f rangeOfString:self.query options:NSCaseInsensitiveSearch].location != NSNotFound) { [m addObject:r]; break; }
			}
		}
		self.shown = m;
	}
	[self.tableView reloadData];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)bar { [bar resignFirstResponder]; }

- (BOOL)searching { return self.query.length > 0; }

- (NSInteger)numberOfSectionsInTableView:(UITableView *)t { return self.searching ? 1 : 2; }

- (NSString *)tableView:(UITableView *)t titleForHeaderInSection:(NSInteger)s {
	if (self.searching) return [NSString stringWithFormat:@"Results (%lu)", (unsigned long)self.shown.count];
	return s == 0 ? @"This Device" : @"All Models";
}

- (NSString *)tableView:(UITableView *)t titleForFooterInSection:(NSInteger)s {
	return (s == [self numberOfSectionsInTableView:t] - 1) ? @"Not affiliated with Apple." : nil;
}

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s {
	return (!self.searching && s == 0) ? self.info.count : self.shown.count;
}

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
	BOOL infoRow = !self.searching && ip.section == 0;
	NSString *rid = infoRow ? @"info" : @"model";
	UITableViewCell *c = [t dequeueReusableCellWithIdentifier:rid];
	if (!c) {
		c = [[UITableViewCell alloc] initWithStyle:(infoRow ? UITableViewCellStyleValue1 : UITableViewCellStyleSubtitle) reuseIdentifier:rid];
		c.selectionStyle = UITableViewCellSelectionStyleNone;
		c.detailTextLabel.adjustsFontSizeToFitWidth = YES;
	}
	if (infoRow) {
		NSArray *r = self.info[ip.row];
		c.textLabel.text = r[0];
		c.detailTextLabel.text = r[1];
	} else {
		NSArray *r = self.shown[ip.row];
		c.textLabel.text = r[0];
		c.detailTextLabel.text = [NSString stringWithFormat:@"%@  ·  %@  ·  %@  ·  %@", r[1], r[4], r[2], r[3]];
	}
	return c;
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)s { [self.tableView.tableHeaderView resignFirstResponder]; }

@end

#pragma mark - App

@interface DBAppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation DBAppDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
	self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
	DBController *vc = [[DBController alloc] initWithStyle:UITableViewStyleGrouped];
	self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:vc];
	[self.window makeKeyAndVisible];
	return YES;
}
@end

int main(int argc, char *argv[]) {
	@autoreleasepool {
		return UIApplicationMain(argc, argv, nil, NSStringFromClass(DBAppDelegate.class));
	}
}
