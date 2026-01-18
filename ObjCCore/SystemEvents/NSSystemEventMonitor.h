#import <Foundation/Foundation.h>
#import "NSSystemEvent.h"

NS_ASSUME_NONNULL_BEGIN

@protocol NSSystemEventMonitorDelegate <NSObject>
@optional
- (void)systemEventMonitor:(NSSystemEventMonitor *)monitor didCaptureEvent:(NSSystemEvent *)event;
@end

/// Monitors system events and app lifecycle changes
@interface NSSystemEventMonitor : NSObject

/// Delegate for receiving captured events
@property (nonatomic, weak, nullable) id<NSSystemEventMonitorDelegate> delegate;

/// Shared singleton instance
@property (class, readonly, strong) NSSystemEventMonitor *sharedMonitor;

/// Start monitoring system events
- (void)startMonitoring;

/// Stop monitoring system events
- (void)stopMonitoring;

/// Check if monitoring is currently active
@property (nonatomic, readonly, getter=isMonitoring) BOOL monitoring;

@end

NS_ASSUME_NONNULL_END