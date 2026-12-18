import SwiftUI

enum Theme {
    static let accent = Color("AccentColor")
    static let onSunset = Color(.onSunset)
    static let secondaryText = Color(.secondaryText)

    static let sunset = LinearGradient(
        colors: [Color(.sunsetStart), accent],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}
