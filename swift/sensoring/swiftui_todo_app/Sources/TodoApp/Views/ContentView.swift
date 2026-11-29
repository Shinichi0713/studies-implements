import SwiftUI
import SwiftData

public struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: TodoListViewModel
    @State private var showAddSheet = false

    public init() {
        _viewModel = State(initialValue: TodoListViewModel())
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ProgressView(value: viewModel.completionRate)
                    .padding(.horizontal)
                    .padding(.top, 8)
                Text("完了率: \(Int(viewModel.completionRate * 100))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                List {
                    ForEach(viewModel.filteredItems) { item in
                        TodoRowView(item: item) {
                            viewModel.toggleCompletion(item)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            viewModel.deleteItem(viewModel.filteredItems[index])
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Todoリスト")
            .searchable(text: $viewModel.searchText, prompt: "検索")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu("フィルタ: \(viewModel.filter.rawValue)") {
                        ForEach(TodoListViewModel.Filter.allCases, id: \.self) { filter in
                            Button(filter.rawValue) {
                                viewModel.filter = filter
                            }
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("並び替え") {
                        ForEach(TodoListViewModel.Sort.allCases, id: \.self) { sort in
                            Button(sort.rawValue) {
                                viewModel.sort = sort
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddTodoView { title, priority, dueDate, notes, tags in
                    viewModel.addItem(title: title, priority: priority, dueDate: dueDate, notes: notes, tags: tags)
                }
            }
            .alert("エラー", isPresented: $viewModel.showError) {
                Button("OK") { viewModel.showError = false }
            } message: {
                Text(viewModel.errorMessage ?? "不明なエラー")
            }
            .onAppear {
                viewModel = TodoListViewModel(modelContext: modelContext)
                viewModel.loadLocalItems()
            }
            .refreshable {
                await viewModel.fetchFromServer()
            }
        }
    }
}
