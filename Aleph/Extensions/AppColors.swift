import SwiftUI

/// Palette de couleurs de l'application Aleph
enum AppColors {
    /// Bleu profond - Couleur principale (#1E3A5F)
    static let primary = Color(red: 30/255, green: 58/255, blue: 95/255)

    /// Or/Dore - Couleur secondaire (#C9A227)
    static let secondary = Color(red: 201/255, green: 162/255, blue: 39/255)

    /// Bleu ciel - Couleur d'accent (#4A90D9)
    static let accent = Color(red: 74/255, green: 144/255, blue: 217/255)

    /// Vert succes (#34A853)
    static let success = Color(red: 52/255, green: 168/255, blue: 83/255)

    /// Rouge erreur (#E57373)
    static let error = Color(red: 229/255, green: 115/255, blue: 115/255)

    /// Fond blanc casse (#FAFAFA)
    static let background = Color(red: 250/255, green: 250/255, blue: 250/255)
}

// MARK: - Color Extensions

extension Color {
    /// Cree une couleur a partir d'un code hexadecimal
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
