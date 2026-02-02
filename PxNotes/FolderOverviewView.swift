import SwiftUI

struct FolderOverviewView: View {
    @ObservedObject var folder: Folder
    @EnvironmentObject var appData: AppData
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "folder.fill")
                    .font(.title)
                    .foregroundColor(themeManager.colors.folderIcon)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(folder.name)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(themeManager.colors.text)
                    
                    Text("\(folder.notes.count) \(folder.notes.count == 1 ? "note" : "notes")")
                        .font(.subheadline)
                        .foregroundColor(themeManager.colors.secondaryText)
                }
                
                Spacer()
            }
            .padding()
            .background(themeManager.colors.secondaryBackground)
            
            Divider()
                .background(themeManager.colors.divider)
            
            // Notes grid/list
            if folder.notes.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "note.text")
                        .font(.system(size: 64))
                        .foregroundColor(themeManager.colors.secondaryText)
                    Text("No notes in this folder")
                        .font(.title2)
                        .foregroundColor(themeManager.colors.text)
                    Text("Create a new note with ⌘+N")
                        .font(.caption)
                        .foregroundColor(themeManager.colors.secondaryText)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(themeManager.colors.background)
            } else {
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.adaptive(minimum: 280, maximum: 400), spacing: 16)
                    ], spacing: 16) {
                        ForEach(folder.notes) { note in
                            NotePreviewCard(note: note)
                                .onTapGesture {
                                    appData.selectedNote = note
                                }
                        }
                    }
                    .padding()
                }
                .background(themeManager.colors.background)
            }
        }
        .background(themeManager.colors.background)
    }
}

struct NotePreviewCard: View {
    @ObservedObject var note: Note
    @EnvironmentObject var appData: AppData
    @EnvironmentObject var themeManager: ThemeManager
    
    var isSelected: Bool {
        appData.selectedNote?.id == note.id
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: note.fileType == .markdown ? "doc.richtext" : "doc.text")
                    .foregroundColor(themeManager.colors.accent)
                
                Text(note.title)
                    .font(.headline)
                    .foregroundColor(themeManager.colors.text)
                    .lineLimit(1)
                
                Spacer()
            }
            
            Text(previewText)
                .font(.body)
                .foregroundColor(themeManager.colors.secondaryText)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack {
                Text(note.fileType.rawValue.uppercased())
                    .font(.caption2)
                    .foregroundColor(themeManager.colors.secondaryText)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(themeManager.colors.accentBackground)
                    .cornerRadius(4)
                
                Spacer()
                
                Text(formattedDate)
                    .font(.caption)
                    .foregroundColor(themeManager.colors.secondaryText)
            }
        }
        .padding(12)
        .background(isSelected ? themeManager.colors.selectedNoteBackground : themeManager.colors.secondaryBackground)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(isSelected ? themeManager.colors.accent : themeManager.colors.divider, lineWidth: isSelected ? 2 : 1)
        )
    }
    
    var previewText: String {
        if note.content.isEmpty {
            return "Empty note"
        }
        
        // Get first few lines
        let lines = note.content.components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .prefix(3)
        
        return lines.joined(separator: "\n")
    }
    
    var formattedDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: note.modifiedAt, relativeTo: Date())
    }
}
