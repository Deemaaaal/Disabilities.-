import Foundation
import Observation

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

/// One goal (home object) and how far the child got.
struct GoalProgress: Identifiable {
    let id = UUID()
    let name: String
    let icon: String          // SF Symbol name
    let completedStages: Int  // 0...4

    var isDone: Bool { completedStages >= LearningStage.allCases.count }

    enum StageState { case done, current, locked }

    func state(of stage: LearningStage) -> StageState {
        if stage.rawValue < completedStages { return .done }
        if stage.rawValue == completedStages { return .current }
        return .locked
    }
}

@Observable
final class PerformanceViewModel {
    // Sample data for now. Later this comes from the child's real progress.
    var goals: [GoalProgress] = [
        GoalProgress(name: "فرشاة الأسنان", icon: "paintbrush.pointed.fill", completedStages: 4),
        GoalProgress(name: "الصابون",       icon: "bubbles.and.sparkles.fill", completedStages: 2)
    ]

    var doneCount: Int { goals.filter(\.isDone).count }

    func summary(childName: String) -> String {
        let name = childName.isEmpty ? "الطفل" : childName
        return "\(name) أنجز \(doneCount) من \(goals.count) أهداف"
    }
}
