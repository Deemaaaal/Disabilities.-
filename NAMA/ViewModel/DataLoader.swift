import Foundation

struct AppData: Decodable { let highlight_color: String; let objects: [LearningObject]; let divider: Divide; let avatars: Avatars? }
struct Avatars: Decodable { let boy: [String]; let girl: [String] }
struct Divide: Decodable { let seconds: Double; let background: String; let grid: String; let items: [Decoration] }
struct Decoration: Decodable { let image: String; let x: Double; let y: Double; let width: Double; let motion: String }
struct LearningObject: Decodable { let id: String; let stages: [Stage] }
struct Stage: Decodable { let screens: [StageScreen]; let activities: [Activity] }
struct Activity: Decodable { let id: String; let type: String }

enum ScreenType: String, Decodable { case images, grid, video, audio }

struct StageScreen: Decodable {
    let type: ScreenType
    let items: [Picture]?
    let audio: AudioList?
    let video: String?
    let highlight_seconds: Double?
}

struct Picture: Decodable {
    let image: String
    let audio: AudioList?
    let highlight: Ring?
}

// x, y, size are fractions of the image (0 to 1)
struct Ring: Decodable { let x: Double; let y: Double; let size: Double }

enum DataLoader {
    // Finds a file by name anywhere it was copied inside appData
    static func fileURL(_ name: String) -> URL? {
        for folder in ["appData", "appData/images", "appData/audio", "appData/video"] {
            if let url = Bundle.main.url(forResource: name, withExtension: nil, subdirectory: folder) {
                return url
            }
        }
        return Bundle.main.url(forResource: name, withExtension: nil)
    }

    static func load() throws -> AppData {
        guard let url = fileURL("appData.json") else { throw CocoaError(.fileNoSuchFile) }
        return try JSONDecoder().decode(AppData.self, from: Data(contentsOf: url))
    }
}

// "audio" can be one name or a list of names
struct AudioList: Decodable {
    let names: [String]

    init(from decoder: Decoder) throws {
        let value = try decoder.singleValueContainer()
        if let one = try? value.decode(String.self) {
            names = [one]
        } else {
            names = try value.decode([String].self)
        }
    }
}
