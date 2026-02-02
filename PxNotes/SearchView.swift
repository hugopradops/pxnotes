import SwiftUI

struct SearchView: View {
    @EnvironmentObject var appData: AppData
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(themeManager.colors.secondaryText)
                
                TextField("Search notes...", text: $appData.searchText)
                    .textFieldStyle(.plain)
                    .font(.title3)
                    .foregroundColor(themeManager.colors.text)
                
                if !appData.searchText.isEmpty {
                    Button(action: { appData.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(themeManager.colors.secondaryText)
                    }
                    .buttonStyle(.plain)
                }
                
                Button("Done") {
                    appData.isSearching = false
                    appData.searchText = ""
                    dismiss()
                }
                .keyboardShortcut(.escape, modifiers: [])
            }
            .padding()
            .background(themeManager.colors.secondaryBackground)
            
            Divider()
                .background(themeManager.colors.divider)
            
            // Results
            if appData.searchText.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(themeManager.colors.secondaryText)
                    Text("Search your notes")
                        .font(.title2)
                        .foregroundColor(themeManager.colors.text)
                    Text("Type to find notes by title or content")
                        .foregroundColor(themeManager.colors.secondaryText)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(themeManager.colors.background)
            } else if appData.searchResults.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(themeManager.colors.secondaryText)
                    Text("No results found")
                        .font(.title2)
                        .foregroundColor(themeManager.colors.text)
                    Text("Try different keywords")
                        .foregroundColor(themeManager.colors.secondaryText)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(themeManager.colors.background)
            } else {
                List {
                    ForEach(appData.searchResults, id: \.note.id) { result in
                        SearchResultRow(folder: result.folder, note: result.note)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                appData.selectedNote = result.note
                                appData.isSearching = false
                                appData.searchText = ""
                                dismiss()
                            }
                    }
                }
                .listStyle(.inset)
                .scrollContentBackground(.hidden)
                .background(themeManager.colors.background)
            }
        }
        .frame(width: 600, height: 500)
        .background(themeManager.colors.background)
    }
}

struct SearchResultRow: View {
    let folder: Folder
    @ObservedObject var note: Note
    @EnvironmentObject var appData: AppData
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: note.fileType == .markdown ? "doc.richtext" : "doc.text")
                    .foregroundColor(themeManager.colors.accent)
                
                Text(note.title)
                    .font(.headline)
                    .foregroundColor(themeManager.colors.text)
                
                Spacer()
                
                Text(folder.name)
                    .font(.caption)
                    .foregroundColor(themeManager.colors.secondaryText)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(themeManager.colors.accentBackground)
                    .cornerRadius(4)
            }
            
            Text(highlightedPreview)
                .font(.body)
                .foregroundColor(themeManager.colors.secondaryText)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }
    
    var highlightedPreview: String {
        let content = note.content
        guard !appData.searchText.isEmpty else { return note.preview }
        
        // Get context around the search term
        let lowercaseContent = content.lowercased()
        let lowercaseSearch = appData.searchText.lowercased()
        
        if let range = lowercaseContent.range(of: lowercaseSearch) {
            let startIndex = content.index(range.lowerBound, offsetBy: -30, limitedBy: content.startIndex) ?? content.startIndex
            let endIndex = content.index(range.upperBound, offsetBy: 30, limitedBy: content.endIndex) ?? content.endIndex
            
            var preview = String(content[startIndex..<endIndex])
            if startIndex != content.startIndex {
                preview = "..." + preview
            }
            if endIndex != content.endIndex {
                preview = preview + "..."
            }
            return preview
        }
        
        return note.preview
    }
}
