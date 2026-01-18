#import <Foundation/Foundation.h>
#import "NSTelemetryEvent.h"

NS_ASSUME_NONNULL_BEGIN

/// Represents a diagnostic insight or anomaly detection
@interface NSDiagnosticInsight : NSObject

/// Unique identifier for the insight
@property (nonatomic, readonly, strong) NSUUID *insightID;

/// Timestamp when insight was generated
@property (nonatomic, readonly, strong) NSDate *timestamp;

/// Severity level
typedef NS_ENUM(NSInteger, NSDiagnosticSeverity) {
    NSDiagnosticSeverityInfo,
    NSDiagnosticSeverityWarning,
    NSDiagnosticSeverityCritical
};

@property (nonatomic, readonly) NSDiagnosticSeverity severity;

/// Human-readable title
@property (nonatomic, readonly, copy) NSString *title;

/// Detailed description
@property (nonatomic, readonly, copy) NSString *description;

/// Related telemetry events that led to this insight
@property (nonatomic, readonly, strong) NSArray<NSTelemetryEvent *> *relatedEvents;

/// Suggested actions or recommendations
@property (nonatomic, readonly, strong) NSArray<NSString *> *recommendations;

/// Confidence score (0.0 to 1.0)
@property (nonatomic, readonly) double confidence;

- (instancetype)initWithSeverity:(NSDiagnosticSeverity)severity
                           title:(NSString *)title
                     description:(NSString *)description
                   relatedEvents:(NSArray<NSTelemetryEvent *> *)events
                 recommendations:(NSArray<NSString *> *)recommendations
                      confidence:(double)confidence;

@end

@protocol NSDiagnosticsEngineDelegate <NSObject>
@optional
- (void)diagnosticsEngine:(NSDiagnosticsEngine *)engine didGenerateInsight:(NSDiagnosticInsight *)insight;
@end

/// Analyzes telemetry data to generate insights and detect anomalies
@interface NSDiagnosticsEngine : NSObject

/// Delegate for receiving generated insights
@property (nonatomic, weak, nullable) id<NSDiagnosticsEngineDelegate> delegate;

/// Shared singleton instance
@property (class, readonly, strong) NSDiagnosticsEngine *sharedEngine;

/// Start the diagnostics engine
- (void)startEngine;

/// Stop the diagnostics engine
- (void)stopEngine;

/// Check if engine is running
@property (nonatomic, readonly, getter=isRunning) BOOL running;

/// Analyze a batch of telemetry events
- (void)analyzeEvents:(NSArray<NSTelemetryEvent *> *)events;

/// Get recent insights
- (NSArray<NSDiagnosticInsight *> *)recentInsightsWithLimit:(NSUInteger)limit;

@end

NS_ASSUME_NONNULL_END