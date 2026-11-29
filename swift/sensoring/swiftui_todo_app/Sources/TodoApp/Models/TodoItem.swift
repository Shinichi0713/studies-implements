import Foundation
import SwiftData

@Model
public final class TodoItem {
    @Attribute(.unique) public var id: UUID
    public var title: String
    public var isCompleted: Bool
    public var createdAt: Date
    public var dueDate: Date?
    public var priority: Priority
    public var tags: [String]
    public var notes: String

    public enum Priority: Int, Codable, CaseIterable {
        case low = 0
        case medium = 1
        case high = 2

        public var displayName: String {
            switch self {
            case .low: return "低"
            case .medium: return "中"
            case .high: return "高"
            }
        }

        public var colorName: String {
            switch self {
            case .low: return "gray"
            case .medium: return "orange"
            case .high: return "red"
            }
        }
    }

    public init(
        id: UUID = UUID(),
        title: String,
        isCompleted: Bool = false,
        createdAt: Date = Date(),
        dueDate: Date? = nil,
        priority: Priority = .medium,
        tags: [String] = [],
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.priority = priority
        self.tags = tags
        self.notes = notes
    }
}

public struct TodoItemDTO: Codable, Sendable {
    public let id: UUID
    public let title: String
    public let isCompleted: Bool
    public let createdAt: Date
    public let dueDate: Date?
    public let priority: Int
    public let tags: [String]
    public let notes: String

    public init(from item: TodoItem) {
        self.id = item.id
        self.title = item.title
        self.isCompleted = item.isCompleted
        self.createdAt = item.createdAt
        self.dueDate = item.dueDate
        self.priority = item.priority.rawValue
        self.tags = item.tags
        self.notes = item.notes
    }
}
