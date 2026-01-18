#import "NSTelemetryPersistence.h"
#import "NSPerformanceEvent.h"
#import "NSMLInferenceEvent.h"
#import "NSSystemEvent.h"

@interface NSTelemetryPersistence ()

@property (nonatomic, strong) NSPersistentContainer *persistentContainer;
@property (nonatomic, strong) NSManagedObjectContext *backgroundContext;

@end

@implementation NSTelemetryPersistence

+ (NSTelemetryPersistence *)sharedPersistence {
    static NSTelemetryPersistence *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [self setupCoreDataStack];
    }
    return self;
}

- (void)setupCoreDataStack {
    self.persistentContainer = [[NSPersistentContainer alloc] initWithName:@"NeuralScope"];
    
    [self.persistentContainer loadPersistentStoresWithCompletionHandler:^(NSPersistentStoreDescription *storeDescription, NSError *error) {
        if (error) {
            NSLog(@"Failed to load Core Data stack: %@", error);
            return;
        }
        
        // Enable automatic lightweight migration
        storeDescription.shouldMigrateStoreAutomatically = YES;
        storeDescription.shouldInferMappingModelAutomatically = YES;
        
        // Configure for performance
        storeDescription.type = NSSQLiteStoreType;
        
        NSLog(@"Core Data stack loaded successfully");
    }];
    
    // Create background context
    self.backgroundContext = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];
    self.backgroundContext.persistentStoreCoordinator = self.persistentContainer.persistentStoreCoordinator;
    self.backgroundContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy;
}

- (void)initializePersistence {
    // Ensure the persistent stores are loaded
    [self.persistentContainer loadPersistentStoresWithCompletionHandler:^(NSPersistentStoreDescription *storeDescription, NSError *error) {
        if (error) {
            NSLog(@"Error initializing persistence: %@", error);
        } else {
            NSLog(@"NeuralScope persistence initialized");
        }
    }];
}

- (void)saveEvents:(NSArray<NSTelemetryEvent *> *)events {
    [self.backgroundContext performBlock:^{
        NSError *error = nil;
        
        for (NSTelemetryEvent *event in events) {
            [self insertEvent:event inContext:self.backgroundContext];
        }
        
        if ([self.backgroundContext hasChanges]) {
            if ([self.backgroundContext save:&error]) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.delegate persistenceManager:self didSaveEvents:events];
                });
            } else {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.delegate persistenceManager:self didFailToSaveWithError:error];
                });
            }
        }
    }];
}

- (void)insertEvent:(NSTelemetryEvent *)event inContext:(NSManagedObjectContext *)context {
    // Create managed object for the event
    NSManagedObject *managedEvent = [NSEntityDescription insertNewObjectForEntityForName:@"TelemetryEvent" inManagedObjectContext:context];
    
    [managedEvent setValue:[event.eventID UUIDString] forKey:@"eventID"];
    [managedEvent setValue:event.timestamp forKey:@"timestamp"];
    [managedEvent setValue:event.eventType forKey:@"eventType"];
    
    // Serialize metadata
    NSError *jsonError = nil;
    NSData *metadataData = [NSJSONSerialization dataWithJSONObject:event.metadata options:0 error:&jsonError];
    if (metadataData) {
        [managedEvent setValue:metadataData forKey:@"metadata"];
    }
    
    // Handle specific event types
    if ([event isKindOfClass:[NSPerformanceEvent class]]) {
        NSPerformanceEvent *perfEvent = (NSPerformanceEvent *)event;
        [managedEvent setValue:@(perfEvent.metricType) forKey:@"performanceMetricType"];
        [managedEvent setValue:@(perfEvent.value) forKey:@"performanceValue"];
        [managedEvent setValue:perfEvent.unit forKey:@"performanceUnit"];
    } else if ([event isKindOfClass:[NSMLInferenceEvent class]]) {
        NSMLInferenceEvent *mlEvent = (NSMLInferenceEvent *)event;
        [managedEvent setValue:@(mlEvent.inferenceEventType) forKey:@"mlInferenceEventType"];
        [managedEvent setValue:mlEvent.modelIdentifier forKey:@"mlModelIdentifier"];
        [managedEvent setValue:@(mlEvent.duration) forKey:@"mlDuration"];
    } else if ([event isKindOfClass:[NSSystemEvent class]]) {
        NSSystemEvent *sysEvent = (NSSystemEvent *)event;
        [managedEvent setValue:@(sysEvent.systemEventType) forKey:@"systemEventType"];
    }
}

- (void)fetchEventsWithPredicate:(nullable NSPredicate *)predicate
                 sortDescriptors:(nullable NSArray<NSSortDescriptor *> *)sortDescriptors
                      completion:(void (^)(NSArray<NSTelemetryEvent *> *events, NSError *error))completion {
    
    NSManagedObjectContext *context = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];
    context.persistentStoreCoordinator = self.persistentContainer.persistentStoreCoordinator;
    
    [context performBlock:^{
        NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:@"TelemetryEvent"];
        fetchRequest.predicate = predicate;
        fetchRequest.sortDescriptors = sortDescriptors;
        
        NSError *error = nil;
        NSArray *managedEvents = [context executeFetchRequest:fetchRequest error:&error];
        
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(@[], error);
            });
            return;
        }
        
        NSMutableArray<NSTelemetryEvent *> *events = [[NSMutableArray alloc] init];
        for (NSManagedObject *managedEvent in managedEvents) {
            NSTelemetryEvent *event = [self telemetryEventFromManagedObject:managedEvent];
            if (event) {
                [events addObject:event];
            }
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(events, nil);
        });
    }];
}

- (nullable NSTelemetryEvent *)telemetryEventFromManagedObject:(NSManagedObject *)managedObject {
    NSString *eventType = [managedObject valueForKey:@"eventType"];
    NSDictionary *metadata = @{};
    
    // Deserialize metadata
    NSData *metadataData = [managedObject valueForKey:@"metadata"];
    if (metadataData) {
        NSError *jsonError = nil;
        metadata = [NSJSONSerialization JSONObjectWithData:metadataData options:0 error:&jsonError];
        if (!metadata) metadata = @{};
    }
    
    // Create appropriate event subclass
    if ([eventType hasPrefix:@"performance."]) {
        NSNumber *metricType = [managedObject valueForKey:@"performanceMetricType"];
        NSNumber *value = [managedObject valueForKey:@"performanceValue"];
        NSString *unit = [managedObject valueForKey:@"performanceUnit"];
        
        if (metricType && value && unit) {
            return [[NSPerformanceEvent alloc] initWithMetricType:metricType.integerValue
                                                            value:value.doubleValue
                                                             unit:unit
                                                          context:nil];
        }
    } else if ([eventType hasPrefix:@"ml."]) {
        NSNumber *inferenceType = [managedObject valueForKey:@"mlInferenceEventType"];
        NSString *modelID = [managedObject valueForKey:@"mlModelIdentifier"];
        NSNumber *duration = [managedObject valueForKey:@"mlDuration"];
        
        if (inferenceType && modelID) {
            return [[NSMLInferenceEvent alloc] initWithInferenceEventType:inferenceType.integerValue
                                                           modelIdentifier:modelID
                                                                  duration:duration ? duration.doubleValue : 0
                                                         inferenceMetadata:metadata];
        }
    } else if ([eventType hasPrefix:@"system."]) {
        NSNumber *systemType = [managedObject valueForKey:@"systemEventType"];
        if (systemType) {
            return [[NSSystemEvent alloc] initWithSystemEventType:systemType.integerValue
                                                      systemData:metadata];
        }
    }
    
    // Fallback to base event
    return [[NSTelemetryEvent alloc] initWithEventType:eventType metadata:metadata];
}

- (void)deleteEventsOlderThan:(NSDate *)date completion:(void (^)(NSUInteger deletedCount, NSError *error))completion {
    [self.backgroundContext performBlock:^{
        NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:@"TelemetryEvent"];
        fetchRequest.predicate = [NSPredicate predicateWithFormat:@"timestamp < %@", date];
        
        NSError *error = nil;
        NSArray *eventsToDelete = [self.backgroundContext executeFetchRequest:fetchRequest error:&error];
        
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(0, error);
            });
            return;
        }
        
        for (NSManagedObject *event in eventsToDelete) {
            [self.backgroundContext deleteObject:event];
        }
        
        if ([self.backgroundContext save:&error]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(eventsToDelete.count, nil);
            });
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(0, error);
            });
        }
    }];
}

- (void)storageStatisticsWithCompletion:(void (^)(NSDictionary *stats, NSError *error))completion {
    [self.backgroundContext performBlock:^{
        NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:@"TelemetryEvent"];
        
        NSError *error = nil;
        NSUInteger totalEvents = [self.backgroundContext countForFetchRequest:fetchRequest error:&error];
        
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(nil, error);
            });
            return;
        }
        
        // Get date range
        NSFetchRequest *dateRequest = [NSFetchRequest fetchRequestWithEntityName:@"TelemetryEvent"];
        dateRequest.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"timestamp" ascending:YES]];
        dateRequest.fetchLimit = 1;
        
        NSArray *oldestEvents = [self.backgroundContext executeFetchRequest:dateRequest error:&error];
        NSDate *oldestDate = oldestEvents.firstObject ? [oldestEvents.firstObject valueForKey:@"timestamp"] : nil;
        
        dateRequest.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"timestamp" ascending:NO]];
        NSArray *newestEvents = [self.backgroundContext executeFetchRequest:dateRequest error:&error];
        NSDate *newestDate = newestEvents.firstObject ? [newestEvents.firstObject valueForKey:@"timestamp"] : nil;
        
        NSDictionary *stats = @{
            @"totalEvents": @(totalEvents),
            @"oldestEventDate": oldestDate ?: [NSNull null],
            @"newestEventDate": newestDate ?: [NSNull null]
        };
        
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(stats, nil);
        });
    }];
}

@end