import Foundation
import SwiftUI

enum FileType: String, Codable {
    case text = "txt"
    case markdown = "md"
}

class Note: Identifiable, ObservableObject {
    let id: UUID
    @Published var title: String
    @Published var content: String
    @Published var fileType: FileType
    var folderId: UUID
    let createdAt: Date
    @Published var modifiedAt: Date
    
    init(id: UUID = UUID(), title: String, content: String = "", fileType: FileType = .text, folderId: UUID, createdAt: Date = Date(), modifiedAt: Date = Date()) {
        self.id = id
        self.title = title
        self.content = content
        self.fileType = fileType
        self.folderId = folderId
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
    }
    
    var preview: String {
        let lines = content.components(separatedBy: .newlines)
        return lines.first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) ?? "Empty note"
    }
    
    func updateModifiedDate() {
        modifiedAt = Date()
    }
}
