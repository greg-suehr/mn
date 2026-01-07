import Foundation

struct Project: Identifiable, Hashable {
    let id: UUID
    var name: String
    var parentId: UUID?
    var createdAt: Date
    
    init(id: UUID = UUID(), name: String, parentId: UUID? = nil, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.parentId = parentId
        self.createdAt = createdAt
    }
}

struct Note: Identifiable, Hashable {
    let id: UUID
    var title: String
    var content: String
    var projectId: UUID
    var createdAt: Date
    var modifiedAt: Date
    
    init(id: UUID = UUID(), title: String, content: String = "", projectId: UUID, createdAt: Date = Date(), modifiedAt: Date = Date()) {
        self.id = id
        self.title = title
        self.content = content
        self.projectId = projectId
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
    }
}
