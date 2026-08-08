import Foundation

struct MediaRemoteNowPlayingInfo {
    let title: String
    let artist: String
    let album: String
    let duration: TimeInterval
    let elapsedTime: TimeInterval
    let isPlaying: Bool
}

final class MediaRemoteBridge {

    static let shared = MediaRemoteBridge()

    private init() {}

    func fetchNowPlayingInfo(
        completion: @escaping (MediaRemoteNowPlayingInfo?) -> Void
    ) {

        MediaRemoteBridgeObjC.sharedBridge()
            .getNowPlayingInfo { info in

                guard let info else {
                    completion(nil)
                    return
                }

                print("🎵 MediaRemote RAW INFO:")
                print(info)

                completion(nil)
            }
    }
}
