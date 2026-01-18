#import "NSDiagnosticsEngine.h"
#import "NSPerformanceEvent.h"
#import "NSMLInferenceEvent.h"
#import "NSSystemEvent.h"

@interface NSDiagnosticsEngine ()

@property (nonatomic, assign) BOOL running;
@property (nonatomic, strong) dispatch_queue_t analysisQueue;
@property (nonatomic, strong) NSMutableArray<NSDiagnosticInsight *> *insights;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSMutableArray<NSTelemetryEvent *> *> *eventBuffers;

@end

@implementation NSDiagnosticsEngine

+ (NSDiagnosticsEngine *)sharedEngine {
    static NSDiagnosticsEngine *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _running = NO;
        _analysisQueue = dispatch_queue_create("com.neuralscope.diagnostics", DISPATCH_QUEUE_SERIAL);
        _insights = [[NSMutableArray alloc] init];
        _eventBuffers = [[NSMutableDictionary alloc] init];
    }
    return self;
}

- (void)startEngine {
    if (self.running) return;
    self.running = YES;
}

- (void)stopEngine {
    if (!self.running) return;
    self.running = NO;
}

- (void)analyzeEvents:(NSArray<NSTelemetryEvent *> *)events {
    if (!self.running) return;
    
    dispatch_async(self.analysisQueue, ^{
        [self bufferEvents:events];
        [self performAnalysis];
    });
}

- (void)bufferEvents:(NSArray<NSTelemetryEvent *> *)events {
    for (NSTelemetryEvent *event in events) {
        NSString *eventType = event.eventType;
        if (!self.eventBuffers[eventType]) {
            self.eventBuffers[eventType] = [[NSMutableArray alloc] init];
        }
        
        NSMutableArray *buffer = self.eventBuffers[eventType];
        [buffer addObject:event];
        
        // Keep only recent events (last 1000 per type)
        if (buffer.count > 1000) {
            [buffer removeObjectsInRange:NSMakeRange(0, buffer.count - 1000)];
        }
    }
}

- (void)performAnalysis {
    [self analyzePerformanceBottlenecks];
    [self analyzeMemoryPressure];
    [self analyzeMLInferencePatterns];
    [self analyzeSystemStability];
}

#pragma mark - Performance Analysis

- (void)analyzePerformanceBottlenecks {
    NSArray *cpuEvents = [self recentEventsForType:@"performance.cpu.usage" limit:50];
    if (cpuEvents.count < 10) return;
    
    double avgCPU = [self averageValueFromPerformanceEvents:cpuEvents];
    double maxCPU = [self maxValueFromPerformanceEvents:cpuEvents];
    
    if (maxCPU > 90.0) {
        NSString *title = @"High CPU Usage Detected";
        NSString *description = [NSString stringWithFormat:@"CPU usage peaked at %.1f%% with average of %.1f%%", maxCPU, avgCPU];
        NSArray *recommendations = @[
            @"Check for infinite loops or heavy computations on main thread",
            @"Consider moving CPU-intensive tasks to background threads",
            @"Profile with Instruments CPU profiler"
        ];
        
        NSDiagnosticInsight *insight = [[NSDiagnosticInsight alloc] initWithSeverity:NSDiagnosticSeverityWarning
                                                                               title:title
                                                                         description:description
                                                                       relatedEvents:cpuEvents
                                                                     recommendations:recommendations
                                                                          confidence:0.85];
        [self addInsight:insight];
    }
}

- (void)analyzeMemoryPressure {
    NSArray *memoryEvents = [self recentEventsForType:@"performance.memory.usage" limit:50];
    if (memoryEvents.count < 10) return;
    
    double avgMemory = [self averageValueFromPerformanceEvents:memoryEvents];
    double maxMemory = [self maxValueFromPerformanceEvents:memoryEvents];
    
    // Check for memory warnings in system events
    NSArray *memoryWarnings = [self recentEventsForType:@"system.memory.warning" limit:10];
    
    if (memoryWarnings.count > 0 || maxMemory > 500) { // 500MB threshold
        NSString *title = @"Memory Pressure Detected";
        NSString *description = [NSString stringWithFormat:@"Memory usage peaked at %.1fMB with %lu warnings", maxMemory, (unsigned long)memoryWarnings.count];
        NSArray *recommendations = @[
            @"Check for memory leaks using Instruments",
            @"Implement image downsampling for large assets",
            @"Use autorelease pools for large data processing"
        ];
        
        NSDiagnosticInsight *insight = [[NSDiagnosticInsight alloc] initWithSeverity:NSDiagnosticSeverityCritical
                                                                               title:title
                                                                         description:description
                                                                       relatedEvents:[memoryEvents arrayByAddingObjectsFromArray:memoryWarnings]
                                                                     recommendations:recommendations
                                                                          confidence:0.9];
        [self addInsight:insight];
    }
}

#pragma mark - ML Inference Analysis

- (void)analyzeMLInferencePatterns {
    NSArray *inferenceEvents = [self recentEventsForType:@"ml.inference.complete" limit:100];
    if (inferenceEvents.count < 5) return;
    
    // Analyze inference durations
    NSMutableArray *durations = [[NSMutableArray alloc] init];
    for (NSMLInferenceEvent *event in inferenceEvents) {
        if ([event isKindOfClass:[NSMLInferenceEvent class]] && event.duration > 0) {
            [durations addObject:@(event.duration)];
        }
    }
    
    if (durations.count > 0) {
        double avgDuration = [self averageFromNumberArray:durations];
        double maxDuration = [self maxFromNumberArray:durations];
        
        if (maxDuration > 1000) { // 1 second threshold
            NSString *title = @"Slow ML Inference Detected";
            NSString *description = [NSString stringWithFormat:@"ML inference taking up to %.0fms (avg %.0fms)", maxDuration, avgDuration];
            NSArray *recommendations = @[
                @"Consider model optimization or quantization",
                @"Check input data preprocessing overhead",
                @"Profile Core ML performance with Instruments"
            ];
            
            NSDiagnosticInsight *insight = [[NSDiagnosticInsight alloc] initWithSeverity:NSDiagnosticSeverityWarning
                                                                                   title:title
                                                                             description:description
                                                                           relatedEvents:inferenceEvents
                                                                         recommendations:recommendations
                                                                              confidence:0.8];
            [self addInsight:insight];
        }
    }
}

#pragma mark - System Stability Analysis

- (void)analyzeSystemStability {
    NSArray *thermalEvents = [self recentEventsForType:@"system.thermal.change" limit:20];
    if (thermalEvents.count > 0) {
        // Check for thermal throttling
        BOOL hasThrottling = NO;
        for (NSSystemEvent *event in thermalEvents) {
            if ([event isKindOfClass:[NSSystemEvent class]]) {
                NSNumber *thermalState = event.systemData[@"thermalState"];
                if (thermalState.integerValue >= 2) { // NSProcessInfoThermalStateSerious or higher
                    hasThrottling = YES;
                    break;
                }
            }
        }
        
        if (hasThrottling) {
            NSString *title = @"Thermal Throttling Active";
            NSString *description = @"Device is experiencing thermal pressure, which may affect performance";
            NSArray *recommendations = @[
                @"Reduce CPU-intensive operations",
                @"Allow device to cool down",
                @"Check for background processes consuming resources"
            ];
            
            NSDiagnosticInsight *insight = [[NSDiagnosticInsight alloc] initWithSeverity:NSDiagnosticSeverityWarning
                                                                                   title:title
                                                                             description:description
                                                                           relatedEvents:thermalEvents
                                                                         recommendations:recommendations
                                                                              confidence:0.95];
            [self addInsight:insight];
        }
    }
}

#pragma mark - Helper Methods

- (NSArray<NSTelemetryEvent *> *)recentEventsForType:(NSString *)eventType limit:(NSUInteger)limit {
    NSMutableArray *buffer = self.eventBuffers[eventType];
    if (!buffer || buffer.count == 0) return @[];
    
    NSUInteger count = MIN(limit, buffer.count);
    return [buffer subarrayWithRange:NSMakeRange(buffer.count - count, count)];
}

- (double)averageValueFromPerformanceEvents:(NSArray *)events {
    if (events.count == 0) return 0.0;
    
    double sum = 0.0;
    for (NSPerformanceEvent *event in events) {
        if ([event isKindOfClass:[NSPerformanceEvent class]]) {
            sum += event.value;
        }
    }
    return sum / events.count;
}

- (double)maxValueFromPerformanceEvents:(NSArray *)events {
    double max = 0.0;
    for (NSPerformanceEvent *event in events) {
        if ([event isKindOfClass:[NSPerformanceEvent class]]) {
            max = MAX(max, event.value);
        }
    }
    return max;
}

- (double)averageFromNumberArray:(NSArray<NSNumber *> *)numbers {
    if (numbers.count == 0) return 0.0;
    
    double sum = 0.0;
    for (NSNumber *num in numbers) {
        sum += num.doubleValue;
    }
    return sum / numbers.count;
}

- (double)maxFromNumberArray:(NSArray<NSNumber *> *)numbers {
    double max = 0.0;
    for (NSNumber *num in numbers) {
        max = MAX(max, num.doubleValue);
    }
    return max;
}

- (void)addInsight:(NSDiagnosticInsight *)insight {
    [self.insights addObject:insight];
    
    // Keep only recent insights (last 100)
    if (self.insights.count > 100) {
        [self.insights removeObjectsInRange:NSMakeRange(0, self.insights.count - 100)];
    }
    
    // Notify delegate
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.delegate diagnosticsEngine:self didGenerateInsight:insight];
    });
}

- (NSArray<NSDiagnosticInsight *> *)recentInsightsWithLimit:(NSUInteger)limit {
    NSUInteger count = MIN(limit, self.insights.count);
    return [self.insights subarrayWithRange:NSMakeRange(self.insights.count - count, count)];
}

@end

#pragma mark - NSDiagnosticInsight Implementation

@implementation NSDiagnosticInsight

- (instancetype)initWithSeverity:(NSDiagnosticSeverity)severity
                           title:(NSString *)title
                     description:(NSString *)description
                   relatedEvents:(NSArray<NSTelemetryEvent *> *)events
                 recommendations:(NSArray<NSString *> *)recommendations
                      confidence:(double)confidence {
    self = [super init];
    if (self) {
        _insightID = [NSUUID UUID];
        _timestamp = [NSDate date];
        _severity = severity;
        _title = [title copy];
        _description = [description copy];
        _relatedEvents = [events copy];
        _recommendations = [recommendations copy];
        _confidence = confidence;
    }
    return self;
}

@end