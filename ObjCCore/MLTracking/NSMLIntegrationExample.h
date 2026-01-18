#import <Foundation/Foundation.h>
#import <CoreML/CoreML.h>
#import "NSMLInferenceTracker.h"

// Example: How to integrate NeuralScope ML tracking into your Core ML code

@interface NeuralScopeMLIntegration : NSObject

/// Shared integration instance
@property (class, readonly, strong) NeuralScopeMLIntegration *shared;

/// Example: Load and track a Core ML model
- (MLModel *)loadModelWithName:(NSString *)modelName
                       tracker:(NSMLInferenceTracker *)tracker;

/// Example: Run inference with tracking
- (NSDictionary *)runInferenceOnModel:(MLModel *)model
                           withInputs:(NSDictionary *)inputs
                             tracker:(NSMLInferenceTracker *)tracker
                                error:(NSError **)error;

@end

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

#pragma mark - Usage Examples

/*
 
 // Example 1: Basic Model Loading with Tracking
 
 NSMLInferenceTracker *tracker = [NSMLInferenceTracker sharedTracker];
 NeuralScopeMLIntegration *integration = [NeuralScopeMLIntegration shared];
 
 MLModel *model = [integration loadModelWithName:@"MyModel" tracker:tracker];
 
 
 // Example 2: Inference with Tracking
 
 NSDictionary *inputs = @{
     @"input1": inputData,
     @"input2": anotherInput
 };
 
 NSError *error = nil;
 NSDictionary *results = [integration runInferenceOnModel:model
                                                withInputs:inputs
                                                  tracker:tracker
                                                     error:&error];
 
 if (results) {
     // Process results
 } else {
     NSLog(@"Inference failed: %@", error);
 }
 
 
 // Example 3: Manual Tracking for Custom ML Code
 
 // At the start of your inference
 [tracker logInferenceStart:@"CustomModel" metadata:@{@"custom": @"data"}];
 
 // Your inference code here
 // ...
 
 // On completion
 [tracker logInferenceComplete:@"CustomModel"
                      duration:45.6
                      metadata:@{@"accuracy": @0.95}];
 
 // Or on error
 [tracker logInferenceError:myError
            modelIdentifier:@"CustomModel"
                 metadata:@{@"step": @"preprocessing"}];
 
 */

#pragma mark - Advanced Integration

/*

// For more advanced scenarios, you can create category extensions:

@interface NSMLInferenceTracker (CustomExtensions)

- (void)trackVisionInference:(NSString *)modelName
                 inputImage:(UIImage *)image
                predictions:(NSDictionary *)predictions
                   duration:(NSTimeInterval)duration;

@end

@implementation NSMLInferenceTracker (CustomExtensions)

- (void)trackVisionInference:(NSString *)modelName
                 inputImage:(UIImage *)image
                predictions:(NSDictionary *)predictions
                   duration:(NSTimeInterval)duration {

    NSDictionary *metadata = @{
        @"framework": @"Vision",
        @"inputType": @"image",
        @"imageSize": NSStringFromCGSize(image.size),
        @"predictionCount": @(predictions.count),
        @"topConfidence": predictions[@"confidence"] ?: @0.0
    };

    [self logInferenceComplete:modelName
                      duration:duration
                      metadata:metadata];
}

@end

*/