import SwiftUI
import AVFoundation

@main
struct TheApp: App {
    init() {
        // Configure and activate the audio session once, off the main thread,
        // so starting playback later doesn't block the UI.
        Task.detached(priority: .userInitiated) {
            let session = AVAudioSession.sharedInstance()
            try? session.setCategory(.playback)
            try? session.setActive(true)
        }
    }

    var body: some Scene { WindowGroup { AppFlowView() } }
}
