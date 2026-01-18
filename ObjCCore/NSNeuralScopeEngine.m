#import "NSNeuralScopeEngine.h"

@interface NSNeuralScopeEngine ()

@property (nonatomic, assign) BOOL monitoring;
@property (nonatomic, strong) NSMutableArray<NSTelemetryEvent *> *eventBuffer;
@property (nonatomic, strong) dispatch_queue_t bufferQueue;

@end

@implementation NSNeuralScopeEngine

+ (NSNeuralScopeEngine *)sharedEngine {
    static NSNeuralScopeEngine *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _monitoring = NO;
        _systemMonitor = [NSSystemEventMonitor sharedMonitor];
        _performanceSampler = [NSPerformanceSampler sharedSampler];
        _mlTracker = [NSMLInferenceTracker sharedTracker];
        _diagnosticsEngine = [NSDiagnosticsEngine sharedEngine];
        _persistence = [NSTelemetryPersistence sharedPersistence];
        
        _eventBuffer = [[NSMutableArray alloc] init];
        _bufferQueue = dispatch_queue_create("com.neuralscope.buffer", DISPATCH_QUEUE_SERIAL);
        
        [self setupComponentDelegates];
    }
    return self;
}

- (void)setupComponentDelegates {
    self.systemMonitor.delegate = self;
    self.performanceSampler.delegate = self;
    self.mlTracker.delegate = self;
    self.diagnosticsEngine.delegate = self;
    self.persistence.delegate = self;
}

- (void)startMonitoring {
    if (self.monitoring) return;
    
    self.monitoring = YES;
    
    // Initialize persistence
    [self.persistence initializePersistence];
    
    // Start all monitors
    [self.systemMonitor startMonitoring];
    [self.performanceSampler startSampling];
    [self.mlTracker startTracking];
    [self.diagnosticsEngine startEngine];
    
    NSLog(@"NeuralScope monitoring started");
}

- (void)stopMonitoring {
    if (!self.monitoring) return;
    
    self.monitoring = NO;
    
    // Stop all monitors
    [self.systemMonitor stopMonitoring];
    [self.performanceSampler stopSampling];
    [self.mlTracker stopTracking];
    [self.diagnosticsEngine stopEngine];
    
    // Flush any remaining events
    [self flushEventBuffer];
    
    NSLog(@"NeuralScope monitoring stopped");
}

- (void)analyzeNow {
    dispatch_async(self.bufferQueue, ^{
        NSArray *eventsToAnalyze = [self.eventBuffer copy];
        [self.eventBuffer removeAllObjects];
        
        if (eventsToAnalyze.count > 0) {
            [self.diagnosticsEngine analyzeEvents:eventsToAnalyze];
        }
    });
}

- (NSArray<NSDiagnosticInsight *> *)recentInsightsWithLimit:(NSUInteger)limit {
    return [self.diagnosticsEngine recentInsightsWithLimit:limit];
}

#pragma mark - Event Buffering

- (void)bufferEvent:(NSTelemetryEvent *)event {
    dispatch_async(self.bufferQueue, ^{
        [self.eventBuffer addObject:event];
        
        // Auto-flush when buffer gets large
        if (self.eventBuffer.count >= 100) {
            [self flushEventBuffer];
        }
        
        // Periodic analysis
        static dispatch_once_t onceToken;
        static dispatch_source_t timer;
        dispatch_once(&onceToken, ^{
            timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, self.bufferQueue);
            dispatch_source_set_timer(timer, dispatch_time(DISPATCH_TIME_NOW, 30 * NSEC_PER_SEC), 30 * NSEC_PER_SEC, 1 * NSEC_PER_SEC);
            dispatch_source_set_event_handler(timer, ^{
                [self flushEventBuffer];
            });
            dispatch_resume(timer);
        });
    });
}

- (void)flushEventBuffer {
    NSArray *eventsToFlush = [self.eventBuffer copy];
    [self.eventBuffer removeAllObjects];
    
    if (eventsToFlush.count > 0) {
        // Save to persistence
        [self.persistence saveEvents:eventsToFlush];
        
        // Send to diagnostics
        [self.diagnosticsEngine analyzeEvents:eventsToFlush];
    }
}

#pragma mark - Delegate Implementations

- (void)systemEventMonitor:(NSSystemEventMonitor *)monitor didCaptureEvent:(NSSystemEvent *)event {
    [self bufferEvent:event];
    [self.delegate neuralScopeEngine:self didCaptureEvent:event];
}

- (void)performanceSampler:(NSPerformanceSampler *)sampler didCaptureEvent:(NSPerformanceEvent *)event {
    [self bufferEvent:event];
    [self.delegate neuralScopeEngine:self didCaptureEvent:event];
}

- (void)mlInferenceTracker:(NSMLInferenceTracker *)tracker didCaptureEvent:(NSMLInferenceEvent *)event {
    [self bufferEvent:event];
    [self.delegate neuralScopeEngine:self didCaptureEvent:event];
}

- (void)diagnosticsEngine:(NSDiagnosticsEngine *)engine didGenerateInsight:(NSDiagnosticInsight *)insight {
    [self.delegate neuralScopeEngine:self didGenerateInsight:insight];
}

- (void)persistenceManager:(NSTelemetryPersistence *)manager didSaveEvents:(NSArray<NSTelemetryEvent *> *)events {
    // Events saved successfully
    NSLog(@"Saved %lu events to persistence", (unsigned long)events.count);
}

- (void)persistenceManager:(NSTelemetryPersistence *)manager didFailToSaveWithError:(NSError *)error {
    NSLog(@"Failed to save events: %@", error);
}

@end