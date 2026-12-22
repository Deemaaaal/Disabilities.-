import SwiftUI

enum Gender: String, CaseIterable, Identifiable {
    case boy
    case girl

    var id: String { rawValue }

    var title: String {
        switch self {
        case .boy: "ولد"
        case .girl: "بنت"
        }
    }
}

/// What the parent enters during setup. Shared across the setup screens.
@Observable
final class ChildProfile {
    var name = ""
    var gender: Gender?
    var photo: UIImage?

    var environment = "دورة المياه"
    var item: HomeItem = .toothbrush
    var repetitions = 5

    var canContinue: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && gender != nil
    }
}
