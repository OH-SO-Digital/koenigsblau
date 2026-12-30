#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN
@interface InkPDF : NSObject
@property(readonly) NSArray<NSData *> *streams;
@property(readonly) NSArray<NSArray<NSNumber *> *> *streamRotations;
@property(readonly) NSArray<NSArray<NSNumber *> *> *pageStreams;
@property(readonly) NSArray<NSNumber *> *signatureFields;
@property(readonly) NSString *problem;
- (instancetype)initWithData:(NSData *)data;
- (nullable NSData *)render:(NSDictionary<NSNumber *, NSData *> *)changes;
- (nullable NSData *)render:(NSDictionary<NSNumber *, NSData *> *)changes
                  placements:(NSDictionary<NSNumber *, NSString *> *)placements
                       stamp:(NSData *)stamp;
@end
NS_ASSUME_NONNULL_END
