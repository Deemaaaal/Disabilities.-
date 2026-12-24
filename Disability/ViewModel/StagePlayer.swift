import AVFoundation
import Combine

enum Media {
    case blank
    case picture(Picture)
    case grid([Picture], highlighted: Int)
    case video(AVPlayer)
    case activity(Activity)
    case message(String)
    case divider(Divide)
}

@MainActor
final class StagePlayer: ObservableObject {
    @Published var media: Media = .blank
    @Published var highlightColor = "#DD88C1"
    private var speaker: AVAudioPlayer?

    // How many times each screen plays. Later this comes from the user.
    var repeatCount = 1

    func run(objectID: String) async {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        do {
            let data = try DataLoader.load()
            highlightColor = data.highlight_color
            guard let object = data.objects.first(where: { $0.id == objectID }) else {
                media = .message("No object called \(objectID)")
                return
            }
            for stage in object.stages {
                for screen in stage.screens { await play(screen) }
                for activity in stage.activities { await play(activity) }
                // divider after every stage
                media = .divider(data.divider)
                await pause(data.divider.seconds)
            }
        } catch {
            media = .message("JSON problem: \(error)")
        }
    }

    private func play(_ screen: StageScreen) async {
        for _ in 0..<max(1, repeatCount) {
            if Task.isCancelled { return }
            switch screen.type {
            case .images: await playImages(screen)
            case .grid: await playGrid(screen)
            case .video: await playVideo(screen)
            case .audio: await pause(startVoice(screen.audio) + 0.5)
            }
        }
    }

    // Placeholder: replace with the real activity later
    private func play(_ activity: Activity) async {
        media = .activity(activity)
        await pause(3)
    }

    // One or more full-screen images sharing one voice-over
    private func playImages(_ screen: StageScreen) async {
        let items = screen.items ?? []
        guard !items.isEmpty else { return }
        let voiceLength = startVoice(screen.audio)
        let each = max(3, voiceLength / Double(items.count))
        for item in items {
            media = .picture(item)
            await pause(each)
        }
    }

    // All images together, highlighted one after another
    private func playGrid(_ screen: StageScreen) async {
        let items = screen.items ?? []
        for (index, item) in items.enumerated() {
            media = .grid(items, highlighted: index)
            let voiceLength = startVoice(item.audio)
            await pause(max(screen.highlight_seconds ?? 5, voiceLength))
        }
    }

    private func playVideo(_ screen: StageScreen) async {
        guard let name = screen.video, let url = DataLoader.fileURL(name) else {
            media = .message(screen.video ?? "video missing")
            await pause(3)
            return
        }
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        let voiceLength = startVoice(screen.audio)
        player.isMuted = voiceLength > 0
        media = .video(player)
        player.play()

        while item.status != .failed && !Task.isCancelled {
            let length = item.duration.seconds
            if length.isFinite && item.currentTime().seconds >= length - 0.1
                && speaker?.isPlaying != true { break }
            await pause(0.1)
        }
    }

    // Starts a sound and returns its length (0 if there is no file)
    private func startVoice(_ name: String?) -> Double {
        speaker?.stop()
        speaker = nil
        guard let name, let url = DataLoader.fileURL(name),
              let player = try? AVAudioPlayer(contentsOf: url) else { return 0 }
        speaker = player
        player.play()
        return player.duration
    }

    private func pause(_ seconds: Double) async {
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }
}
