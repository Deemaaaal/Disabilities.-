import SwiftUI

struct ColorsView: View {
    @AppStorage("backgroundColor") private var background = "#FFFFFF"
    @AppStorage("frameColor") private var frame = "#99CC72"

    private let backgrounds = ["#FFFFFF", "#E8EFFB", "#FFF8D6", "#EAF5E2", "#FBEAF5"]
    private let frames = ["#99CC72", "#407ADD", "#DD88C1", "#FFF183", "#E9EBF2"]

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Text("التفضيلات").font(.pageTitle)
                row("لون الخلفية", backgrounds, $background)
                row("لون إطار الأسئلة", frames, $frame)

                RoundedRectangle(cornerRadius: 32)
                    .fill(Color(hex: frame))
                    .overlay { RoundedRectangle(cornerRadius: 20).fill(.white).padding(24) }
                    .padding(24)
                    .frame(width: 360, height: 250)
                    .background(Color(hex: background), in: .rect(cornerRadius: 24))
                    .overlay { RoundedRectangle(cornerRadius: 24).stroke(Color.appGray, lineWidth: 2) }
            }
            .foregroundStyle(Color.appInk)
            .padding(.top, 90)
            .frame(maxWidth: .infinity)
        }
    }

    private func row(_ title: String, _ colors: [String], _ picked: Binding<String>) -> some View {
        VStack(spacing: 14) {
            Text(title).font(.heading)
            HStack(spacing: 20) {
                ForEach(colors, id: \.self) { hex in
                    Button { picked.wrappedValue = hex } label: {
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 64, height: 64)
                            .overlay { Circle().stroke(Color.appSub, lineWidth: 1) }
                            .overlay {
                                if picked.wrappedValue == hex {
                                    Image(systemName: "checkmark").font(.icon).foregroundStyle(Color.appInk)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(title) \((colors.firstIndex(of: hex) ?? 0) + 1)")
                    .accessibilityAddTraits(picked.wrappedValue == hex ? .isSelected : [])
                }
            }
        }
    }
}


