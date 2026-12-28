import SwiftUI
import AVFoundation

enum Route {
    case registration, goal, start, stages, settings, personalInfo, editGoal, performance, colors

    // the instruction in the corner of each page
    var hint: String {
        switch self {
        case .registration: "أكمل بيانات الطفل ثم اضغط التالي"
        case .goal: "اختر العنصر وعدد مرات التكرار ثم اضغط ابدأ"
        case .start: "اضغط على صورة الطفل لبدء الدرس"
        case .stages: "اضغط مطولًا لثانيتين لفتح الإعدادات"
        case .settings: "اختر ما تريد تعديله"
        case .personalInfo: "عدّل معلومات الطفل ثم اضغط حفظ"
        case .editGoal: "غيّر الهدف ثم اضغط حفظ"
        case .performance: "تابع المراحل التي أكملها الطفل"
        case .colors: "اختر ألوان الدرس"
        }
    }
}

struct AppFlowView: View {
    @State private var profile: ChildProfile
    @State private var route: Route
    @State private var speaker: AVAudioPlayer?
    @Environment(\.scenePhase) private var scenePhase

    // skip registration and goal if they were saved before
    init() {
        let saved = ChildProfile()
        let first: Route = !saved.missing.isEmpty ? .registration : saved.hasGoal ? .start : .goal
        _profile = State(initialValue: saved)
        _route = State(initialValue: first)
    }

    var body: some View {
        screen
            .cornerHint(route.hint, ownStrip: route == .stages)
            .environment(profile)
            .environment(\.layoutDirection, .rightToLeft)
            .preferredColorScheme(.light)
            .onChange(of: scenePhase) { _, phase in
                // no sound once the app leaves the screen
                if phase == .background {
                    speaker?.stop()
                    Task { await AudioSession.deactivate() }
                }
            }
    }

    @ViewBuilder private var screen: some View {
        switch route {
        case .registration:
            RegistrationView(profile: profile) { route = .goal }
        case .goal:
            GoalView(profile: profile) { saveGoal() }
        case .start:
            ZStack {
                Color.appGreen.ignoresSafeArea()
                ChildAvatarView(uiImage: profile.photo).frame(width: 320, height: 320)
            }
            .onTapGesture { route = .stages }
            .task { await playLetsGo() }
            .onDisappear { speaker?.stop() }
        case .stages:
            StageView(profile: profile,
                      openSettings: { route = .settings },
                      finished: { route = .performance })
        case .settings:
            SettingsView { choice in
                switch choice {
                case .personalInfo: route = .personalInfo
                case .goal: route = .editGoal
                case .performance: route = .performance
                case .colors: route = .colors
                }
            }
            .overlay(alignment: .topLeading) { back(to: profile.hasGoal ? .start : .goal) }
        case .personalInfo:
            RegistrationView(profile: profile, isEditing: true) { route = .settings }
                .overlay(alignment: .topLeading) {
                    // stays in the page until the info is complete
                    back(to: .settings).disabled(!profile.missing.isEmpty)
                }
        case .editGoal:
            GoalView(profile: profile, isEditing: true) { saveGoal() }
                .overlay(alignment: .topLeading) { back(to: .settings) }
        case .colors:
            ColorsView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .topLeading) { back(to: .settings) }
        case .performance:
            Group {
                if profile.hasGoal {
                    PerformanceView()
                } else {
                    Text("لا يوجد هدف بعد").font(.pageTitle)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .topLeading) { back(to: .settings) }
        }
    }

    // "let's go" voice on the screen with the child's photo
    private func playLetsGo() async {
        let name = profile.gender == .girl ? "letsgogirl.mp3" : "letsgoboy.mp3"
        guard let url = DataLoader.fileURL(name) else { return }
        await AudioSession.activate()
        if Task.isCancelled { return }
        speaker = try? AVAudioPlayer(contentsOf: url)
        speaker?.play()
    }

    private func saveGoal() {
        if profile.progress[profile.item] == nil { profile.progress[profile.item] = 0 }
        route = .start
    }

    private func back(to destination: Route) -> some View {
        Button { route = destination } label: {
            Label("رجوع", systemImage: "chevron.backward")
                .font(.heading)
                .foregroundStyle(Color.appInk)
                .padding(.horizontal, 20)
                .frame(minHeight: 48)
                .background(.white, in: Capsule())
                .shadow(radius: 3)
        }
        .padding(.horizontal, 24)
        .padding(.top, 40)
    }
}
