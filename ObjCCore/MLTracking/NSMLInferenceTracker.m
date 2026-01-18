#import "NSMLInferenceTracker.h"

@interface NSMLInferenceTracker ()

@property (nonatomic, assign) BOOL tracking;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSDate *> *activeInferences;

@end

@implementation NSMLInferenceTracker

+ (NSMLInferenceTracker *)sharedTracker {
    static NSMLInferenceTracker *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _tracking = NO;
        _activeInferences = [[NSMutableDictionary alloc] init];
    }
    return self;
}

- (void)startTracking {
    if (self.tracking) return;
    self.tracking = YES;
    
    // Initialize tracking state
    [self.activeInferences removeAllObjects];
}

- (void)stopTracking {
    if (!self.tracking) return;
    self.tracking = NO;
    
    // Clean up any pending inferences
    [self.activeInferences removeAllObjects];
}

- (void)logModelLoad:(NSString *)modelIdentifier metadata:(nullable NSDictionary *)metadata {
    if (!self.tracking) return;
    
    NSMLInferenceEvent *event = [[NSMLInferenceEvent alloc] initWithInferenceEventType:NSMLInferenceEventTypeModelLoad
                                                                        modelIdentifier:modelIdentifier
                                                                               duration:0
                                                                      inferenceMetadata:metadata];
    [self notifyDelegateWithEvent:event];
}

- (void)logModelUnload:(NSString *)modelIdentifier metadata:(nullable NSDictionary *)metadata {
    if (!self.tracking) return;
    
    NSMLInferenceEvent *event = [[NSMLInferenceEvent alloc] initWithInferenceEventType:NSMLInferenceEventTypeModelUnload
                                                                        modelIdentifier:modelIdentifier
                                                                               duration:0
                                                                      inferenceMetadata:metadata];
    [self notifyDelegateWithEvent:event];
}

- (void)logInferenceStart:(NSString *)modelIdentifier metadata:(nullable NSDictionary *)metadata {
    if (!self.tracking) return;
    
    // Track start time for duration calculation
    self.activeInferences[modelIdentifier] = [NSDate date];
    
    NSMLInferenceEvent *event = [[NSMLInferenceEvent alloc] initWithInferenceEventType:NSMLInferenceEventTypeInferenceStart
                                                                        modelIdentifier:modelIdentifier
                                                                               duration:0
                                                                      inferenceMetadata:metadata];
    [self notifyDelegateWithEvent:event];
}

- (void)logInferenceComplete:(NSString *)modelIdentifier
                    duration:(NSTimeInterval)duration
                    metadata:(nullable NSDictionary *)metadata {
    if (!self.tracking) return;
    
    // If duration not provided, calculate from start time
    if (duration == 0) {
        NSDate *startTime = self.activeInferences[modelIdentifier];
        if (startTime) {
            duration = [[NSDate date] timeIntervalSinceDate:startTime] * 1000.0; // Convert to milliseconds
            [self.activeInferences removeObjectForKey:modelIdentifier];
        }
    }
    
    NSMLInferenceEvent *event = [[NSMLInferenceEvent alloc] initWithInferenceEventType:NSMLInferenceEventTypeInferenceComplete
                                                                        modelIdentifier:modelIdentifier
                                                                               duration:duration
                                                                      inferenceMetadata:metadata];
    [self notifyDelegateWithEvent:event];
}

- (void)logInferenceError:(NSError *)error
          modelIdentifier:(NSString *)modelIdentifier
                 metadata:(nullable NSDictionary *)metadata {
    if (!self.tracking) return;
    
    // Clean up any pending inference
    [self.activeInferences removeObjectForKey:modelIdentifier];
    
    NSMLInferenceEvent *event = [[NSMLInferenceEvent alloc] initWithInferenceError:error
                                                                    modelIdentifier:modelIdentifier
                                                                  inferenceMetadata:metadata];
    [self notifyDelegateWithEvent:event];
}

#pragma mark - Delegate Notification

- (void)notifyDelegateWithEvent:(NSMLInferenceEvent *)event {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        [self.delegate mlInferenceTracker:self didCaptureEvent:event];
    });
}

@end