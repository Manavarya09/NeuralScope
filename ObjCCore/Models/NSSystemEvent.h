#import "NSTelemetryEvent.h"

NS_ASSUME_NONNULL_BEGIN

/// System lifecycle events (app state, scene changes, etc.)
@interface NSSystemEvent : NSTelemetryEvent

/// System event subtypes
typedef NS_ENUM(NSInteger, NSSystemEventType) {
    NSSystemEventTypeAppLaunch,
    NSSystemEventTypeAppTermination,
    NSSystemEventTypeAppForeground,
    NSSystemEventTypeAppBackground,
    NSSystemEventTypeSceneWillConnect,
    NSSystemEventTypeSceneDidDisconnect,
    NSSystemEventTypeMemoryWarning,
    NSSystemEventTypeThermalStateChange,
    NSSystemEventTypeOrientationChange
};

/// The specific system event type
@property (nonatomic, readonly) NSSystemEventType systemEventType;

/// Additional system-specific data
@property (nonatomic, readonly, nullable, strong) NSDictionary *systemData;

- (instancetype)initWithSystemEventType:(NSSystemEventType)type
                             systemData:(nullable NSDictionary *)data;

@end

NS_ASSUME_NONNULL_END