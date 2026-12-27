import UIKit
import Observation

enum HomeItem: String, CaseIterable, Identifiable {
    case toothbrush = "فرشاة الأسنان", soap = "الصابون", toothpaste = "معجون الأسنان"
    var id: Self { self }
}

enum Gender: String, CaseIterable { case boy = "ولد", girl = "بنت" }
enum Level: String, CaseIterable { case first = "الأول", second = "الثاني" }

//The child's info shared with every screen
// Each change is saved right away: text and numbers in UserDefaults
// the photo as a file in Doc
@Observable final class ChildProfile {
    var name = "" { didSet { store.set(name, forKey: "name") } }
    var gender: Gender? { didSet { store.set(gender?.rawValue, forKey: "gender") } }
    var level: Level? { didSet { store.set(level?.rawValue, forKey: "level") } }
    var photo: UIImage? { didSet { savePhoto() } }
    var environment = "دورة المياه"
    var item = HomeItem.toothbrush { didSet { store.set("\(item)", forKey: "item") } }
    var repetitions = 5 { didSet { store.set(repetitions, forKey: "repetitions") } }
    // Finished stages (0...4) for each goal that was set
    var progress: [HomeItem: Int] = [:] { didSet { saveProgress() } }
    var hasGoal: Bool { !progress.isEmpty }

    private var store: UserDefaults { .standard }
    private static var photoURL: URL { URL.documentsDirectory.appending(path: "child.jpg") }

    // Loads what was saved last time
    init() {
        let store = UserDefaults.standard
        name = store.string(forKey: "name") ?? ""
        gender = store.string(forKey: "gender").flatMap(Gender.init(rawValue:))
        level = store.string(forKey: "level").flatMap(Level.init(rawValue:))
        photo = UIImage(contentsOfFile: Self.photoURL.path)

        let savedItem = store.string(forKey: "item")
        item = HomeItem.allCases.first { "\($0)" == savedItem } ?? .toothbrush
        let savedCount = store.integer(forKey: "repetitions")
        repetitions = savedCount > 0 ? savedCount : 5

        let saved = store.dictionary(forKey: "progress") as? [String: Int] ?? [:]
        progress = Dictionary(uniqueKeysWithValues: HomeItem.allCases.compactMap { item in
            saved["\(item)"].map { (item, $0) }
        })
    }

    private func saveProgress() {
        let values = Dictionary(uniqueKeysWithValues: progress.map { ("\($0.key)", $0.value) })
        store.set(values, forKey: "progress")
    }

    private func savePhoto() {
        guard let data = photo?.jpegData(compressionQuality: 0.8) else { return }
        try? data.write(to: Self.photoURL, options: .atomic)
    }

    // Arabic letters only
    var nameIsValid: Bool {
        let letters = name.unicodeScalars
        return letters.contains { $0.properties.generalCategory == .otherLetter } && letters.allSatisfy { letter in
            [0x20...0x20, 0x621...0x63A, 0x641...0x652, 0x670...0x6D3].contains { $0.contains(letter.value) }
        }
    }
    // What user still has to fill in
    var missing: [String] {
        [photo == nil ? "صورة الطفل" : nil, nameIsValid ? nil : "الاسم بالعربية", gender == nil ? "الجنس" : nil,
         level == nil ? "المستوى" : nil].compactMap { $0 }
    }
}
