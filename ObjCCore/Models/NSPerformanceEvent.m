#import "NSPerformanceEvent.h"

@implementation NSPerformanceEvent

- (instancetype)initWithMetricType:(NSPerformanceMetricType)type
                             value:(double)value
                              unit:(NSString *)unit
                           context:(nullable NSDictionary *)context {
    NSString *eventTypeString;
    switch (type) {
        case NSPerformanceMetricTypeCPUUsage:
            eventTypeString = @"performance.cpu.usage";
            break;
        case NSPerformanceMetricTypeMemoryUsage:
            eventTypeString = @"performance.memory.usage";
            break;
        case NSPerformanceMetricTypeDiskIO:
            eventTypeString = @"performance.disk.io";
            break;
        case NSPerformanceMetricTypeNetworkIO:
            eventTypeString = @"performance.network.io";
            break;
        case NSPerformanceMetricTypeThreadCount:
            eventTypeString = @"performance.thread.count";
            break;
        case NSPerformanceMetricTypeMainThreadBlock:
            eventTypeString = @"performance.mainthread.block";
            break;
        case NSPerformanceMetricTypeGCDQueueDepth:
            eventTypeString = @"performance.gcd.queue.depth";
            break;
    }
    
    NSMutableDictionary *metadata = [NSMutableDictionary dictionary];
    metadata[@"metricType"] = @(type);
    metadata[@"value"] = @(value);
    metadata[@"unit"] = unit;
    if (context) {
        metadata[@"context"] = context;
    }
    
    self = [super initWithEventType:eventTypeString metadata:metadata];
    if (self) {
        _metricType = type;
        _value = value;
        _unit = [unit copy];
        _context = [context copy];
    }
    return self;
}

@end