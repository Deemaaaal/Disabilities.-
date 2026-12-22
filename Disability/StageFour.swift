import SwiftUI

// MARK: - Theme

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }

    static let appGreen = Color(hex: 0x99CC72)
    static let appBlue = Color(hex: 0x407ADD)
}

// MARK: - Metrics

private enum StageFourMetrics {
    static let outerRadius: CGFloat = 32
    static let innerRadius: CGFloat = 24
    static let cardRadius: CGFloat = 20
    static let padding: CGFloat = 24
    static let spacing: CGFloat = 16
}

// MARK: - Stage 4 layout

struct StageFourView<Prompt: View, Options: View>: View {
    private let prompt: Prompt
    private let options: Options

    init(
        @ViewBuilder prompt: () -> Prompt,
        @ViewBuilder options: () -> Options
    ) {
        self.prompt = prompt()
        self.options = options()
    }

    var body: some View {
        VStack(spacing: StageFourMetrics.spacing) {
            promptCard
            optionsTray
        }
        .padding(StageFourMetrics.padding)
        .background(
            Color.appGreen,
            in: RoundedRectangle(cornerRadius: StageFourMetrics.outerRadius, style: .continuous)
        )
    }

    private var promptCard: some View {
        prompt
            .padding(StageFourMetrics.padding)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                Color.white,
                in: RoundedRectangle(cornerRadius: StageFourMetrics.innerRadius, style: .continuous)
            )
    }

    private var optionsTray: some View {
        HStack(spacing: StageFourMetrics.spacing) {
            options
        }
        .padding(StageFourMetrics.spacing)
        .frame(maxWidth: .infinity)
        .background(
            Color.white.opacity(0.4),
            in: RoundedRectangle(cornerRadius: StageFourMetrics.innerRadius, style: .continuous)
        )
    }
}

// MARK: - Option card

struct StageFourOptionCard<Content: View>: View {
    let isSelected: Bool
    let action: () -> Void
    private let content: Content

    init(
        isSelected: Bool = false,
        action: @escaping () -> Void = {},
        @ViewBuilder content: () -> Content
    ) {
        self.isSelected = isSelected
        self.action = action
        self.content = content()
    }

    var body: some View {
        Button(action: action) {
            content
                .padding(12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    Color.white,
                    in: RoundedRectangle(cornerRadius: StageFourMetrics.cardRadius, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: StageFourMetrics.cardRadius, style: .continuous)
                        .strokeBorder(Color.appBlue, lineWidth: isSelected ? 4 : 0)
                }
        }
        .buttonStyle(.plain)
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 200)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Preview (empty placeholders only)

#Preview {
    StageFourView {
        Color.clear
    } options: {
        StageFourOptionCard { Color.clear }
        StageFourOptionCard { Color.clear }
        StageFourOptionCard { Color.clear }
    }
    .padding()
    .environment(\.layoutDirection, .rightToLeft)
}
