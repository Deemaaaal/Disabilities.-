import SwiftUI

// Placeholder for the activities
struct ActivityView: View {
    let activity: Activity

    var body: some View {
        Text("نشاط: \(activity.id)")
            .font(.largeTitle)
            .foregroundColor(.gray)
    }
}
