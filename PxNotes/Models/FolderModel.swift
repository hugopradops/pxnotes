import Foundation
import SwiftUI

class Folder: Identifiable, ObservableObject {
    let id: UUID
    @Published var name: String
    @Published var notes: [Note]
    
    init(id: UUID = UUID(), name: String, notes: [Note] = []) {
        self.id = id
        self.name = name
        self.notes = notes
    }
}
