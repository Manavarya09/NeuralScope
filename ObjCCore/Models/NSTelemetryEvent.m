#import "NSTelemetryEvent.h"

@implementation NSTelemetryEvent

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (instancetype)initWithEventType:(NSString *)eventType
                         metadata:(nullable NSDictionary<NSString *, id> *)metadata {
    self = [super init];
    if (self) {
        _eventID = [NSUUID UUID];
        _timestamp = [NSDate date];
        _eventType = [eventType copy];
        _metadata = metadata ? [metadata copy] : @{};
    }
    return self;
}

- (instancetype)initWithEventType:(NSString *)eventType {
    return [self initWithEventType:eventType metadata:nil];
}

- (NSDictionary *)dictionaryRepresentation {
    return @{
        @"eventID": [self.eventID UUIDString],
        @"timestamp": [NSNumber numberWithDouble:[self.timestamp timeIntervalSince1970]],
        @"eventType": self.eventType,
        @"metadata": self.metadata
    };
}

#pragma mark - NSCoding

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.eventID forKey:@"eventID"];
    [coder encodeObject:self.timestamp forKey:@"timestamp"];
    [coder encodeObject:self.eventType forKey:@"eventType"];
    [coder encodeObject:self.metadata forKey:@"metadata"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        _eventID = [coder decodeObjectOfClass:[NSUUID class] forKey:@"eventID"];
        _timestamp = [coder decodeObjectOfClass:[NSDate class] forKey:@"timestamp"];
        _eventType = [coder decodeObjectOfClass:[NSString class] forKey:@"eventType"];
        _metadata = [coder decodeObjectOfClasses:[NSSet setWithObjects:[NSDictionary class], [NSString class], [NSNumber class], [NSArray class], nil] forKey:@"metadata"];
    }
    return self;
}

@end