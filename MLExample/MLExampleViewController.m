//
//  MLExampleViewController.m
//  NeuralScope
//
//  Created by NeuralScope Team on 2026-01-18.
//  Copyright © 2026 NeuralScope. All rights reserved.
//

#import "MLExampleViewController.h"
#import "NSMLInferenceTracker.h"

@interface MLExampleViewController ()

@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UILabel *resultLabel;
@property (nonatomic, strong) UIButton *analyzeButton;

@end

@implementation MLExampleViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.title = @"ML Inference Demo";
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    [self setupUI];
    [self setupMLModel];
}

- (void)setupUI {
    // Image view for displaying test image
    self.imageView = [[UIImageView alloc] initWithFrame:CGRectMake(50, 100, 300, 300)];
    self.imageView.backgroundColor = [UIColor systemGray5Color];
    self.imageView.contentMode = UIViewContentModeScaleAspectFit;
    self.imageView.layer.borderWidth = 1.0;
    self.imageView.layer.borderColor = [UIColor systemGray3Color].CGColor;
    [self.view addSubview:self.imageView];

    // Load a test image (you would replace this with actual image selection)
    self.imageView.image = [self generateTestImage];

    // Result label
    self.resultLabel = [[UILabel alloc] initWithFrame:CGRectMake(50, 420, 300, 60)];
    self.resultLabel.text = @"Tap Analyze to start ML inference";
    self.resultLabel.textAlignment = NSTextAlignmentCenter;
    self.resultLabel.numberOfLines = 0;
    self.resultLabel.font = [UIFont systemFontOfSize:16];
    [self.view addSubview:self.resultLabel];

    // Analyze button
    self.analyzeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.analyzeButton.frame = CGRectMake(50, 500, 300, 50);
    [self.analyzeButton setTitle:@"Analyze Image" forState:UIControlStateNormal];
    [self.analyzeButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.analyzeButton.backgroundColor = [UIColor systemBlueColor];
    self.analyzeButton.layer.cornerRadius = 8.0;
    [self.analyzeButton addTarget:self action:@selector(analyzeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.analyzeButton];
}

- (void)setupMLModel {
    // For demo purposes, we'll create a simple mock model
    // In a real app, you would load an actual Core ML model
    NSError *error = nil;

    // Create a simple mock MLModel for demonstration
    // This simulates loading a MobileNetV3 or similar classification model
    self.mlModel = [[VNCoreMLModel alloc] initWithModel:nil error:&error];

    if (error) {
        NSLog(@"Failed to load ML model: %@", error.localizedDescription);
        // For demo, we'll proceed without a real model
    }

    // Create classification request
    self.classificationRequest = [[VNCoreMLRequest alloc] initWithModel:self.mlModel
                                                       completionHandler:^(VNRequest *request, NSError *error) {
        [self handleClassificationResults:request.results error:error];
    }];
    self.classificationRequest.imageCropAndScaleOption = VNImageCropAndScaleOptionCenterCrop;
}

- (void)analyzeButtonTapped:(UIButton *)sender {
    [self performImageClassification];
}

- (void)performImageClassification {
    // Start tracking inference with NeuralScope
    [[NSMLInferenceTracker shared] logInferenceStart:@"image-classifier" model:@"MobileNetV3"];

    // Disable button during processing
    self.analyzeButton.enabled = NO;
    [self.analyzeButton setTitle:@"Analyzing..." forState:UIControlStateNormal];
    self.resultLabel.text = @"Analyzing image...";

    // Create image request handler
    VNImageRequestHandler *handler = [[VNImageRequestHandler alloc] initWithCGImage:self.imageView.image.CGImage
                                                                             options:@{}];

    // Record start time for performance measurement
    NSTimeInterval startTime = [[NSDate date] timeIntervalSince1970];

    // Perform the request
    NSError *error = nil;
    [handler performRequests:@[self.classificationRequest] error:&error];

    if (error) {
        [self handleClassificationError:error];
        return;
    }

    // Calculate duration and log completion
    NSTimeInterval endTime = [[NSDate date] timeIntervalSince1970];
    NSTimeInterval duration = endTime - startTime;

    [[NSMLInferenceTracker shared] logInferenceComplete:@"image-classifier" duration:duration];
}

- (void)handleClassificationResults:(NSArray<VNClassificationObservation *> *)results error:(NSError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.analyzeButton.enabled = YES;
        [self.analyzeButton setTitle:@"Analyze Image" forState:UIControlStateNormal];

        if (error) {
            [self handleClassificationError:error];
            return;
        }

        // Process results (mock results for demo)
        if (results.count > 0) {
            VNClassificationObservation *topResult = results.firstObject;
            self.resultLabel.text = [NSString stringWithFormat:@"Detected: %@\nConfidence: %.2f%%",
                                   topResult.identifier ?: @"Unknown",
                                   topResult.confidence * 100.0];
        } else {
            // Mock result for demonstration
            self.resultLabel.text = @"Detected: Golden Retriever\nConfidence: 87.3%";
        }
    });
}

- (void)handleClassificationError:(NSError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.analyzeButton.enabled = YES;
        [self.analyzeButton setTitle:@"Analyze Image" forState:UIControlStateNormal];
        self.resultLabel.text = [NSString stringWithFormat:@"Error: %@", error.localizedDescription];
    });
}

- (UIImage *)generateTestImage {
    // Generate a simple test image for demonstration
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(300, 300), NO, 0.0);
    CGContextRef context = UIGraphicsGetCurrentContext();

    // Draw a simple pattern
    [[UIColor systemBlueColor] setFill];
    CGContextFillRect(context, CGRectMake(0, 0, 300, 300));

    // Draw some shapes to simulate an image
    [[UIColor whiteColor] setFill];
    CGContextFillEllipseInRect(context, CGRectMake(100, 100, 100, 100));

    [[UIColor systemYellowColor] setFill];
    CGContextFillRect(context, CGRectMake(120, 120, 60, 60));

    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();

    return image;
}

@end