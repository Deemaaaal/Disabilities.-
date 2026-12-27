import SwiftUI

struct PerformanceView: View {
    @Environment(ChildProfile.self) private var profile
    private let viewModel = PerformanceViewModel()

    var body: some View {
        ScrollView {
            PatternHeader { PhotoRing(photo: profile.photo) }

            VStack(spacing: 0) {
                summaryCard.padding(.bottom, 24)
                ForEach(viewModel.goals(for: profile)) { goal in
                    goalRow(goal)
                    Divider()
                }
            }
            .frame(maxWidth: 1000)
            .padding(.horizontal, 32)
            .padding(.top, 36)
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: .top)
    }

    private var summaryCard: some View {
        HStack(spacing: 16) {
            Image(systemName: "star.circle.fill").font(.largeTitle).foregroundStyle(Color.appGreen)
            Text(viewModel.summary(for: profile)).font(.title2.bold()).foregroundStyle(Color.appInk)
            Spacer()
        }
        .padding(.horizontal, 24)
        .frame(minHeight: 76)
        .background(Color.appYellow, in: .rect(cornerRadius: 20))
    }

    private func goalRow(_ goal: GoalProgress) -> some View {
        HStack(spacing: 16) {
            Image(systemName: goal.icon)
                .font(.title2)
                .foregroundStyle(Color.appBlue)
                .frame(width: 60, height: 60)
                .overlay(Circle().stroke(Color.appInk, lineWidth: 2))
            Text(goal.name)
                .font(.heading)
                .foregroundStyle(Color.appInk)
                .frame(width: 140, alignment: .leading)
            HStack(spacing: 14) {
                ForEach(LearningStage.allCases) { stage in
                    stagePill(stage, state: goal.state(of: stage))
                }
            }
        }
        .padding(.vertical, 18)
    }

    private func stagePill(_ stage: LearningStage, state: GoalProgress.StageState) -> some View {
        let background: Color = switch state {
            case .done:    .appGreen
            case .current: .appYellow
            case .locked:  .appGray
        }
        return HStack(spacing: 6) {
            if state == .done { Image(systemName: "checkmark.square") }
            Text(stage.title).lineLimit(1).minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 10)
        .font(.callout.weight(.semibold))
        .foregroundStyle(Color.appInk)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(background, in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityValue(state == .done ? "مكتملة" : state == .current ? "الحالية" : "لم تبدأ")
    }
}

#Preview {
    PerformanceView().environment(ChildProfile())
}
