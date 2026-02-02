import SwiftUI
import UniformTypeIdentifiers

struct SidebarView: View {
    @EnvironmentObject var appData: AppData
    @EnvironmentObject var themeManager: ThemeManager
    @State private var draggedNote: Note?
    @State private var showingDeleteAlert = false
    @FocusState private var isFocused: Bool
    @State private var focusedItemId: UUID?
    @State private var focusedItemType: ItemType = .note
    @State private var collapsedFolders: Set<UUID> = []
    @State private var currentEmojiIndex = 0
    
    let pixelArtEmojis = ["🎮", "👾", "🕹️", "🖥️", "📟", "🎨", "🔲", "⬛", "⬜"]
    
    let emojiTimer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()
    
    enum ItemType {
        case note, folder
    }
    
    var allItems: [(id: UUID, type: ItemType)] {
        var items: [(id: UUID, type: ItemType)] = []
        for folder in appData.folders {
            items.append((id: folder.id, type: .folder))
            if !collapsedFolders.contains(folder.id) {
                for note in folder.notes {
                    items.append((id: note.id, type: .note))
                }
            }
        }
        return items
    }
    
    var body: some View {
        List {
            ForEach(appData.folders) { folder in
                Section {
                    if !collapsedFolders.contains(folder.id) {
                        ForEach(folder.notes) { note in
                            NoteRowView(note: note)
                                .onDrag {
                                    self.draggedNote = note
                                    return NSItemProvider(object: note.id.uuidString as NSString)
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    handleNoteSelection(note)
                                }
                        }
                        .id(folder.notes.map { $0.id })
                        
                        // Empty state - allows clicking on empty folders
                        if folder.notes.isEmpty {
                            Text("No notes")
                                .font(.caption)
                                .foregroundColor(themeManager.colors.secondaryText)
                                .italic()
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                        }
                    }
                } header: {
                    FolderHeaderView(
                        folder: folder, 
                        draggedNote: $draggedNote,
                        isCollapsed: collapsedFolders.contains(folder.id)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        let shiftPressed = NSEvent.modifierFlags.contains(.shift)
                        if shiftPressed {
                            handleFolderSelection(folder)
                        } else {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                if collapsedFolders.contains(folder.id) {
                                    // Always expand when collapsed
                                    collapsedFolders.remove(folder.id)
                                } else {
                                    // Only collapse if already expanded
                                    collapsedFolders.insert(folder.id)
                                }
                            }
                            // Also select the folder when toggling
                            handleFolderSelection(folder)
                        }
                    }
                }
            }
        }
        .listStyle(SidebarListStyle())
        .scrollContentBackground(.hidden)
        .background(themeManager.colors.sidebarBackground)
        .frame(minWidth: 220, idealWidth: 250, maxWidth: 400)
        .navigationTitle("")
        .focusable()
        .focused($isFocused)
        .toolbar {
            ToolbarItemGroup(placement: .navigation) {
                Button(action: { appData.createNewNote() }) {
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 14))
                }
                .help("New Note (⌘N)")
                
                Button(action: { appData.createNewFolder() }) {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 14))
                }
                .help("New Folder (⌘⇧N)")
                
                Button(action: { appData.isSearching = true }) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14))
                }
                .help("Search (⌘F)")
                
                Button(action: { appData.showingSettings = true }) {
                    Image(systemName: "gear")
                        .font(.system(size: 14))
                }
                .help("Settings (⌘,)")
            }
        }
        .onAppear {
            isFocused = true
            NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                guard self.isFocused else { return event }
                return self.handleKeyEvent(event) ?? event
            }
        }
        .onDeleteCommand {
            if !appData.selectedNotes.isEmpty || !appData.selectedFolders.isEmpty {
                showingDeleteAlert = true
            }
        }
        .alert("Delete Selected Items?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                appData.deleteSelectedItems()
            }
            .keyboardShortcut(.defaultAction)
        } message: {
            let noteCount = appData.selectedNotes.count
            let folderCount = appData.selectedFolders.count
            if noteCount > 0 && folderCount > 0 {
                Text("Are you sure you want to delete \(noteCount) note(s) and \(folderCount) folder(s)? This cannot be undone.")
            } else if noteCount > 0 {
                Text("Are you sure you want to delete \(noteCount) note(s)? This cannot be undone.")
            } else {
                Text("Are you sure you want to delete \(folderCount) folder(s) and all their notes? This cannot be undone.")
            }
        }
    }
    
    private func handleNoteSelection(_ note: Note) {
        let shiftPressed = NSEvent.modifierFlags.contains(.shift)
        
        if shiftPressed {
            // Multi-select mode
            if appData.selectedNotes.contains(note.id) {
                appData.selectedNotes.remove(note.id)
            } else {
                appData.selectedNotes.insert(note.id)
            }
        } else {
            // Single select mode
            appData.selectedNotes.removeAll()
            appData.selectedFolders.removeAll()
            appData.selectedNote = note
            appData.selectedFolder = nil
        }
        
        focusedItemId = note.id
        focusedItemType = .note
    }
    
    private func handleFolderSelection(_ folder: Folder) {
        let shiftPressed = NSEvent.modifierFlags.contains(.shift)
        
        if shiftPressed {
            // Multi-select mode
            if appData.selectedFolders.contains(folder.id) {
                appData.selectedFolders.remove(folder.id)
            } else {
                appData.selectedFolders.insert(folder.id)
            }
        } else {
            // Single select mode
            appData.selectedNotes.removeAll()
            appData.selectedFolders.removeAll()
            appData.selectedFolder = folder
            appData.selectedNote = nil
        }
        
        focusedItemId = folder.id
        focusedItemType = .folder
    }
    
    private func handleArrowKey(direction: ArrowDirection, shiftPressed: Bool) {
        let items = allItems
        guard !items.isEmpty else { return }
        
        // Find current focus
        var currentIndex: Int
        if let focusedId = focusedItemId,
           let index = items.firstIndex(where: { $0.id == focusedId }) {
            currentIndex = index
        } else {
            // No focus, start at first item
            currentIndex = direction == .down ? -1 : items.count
        }
        
        // Move to next/previous
        let newIndex: Int
        if direction == .down {
            newIndex = min(currentIndex + 1, items.count - 1)
        } else {
            newIndex = max(currentIndex - 1, 0)
        }
        
        guard newIndex >= 0 && newIndex < items.count else { return }
        
        let item = items[newIndex]
        focusedItemId = item.id
        focusedItemType = item.type
        
        if shiftPressed {
            // Add to selection
            if item.type == .note {
                appData.selectedNotes.insert(item.id)
            } else {
                appData.selectedFolders.insert(item.id)
            }
        } else {
            // Single select
            appData.selectedNotes.removeAll()
            appData.selectedFolders.removeAll()
            
            if item.type == .note {
                if let folder = appData.folders.first(where: { $0.notes.contains(where: { $0.id == item.id }) }),
                   let note = folder.notes.first(where: { $0.id == item.id }) {
                    appData.selectedNote = note
                    appData.selectedFolder = nil
                }
            } else {
                if let folder = appData.folders.first(where: { $0.id == item.id }) {
                    appData.selectedFolder = folder
                    appData.selectedNote = nil
                }
            }
        }
    }
    
    enum ArrowDirection {
        case up, down
    }
    
    private func handleKeyEvent(_ event: NSEvent) -> NSEvent? {
        // Only handle keyboard when sidebar is actually focused
        guard isFocused else { return event }
        
        let shiftPressed = event.modifierFlags.contains(.shift)
        
        switch event.keyCode {
        case 125: // Down arrow
            handleArrowKey(direction: .down, shiftPressed: shiftPressed)
            return nil
        case 126: // Up arrow
            handleArrowKey(direction: .up, shiftPressed: shiftPressed)
            return nil
        case 123: // Left arrow - collapse folder
            if let focusedId = focusedItemId, focusedItemType == .folder {
                _ = withAnimation(.easeInOut(duration: 0.2)) {
                    collapsedFolders.insert(focusedId)
                }
                return nil
            }
        case 124: // Right arrow - expand folder
            if let focusedId = focusedItemId, focusedItemType == .folder {
                _ = withAnimation(.easeInOut(duration: 0.2)) {
                    collapsedFolders.remove(focusedId)
                }
                return nil
            }
        case 36, 76: // Return/Enter - open selected item
            if let focusedId = focusedItemId {
                if focusedItemType == .note {
                    if let folder = appData.folders.first(where: { $0.notes.contains(where: { $0.id == focusedId }) }),
                       let note = folder.notes.first(where: { $0.id == focusedId }) {
                        appData.selectedNote = note
                        appData.selectedFolder = nil
                        return nil
                    }
                } else if focusedItemType == .folder {
                    // Enter on folder: open folder view
                    if let folder = appData.folders.first(where: { $0.id == focusedId }) {
                        appData.selectedFolder = folder
                        appData.selectedNote = nil
                        return nil
                    }
                }
            }
        case 51, 117: // Delete/Backspace
            if !appData.selectedNotes.isEmpty || !appData.selectedFolders.isEmpty {
                showingDeleteAlert = true
                return nil
            }
        case 53: // ESC - clear selection
            if !appData.selectedNotes.isEmpty || !appData.selectedFolders.isEmpty {
                appData.selectedNotes.removeAll()
                appData.selectedFolders.removeAll()
                return nil
            }
        default:
            break
        }
        return event
    }
}

struct FolderHeaderView: View {
    @ObservedObject var folder: Folder
    @Binding var draggedNote: Note?
    let isCollapsed: Bool
    @EnvironmentObject var appData: AppData
    @EnvironmentObject var themeManager: ThemeManager
    @State private var isEditing = false
    @State private var editedName: String = ""
    @State private var showingDeleteAlert = false
    @State private var isDropTarget = false
    @State private var isHovering = false
    
    var isSelected: Bool {
        appData.selectedFolder?.id == folder.id
    }
    
    var isMultiSelected: Bool {
        appData.selectedFolders.contains(folder.id)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                // Disclosure triangle
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(themeManager.colors.secondaryText)
                    .rotationEffect(.degrees(isCollapsed ? 0 : 90))
                    .animation(.easeInOut(duration: 0.2), value: isCollapsed)
                
                Image(systemName: "folder.fill")
                    .foregroundColor(isSelected ? themeManager.colors.accent : themeManager.colors.folderIcon)
                    .font(.system(size: 14))
                
                if isEditing {
                    TextField("Folder name", text: $editedName, onCommit: {
                        if !editedName.trimmingCharacters(in: .whitespaces).isEmpty {
                            appData.renameFolder(folder, to: editedName)
                        }
                        isEditing = false
                    })
                    .textFieldStyle(.plain)
                    .font(.headline)
                    .foregroundColor(themeManager.colors.text)
                } else {
                    Text(folder.name)
                        .font(.headline)
                        .foregroundColor(themeManager.colors.text)
                    
                    Spacer()
                    
                    Text("\(folder.notes.count)")
                        .font(.caption)
                        .foregroundColor(themeManager.colors.secondaryText)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(themeManager.colors.accentBackground)
                        .cornerRadius(10)
                    
                    if isMultiSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(themeManager.colors.accent)
                            .font(.system(size: 14))
                    } else if isSelected {
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(themeManager.colors.accent)
                    }
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(
                isDropTarget ? themeManager.colors.dropTargetHighlight : 
                (isSelected || isMultiSelected) ? themeManager.colors.selectedNoteBackground :
                isHovering ? themeManager.colors.selectedNoteBackground.opacity(0.5) : Color.clear
            )
            .animation(.easeInOut(duration: 0.15), value: isDropTarget)
            .animation(.easeInOut(duration: 0.15), value: isHovering)
            .cornerRadius(8)
            
            // Subtle divider line for better visual separation
            if !isCollapsed {
                Divider()
                    .opacity(0.3)
                    .padding(.horizontal, 12)
                    .padding(.top, 2)
            }
        }
        .onHover { hovering in
            isHovering = hovering
        }
        .contentShape(Rectangle())
        .onDrop(of: [.text], delegate: FolderDropDelegate(
            folder: folder,
            draggedNote: $draggedNote,
            isDropTarget: $isDropTarget,
            appData: appData
        ))
        .contextMenu {
            Button("Rename") {
                editedName = folder.name
                isEditing = true
            }
            
            Divider()
            
            Button(role: .destructive) {
                showingDeleteAlert = true
            } label: {
                Label("Delete Folder", systemImage: "trash")
            }
        }
        .alert("Delete Folder?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                appData.deleteFolder(folder)
            }
        } message: {
            Text("Are you sure you want to delete \"\(folder.name)\" and all its notes? This cannot be undone.")
        }
    }
}

struct NoteRowView: View {
    @ObservedObject var note: Note
    @EnvironmentObject var appData: AppData
    @EnvironmentObject var themeManager: ThemeManager
    @State private var showingDeleteAlert = false
    @State private var isHovering = false
    
    var isSelected: Bool {
        appData.selectedNote?.id == note.id
    }
    
    var isMultiSelected: Bool {
        appData.selectedNotes.contains(note.id)
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: note.fileType == .markdown ? "doc.richtext" : "doc.text")
                .foregroundColor((isSelected || isMultiSelected) ? themeManager.colors.accent : themeManager.colors.noteIcon)
                .font(.system(size: 13))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(note.title)
                    .lineLimit(1)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(themeManager.colors.text)
                Text(note.preview)
                    .font(.caption)
                    .foregroundColor(themeManager.colors.secondaryText)
                    .lineLimit(1)
            }
            
            Spacer()
            
            if isMultiSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(themeManager.colors.accent)
                    .font(.system(size: 14))
            } else if isSelected {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(themeManager.colors.accent)
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(
                    (isSelected || isMultiSelected) ? themeManager.colors.selectedNoteBackground :
                    isHovering ? themeManager.colors.selectedNoteBackground.opacity(0.4) : Color.clear
                )
        )
        .animation(.easeInOut(duration: 0.15), value: isHovering)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
        .onHover { hovering in
            isHovering = hovering
        }
        .contextMenu {
            Button(role: .destructive) {
                showingDeleteAlert = true
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .alert("Delete Note?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                appData.deleteNote(note)
            }
        } message: {
            Text("Are you sure you want to delete \"\(note.title)\"? This cannot be undone.")
        }
    }
}

struct FolderDropDelegate: DropDelegate {
    let folder: Folder
    @Binding var draggedNote: Note?
    @Binding var isDropTarget: Bool
    let appData: AppData
    
    func dropEntered(info: DropInfo) {
        if draggedNote != nil && draggedNote?.folderId != folder.id {
            isDropTarget = true
        }
    }
    
    func dropExited(info: DropInfo) {
        isDropTarget = false
    }
    
    func performDrop(info: DropInfo) -> Bool {
        isDropTarget = false
        guard let note = draggedNote else { return false }
        
        // Don't move if already in this folder
        if note.folderId == folder.id {
            return false
        }
        
        // Animate the move for real-time visual feedback
        withAnimation(.easeInOut(duration: 0.25)) {
            appData.moveNote(note, to: folder)
        }
        draggedNote = nil
        return true
    }
    
    func validateDrop(info: DropInfo) -> Bool {
        return draggedNote != nil && draggedNote?.folderId != folder.id
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: draggedNote != nil ? .move : .cancel)
    }
}
