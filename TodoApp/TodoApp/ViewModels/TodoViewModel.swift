import Foundation
import SwiftUI
import Combine

enum FilterOption: String, CaseIterable, Identifiable {
    case all       = "All"
    case active    = "Active"
    case today     = "Today"
    case overdue   = "Overdue"
    case completed = "Done"
    var id: String { rawValue }
}

enum SortOption: String, CaseIterable, Identifiable {
    case createdAt = "Date Created"
    case dueDate   = "Due Date"
    case priority  = "Priority"
    case title     = "Title"
    var id: String { rawValue }
}

class TodoViewModel: ObservableObject {
    @Published var todos      : [TodoItem]      = []
    @Published var categories : [TodoCategory]  = TodoCategory.defaults
    @Published var searchText      = ""
    @Published var selectedFilter  : FilterOption = .all
    @Published var selectedCatId   : UUID?        = nil
    @Published var sortOption      : SortOption   = .createdAt

    private let todosKey = "app.todos"
    private let catsKey  = "app.categories"

    init() { load() }

    // MARK: - Derived

    var filteredTodos: [TodoItem] {
        var result = todos

        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.notes.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }

        if let catId = selectedCatId {
            result = result.filter { $0.categoryId == catId }
        }

        switch selectedFilter {
        case .all:       break
        case .active:    result = result.filter { !$0.isCompleted }
        case .today:     result = result.filter { $0.isDueToday }
        case .overdue:   result = result.filter { $0.isOverdue }
        case .completed: result = result.filter { $0.isCompleted }
        }

        switch sortOption {
        case .createdAt:
            result.sort { $0.createdAt > $1.createdAt }
        case .dueDate:
            result.sort {
                guard let d1 = $0.dueDate, let d2 = $1.dueDate else { return $0.dueDate != nil }
                return d1 < d2
            }
        case .priority:
            result.sort { $0.priority.sortOrder < $1.priority.sortOrder }
        case .title:
            result.sort { $0.title.localizedCompare($1.title) == .orderedAscending }
        }

        return result
    }

    var stats: (total: Int, completed: Int, active: Int, overdue: Int) {
        let completed = todos.filter(\.isCompleted).count
        let overdue   = todos.filter(\.isOverdue).count
        return (todos.count, completed, todos.count - completed, overdue)
    }

    var todayTodos: [TodoItem] { todos.filter(\.isDueToday) }

    var completionRate: Double {
        guard !todos.isEmpty else { return 0 }
        return Double(todos.filter(\.isCompleted).count) / Double(todos.count)
    }

    var weeklyData: [DayData] {
        let cal = Calendar.current
        return (0..<7).reversed().map { offset in
            let date = cal.date(byAdding: .day, value: -offset, to: Date())!
            let dayTodos = todos.filter {
                guard let d = $0.dueDate else { return false }
                return cal.isDate(d, inSameDayAs: date)
            }
            return DayData(
                date: date,
                total: dayTodos.count,
                completed: dayTodos.filter(\.isCompleted).count
            )
        }
    }

    // MARK: - CRUD

    func add(_ todo: TodoItem) {
        todos.append(todo)
        save()
    }

    func update(_ todo: TodoItem) {
        guard let idx = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        todos[idx] = todo
        save()
    }

    func delete(_ todo: TodoItem) {
        todos.removeAll { $0.id == todo.id }
        save()
    }

    func delete(at offsets: IndexSet) {
        let ids = offsets.map { filteredTodos[$0].id }
        todos.removeAll { ids.contains($0.id) }
        save()
    }

    func toggleComplete(_ todo: TodoItem) {
        guard let idx = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        todos[idx].isCompleted.toggle()
        todos[idx].completedAt = todos[idx].isCompleted ? Date() : nil
        save()
    }

    func toggleSubtask(todoId: UUID, subtaskId: UUID) {
        guard let tIdx = todos.firstIndex(where: { $0.id == todoId }),
              let sIdx = todos[tIdx].subtasks.firstIndex(where: { $0.id == subtaskId }) else { return }
        todos[tIdx].subtasks[sIdx].isCompleted.toggle()
        save()
    }

    func category(for id: UUID?) -> TodoCategory? {
        guard let id else { return nil }
        return categories.first { $0.id == id }
    }

    func addCategory(_ cat: TodoCategory) {
        categories.append(cat)
        save()
    }

    // MARK: - Persistence

    private func save() {
        if let data = try? JSONEncoder().encode(todos) { UserDefaults.standard.set(data, forKey: todosKey) }
        if let data = try? JSONEncoder().encode(categories) { UserDefaults.standard.set(data, forKey: catsKey) }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: todosKey),
           let decoded = try? JSONDecoder().decode([TodoItem].self, from: data) {
            todos = decoded
        }
        if let data = UserDefaults.standard.data(forKey: catsKey),
           let decoded = try? JSONDecoder().decode([TodoCategory].self, from: data) {
            categories = decoded
        }
    }
}

struct DayData: Identifiable {
    let id        = UUID()
    let date      : Date
    let total     : Int
    let completed : Int
    var dayLabel  : String {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f.string(from: date)
    }
}
