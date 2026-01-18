//
//  MLExampleViewController.h
//  NeuralScope
//
//  Created by NeuralScope Team on 2026-01-18.
//  Copyright © 2026 NeuralScope. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreML/CoreML.h>
#import <Vision/Vision.h>

NS_ASSUME_NONNULL_BEGIN

@interface MLExampleViewController : UIViewController

@property (nonatomic, strong) VNCoreMLModel *mlModel;
@property (nonatomic, strong) VNCoreMLRequest *classificationRequest;

@end

NS_ASSUME_NONNULL_END