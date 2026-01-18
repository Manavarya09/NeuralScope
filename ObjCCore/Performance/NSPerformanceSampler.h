#import <Foundation/Foundation.h>
#import "NSPerformanceEvent.h"

NS_ASSUME_NONNULL_BEGIN

@protocol NSPerformanceSamplerDelegate <NSObject>
@optional
- (void)performanceSampler:(NSPerformanceSampler *)sampler didCaptureEvent:(NSPerformanceEvent *)event;
@end

/// Samples system performance metrics at configurable intervals
@interface NSPerformanceSampler : NSObject

/// Delegate for receiving sampled metrics
@property (nonatomic, weak, nullable) id<NSPerformanceSamplerDelegate> delegate;

/// Shared singleton instance
@property (class, readonly, strong) NSPerformanceSampler *sharedSampler;

/// Sampling interval in seconds (default: 1.0)
@property (nonatomic, assign) NSTimeInterval samplingInterval;

/// Start sampling with current configuration
- (void)startSampling;

/// Stop sampling
- (void)stopSampling;

/// Check if currently sampling
@property (nonatomic, readonly, getter=isSampling) BOOL sampling;

/// Manually trigger a sampling cycle
- (void)sampleNow;

@end

NS_ASSUME_NONNULL_END