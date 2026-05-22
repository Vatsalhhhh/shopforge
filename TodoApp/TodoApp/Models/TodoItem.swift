import Foundation
import SwiftUI

enum Priority: String, CaseIterable, Codable, Identifiable {
    case high   = "High"
    case medium = "Medium"
    case low    = "Low"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .high:   return AppTheme.priorityHigh
        case .medium: return AppTheme.priorityMedium
        case .low:    return AppTheme.priorityLow
        }
    }

    var icon: String {
        switch self {
        case .high:   return "flame.fill"
        case .medium: return "bolt.fill"
        case .low:    return "leaf.fill"
        }
    }

    var sortOrder: Int {
        switch self { case .high: return 0; case .medium: return 1; case .low: return 2 }
    }
}

struct SubTask: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool = false
}

struct TodoItem: Identifiable, Codable {
    var id          = UUID()
    var title       : String
    var notes       : String  = ""
    var isCompleted : Bool    = false
    var priority    : Priority = .medium
    var categoryId  : UUID?
    var dueDate     : Date?
    var createdAt   : Date    = Date()
    var completedAt : Date?
    var subtasks    : [SubTask] = []
    var tags        : [String]  = []

    var isOverdue: Bool {
        guard let dueDate, !isCompleted else { return false }
        return dueDate < Date()
    }

    var isDueToday: Bool {
        guard let dueDate else { return false }
        return Calendar.current.isDateInToday(dueDate)
    }

    var subtaskProgress: Double {
        guard !subtasks.isEmpty else { return 0 }
        return Double(subtasks.filter(\.isCompleted).count) / Double(subtasks.count)
    }

    var completedSubtasks: Int { subtasks.filter(\.isCompleted).count }
}
