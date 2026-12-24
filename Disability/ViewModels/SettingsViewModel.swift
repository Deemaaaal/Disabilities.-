import Foundation
import Observation

enum SettingsDestination: Hashable {
    case personalInfo, goal, performance
}

struct SettingsItem: Identifiable {
    let id: SettingsDestination
    let title: String
    let icon: String
}

@Observable
final class SettingsViewModel {
    let items: [SettingsItem] = [
        SettingsItem(id: .personalInfo, title: "المعلومات الشخصية", icon: "person.crop.circle"),
        SettingsItem(id: .goal,         title: "الهدف",              icon: "scope"),
        SettingsItem(id: .performance,  title: "متابعة الأداء",       icon: "chart.bar.fill")
    ]
}
