import SwiftUI

struct StageView: View {
    let objectID: String
    @StateObject private var player = StagePlayer()
    @State private var showSettings = false

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            content
        }
        .contentShape(Rectangle())
        // hold for 2 seconds: adult settings
        .onLongPressGesture(minimumDuration: 2) { showSettings = true }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .task { await player.run(objectID: objectID) }
    }

    @ViewBuilder private var content: some View {
        let color = Color(hex: player.highlightColor)
        switch player.media {
        case .blank:
            EmptyView()
        case .picture(let picture):
            MediaBox { PictureView(picture: picture, color: color) }
                .padding(40)
        case .grid(let pictures, let highlighted):
            GridView(pictures: pictures, highlighted: highlighted, color: color)
        case .video(let video):
            MediaBox { VideoView(player: video) }
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .padding(40)
        case .activity(let activity):
            ActivityView(activity: activity)
        case .divider(let divide):
            DividerView(divide: divide)
        case .message(let text):
            Text(text).foregroundColor(.gray).padding()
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
