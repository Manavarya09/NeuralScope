#import "NSTelemetryEvent.h"

NS_ASSUME_NONNULL_BEGIN

/// Performance sampling events
@interface NSPerformanceEvent : NSTelemetryEvent

/// Performance metric types
typedef NS_ENUM(NSInteger, NSPerformanceMetricType) {
    NSPerformanceMetricTypeCPUUsage,
    NSPerformanceMetricTypeMemoryUsage,
    NSPerformanceMetricTypeDiskIO,
    NSPerformanceMetricTypeNetworkIO,
    NSPerformanceMetricTypeThreadCount,
    NSPerformanceMetricTypeMainThreadBlock,
    NSPerformanceMetricTypeGCDQueueDepth
};

/// The metric being sampled
@property (nonatomic, readonly) NSPerformanceMetricType metricType;

/// The sampled value
@property (nonatomic, readonly) double value;

/// Unit of measurement (e.g., "percent", "MB", "ms")
@property (nonatomic, readonly, copy) NSString *unit;

/// Additional context for the measurement
@property (nonatomic, readonly, nullable, strong) NSDictionary *context;

- (instancetype)initWithMetricType:(NSPerformanceMetricType)type
                             value:(double)value
                              unit:(NSString *)unit
                           context:(nullable NSDictionary *)context;

@end

NS_ASSUME_NONNULL_END