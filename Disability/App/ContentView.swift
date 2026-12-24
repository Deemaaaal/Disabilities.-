import SwiftUI

/// First time: registration → goal → settings. After that, settings opens each page.
struct ContentView: View {
    @State private var profile = ChildProfile()
    @State private var path: [SettingsDestination] = []
    @State private var isSetUp = false

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if isSetUp { SettingsView { path.append($0) } }
                else { RegistrationView(profile: profile) { path.append(.goal) } }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SettingsDestination.self) { page in
                switch page {
                case .personalInfo:
                    RegistrationView(profile: profile, isEditing: true) { path = [] }.toolbar(.hidden, for: .navigationBar)
                case .goal:
                    GoalView(profile: profile, isEditing: isSetUp) { isSetUp = true; path = [] }.toolbar(.hidden, for: .navigationBar)
                case .performance:
                    PerformanceView()
                }
            }
        }
        .foregroundStyle(Color.navy)
        .environment(profile)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
    }
}

#Preview {
    ContentView()
}
