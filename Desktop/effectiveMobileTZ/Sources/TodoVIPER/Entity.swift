import Foundation

public struct TodoItem: Equatable, Identifiable, Sendable {
    public let id: UUID
    public var title: String
    public var details: String
    public let createdAt: Date
    public var isCompleted: Bool

    public init(
        id: UUID = UUID(),
        title: String,
        details: String,
        createdAt: Date = .now,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.createdAt = createdAt
        self.isCompleted = isCompleted
    }
}

public struct TodoDraft: Sendable {
    public let title: String
    public let details: String
    public let isCompleted: Bool

    public init(title: String, details: String, isCompleted: Bool = false) {
        self.title = title
        self.details = details
        self.isCompleted = isCompleted
    }
}
