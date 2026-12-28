import AVFoundation
import Combine

enum Media {
    case blank
    case picture(Picture)
    case grid([Picture], highlighted: Int)
    case video(AVPlayer)
    case quiz(Quiz, choices: [String])
    case celebration(Int)
    case divider(Divide)
    case message(String)
}

/// The app's single audio session. Activation runs off the main thread
/// so starting a sound never freezes the UI.
enum AudioSession {
    @concurrent static func activate() async {
        let session = AVAudioSession.sharedInstance()
        if session.category != .playback { try? session.setCategory(.playback) }
        try? session.setActive(true)
    }

    @concurrent static func deactivate() async {
        try? AVAudioSession.sharedInstance().setActive(false)
    }
}

@MainActor
final class StagePlayer: ObservableObject {
    @Published var media: Media = .blank
    @Published var highlightColor = "#DD88C1"
    private var speakers: [AVAudioPlayer] = []
    private var video: AVPlayer?
    private var solved = false

    func run(profile: ChildProfile, finished: () -> Void) async {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        let data: AppData
        do { data = try DataLoader.load() }
        catch { media = .message("JSON problem: \(error)"); return }
        highlightColor = data.highlight_color
        guard let object = data.objects.first(where: { $0.id == "\(profile.item)" }) else {
            media = .message("No object called \(profile.item)"); return
        }
        let done = profile.progress[profile.item] ?? 0
        let first = done < object.stages.count ? done : 0

        for index in first..<object.stages.count {
            let stage = object.stages[index]
            for screen in stage.screens {
                for _ in 0..<max(1, profile.repetitions) {
                    if Task.isCancelled { return }
                    await play(screen)
                }
            }
            for activity in stage.activities {
                await ask(activity.id, level: profile.level)
                if Task.isCancelled { return }
                await celebrate(index % 3 + 1, gender: profile.gender)
            }
            if Task.isCancelled { return }
            profile.progress[profile.item] = max(done, index + 1)
            if index < object.stages.count - 1 {
                media = .divider(data.divider)
                await pause(data.divider.seconds)
            }
        }
        await celebrate(4, gender: profile.gender) // final celebration
        if Task.isCancelled { return }
        profile.progress[profile.item] = 4 // fills all the pills in the performance screen
        finished()
    }

    func choose(_ name: String, quiz: Quiz) {
        if name == quiz.answer { solved = true } else { startVoice(["try_again.mp3"]) }
    }

    func stop() {
        speakers.forEach { $0.stop() }
        video?.pause()
    }

    private func ask(_ id: String, level: Level?) async {
        guard let quiz = Quiz.load(id) else {
            media = .message("No activity: \(id)"); await pause(3); return
        }
        // level 1: two choices, level 2: three choices
        let wrong = quiz.wrong.prefix(level == .second ? 2 : 1)
        solved = false
        media = .quiz(quiz, choices: ([quiz.answer] + wrong).shuffled())
        startVoice([quiz.question_audio])
        while !solved && !Task.isCancelled { await pause(0.2) }
    }

    private func celebrate(_ number: Int, gender: Gender?) async {
        if Task.isCancelled { return }
        media = .celebration(number)
        let excellent = gender == .girl ? "excellent_girl.mp3" : "excellent_boy.mp3"
        let sounds: [String]
        switch number {
        case 1: sounds = ["confetti.mp3", excellent]   // party hat
        case 2: sounds = ["clap.mp3", "good_job.mp3"]  // clapping hands
        case 3: sounds = ["good_job.mp3"]              // balloons
        default: sounds = ["clap.mp3", excellent]      // final
        }
        await pause(max(4, startVoice(sounds)))
    }

    private func play(_ screen: StageScreen) async {
        let audio = screen.audio?.names ?? []
        let items = screen.items ?? []
        switch screen.type {
        case .images:
            let length = startVoice(audio)
            for item in items {
                if Task.isCancelled { return }
                media = .picture(item)
                await pause(max(3, length / Double(items.count)))
            }
        case .grid:
            for (index, item) in items.enumerated() {
                if Task.isCancelled { return }
                media = .grid(items, highlighted: index)
                await pause(max(screen.highlight_seconds ?? 5, startVoice(item.audio?.names ?? [])))
            }
        case .audio:
            await pause(startVoice(audio) + 0.5)
        case .video:
            guard let name = screen.video, let url = DataLoader.fileURL(name) else {
                media = .message(screen.video ?? "video missing"); await pause(3); return
            }
            let item = AVPlayerItem(url: url)
            let player = AVPlayer(playerItem: item)
            video = player
            player.isMuted = startVoice(audio) > 0
            media = .video(player)
            player.play()
            while item.status != .failed && !Task.isCancelled {
                let length = item.duration.seconds
                if length.isFinite && item.currentTime().seconds >= length - 0.1 { break }
                await pause(0.1)
            }
        }
    }

    @discardableResult
    private func startVoice(_ names: [String]) -> Double {
        speakers.forEach { $0.stop() }
        speakers = names.compactMap { name in
            DataLoader.fileURL(name).flatMap { try? AVAudioPlayer(contentsOf: $0) }
        }
        guard let first = speakers.first else { return 0 }
        let start = first.deviceCurrentTime + 0.05
        var offset = 0.0
        for player in speakers {
            player.play(atTime: start + offset)
            offset += player.duration + 0.5
        }
        return offset - 0.5
    }

    private func pause(_ seconds: Double) async {
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }
}
