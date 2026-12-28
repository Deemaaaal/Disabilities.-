import SwiftUI

// Team layout: question picture on top, choices below
private enum StageFourMetrics {
    static let outerRadius: CGFloat = 32
    static let innerRadius: CGFloat = 24
    static let cardRadius: CGFloat = 20
    static let padding: CGFloat = 24
    static let spacing: CGFloat = 16
}

struct StageFourView<Prompt: View, Options: View>: View {
    private let prompt: Prompt
    private let options: Options
    private let showsPrompt: Bool
    @AppStorage("frameColor") private var frameColor = "#99CC72"

    init(showsPrompt: Bool = true, @ViewBuilder prompt: () -> Prompt, @ViewBuilder options: () -> Options) {
        self.showsPrompt = showsPrompt
        self.prompt = prompt()
        self.options = options()
    }

    var body: some View {
        VStack(spacing: StageFourMetrics.spacing) {
            if showsPrompt {
                prompt
                    .padding(StageFourMetrics.padding)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white, in: .rect(cornerRadius: StageFourMetrics.innerRadius))
            }
            HStack(spacing: StageFourMetrics.spacing) { options }
                .padding(StageFourMetrics.spacing)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.4), in: .rect(cornerRadius: StageFourMetrics.innerRadius))
        }
        .padding(StageFourMetrics.padding)
        .frame(maxHeight: .infinity) // options stay centered without a picture
        .background(Color(hex: frameColor), in: .rect(cornerRadius: StageFourMetrics.outerRadius))
    }
}

struct StageFourOptionCard<Content: View>: View {
    let action: () -> Void
    private let content: Content

    init(action: @escaping () -> Void = {}, @ViewBuilder content: () -> Content) {
        self.action = action
        self.content = content()
    }

    var body: some View {
        Button(action: action) {
            content
                .padding(12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white, in: .rect(cornerRadius: StageFourMetrics.cardRadius))
        }
        .buttonStyle(.plain)
        .aspectRatio(4.0 / 3.0, contentMode: .fit) // same shape as the pictures
        .frame(maxWidth: 360)
    }
}
