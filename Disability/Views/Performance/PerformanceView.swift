import SwiftUI

struct PerformanceView: View {
    @Environment(ChildProfile.self) private var profile
    @State private var viewModel = PerformanceViewModel()

    var body: some View {
        VStack(spacing: 0) {
            ProfilePhotoHeader {
                PhotoCircle(image: profile.photo.map(Image.init(uiImage:)))
            }

            VStack(spacing: 0) {
                summaryCard
                    .padding(.bottom, 24)

                ForEach(viewModel.goals) { goal in
                    goalRow(goal)
                    Divider()
                }
            }
            .frame(maxWidth: 1000)
            .padding(.horizontal, 32)
            .padding(.top, 36)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .ignoresSafeArea(edges: .top)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.light)
    }

    // MARK: Yellow summary card
    private var summaryCard: some View {
        HStack(spacing: 16) {
            Image(systemName: "star.circle.fill")
                .font(.system(size: 40))
                .foregroundStyle(Color.appGreen)
            Text(viewModel.summary(childName: profile.name))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.appInk)
            Spacer()
        }
        .padding(.horizontal, 24)
        .frame(height: 76)
        .background(Color.appYellow, in: RoundedRectangle(cornerRadius: 20))
    }

    // MARK: One goal row
    private func goalRow(_ goal: GoalProgress) -> some View {
        HStack(spacing: 16) {
            Image(systemName: goal.icon)
                .font(.system(size: 26))
                .foregroundStyle(Color.appBlue)
                .frame(width: 60, height: 60)
                .background(Circle().fill(Color.white))
                .overlay(Circle().stroke(Color.appInk, lineWidth: 2))

            Text(goal.name)
                .font(.system(size: 18, weight: .bold))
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
            if state == .done {
                Image(systemName: "checkmark.square")
                    .font(.system(size: 15, weight: .semibold))
            }
            Text(stage.title)
                .font(.system(size: 16, weight: .semibold))
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 10)
        .foregroundStyle(Color.appInk)
        .frame(maxWidth: .infinity)
        .frame(height: 48)
        .background(background, in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityValue(state == .done ? "مكتملة" : state == .current ? "الحالية" : "لم تبدأ")
    }
}

#Preview {
    PerformanceView()
        .environment(ChildProfile())
}
