import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
public final class TodoListViewModel {
    public var items: [TodoItem] = []
    public var filter: Filter = .all
    public var sort: Sort = .dateDesc
    public var searchText: String = ""
    public var isLoading: Bool = false
    public var errorMessage: String?
    public var showError: Bool = false

    public enum Filter: String, CaseIterable {
        case all = "すべて"
        case active = "未完了"
        case completed = "完了"
        case highPriority = "高優先度"
    }

    public enum Sort: String, CaseIterable {
        case dateDesc = "新しい順"
        case dateAsc = "古い順"
        case priority = "優先度順"
    }

    private let apiService: TodoAPIService
    private let modelContext: ModelContext?

    public init(apiService: TodoAPIService = TodoAPIService(), modelContext: ModelContext? = nil) {
        self.apiService = apiService
        self.modelContext = modelContext
    }

    public var filteredItems: [TodoItem] {
        var result = items

        switch filter {
        case .active:
            result = result.filter { !$0.isCompleted }
        case .completed:
            result = result.filter { $0.isCompleted }
        case .highPriority:
            result = result.filter { $0.priority == .high }
        case .all:
            break
        }

        if !searchText.isEmpty {
            result = result.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }

        switch sort {
        case .dateDesc:
            result.sort { $0.createdAt > $1.createdAt }
        case .dateAsc:
            result.sort { $0.createdAt < $1.createdAt }
        case .priority:
            result.sort { $0.priority.rawValue > $1.priority.rawValue }
        }

        return result
    }

    public var completionRate: Double {
        guard !items.isEmpty else { return 0 }
        let completed = items.filter(\.isCompleted).count
        return Double(completed) / Double(items.count)
    }

    public func loadLocalItems() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<TodoItem>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        do {
            items = try context.fetch(descriptor)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    public func addItem(title: String, priority: TodoItem.Priority, dueDate: Date?, notes: String, tags: [String]) {
        let newItem = TodoItem(title: title, dueDate: dueDate, priority: priority, tags: tags, notes: notes)
        modelContext?.insert(newItem)
        items.insert(newItem, at: 0)
        save()
    }

    public func toggleCompletion(_ item: TodoItem) {
        item.isCompleted.toggle()
        save()
    }

    public func deleteItem(_ item: TodoItem) {
        modelContext?.delete(item)
        items.removeAll { $0.id == item.id }
        save()
    }

    public func updateItem(_ item: TodoItem, title: String, priority: TodoItem.Priority, dueDate: Date?, notes: String) {
        item.title = title
        item.priority = priority
        item.dueDate = dueDate
        item.notes = notes
        save()
    }

    public func fetchFromServer() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let dtos = try await apiService.fetchTodos()
            print("Fetched \(dtos.count) items from server")
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    private func save() {
        do {
            try modelContext?.save()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
