#import <Foundation/Foundation.h>
#import "NSMLInferenceEvent.h"

NS_ASSUME_NONNULL_BEGIN

@protocol NSMLInferenceTrackerDelegate <NSObject>
@optional
- (void)mlInferenceTracker:(NSMLInferenceTracker *)tracker didCaptureEvent:(NSMLInferenceEvent *)event;
@end

/// Tracks ML model loading, inference execution, and performance
@interface NSMLInferenceTracker : NSObject

/// Delegate for receiving inference events
@property (nonatomic, weak, nullable) id<NSMLInferenceTrackerDelegate> delegate;

/// Shared singleton instance
@property (class, readonly, strong) NSMLInferenceTracker *sharedTracker;

/// Start tracking ML inference events
- (void)startTracking;

/// Stop tracking ML inference events
- (void)stopTracking;

/// Check if tracking is active
@property (nonatomic, readonly, getter=isTracking) BOOL tracking;

/// Manually log a model load event
- (void)logModelLoad:(NSString *)modelIdentifier metadata:(nullable NSDictionary *)metadata;

/// Manually log a model unload event
- (void)logModelUnload:(NSString *)modelIdentifier metadata:(nullable NSDictionary *)metadata;

/// Manually log inference start
- (void)logInferenceStart:(NSString *)modelIdentifier metadata:(nullable NSDictionary *)metadata;

/// Manually log inference completion
- (void)logInferenceComplete:(NSString *)modelIdentifier
                    duration:(NSTimeInterval)duration
                    metadata:(nullable NSDictionary *)metadata;

/// Manually log inference error
- (void)logInferenceError:(NSError *)error
          modelIdentifier:(NSString *)modelIdentifier
                 metadata:(nullable NSDictionary *)metadata;

@end

NS_ASSUME_NONNULL_END