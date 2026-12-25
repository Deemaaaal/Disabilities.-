import SwiftUI

struct StageView: View {
    let profile: ChildProfile
    var openSettings: () -> Void
    var finished: () -> Void
    @StateObject private var player = StagePlayer()
    @State private var showGear = false
    @AppStorage("backgroundColor") private var background = "#FFFFFF"
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            Color(hex: background).ignoresSafeArea()
            content
        }
        .contentShape(Rectangle())
        .simultaneousGesture(LongPressGesture(minimumDuration: 2).onEnded { _ in showGear = true })
        .overlay(alignment: .topTrailing) {
            if showGear {
                Button(action: openSettings) {
                    Image(systemName: "gearshape.fill")
                        .font(.largeTitle)
                        .foregroundStyle(Color.appInk)
                        .padding(14)
                        .background(Color.appGray, in: Circle())
                }
                .padding()
                .task {   // hides again after 5 seconds
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                    showGear = false
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight) // gear top right, circles in place
        .statusBarHidden()
        .task { await player.run(profile: profile, finished: finished) }
        .onDisappear { player.stop() }
        .onChange(of: scenePhase) { _, phase in player.setBackground(phase == .background) }
    }

    @ViewBuilder private var content: some View {
        let color = Color(hex: player.highlightColor)
        switch player.media {
        case .blank:
            EmptyView()
        case .picture(let picture):
            MediaBox { PictureView(picture: picture, color: color) }.padding(40)
        case .grid(let pictures, let highlighted):
            GridView(pictures: pictures, highlighted: highlighted, color: color)
        case .video(let video):
            MediaBox { VideoView(player: video) }
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .padding(40)
        case .quiz(let quiz, let choices):
            ActivityView(quiz: quiz, choices: choices, showsQuestion: profile.level != .second) { player.choose($0, quiz: quiz) }
        case .celebration(let number):
            CelebrationScreen(number: number, photo: profile.photo)
        case .divider(let divide):
            DividerView(divide: divide)
        case .message(let text):
            Text(text).foregroundStyle(.gray).padding()
        }
    }
}

struct MediaBox<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        Color.clear
            .aspectRatio(4.0 / 3.0, contentMode: .fit)
            .overlay { content() }
    }
}
