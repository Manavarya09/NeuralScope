#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#import "NSTelemetryEvent.h"

NS_ASSUME_NONNULL_BEGIN

@protocol NSTelemetryPersistenceDelegate <NSObject>
@optional
- (void)persistenceManager:(NSTelemetryPersistence *)manager didSaveEvents:(NSArray<NSTelemetryEvent *> *)events;
- (void)persistenceManager:(NSTelemetryPersistence *)manager didFailToSaveWithError:(NSError *)error;
@end

/// Manages persistence of telemetry data using Core Data
@interface NSTelemetryPersistence : NSObject

/// Delegate for persistence events
@property (nonatomic, weak, nullable) id<NSTelemetryPersistenceDelegate> delegate;

/// Shared singleton instance
@property (class, readonly, strong) NSTelemetryPersistence *sharedPersistence;

/// Core Data persistent container
@property (nonatomic, readonly, strong) NSPersistentContainer *persistentContainer;

/// Background context for saving data
@property (nonatomic, readonly, strong) NSManagedObjectContext *backgroundContext;

/// Initialize persistence (call once at app startup)
- (void)initializePersistence;

/// Save telemetry events asynchronously
- (void)saveEvents:(NSArray<NSTelemetryEvent *> *)events;

/// Fetch events with predicate and sort descriptors
- (void)fetchEventsWithPredicate:(nullable NSPredicate *)predicate
                 sortDescriptors:(nullable NSArray<NSSortDescriptor *> *)sortDescriptors
                      completion:(void (^)(NSArray<NSTelemetryEvent *> *events, NSError *error))completion;

/// Delete events older than specified date
- (void)deleteEventsOlderThan:(NSDate *)date completion:(void (^)(NSUInteger deletedCount, NSError *error))completion;

/// Get storage statistics
- (void)storageStatisticsWithCompletion:(void (^)(NSDictionary *stats, NSError *error))completion;

@end

NS_ASSUME_NONNULL_END