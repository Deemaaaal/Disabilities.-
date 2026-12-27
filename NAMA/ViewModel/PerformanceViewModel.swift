import Foundation

/// The 4 learning stages, in order.
enum LearningStage: Int, CaseIterable, Identifiable {
    case item, environment, use, generalization
    var id: Int { rawValue }

    var title: String {
        switch self {
        case .item:           return "العنصر"
        case .environment:    return "في البيئة"
        case .use:            return "الاستخدام"
        case .generalization: return "التعميم"
        }
    }
}

/// One goal and how far the child got.
struct GoalProgress: Identifiable {
    let name: String
    let icon: String          // SF Symbol name
    let completedStages: Int  // 0...4
    var id: String { name }

    var isDone: Bool { completedStages >= LearningStage.allCases.count }

    enum StageState { case done, current, locked }

    func state(of stage: LearningStage) -> StageState {
        if stage.rawValue < completedStages { return .done }
        if stage.rawValue == completedStages { return .current }
        return .locked
    }
}

struct PerformanceViewModel {
    func goals(for profile: ChildProfile) -> [GoalProgress] {
        HomeItem.allCases.compactMap { item in
            guard let done = profile.progress[item] else { return nil }
            let icon = switch item {
                case .toothbrush: "paintbrush.pointed.fill"
                case .soap:       "bubbles.and.sparkles.fill"
                case .toothpaste: "drop.fill"
            }
            return GoalProgress(name: item.rawValue, icon: icon, completedStages: done)
        }
    }

    func summary(for profile: ChildProfile) -> String {
        let all = goals(for: profile)
        let name = profile.name.isEmpty ? "الطفل" : profile.name
        return "\(name) أنجز \(all.filter(\.isDone).count) من \(all.count) أهداف"
    }
}
