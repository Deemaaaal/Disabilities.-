import SwiftUI

struct SettingsView: View {
    @Environment(ChildProfile.self) private var profile
    private let viewModel = SettingsViewModel()
    var onSelect: (SettingsDestination) -> Void = { _ in }

    var body: some View {
        ScrollView {
            PatternHeader { PhotoRing(photo: profile.photo) }

            VStack(spacing: 22) {
                // above the list, on the right
                tip.frame(maxWidth: .infinity, alignment: .leading)
                ForEach(viewModel.items) { item in row(item) }
            }
            .frame(maxWidth: 750)
            .padding(.horizontal, 32)
            .padding(.top, 32)
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: .top)
    }

    // both tips behind one icon
    private var tip: some View {
        InfoTip(tips: [
            "للعودة إلى الإعدادات: أثناء المراحل اضغط مطولاً على الشاشة، ثم اضغط على الإعدادات أعلى اليمين",
                        "لقفل التطبيق على الطفل: فعّل «الوصول الموجّه» من إعدادات الجهاز (تسهيلات الاستخدام > الوصول الموجة > تفعيل الوصول الموجة)،وعند دخول التطبيق اضغط زر القفل ثلاث مرات للتفعيل والالغاء"        ])
    }

    private func row(_ item: SettingsItem) -> some View {
        Button { onSelect(item.id) } label: {
            HStack(spacing: 18) {
                Image(systemName: item.icon)
                    .font(.title)
                    .foregroundStyle(Color.appGreen)
                    .frame(width: 48)
                Text(item.title).font(.heading).foregroundStyle(Color.appInk)
                Spacer()
            }
            .padding(.horizontal, 24)
            .frame(minHeight: 72)
            .background(Color.appGray, in: .rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView().environment(ChildProfile())
}
