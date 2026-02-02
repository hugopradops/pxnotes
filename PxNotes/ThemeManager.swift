import SwiftUI

enum AppTheme: String, CaseIterable, Codable {
    case pxlight = "PxLight"
    case pxdark = "PxDark"
    case dracula = "Dracula"
    
    var colors: ThemeColors {
        switch self {
        case .pxlight:
            return ThemeColors(
                background: Color.white,
                secondaryBackground: Color(red: 0.97, green: 0.97, blue: 0.98),
                text: Color(red: 0.15, green: 0.15, blue: 0.18),
                secondaryText: Color(red: 0.45, green: 0.45, blue: 0.50),
                accent: Color(red: 0.0, green: 0.48, blue: 0.99),
                accentBackground: Color(red: 0.0, green: 0.48, blue: 0.99).opacity(0.1),
                sidebarBackground: Color(red: 0.98, green: 0.98, blue: 0.99),
                selectedNoteBackground: Color(red: 0.0, green: 0.48, blue: 0.99).opacity(0.15),
                divider: Color(red: 0.88, green: 0.88, blue: 0.90),
                folderIcon: Color(red: 0.0, green: 0.48, blue: 0.99),
                noteIcon: Color(red: 0.45, green: 0.45, blue: 0.50),
                dropTargetHighlight: Color(red: 0.0, green: 0.48, blue: 0.99).opacity(0.3)
            )
        case .pxdark:
            return ThemeColors(
                background: Color(red: 0.12, green: 0.12, blue: 0.14),
                secondaryBackground: Color(red: 0.16, green: 0.16, blue: 0.18),
                text: Color(red: 0.90, green: 0.90, blue: 0.92),
                secondaryText: Color(red: 0.60, green: 0.60, blue: 0.65),
                accent: Color(red: 0.40, green: 0.70, blue: 1.00),
                accentBackground: Color(red: 0.40, green: 0.70, blue: 1.00).opacity(0.15),
                sidebarBackground: Color(red: 0.14, green: 0.14, blue: 0.16),
                selectedNoteBackground: Color(red: 0.40, green: 0.70, blue: 1.00).opacity(0.20),
                divider: Color.white.opacity(0.10),
                folderIcon: Color(red: 0.40, green: 0.70, blue: 1.00),
                noteIcon: Color(red: 0.60, green: 0.60, blue: 0.65),
                dropTargetHighlight: Color(red: 0.40, green: 0.70, blue: 1.00).opacity(0.30)
            )
        case .dracula:
            return ThemeColors(
                background: Color(red: 0.16, green: 0.16, blue: 0.21),
                secondaryBackground: Color(red: 0.19, green: 0.19, blue: 0.25),
                text: Color(red: 0.95, green: 0.96, blue: 0.97),
                secondaryText: Color(red: 0.62, green: 0.63, blue: 0.71),
                accent: Color(red: 1.00, green: 0.47, blue: 0.78),
                accentBackground: Color(red: 1.00, green: 0.47, blue: 0.78).opacity(0.15),
                sidebarBackground: Color(red: 0.17, green: 0.17, blue: 0.22),
                selectedNoteBackground: Color(red: 0.31, green: 0.32, blue: 0.41),
                divider: Color(red: 0.28, green: 0.28, blue: 0.36),
                folderIcon: Color(red: 0.74, green: 0.58, blue: 0.98),
                noteIcon: Color(red: 0.62, green: 0.63, blue: 0.71),
                dropTargetHighlight: Color(red: 1.00, green: 0.47, blue: 0.78).opacity(0.30)
            )
        }
    }
}

struct ThemeColors {
    let background: Color
    let secondaryBackground: Color
    let text: Color
    let secondaryText: Color
    let accent: Color
    let accentBackground: Color
    let sidebarBackground: Color
    let selectedNoteBackground: Color
    let divider: Color
    let folderIcon: Color
    let noteIcon: Color
    let dropTargetHighlight: Color
}

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: AppTheme {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selectedTheme")
        }
    }
    
    private init() {
        if let savedTheme = UserDefaults.standard.string(forKey: "selectedTheme"),
           let theme = AppTheme(rawValue: savedTheme) {
            currentTheme = theme
        } else {
            currentTheme = .pxlight
        }
    }
    
    var colors: ThemeColors {
        currentTheme.colors
    }
}

struct ThemeKey: EnvironmentKey {
    static let defaultValue = ThemeManager.shared
}

extension EnvironmentValues {
    var theme: ThemeManager {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}
