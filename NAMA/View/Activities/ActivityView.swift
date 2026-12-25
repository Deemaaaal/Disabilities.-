import SwiftUI

// One screen for all activities, built on the team's StageFourView
struct ActivityView: View {
    let quiz: Quiz
    let choices: [String]
    let showsQuestion: Bool   // level 1 only
    var onChoose: (String) -> Void

    var body: some View {
        StageFourView(showsPrompt: showsQuestion) {
            picture(quiz.image)
        } options: {
            ForEach(choices, id: \.self) { name in
                StageFourOptionCard(action: { onChoose(name) }) { picture(name) }
            }
        }
        .padding()
    }

    private func picture(_ name: String) -> some View {
        PictureView(picture: Picture(image: name, audio: nil, highlight: nil), color: .clear)
    }
}
