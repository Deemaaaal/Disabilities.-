import SwiftUI

enum HomeItem: String, CaseIterable, Identifiable {
    case toothbrush = "فرشاة الأسنان", soap = "الصابون", toothpaste = "معجون الأسنان"
    var id: Self { self }
}

enum Gender: String, CaseIterable { case boy = "ولد", girl = "بنت" }

@Observable final class ChildProfile {
    var name = ""
    var gender: Gender?
    var photo: UIImage?
    var environment = "دورة المياه"
    var item = HomeItem.toothbrush
    var repetitions = 5
    var canContinue: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && gender != nil }
}

/// Setup flow: registration (1, 1b) → goal (2, 2b) → stages (not built yet).
struct ContentView: View {
    @State private var profile = ChildProfile()
    @State private var path: [Int] = []

    var body: some View {
        NavigationStack(path: $path) {
            RegistrationView(profile: profile) { path.append(1) }
                .navigationDestination(for: Int.self) { step in
                    Group {
                        if step == 1 {
                            GoalView(profile: profile) { path.append(2) }
                        } else {
                            VStack(spacing: 16) {
                                ItemArt(item: profile.item, size: 140)
                                Text("هدف \(profile.name): \(profile.item.rawValue)").font(.pageTitle)
                                Text("\(profile.environment) · \(profile.repetitions) مرات").foregroundStyle(Color.muted)
                            }
                        }
                    }
                    .toolbar(.hidden, for: .navigationBar)
                }
                .toolbar(.hidden, for: .navigationBar)
        }
        .foregroundStyle(Color.navy)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
    }
}
