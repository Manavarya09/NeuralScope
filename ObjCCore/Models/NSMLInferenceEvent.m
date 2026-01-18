#import "NSMLInferenceEvent.h"

@implementation NSMLInferenceEvent

- (instancetype)initWithInferenceEventType:(NSMLInferenceEventType)type
                           modelIdentifier:(NSString *)modelID
                                  duration:(NSTimeInterval)duration
                         inferenceMetadata:(nullable NSDictionary *)metadata {
    NSString *eventTypeString;
    switch (type) {
        case NSMLInferenceEventTypeModelLoad:
            eventTypeString = @"ml.model.load";
            break;
        case NSMLInferenceEventTypeModelUnload:
            eventTypeString = @"ml.model.unload";
            break;
        case NSMLInferenceEventTypeInferenceStart:
            eventTypeString = @"ml.inference.start";
            break;
        case NSMLInferenceEventTypeInferenceComplete:
            eventTypeString = @"ml.inference.complete";
            break;
        case NSMLInferenceEventTypeInferenceError:
            eventTypeString = @"ml.inference.error";
            break;
    }
    
    NSMutableDictionary *metadataDict = [NSMutableDictionary dictionary];
    metadataDict[@"inferenceEventType"] = @(type);
    metadataDict[@"modelIdentifier"] = modelID;
    if (duration > 0) {
        metadataDict[@"duration"] = @(duration);
    }
    if (metadata) {
        metadataDict[@"inferenceMetadata"] = metadata;
    }
    
    self = [super initWithEventType:eventTypeString metadata:metadataDict];
    if (self) {
        _inferenceEventType = type;
        _modelIdentifier = [modelID copy];
        _duration = duration;
        _inferenceMetadata = [metadata copy];
        _error = nil;
    }
    return self;
}

- (instancetype)initWithInferenceError:(NSError *)error
                       modelIdentifier:(NSString *)modelID
                     inferenceMetadata:(nullable NSDictionary *)metadata {
    NSMutableDictionary *metadataDict = [NSMutableDictionary dictionary];
    metadataDict[@"inferenceEventType"] = @(NSMLInferenceEventTypeInferenceError);
    metadataDict[@"modelIdentifier"] = modelID;
    metadataDict[@"errorDomain"] = error.domain;
    metadataDict[@"errorCode"] = @(error.code);
    metadataDict[@"errorDescription"] = error.localizedDescription;
    if (metadata) {
        metadataDict[@"inferenceMetadata"] = metadata;
    }
    
    self = [super initWithEventType:@"ml.inference.error" metadata:metadataDict];
    if (self) {
        _inferenceEventType = NSMLInferenceEventTypeInferenceError;
        _modelIdentifier = [modelID copy];
        _duration = 0;
        _inferenceMetadata = [metadata copy];
        _error = error;
    }
    return self;
}

@end