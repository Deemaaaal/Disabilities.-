import SwiftUI

/// For now this opens Settings directly (registration is another teammate's part).
struct ContentView: View {
    @State private var profile = ChildProfile()
    @State private var path: [SettingsDestination] = []

    var body: some View {
        NavigationStack(path: $path) {
            SettingsView(onSelect: { destination in
                path.append(destination)
            })
            .navigationDestination(for: SettingsDestination.self) { destination in
                switch destination {
                case .performance:
                    PerformanceView()
                case .personalInfo, .goal:
                    Text("قريباً")
                        .font(.title)
                }
            }
        }
        .environment(profile)
    }
}

#Preview {
    ContentView()
}
