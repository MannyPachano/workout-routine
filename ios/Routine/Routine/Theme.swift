import SwiftUI

enum Theme {
    static let bg = Color(red: 18 / 255, green: 18 / 255, blue: 18 / 255)
    static let card = Color(red: 27 / 255, green: 27 / 255, blue: 27 / 255)
    static let row = Color(red: 35 / 255, green: 35 / 255, blue: 35 / 255)
    static let line = Color(red: 51 / 255, green: 51 / 255, blue: 51 / 255)
    static let border = Color(red: 74 / 255, green: 74 / 255, blue: 74 / 255)
    static let text = Color(red: 214 / 255, green: 214 / 255, blue: 214 / 255)
    static let head = Color(red: 240 / 255, green: 240 / 255, blue: 240 / 255)
    static let muted = Color(red: 143 / 255, green: 143 / 255, blue: 143 / 255)
    static let accent = Color(red: 161 / 255, green: 158 / 255, blue: 250 / 255)
    static let accentFill = Color(red: 70 / 255, green: 65 / 255, blue: 200 / 255)
    static let accentSoft = Color(red: 38 / 255, green: 36 / 255, blue: 76 / 255)
    static let onAccent = Color(red: 220 / 255, green: 220 / 255, blue: 255 / 255)
    static let ssBg = Color(red: 30 / 255, green: 29 / 255, blue: 52 / 255)
    static let ssLine = Color(red: 56 / 255, green: 55 / 255, blue: 98 / 255)
    static let timerBg = Color(red: 26 / 255, green: 26 / 255, blue: 40 / 255)
    static let ok = Color(red: 110 / 255, green: 206 / 255, blue: 145 / 255)
}

struct SectionLabel: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.caption.weight(.bold))
            .tracking(0.8)
            .foregroundStyle(Theme.muted)
            .padding(.top, 8)
    }
}
