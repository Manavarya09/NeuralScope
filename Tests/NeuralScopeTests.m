#import <XCTest/XCTest.h>
#import "NSNeuralScopeEngine.h"
#import "NSTelemetryEvent.h"
#import "NSDiagnosticsEngine.h"

@interface NeuralScopeTests : XCTestCase

@property (nonatomic, strong) NSNeuralScopeEngine *engine;

@end

@implementation NeuralScopeTests

- (void)setUp {
    [super setUp];
    self.engine = [[NSNeuralScopeEngine alloc] init];
}

- (void)tearDown {
    self.engine = nil;
    [super tearDown];
}

- (void)testEngineInitialization {
    XCTAssertNotNil(self.engine);
    XCTAssertNotNil(self.engine.systemMonitor);
    XCTAssertNotNil(self.engine.performanceSampler);
    XCTAssertNotNil(self.engine.mlTracker);
    XCTAssertNotNil(self.engine.diagnosticsEngine);
    XCTAssertNotNil(self.engine.persistence);
}

- (void)testTelemetryEventCreation {
    NSTelemetryEvent *event = [[NSTelemetryEvent alloc] initWithEventType:@"test.event"
                                                                  metadata:@{@"key": @"value"}];
    
    XCTAssertNotNil(event);
    XCTAssertNotNil(event.eventID);
    XCTAssertNotNil(event.timestamp);
    XCTAssertEqualObjects(event.eventType, @"test.event");
    XCTAssertEqualObjects(event.metadata[@"key"], @"value");
}

- (void)testPerformanceEventCreation {
    NSPerformanceEvent *event = [[NSPerformanceEvent alloc] initWithMetricType:NSPerformanceMetricTypeCPUUsage
                                                                         value:75.5
                                                                          unit:@"percent"
                                                                       context:nil];
    
    XCTAssertNotNil(event);
    XCTAssertEqual(event.metricType, NSPerformanceMetricTypeCPUUsage);
    XCTAssertEqual(event.value, 75.5);
    XCTAssertEqualObjects(event.unit, @"percent");
}

- (void)testDiagnosticsEngineAnalysis {
    NSDiagnosticsEngine *diagnostics = [NSDiagnosticsEngine sharedEngine];
    
    // Create some mock performance events with high CPU usage
    NSMutableArray *events = [NSMutableArray array];
    for (int i = 0; i < 20; i++) {
        NSPerformanceEvent *event = [[NSPerformanceEvent alloc] initWithMetricType:NSPerformanceMetricTypeCPUUsage
                                                                             value:95.0 + (double)(arc4random_uniform(10))
                                                                              unit:@"percent"
                                                                           context:nil];
        [events addObject:event];
    }
    
    [diagnostics analyzeEvents:events];
    
    // Allow some time for analysis
    XCTestExpectation *expectation = [self expectationWithDescription:@"Analysis completion"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [expectation fulfill];
    });
    
    [self waitForExpectationsWithTimeout:2.0 handler:nil];
    
    // Check if insights were generated
    NSArray *insights = [diagnostics recentInsightsWithLimit:10];
    XCTAssertGreaterThan(insights.count, 0);
}

@end