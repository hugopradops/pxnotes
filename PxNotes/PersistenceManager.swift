import Foundation
import SwiftUI

class PersistenceManager {
    static let shared = PersistenceManager()
    
    private let appSupportURL: URL
    private let notesDirectory: URL
    
    private init() {
        // Get Application Support directory
        let fileManager = FileManager.default
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        appSupportURL = appSupport.appendingPathComponent("PxNotes", isDirectory: true)
        notesDirectory = appSupportURL.appendingPathComponent("Notes", isDirectory: true)
        
        // Create directories if they don't exist
        try? fileManager.createDirectory(at: appSupportURL, withIntermediateDirectories: true)
        try? fileManager.createDirectory(at: notesDirectory, withIntermediateDirectories: true)
    }
    
    // MARK: - Folder Persistence
    
    func saveFolders(_ folders: [Folder]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        let folderData = folders.map { folder -> FolderData in
            FolderData(
                id: folder.id,
                name: folder.name,
                notes: folder.notes.map { note -> NoteData in
                    NoteData(
                        id: note.id,
                        title: note.title,
                        content: note.content,
                        fileType: note.fileType,
                        folderId: note.folderId,
                        createdAt: note.createdAt,
                        modifiedAt: note.modifiedAt
                    )
                }
            )
        }
        
        let fileURL = appSupportURL.appendingPathComponent("folders.json")
        if let data = try? encoder.encode(folderData) {
            try? data.write(to: fileURL)
        }
    }
    
    func loadFolders() -> [Folder] {
        let fileURL = appSupportURL.appendingPathComponent("folders.json")
        guard let data = try? Data(contentsOf: fileURL) else {
            return createDefaultFolders()
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        guard let folderData = try? decoder.decode([FolderData].self, from: data) else {
            return createDefaultFolders()
        }
        
        return folderData.map { data -> Folder in
            let folder = Folder(id: data.id, name: data.name)
            folder.notes = data.notes.map { noteData -> Note in
                Note(
                    id: noteData.id,
                    title: noteData.title,
                    content: noteData.content,
                    fileType: noteData.fileType,
                    folderId: noteData.folderId,
                    createdAt: noteData.createdAt,
                    modifiedAt: noteData.modifiedAt
                )
            }
            return folder
        }
    }
    
    private func createDefaultFolders() -> [Folder] {
        let inboxFolder = Folder(name: "Inbox")
        let personalFolder = Folder(name: "Personal")
        let workFolder = Folder(name: "Work")
        
        // Add a welcome note
        let welcomeNote = Note(
            title: "Welcome to PxNotes",
            content: """
            # Welcome to PxNotes! 📝
            
            This is a simple and straightforward notes app for macOS.
            
            ## Features:
            - Create and organize notes in folders
            - Drag and drop notes between folders
            - Support for .txt and .md files
            - Auto-save functionality
            - Search through all your notes
            - Markdown preview for .md files
            
            ## Keyboard Shortcuts:
            - ⌘+N: Create new note
            - ⌘+Shift+N: Create new folder
            - ⌘+F: Search notes
            
            Your notes are automatically saved to:
            ~/Library/Application Support/PxNotes/
            
            Happy note-taking! ✨
            """,
            fileType: .markdown,
            folderId: inboxFolder.id
        )
        inboxFolder.notes.append(welcomeNote)
        
        return [inboxFolder, personalFolder, workFolder]
    }
}

// MARK: - Codable Data Structures

struct FolderData: Codable {
    let id: UUID
    let name: String
    let notes: [NoteData]
}

struct NoteData: Codable {
    let id: UUID
    let title: String
    let content: String
    let fileType: FileType
    let folderId: UUID
    let createdAt: Date
    let modifiedAt: Date
}
