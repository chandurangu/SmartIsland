#import "MediaRemoteBridge.h"
#import <dlfcn.h>

typedef void (*MRMediaRemoteGetNowPlayingInfoFunction)(
    dispatch_queue_t queue,
    void (^completion)(CFDictionaryRef information)
);

@implementation MediaRemoteBridgeObjC

+ (instancetype)sharedBridge
{
    static MediaRemoteBridgeObjC *bridge = nil;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        bridge = [[MediaRemoteBridgeObjC alloc] init];
    });

    return bridge;
}

- (void)getNowPlayingInfoWithCompletion:
    (void (^)(NSDictionary * _Nullable info))completion
{
    static void *mediaRemoteHandle = NULL;
    static MRMediaRemoteGetNowPlayingInfoFunction getNowPlayingInfo = NULL;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{

        mediaRemoteHandle = dlopen(
            "/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote",
            RTLD_LAZY
        );

        if (mediaRemoteHandle != NULL) {

            getNowPlayingInfo =
                (MRMediaRemoteGetNowPlayingInfoFunction)dlsym(
                    mediaRemoteHandle,
                    "MRMediaRemoteGetNowPlayingInfo"
                );
        }
    });

    if (getNowPlayingInfo == NULL) {

        dispatch_async(dispatch_get_main_queue(), ^{
            completion(nil);
        });

        return;
    }

    getNowPlayingInfo(
        dispatch_get_global_queue(
            QOS_CLASS_USER_INITIATED,
            0
        ),
        ^(CFDictionaryRef information) {

            NSDictionary *result = nil;

            if (information != NULL) {
                result = [(__bridge NSDictionary *)information copy];
            }

            dispatch_async(dispatch_get_main_queue(), ^{
                completion(result);
            });
        }
    );
}

@end
