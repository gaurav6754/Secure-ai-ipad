import SwiftUI

enum SecureTheme {
    // Matches SECURE AI v3.0.10 desktop ui_theme.py dark palette
    static let bg      = Color(hex: 0x0E1018)
    static let side    = Color(hex: 0x12141F)
    static let card    = Color(hex: 0x1A1D2B)
    static let panel   = Color(hex: 0x232739)
    static let line    = Color(hex: 0x2B3047)
    static let fg      = Color(hex: 0xECEEF7)
    static let muted   = Color(hex: 0x8B91A8)
    static let accent  = Color(hex: 0x8B7BFF)
    static let blue    = Color(hex: 0x3B82F6)
    static let violet  = Color(hex: 0x7C3AED)
    static let green   = Color(hex: 0x22C55E)
    static let red     = Color(hex: 0xEF4444)
    static let amber   = Color(hex: 0xF5A524)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
