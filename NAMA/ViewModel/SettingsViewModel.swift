enum SettingsDestination: Hashable {
    case personalInfo, goal, performance, colors
}

struct SettingsItem: Identifiable {
    let id: SettingsDestination
    let title: String
    let icon: String
}

struct SettingsViewModel {
    let items = [
        SettingsItem(id: .personalInfo, title: "المعلومات الشخصية", icon: "person.crop.circle"),
        SettingsItem(id: .goal,         title: "الهدف",              icon: "scope"),
        SettingsItem(id: .performance,  title: "متابعة الأداء",       icon: "chart.bar.fill"),
        SettingsItem(id: .colors,       title: "الألوان",             icon: "paintpalette.fill")
    ]
}
