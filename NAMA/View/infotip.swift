import SwiftUI

/// One ⓘ button that opens a light bubble with all the tips.
struct InfoTip: View {
    var title = "نصيحة سريعة"
    let tips: [String]
    @State private var isShown = false

    var body: some View {
        Button { isShown = true } label: {
            Image(systemName: "info.circle")
                .font(.title)
                .foregroundStyle(Color.appPink)
                .frame(width: 48, height: 48)
                .background(.white, in: Circle())
                .shadow(radius: 3)
        }
        .accessibilityLabel(title)
        .popover(isPresented: $isShown, arrowEdge: .top) {
            VStack(alignment: .leading, spacing: 14) {
                Text(title).font(.headline)
                ForEach(tips, id: \.self) { tip in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Circle().fill(Color.appPink).frame(width: 8, height: 8)
                        Text(tip).font(.body).lineSpacing(4)
                    }
                }
            }
            .foregroundStyle(Color.appInk)
            .fixedSize(horizontal: false, vertical: true)
            .padding(28)
            .frame(width: 400, alignment: .leading)
            .environment(\.layoutDirection, .rightToLeft)
            .presentationBackground(.white)
            .presentationCompactAdaptation(.popover)
        }
    }
}

#Preview {
    InfoTip(tips: ["النصيحة الأولى", "النصيحة الثانية"])
        .environment(\.layoutDirection, .rightToLeft)
}
