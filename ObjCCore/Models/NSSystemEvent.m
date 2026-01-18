#import "NSSystemEvent.h"

@implementation NSSystemEvent

- (instancetype)initWithSystemEventType:(NSSystemEventType)type
                             systemData:(nullable NSDictionary *)data {
    NSString *eventTypeString;
    switch (type) {
        case NSSystemEventTypeAppLaunch:
            eventTypeString = @"system.app.launch";
            break;
        case NSSystemEventTypeAppTermination:
            eventTypeString = @"system.app.termination";
            break;
        case NSSystemEventTypeAppForeground:
            eventTypeString = @"system.app.foreground";
            break;
        case NSSystemEventTypeAppBackground:
            eventTypeString = @"system.app.background";
            break;
        case NSSystemEventTypeSceneWillConnect:
            eventTypeString = @"system.scene.willConnect";
            break;
        case NSSystemEventTypeSceneDidDisconnect:
            eventTypeString = @"system.scene.didDisconnect";
            break;
        case NSSystemEventTypeMemoryWarning:
            eventTypeString = @"system.memory.warning";
            break;
        case NSSystemEventTypeThermalStateChange:
            eventTypeString = @"system.thermal.change";
            break;
        case NSSystemEventTypeOrientationChange:
            eventTypeString = @"system.orientation.change";
            break;
    }
    
    NSMutableDictionary *metadata = [NSMutableDictionary dictionary];
    metadata[@"systemEventType"] = @(type);
    if (data) {
        metadata[@"systemData"] = data;
    }
    
    self = [super initWithEventType:eventTypeString metadata:metadata];
    if (self) {
        _systemEventType = type;
        _systemData = [data copy];
    }
    return self;
}

@end