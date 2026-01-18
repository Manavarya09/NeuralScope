#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Base class for all telemetry events captured by NeuralScope
@interface NSTelemetryEvent : NSObject <NSCoding, NSSecureCoding>

/// Unique identifier for the event
@property (nonatomic, readonly, strong) NSUUID *eventID;

/// Timestamp when the event occurred
@property (nonatomic, readonly, strong) NSDate *timestamp;

/// Event type identifier
@property (nonatomic, readonly, copy) NSString *eventType;

/// Additional metadata as key-value pairs
@property (nonatomic, readonly, strong) NSDictionary<NSString *, id> *metadata;

/// Designated initializer
- (instancetype)initWithEventType:(NSString *)eventType
                         metadata:(nullable NSDictionary<NSString *, id> *)metadata;

/// Convenience initializer with current timestamp
- (instancetype)initWithEventType:(NSString *)eventType;

/// Returns a dictionary representation for serialization
- (NSDictionary *)dictionaryRepresentation;

@end

NS_ASSUME_NONNULL_END