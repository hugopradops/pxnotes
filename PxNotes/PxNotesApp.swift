import SwiftUI

@main
struct PxNotesApp: App {
    @StateObject private var appData = AppData()
    @StateObject private var themeManager = ThemeManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appData)
                .environmentObject(themeManager)
                .frame(minWidth: 800, minHeight: 600)
                .onAppear {
                    appData.loadData()
                }
                .navigationTitle("")
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Note") {
                    appData.createNewNote()
                }
                .keyboardShortcut("n", modifiers: .command)
                
                Button("New Folder") {
                    appData.createNewFolder()
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])
            }
            
            CommandGroup(after: .textEditing) {
                Button("Find Notes...") {
                    appData.isSearching = true
                }
                .keyboardShortcut("f", modifiers: .command)
            }
            
            CommandGroup(replacing: .undoRedo) {
                Button("Back") {
                    appData.navigateBack()
                }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(!appData.canNavigateBack)
            }
            
            CommandGroup(after: .saveItem) {
                Button("Save") {
                    appData.saveData()
                }
                .keyboardShortcut("s", modifiers: .command)
            }
            
            CommandGroup(after: .appSettings) {
                Button("Preferences...") {
                    appData.showingSettings = true
                }
                .keyboardShortcut(",", modifiers: .command)
            }
        }
    }
}

class AppData: ObservableObject {
    @Published var folders: [Folder] = []
    @Published var selectedNote: Note?
    @Published var selectedFolder: Folder?
    @Published var selectedNotes: Set<UUID> = []
    @Published var selectedFolders: Set<UUID> = []
    @Published var isSearching = false
    @Published var searchText = ""
    @Published var showingSettings = false
    
    // Navigation state
    var canNavigateBack: Bool {
        selectedNote != nil || selectedFolder != nil
    }
    
    init() {
        // Data is saved automatically on create/delete operations
        // Also supports manual save with Cmd+S
    }
    
    func navigateBack() {
        if selectedNote != nil {
            // Navigate from note to folder view
            selectedNote = nil
        } else if selectedFolder != nil {
            // Clear folder selection
            selectedFolder = nil
        }
    }
    
    func loadData() {
        folders = PersistenceManager.shared.loadFolders()
        
        // Ensure there's always an "Inbox" folder for new notes
        if folders.isEmpty || !folders.contains(where: { $0.name == "Inbox" }) {
            let inboxFolder = Folder(name: "Inbox")
            folders.insert(inboxFolder, at: 0)
        }
    }
    
    func saveData() {
        PersistenceManager.shared.saveFolders(folders)
    }
    
    func createNewNote() {
        // Find or create the Inbox folder
        if let folderIndex = folders.firstIndex(where: { $0.name == "Inbox" }) {
            let newNote = Note(title: "Untitled", content: "", folderId: folders[folderIndex].id)
            folders[folderIndex].notes.insert(newNote, at: 0)
            selectedNote = newNote
            selectedFolder = nil
            selectedNotes.removeAll()
            selectedFolders.removeAll()
            saveData()
        } else {
            // Create Inbox folder if it doesn't exist
            let inboxFolder = Folder(name: "Inbox")
            folders.insert(inboxFolder, at: 0)
            let newNote = Note(title: "Untitled", content: "", folderId: inboxFolder.id)
            folders[0].notes.insert(newNote, at: 0)
            selectedNote = newNote
            selectedFolder = nil
            selectedNotes.removeAll()
            selectedFolders.removeAll()
            saveData()
        }
    }
    
    func createNewFolder() {
        let newFolder = Folder(name: "New Folder")
        folders.append(newFolder)
        saveData()
    }
    
    func renameFolder(_ folder: Folder, to newName: String) {
        folder.name = newName
    }
    
    func deleteFolder(_ folder: Folder) {
        // Remove any selected notes that belong to this folder
        for note in folder.notes {
            selectedNotes.remove(note.id)
        }
        
        folders.removeAll { $0.id == folder.id }
        if let note = selectedNote, note.folderId == folder.id {
            selectedNote = nil
        }
        selectedFolders.remove(folder.id)
        saveData()
    }
    
    func deleteSelectedItems() {
        // Delete selected notes
        for noteId in selectedNotes {
            if let folder = folders.first(where: { $0.notes.contains(where: { $0.id == noteId }) }),
               let note = folder.notes.first(where: { $0.id == noteId }) {
                deleteNote(note)
            }
        }
        
        // Delete selected folders
        for folderId in selectedFolders {
            if let folder = folders.first(where: { $0.id == folderId }) {
                deleteFolder(folder)
            }
        }
        
        selectedNotes.removeAll()
        selectedFolders.removeAll()
    }
    
    func moveNote(_ note: Note, to folder: Folder) {
        // Trigger UI update
        objectWillChange.send()
        
        // Remove from old folder
        for folderIndex in folders.indices {
            if let noteIndex = folders[folderIndex].notes.firstIndex(where: { $0.id == note.id }) {
                folders[folderIndex].objectWillChange.send()
                folders[folderIndex].notes.remove(at: noteIndex)
                break
            }
        }
        
        // Add to new folder
        note.folderId = folder.id
        if let targetFolderIndex = folders.firstIndex(where: { $0.id == folder.id }) {
            folders[targetFolderIndex].objectWillChange.send()
            folders[targetFolderIndex].notes.insert(note, at: 0)
        }
    }
    
    func deleteNote(_ note: Note) {
        for folderIndex in folders.indices {
            if let noteIndex = folders[folderIndex].notes.firstIndex(where: { $0.id == note.id }) {
                folders[folderIndex].notes.remove(at: noteIndex)
                if selectedNote?.id == note.id {
                    selectedNote = nil
                }
                selectedNotes.remove(note.id)
                saveData()
                break
            }
        }
    }
    
    var searchResults: [(folder: Folder, note: Note)] {
        guard !searchText.isEmpty else { return [] }
        
        var results: [(Folder, Note)] = []
        let lowercaseSearch = searchText.lowercased()
        
        for folder in folders {
            for note in folder.notes {
                if note.title.lowercased().contains(lowercaseSearch) ||
                   note.content.lowercased().contains(lowercaseSearch) {
                    results.append((folder, note))
                }
            }
        }
        
        return results
    }
}
