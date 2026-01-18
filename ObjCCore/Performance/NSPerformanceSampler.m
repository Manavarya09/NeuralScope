#import "NSPerformanceSampler.h"
#import <mach/mach.h>
#import <mach/task_info.h>
#import <mach/thread_info.h>
#import <mach/vm_statistics.h>
#import <mach/mach_types.h>
#import <sys/sysctl.h>

@interface NSPerformanceSampler ()

@property (nonatomic, assign) BOOL sampling;
@property (nonatomic, strong) NSTimer *samplingTimer;
@property (nonatomic, assign) NSTimeInterval lastCPUTime;

@end

@implementation NSPerformanceSampler

+ (NSPerformanceSampler *)sharedSampler {
    static NSPerformanceSampler *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _samplingInterval = 1.0;
        _sampling = NO;
        _lastCPUTime = 0;
    }
    return self;
}

- (void)startSampling {
    if (self.sampling) return;
    
    self.sampling = YES;
    
    // Start timer on main thread for UI responsiveness monitoring
    dispatch_async(dispatch_get_main_queue(), ^{
        self.samplingTimer = [NSTimer scheduledTimerWithTimeInterval:self.samplingInterval
                                                             target:self
                                                           selector:@selector(performSampling)
                                                           userInfo:nil
                                                            repeats:YES];
    });
}

- (void)stopSampling {
    if (!self.sampling) return;
    
    self.sampling = NO;
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.samplingTimer invalidate];
        self.samplingTimer = nil;
    });
}

- (void)sampleNow {
    [self performSampling];
}

- (void)performSampling {
    // Sample all metrics asynchronously to avoid blocking
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        [self sampleCPUMetrics];
        [self sampleMemoryMetrics];
        [self sampleThreadMetrics];
        [self sampleGCDMetrics];
    });
}

#pragma mark - CPU Sampling

- (void)sampleCPUMetrics {
    double cpuUsage = [self currentCPUUsage];
    if (cpuUsage >= 0) {
        NSPerformanceEvent *event = [[NSPerformanceEvent alloc] initWithMetricType:NSPerformanceMetricTypeCPUUsage
                                                                             value:cpuUsage
                                                                              unit:@"percent"
                                                                           context:nil];
        [self notifyDelegateWithEvent:event];
    }
}

- (double)currentCPUUsage {
    kern_return_t kr;
    thread_array_t thread_list;
    mach_msg_type_number_t thread_count;
    
    kr = task_threads(mach_task_self(), &thread_list, &thread_count);
    if (kr != KERN_SUCCESS) {
        return -1.0;
    }
    
    double totalUsage = 0.0;
    for (mach_msg_type_number_t i = 0; i < thread_count; i++) {
        thread_info_data_t thread_info;
        mach_msg_type_number_t thread_info_count = THREAD_INFO_MAX;
        
        kr = thread_info(thread_list[i], THREAD_BASIC_INFO, (thread_info_t)thread_info, &thread_info_count);
        if (kr == KERN_SUCCESS) {
            thread_basic_info_t basic_info = (thread_basic_info_t)thread_info;
            if (!(basic_info->flags & TH_FLAGS_IDLE)) {
                totalUsage += basic_info->cpu_usage / (double)TH_USAGE_SCALE * 100.0;
            }
        }
    }
    
    vm_deallocate(mach_task_self(), (vm_offset_t)thread_list, thread_count * sizeof(thread_t));
    
    return totalUsage;
}

#pragma mark - Memory Sampling

- (void)sampleMemoryMetrics {
    double memoryUsage = [self currentMemoryUsage];
    if (memoryUsage >= 0) {
        NSPerformanceEvent *event = [[NSPerformanceEvent alloc] initWithMetricType:NSPerformanceMetricTypeMemoryUsage
                                                                             value:memoryUsage
                                                                              unit:@"MB"
                                                                           context:nil];
        [self notifyDelegateWithEvent:event];
    }
}

- (double)currentMemoryUsage {
    task_vm_info_data_t vmInfo;
    mach_msg_type_number_t count = TASK_VM_INFO_COUNT;
    
    kern_return_t result = task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&vmInfo, &count);
    if (result != KERN_SUCCESS) {
        return -1.0;
    }
    
    return (double)vmInfo.phys_footprint / (1024 * 1024); // Convert to MB
}

#pragma mark - Thread Sampling

- (void)sampleThreadMetrics {
    int threadCount = [self currentThreadCount];
    if (threadCount >= 0) {
        NSPerformanceEvent *event = [[NSPerformanceEvent alloc] initWithMetricType:NSPerformanceMetricTypeThreadCount
                                                                             value:threadCount
                                                                              unit:@"count"
                                                                           context:nil];
        [self notifyDelegateWithEvent:event];
    }
}

- (int)currentThreadCount {
    thread_array_t thread_list;
    mach_msg_type_number_t thread_count;
    
    kern_return_t kr = task_threads(mach_task_self(), &thread_list, &thread_count);
    if (kr != KERN_SUCCESS) {
        return -1;
    }
    
    vm_deallocate(mach_task_self(), (vm_offset_t)thread_list, thread_count * sizeof(thread_t));
    
    return (int)thread_count;
}

#pragma mark - GCD Queue Sampling

- (void)sampleGCDMetrics {
    // Note: GCD queue depth sampling is complex and may not be directly accessible
    // This is a simplified implementation
    NSDictionary *context = @{
        @"note": @"GCD queue depth sampling requires private APIs or estimation"
    };
    
    NSPerformanceEvent *event = [[NSPerformanceEvent alloc] initWithMetricType:NSPerformanceMetricTypeGCDQueueDepth
                                                                         value:0
                                                                          unit:@"count"
                                                                       context:context];
    [self notifyDelegateWithEvent:event];
}

#pragma mark - Delegate Notification

- (void)notifyDelegateWithEvent:(NSPerformanceEvent *)event {
    [self.delegate performanceSampler:self didCaptureEvent:event];
}

@end