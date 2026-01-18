#import "NSSystemEventMonitor.h"
#import <UIKit/UIKit.h>

@interface NSSystemEventMonitor ()

@property (nonatomic, assign) BOOL monitoring;
@property (nonatomic, strong) NSNotificationCenter *notificationCenter;

@end

@implementation NSSystemEventMonitor

+ (NSSystemEventMonitor *)sharedMonitor {
    static NSSystemEventMonitor *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _notificationCenter = [NSNotificationCenter defaultCenter];
        _monitoring = NO;
    }
    return self;
}

- (void)startMonitoring {
    if (self.monitoring) return;
    
    self.monitoring = YES;
    
    // App lifecycle notifications
    [self.notificationCenter addObserver:self
                                selector:@selector(handleAppDidBecomeActive:)
                                    name:UIApplicationDidBecomeActiveNotification
                                  object:nil];
    
    [self.notificationCenter addObserver:self
                                selector:@selector(handleAppWillResignActive:)
                                    name:UIApplicationWillResignActiveNotification
                                  object:nil];
    
    [self.notificationCenter addObserver:self
                                selector:@selector(handleAppDidEnterBackground:)
                                    name:UIApplicationDidEnterBackgroundNotification
                                  object:nil];
    
    [self.notificationCenter addObserver:self
                                selector:@selector(handleAppWillEnterForeground:)
                                    name:UIApplicationWillEnterForegroundNotification
                                  object:nil];
    
    [self.notificationCenter addObserver:self
                                selector:@selector(handleAppWillTerminate:)
                                    name:UIApplicationWillTerminateNotification
                                  object:nil];
    
    // Memory warnings
    [self.notificationCenter addObserver:self
                                selector:@selector(handleMemoryWarning:)
                                    name:UIApplicationDidReceiveMemoryWarningNotification
                                  object:nil];
    
    // Thermal state (iOS 11+)
    if (@available(iOS 11.0, *)) {
        [self.notificationCenter addObserver:self
                                    selector:@selector(handleThermalStateChange:)
                                        name:NSProcessInfoThermalStateDidChangeNotification
                                      object:nil];
    }
}

- (void)stopMonitoring {
    if (!self.monitoring) return;
    
    self.monitoring = NO;
    [self.notificationCenter removeObserver:self];
}

#pragma mark - Event Handlers

- (void)handleAppDidBecomeActive:(NSNotification *)notification {
    NSSystemEvent *event = [[NSSystemEvent alloc] initWithSystemEventType:NSSystemEventTypeAppForeground
                                                               systemData:nil];
    [self notifyDelegateWithEvent:event];
}

- (void)handleAppWillResignActive:(NSNotification *)notification {
    NSSystemEvent *event = [[NSSystemEvent alloc] initWithSystemEventType:NSSystemEventTypeAppBackground
                                                               systemData:nil];
    [self notifyDelegateWithEvent:event];
}

- (void)handleAppDidEnterBackground:(NSNotification *)notification {
    NSSystemEvent *event = [[NSSystemEvent alloc] initWithSystemEventType:NSSystemEventTypeAppBackground
                                                               systemData:nil];
    [self notifyDelegateWithEvent:event];
}

- (void)handleAppWillEnterForeground:(NSNotification *)notification {
    NSSystemEvent *event = [[NSSystemEvent alloc] initWithSystemEventType:NSSystemEventTypeAppForeground
                                                               systemData:nil];
    [self notifyDelegateWithEvent:event];
}

- (void)handleAppWillTerminate:(NSNotification *)notification {
    NSSystemEvent *event = [[NSSystemEvent alloc] initWithSystemEventType:NSSystemEventTypeAppTermination
                                                               systemData:nil];
    [self notifyDelegateWithEvent:event];
}

- (void)handleMemoryWarning:(NSNotification *)notification {
    NSDictionary *systemData = @{
        @"warningLevel": @"critical"
    };
    NSSystemEvent *event = [[NSSystemEvent alloc] initWithSystemEventType:NSSystemEventTypeMemoryWarning
                                                               systemData:systemData];
    [self notifyDelegateWithEvent:event];
}

- (void)handleThermalStateChange:(NSNotification *)notification API_AVAILABLE(ios(11.0)) {
    NSProcessInfoThermalState thermalState = [NSProcessInfo processInfo].thermalState;
    NSDictionary *systemData = @{
        @"thermalState": @(thermalState)
    };
    NSSystemEvent *event = [[NSSystemEvent alloc] initWithSystemEventType:NSSystemEventTypeThermalStateChange
                                                               systemData:systemData];
    [self notifyDelegateWithEvent:event];
}

#pragma mark - Delegate Notification

- (void)notifyDelegateWithEvent:(NSSystemEvent *)event {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        [self.delegate systemEventMonitor:self didCaptureEvent:event];
    });
}

- (void)dealloc {
    [self stopMonitoring];
}

@end