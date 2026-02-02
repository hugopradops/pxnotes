import SwiftUI

struct SettingsView: View {
    @ObservedObject var themeManager = ThemeManager.shared
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Settings")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(themeManager.colors.text)
                
                Spacer()
                
                Button("Done") {
                    dismiss()
                }
                .foregroundColor(themeManager.colors.accent)
                .keyboardShortcut(.escape, modifiers: [])
            }
            .padding()
            .background(themeManager.colors.secondaryBackground)
            
            Divider()
                .background(themeManager.colors.divider)
            
            // Content
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Appearance")
                        .font(.headline)
                        .foregroundColor(themeManager.colors.text)
                    
                    ForEach(AppTheme.allCases, id: \.self) { theme in
                        ThemeOption(
                            theme: theme,
                            isSelected: themeManager.currentTheme == theme
                        )
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                themeManager.currentTheme = theme
                            }
                        }
                    }
                }
                .padding()
                .background(themeManager.colors.secondaryBackground)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(themeManager.colors.divider, lineWidth: 1)
                )
                .padding()
            }
            .background(themeManager.colors.background)
        }
        .frame(width: 500, height: 400)
        .background(themeManager.colors.background)
    }
}

struct ThemeOption: View {
    let theme: AppTheme
    let isSelected: Bool
    @ObservedObject var themeManager = ThemeManager.shared
    
    var body: some View {
        HStack(spacing: 12) {
            // Preview colors
            HStack(spacing: 4) {
                Circle()
                    .fill(theme.colors.background)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Circle()
                            .strokeBorder(themeManager.colors.divider, lineWidth: 1)
                    )
                
                Circle()
                    .fill(theme.colors.accent)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Circle()
                            .strokeBorder(themeManager.colors.divider.opacity(0.3), lineWidth: 1)
                    )
                
                Circle()
                    .fill(theme.colors.folderIcon)
                    .frame(width: 24, height: 24)
                    .overlay(
                        Circle()
                            .strokeBorder(themeManager.colors.divider.opacity(0.3), lineWidth: 1)
                    )
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(theme.rawValue)
                    .font(.body)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(themeManager.colors.text)
                
                Text(themeDescription(for: theme))
                    .font(.caption)
                    .foregroundColor(themeManager.colors.secondaryText)
            }
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(themeManager.colors.accent)
                    .font(.title3)
            }
        }
        .padding(12)
        .background(isSelected ? themeManager.colors.accentBackground : themeManager.colors.secondaryBackground)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(isSelected ? themeManager.colors.accent : themeManager.colors.divider, lineWidth: 2)
        )
    }
    
    private func themeDescription(for theme: AppTheme) -> String {
        switch theme {
        case .pxlight:
            return "Clean and modern light theme with blue accents"
        case .pxdark:
            return "Custom dark theme with blue accents"
        case .dracula:
            return "Popular dark theme with purple and pink"
        }
    }
}
