import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appData: AppData
    @EnvironmentObject var themeManager: ThemeManager
    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    @State private var showKeyboardHints = false
    
    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView()
                .navigationTitle("")
        } detail: {
            if let note = appData.selectedNote {
                EditorView(note: note)
            } else if let folder = appData.selectedFolder {
                FolderOverviewView(folder: folder)
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "note.text")
                        .font(.system(size: 64))
                        .foregroundColor(themeManager.colors.secondaryText)
                    Text("Select a folder or note to get started")
                        .font(.title2)
                        .foregroundColor(themeManager.colors.text)
                    Text("⌘+N to create a new note")
                        .font(.caption)
                        .foregroundColor(themeManager.colors.secondaryText)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(themeManager.colors.background)
            }
        }
        .navigationSplitViewStyle(.balanced)
        .toolbarColorScheme(.dark, for: .windowToolbar)
        .tint(.white)
        .sheet(isPresented: $appData.isSearching) {
            SearchView()
        }
        .sheet(isPresented: $appData.showingSettings) {
            SettingsView()
        }
        .overlay(alignment: .bottom) {
            KeyboardHintsBar(isVisible: showKeyboardHints)
        }
        .onAppear {
            // Show keyboard hints briefly
            showKeyboardHints = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                withAnimation {
                    showKeyboardHints = false
                }
            }
        }
    }
}

struct KeyboardHintsBar: View {
    let isVisible: Bool
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        if isVisible {
            HStack(spacing: 20) {
                KeyboardHint(key: "↑↓", description: "Navigate")
                KeyboardHint(key: "⏎", description: "Open")
                KeyboardHint(key: "⌘[", description: "Back")
                KeyboardHint(key: "⌘N", description: "New note")
                KeyboardHint(key: "⌘F", description: "Search")
                KeyboardHint(key: "⌫", description: "Delete")
                
                Spacer()
                
                Text("Keyboard navigation enabled")
                    .font(.caption2)
                    .foregroundColor(themeManager.colors.secondaryText.opacity(0.7))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .overlay(
                Rectangle()
                    .fill(themeManager.colors.divider.opacity(0.3))
                    .frame(height: 1),
                alignment: .top
            )
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

struct KeyboardHint: View {
    let key: String
    let description: String
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        HStack(spacing: 4) {
            Text(key)
                .font(.caption.monospaced())
                .fontWeight(.medium)
                .foregroundColor(themeManager.colors.text)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(themeManager.colors.secondaryBackground)
                .cornerRadius(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(themeManager.colors.divider, lineWidth: 1)
                )
            
            Text(description)
                .font(.caption)
                .foregroundColor(themeManager.colors.secondaryText)
        }
    }
}
