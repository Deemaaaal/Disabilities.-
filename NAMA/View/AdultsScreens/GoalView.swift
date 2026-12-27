import SwiftUI

struct GoalView: View {
    @Bindable var profile: ChildProfile
    var isEditing = false
    var onStart: () -> Void
    @State private var screen = CGSize.zero
    @State private var picking = false
    @State private var custom = 7

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                PatternHeader { PhotoRing(photo: profile.photo).accessibilityLabel("صورة \(profile.name)") }

                layout {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("البيئة المنزلية").font(.heading)
                        Tile(on: true, action: {}) { Text(profile.environment).padding(.horizontal, 26).frame(minHeight: 56) }.fixedSize()
                        Text("عدد مرات التكرار").font(.heading).padding(.top, 14)
                        HStack(spacing: 6) {
                            ForEach([5, 10], id: \.self) { n in Segment(title: "\(n)", on: profile.repetitions == n) { profile.repetitions = n } }
                            Segment(title: isCustom ? "\(profile.repetitions)" : "رقم آخر", on: isCustom) { picking = true }
                                .popover(isPresented: $picking) { countPicker }
                        }
                        .padding(6).panel()
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        Text("العناصر").font(.heading)
                        HStack(spacing: 14) {
                            ForEach(HomeItem.allCases) { item in
                                Tile(on: profile.item == item, off: .white, action: { profile.item = item }) {
                                    VStack(spacing: 12) { ItemArt(item: item, size: isTall ? 120 : 84); Text(item.rawValue).font(.itemName) }
                                        .frame(minHeight: isTall ? 220 : 170)
                                }
                                .accessibilityLabel(item.rawValue)
                            }
                        }
                        .padding(18).panel(24)
                    }
                }
                .foregroundStyle(Color.appInk)
                .frame(maxWidth: isTall ? 800 : .infinity).padding(.horizontal, 40)

                Button(isEditing ? "حفظ" : "ابدأ", action: onStart).buttonStyle(PrimaryButton()).frame(maxWidth: 360).padding(.bottom, 20)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .readScreen($screen)
        .ignoresSafeArea(edges: .top)
    }

    private var isCustom: Bool { ![5, 10].contains(profile.repetitions) }
    /// iPad held upright: the items go under the count instead of beside it.
    private var isTall: Bool { screen.height > screen.width }
    private var layout: AnyLayout {
        isTall ? AnyLayout(VStackLayout(alignment: .leading, spacing: 32)) : AnyLayout(HStackLayout(alignment: .top, spacing: 32))
    }

    private var countPicker: some View {
        VStack(spacing: 16) {
            Text("عدد مرات التكرار").font(.heading)
            Text("\(custom)").font(.bigNumber).contentTransition(.numericText())
            HStack(spacing: 40) {
                Button("إنقاص", systemImage: "minus") { custom = max(custom - 1, 1) }
                Button("زيادة", systemImage: "plus") { custom = min(custom + 1, 30) }
            }
            .labelStyle(.iconOnly).font(.icon).padding(.horizontal, 28).padding(.vertical, 12).panel(30)
            Button("تم") { profile.repetitions = custom; picking = false }.buttonStyle(PrimaryButton())
        }
        .foregroundStyle(Color.appInk).padding(24).frame(width: 280)
        .presentationCompactAdaptation(.popover)
        .environment(\.layoutDirection, .rightToLeft)
    }
}
