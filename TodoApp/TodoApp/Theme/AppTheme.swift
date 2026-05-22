import SwiftUI

struct AppTheme {
    static let background    = Color(hex: "1C1C1E")
    static let surface       = Color(hex: "2C2C2E")
    static let card          = Color(hex: "3A3A3C")
    static let elevated      = Color(hex: "48484A")
    static let separator     = Color(hex: "38383A")

    static let textPrimary   = Color.white
    static let textSecondary = Color(hex: "EBEBF5", alpha: 0.6)
    static let textTertiary  = Color(hex: "EBEBF5", alpha: 0.3)

    static let accent        = Color(hex: "636366")
    static let accentLight   = Color(hex: "8E8E93")

    static let success       = Color(hex: "34C759")
    static let warning       = Color(hex: "FF9F0A")
    static let danger        = Color(hex: "FF453A")
    static let info          = Color(hex: "0A84FF")

    static let priorityHigh   = Color(hex: "FF453A")
    static let priorityMedium = Color(hex: "FF9F0A")
    static let priorityLow    = Color(hex: "30D158")

    static let cornerRadius: CGFloat  = 14
    static let cardPadding: CGFloat   = 16
}

extension Color {
    init(hex: String, alpha: Double = 1.0) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 3:  (r, g, b) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (r, g, b) = (int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default: (r, g, b) = (255, 255, 255)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: alpha)
    }
}
