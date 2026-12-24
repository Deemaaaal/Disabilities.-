import SwiftUI

struct SettingsView: View {
    @AppStorage("repeatCount") private var repeatCount = 0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 30) {
            Stepper(repeatCount == 0 ? "التكرار: حسب الملف" : "التكرار: \(repeatCount)",
                    value: $repeatCount, in: 0...10)
            Button("تم") { dismiss() }
        }
        .font(.title)
        .padding(40)
        .environment(\.layoutDirection, .rightToLeft)
    }
}
