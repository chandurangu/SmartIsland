#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MediaRemoteBridgeObjC : NSObject

+ (instancetype)sharedBridge;

- (void)getNowPlayingInfoWithCompletion:
    (void (^)(NSDictionary * _Nullable info))completion;

@end

NS_ASSUME_NONNULL_END
