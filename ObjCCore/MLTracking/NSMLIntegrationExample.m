#import "NSMLIntegrationExample.h"

@implementation NeuralScopeMLIntegration

+ (NeuralScopeMLIntegration *)shared {
    static NeuralScopeMLIntegration *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (MLModel *)loadModelWithName:(NSString *)modelName
                       tracker:(NSMLInferenceTracker *)tracker {
    NSError *error = nil;

    // Log model load start
    [tracker logModelLoad:modelName metadata:@{
        @"operation": @"load",
        @"framework": @"CoreML"
    }];

    // Load the model (replace with your actual model loading code)
    NSURL *modelURL = [[NSBundle mainBundle] URLForResource:modelName withExtension:@"mlmodelc"];
    MLModel *model = [MLModel modelWithContentsOfURL:modelURL error:&error];

    if (model) {
        // Log successful load
        [tracker logModelLoad:modelName metadata:@{
            @"operation": @"load",
            @"status": @"success",
            @"framework": @"CoreML"
        }];
    } else {
        // Log load error
        [tracker logInferenceError:error
                   modelIdentifier:modelName
                        metadata:@{
                            @"operation": @"load",
                            @"framework": @"CoreML"
                        }];
    }

    return model;
}

- (NSDictionary *)runInferenceOnModel:(MLModel *)model
                           withInputs:(NSDictionary *)inputs
                             tracker:(NSMLInferenceTracker *)tracker
                                error:(NSError **)error {

    // Get model identifier (you might want to store this when loading)
    NSString *modelIdentifier = @"unknown_model";

    // Log inference start
    [tracker logInferenceStart:modelIdentifier metadata:@{
        @"inputCount": @(inputs.count),
        @"framework": @"CoreML"
    }];

    NSError *inferenceError = nil;
    NSTimeInterval startTime = [NSDate timeIntervalSinceReferenceDate];

    // Perform inference (replace with your actual inference code)
    MLPredictionOptions *options = [[MLPredictionOptions alloc] init];
    NSDictionary *predictions = [model predictionsFromInputs:inputs options:options error:&inferenceError];

    NSTimeInterval endTime = [NSDate timeIntervalSinceReferenceDate];
    NSTimeInterval duration = (endTime - startTime) * 1000.0; // Convert to milliseconds

    if (predictions && !inferenceError) {
        // Log successful inference completion
        [tracker logInferenceComplete:modelIdentifier
                             duration:duration
                             metadata:@{
                                 @"outputCount": @(predictions.count),
                                 @"framework": @"CoreML",
                                 @"status": @"success"
                             }];
    } else {
        // Log inference error
        NSError *errorToLog = inferenceError ?: [NSError errorWithDomain:@"NeuralScopeMLIntegration"
                                                                   code:-1
                                                               userInfo:@{NSLocalizedDescriptionKey: @"Unknown inference error"}];

        [tracker logInferenceError:errorToLog
                   modelIdentifier:modelIdentifier
                        metadata:@{
                            @"framework": @"CoreML",
                            @"inputCount": @(inputs.count)
                        }];
    }

    if (error) {
        *error = inferenceError;
    }

    return predictions;
}

@end