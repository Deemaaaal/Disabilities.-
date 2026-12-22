import SwiftUI

/// Setup flow: registration (1, 1b) → goal (2, 2b).
struct ContentView: View {
    @State private var profile = ChildProfile()
    @State private var path: [Step] = []

    enum Step: Hashable {
        case goal
        case started
    }

    var body: some View {
        NavigationStack(path: $path) {
            RegistrationView(profile: profile) {
                path.append(.goal)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Step.self) { step in
                switch step {
                case .goal:
                    GoalView(profile: profile) {
                        path.append(.started)
                    }
                    .toolbar(.hidden, for: .navigationBar)
                case .started:
                    StagesPlaceholder(profile: profile)
                }
            }
        }
        .tint(AppColor.navy)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
    }
}

/// Stand-in until the stage screens are coded.
private struct StagesPlaceholder: View {
    let profile: ChildProfile

    var body: some View {
        VStack(spacing: 16) {
            ItemArt(item: profile.item, size: 140)
            Text("هدف \(profile.name): \(profile.item.title)")
                .font(AppFont.title)
            Text("\(profile.environment) · \(profile.repetitions) مرات")
                .font(AppFont.body)
                .foregroundStyle(AppColor.secondaryText)
        }
        .foregroundStyle(AppColor.navy)
    }
}

#Preview(traits: .landscapeLeft) {
    ContentView()
}
