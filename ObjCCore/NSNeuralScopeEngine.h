#import <Foundation/Foundation.h>
#import "NSSystemEventMonitor.h"
#import "NSPerformanceSampler.h"
#import "NSMLInferenceTracker.h"
#import "NSDiagnosticsEngine.h"
#import "NSTelemetryPersistence.h"

NS_ASSUME_NONNULL_BEGIN

@protocol NSNeuralScopeEngineDelegate <NSObject>
@optional
- (void)neuralScopeEngine:(NSNeuralScopeEngine *)engine didCaptureEvent:(NSTelemetryEvent *)event;
- (void)neuralScopeEngine:(NSNeuralScopeEngine *)engine didGenerateInsight:(NSDiagnosticInsight *)insight;
@end

/// Central engine coordinating all NeuralScope components
@interface NSNeuralScopeEngine : NSObject <
    NSSystemEventMonitorDelegate,
    NSPerformanceSamplerDelegate,
    NSMLInferenceTrackerDelegate,
    NSDiagnosticsEngineDelegate,
    NSTelemetryPersistenceDelegate
>

/// Delegate for engine events
@property (nonatomic, weak, nullable) id<NSNeuralScopeEngineDelegate> delegate;

/// Shared singleton instance
@property (class, readonly, strong) NSNeuralScopeEngine *sharedEngine;

/// Component accessors
@property (nonatomic, readonly, strong) NSSystemEventMonitor *systemMonitor;
@property (nonatomic, readonly, strong) NSPerformanceSampler *performanceSampler;
@property (nonatomic, readonly, strong) NSMLInferenceTracker *mlTracker;
@property (nonatomic, readonly, strong) NSDiagnosticsEngine *diagnosticsEngine;
@property (nonatomic, readonly, strong) NSTelemetryPersistence *persistence;

/// Start all monitoring and analysis
- (void)startMonitoring;

/// Stop all monitoring and analysis
- (void)stopMonitoring;

/// Check if monitoring is active
@property (nonatomic, readonly, getter=isMonitoring) BOOL monitoring;

/// Manually trigger analysis of buffered events
- (void)analyzeNow;

/// Get recent insights
- (NSArray<NSDiagnosticInsight *> *)recentInsightsWithLimit:(NSUInteger)limit;

@end

NS_ASSUME_NONNULL_END