import SwiftUI

/// Screens 2 and 2b: choose the place, the object, and how many times to practise.
struct GoalView: View {
    @Bindable var profile: ChildProfile
    var onStart: () -> Void

    @State private var showCustomCount = false
    @State private var customCount = 7

    private let environments = ["دورة المياه"]
    private let presetCounts = [5, 10]

    var body: some View {
        VStack(spacing: 0) {
            PatternHeader {
                PhotoRing(image: profile.photo.map(Image.init(uiImage:)))
                    .accessibilityLabel(profile.name.isEmpty ? "صورة الطفل" : "صورة \(profile.name)")
            }

            ScrollView {
                VStack(spacing: 28) {
                    HStack(alignment: .top, spacing: 32) {
                        settingsColumn
                            .frame(maxWidth: .infinity, alignment: .leading)
                        itemsColumn
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button("ابدأ", action: onStart)
                        .buttonStyle(PrimaryButtonStyle())
                        .frame(maxWidth: 360)
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 24)
                .frame(maxWidth: 1100)
                .frame(maxWidth: .infinity)
            }
        }
        .background(.white)
        .ignoresSafeArea(edges: .top)
    }

    // MARK: Place and count

    private var settingsColumn: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("البيئة المنزلية")
            HStack(spacing: 12) {
                ForEach(environments, id: \.self) { place in
                    Chip(title: place, isSelected: profile.environment == place) {
                        profile.environment = place
                    }
                }
            }

            sectionTitle("عدد مرات التكرار")
                .padding(.top, 14)
            countPicker
        }
    }

    private var isCustomCount: Bool { !presetCounts.contains(profile.repetitions) }

    private var countPicker: some View {
        HStack(spacing: 6) {
            ForEach(presetCounts, id: \.self) { count in
                Segment(title: "\(count)", isSelected: profile.repetitions == count) {
                    profile.repetitions = count
                }
            }
            Segment(title: isCustomCount ? "\(profile.repetitions)" : "رقم آخر",
                    isSelected: isCustomCount) {
                customCount = isCustomCount ? profile.repetitions : 7
                showCustomCount = true
            }
            .popover(isPresented: $showCustomCount, arrowEdge: .top) {
                CustomCountPopover(count: $customCount) {
                    profile.repetitions = customCount
                    showCustomCount = false
                }
                .environment(\.layoutDirection, .rightToLeft)
            }
            .accessibilityHint("اختر عدداً مختلفاً")
        }
        .padding(6)
        .background(AppColor.field, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    // MARK: Items

    private var itemsColumn: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("العناصر")
            HStack(spacing: 14) {
                ForEach(HomeItem.allCases) { item in
                    ItemCard(item: item, isSelected: profile.item == item) {
                        profile.item = item
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(AppColor.field, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(AppFont.body)
            .foregroundStyle(AppColor.navy)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Pieces

private struct Chip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppColor.navy)
                .padding(.horizontal, 26)
                .frame(minHeight: 56)
                .background(isSelected ? AppColor.green : AppColor.field,
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct Segment: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AppColor.navy)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(isSelected ? AppColor.green : .clear,
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(.easeOut(duration: 0.15), value: isSelected)
    }
}

private struct ItemCard: View {
    let item: HomeItem
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ItemArt(item: item, size: 84)
                Text(item.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColor.navy)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .padding(.vertical, 18)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 170)
            .background(isSelected ? AppColor.green : .white,
                        in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(.easeOut(duration: 0.15), value: isSelected)
    }
}

/// Screen 2b: pick any number with − and +, then تم.
private struct CustomCountPopover: View {
    @Binding var count: Int
    var onDone: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("عدد مرات التكرار")
                .font(AppFont.body)
                .foregroundStyle(AppColor.navy)

            Text("\(count)")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundStyle(AppColor.navy)
                .contentTransition(.numericText())
                .accessibilityLabel("\(count) مرات")

            HStack(spacing: 0) {
                stepButton("plus", label: "زيادة") { count = min(count + 1, 30) }
                Divider().frame(height: 26)
                stepButton("minus", label: "إنقاص") { count = max(count - 1, 1) }
            }
            .background(AppColor.field, in: Capsule())

            Button("تم", action: onDone)
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(24)
        .frame(width: 280)
        .presentationCompactAdaptation(.popover)
    }

    private func stepButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.snappy) { action() }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(AppColor.navy)
                .frame(width: 64, height: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

#Preview(traits: .landscapeLeft) {
    GoalView(profile: ChildProfile(), onStart: {})
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
}
