import SwiftUI
import Observation

enum Gender {
    case boy, girl
}

/// The child's info. Filled in on registration and shared with every screen.
@Observable
final class ChildProfile {
    var name: String = ""
    var gender: Gender? = nil
    var photo: Image? = nil
}
