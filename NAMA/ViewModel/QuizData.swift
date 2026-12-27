import Foundation

struct Quiz: Decodable {
    let image: String          // picture at the top (the question)
    let answer: String         // the correct choice
    let wrong: [String]        // level 1 uses one, level 2 uses two
    let question_audio: String

    static func load(_ id: String) -> Quiz? {
        guard let url = DataLoader.fileURL("activities.json"),
              let data = try? Data(contentsOf: url),
              let all = try? JSONDecoder().decode([String: Quiz].self, from: data)
        else { return nil }
        return all[id]
    }
}
