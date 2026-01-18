#import "NSTelemetryEvent.h"

NS_ASSUME_NONNULL_BEGIN

/// ML inference tracking events
@interface NSMLInferenceEvent : NSTelemetryEvent

/// Inference event types
typedef NS_ENUM(NSInteger, NSMLInferenceEventType) {
    NSMLInferenceEventTypeModelLoad,
    NSMLInferenceEventTypeModelUnload,
    NSMLInferenceEventTypeInferenceStart,
    NSMLInferenceEventTypeInferenceComplete,
    NSMLInferenceEventTypeInferenceError
};

/// The type of inference event
@property (nonatomic, readonly) NSMLInferenceEventType inferenceEventType;

/// Model identifier (e.g., model name or URL)
@property (nonatomic, readonly, copy) NSString *modelIdentifier;

/// Inference duration in milliseconds (for completion events)
@property (nonatomic, readonly) NSTimeInterval duration;

/// Input/output sizes or other metadata
@property (nonatomic, readonly, nullable, strong) NSDictionary *inferenceMetadata;

/// Error information (for error events)
@property (nonatomic, readonly, nullable, strong) NSError *error;

- (instancetype)initWithInferenceEventType:(NSMLInferenceEventType)type
                           modelIdentifier:(NSString *)modelID
                                  duration:(NSTimeInterval)duration
                         inferenceMetadata:(nullable NSDictionary *)metadata;

- (instancetype)initWithInferenceError:(NSError *)error
                       modelIdentifier:(NSString *)modelID
                     inferenceMetadata:(nullable NSDictionary *)metadata;

@end

NS_ASSUME_NONNULL_END