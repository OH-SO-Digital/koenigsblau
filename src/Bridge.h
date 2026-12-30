#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN
@interface InkPDF : NSObject
@property(readonly) NSArray<NSData *> *streams;
@property(readonly) NSArray<NSNumber *> *streamRotations;
@property(readonly) NSArray<NSArray<NSNumber *> *> *pageStreams;
@property(readonly) NSString *problem;
- (instancetype)initWithData:(NSData *)data;
- (nullable NSData *)render:(NSDictionary<NSNumber *, NSData *> *)changes;
@end
NS_ASSUME_NONNULL_END
