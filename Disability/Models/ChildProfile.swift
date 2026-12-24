import SwiftUI
import Observation

enum HomeItem: String, CaseIterable, Identifiable {
    case toothbrush = "فرشاة الأسنان", soap = "الصابون", toothpaste = "معجون الأسنان"
    var id: Self { self }
}

enum Gender: String, CaseIterable { case boy = "ولد", girl = "بنت" }
enum Level: String, CaseIterable { case first = "الأول", second = "الثاني" }

/// The child's info. Filled in on registration and shared with every screen.
@Observable final class ChildProfile {
    var name = ""
    var gender: Gender?
    var level: Level?
    var photo: UIImage?
    var environment = "دورة المياه"
    var item = HomeItem.toothbrush
    var repetitions = 5

    /// Arabic letters, vowel marks and spaces only: no numbers, symbols or other alphabets.
    var nameIsValid: Bool {
        let letters = name.unicodeScalars
        return letters.contains { $0.properties.generalCategory == .otherLetter } && letters.allSatisfy { letter in
            [0x20...0x20, 0x621...0x63A, 0x641...0x652, 0x670...0x6D3].contains { $0.contains(letter.value) }
        }
    }
    /// What the parent still has to fill in; empty means التالي is enabled.
    var missing: [String] {
        [photo == nil ? "صورة الطفل" : nil, nameIsValid ? nil : "الاسم بالعربية", gender == nil ? "الجنس" : nil,
         level == nil ? "المستوى" : nil].compactMap { $0 }
    }
}
