import Foundation

extension Date {
    public var isOverdue: Bool {
        return self < Date() && !Calendar.current.isDateInToday(self)
    }
}

extension Array where Element == TodoItem {
    public var groupedByDate: [String: [TodoItem]] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "ja_JP")
        return Dictionary(grouping: self) { formatter.string(from: $0.createdAt) }
    }
}
