import SwiftUI

struct TodoRowView: View {
    @EnvironmentObject var vm: TodoViewModel
    let todo: TodoItem
    var onTap: () -> Void

    @State private var isPressed = false

    private var category: TodoCategory? { vm.category(for: todo.categoryId) }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Priority bar
                RoundedRectangle(cornerRadius: 3)
                    .fill(todo.isCompleted ? AppTheme.elevated : todo.priority.color)
                    .frame(width: 4)
                    .padding(.vertical, 4)

                // Check button
                CheckButton(isCompleted: todo.isCompleted) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        vm.toggleComplete(todo)
                    }
                }

                // Content
                VStack(alignment: .leading, spacing: 5) {
                    Text(todo.title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(todo.isCompleted ? AppTheme.textTertiary : AppTheme.textPrimary)
                        .strikethrough(todo.isCompleted, color: AppTheme.textTertiary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    // Meta row
                    HStack(spacing: 8) {
                        if let cat = category {
                            Label(cat.name, systemImage: cat.icon)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(cat.color)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(cat.color.opacity(0.15))
                                .clipShape(Capsule())
                        }

                        if let due = todo.dueDate {
                            Label(dueDateLabel(due), systemImage: "calendar")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(todo.isOverdue ? AppTheme.danger : AppTheme.textTertiary)
                        }

                        if !todo.tags.isEmpty {
                            HStack(spacing: 4) {
                                ForEach(todo.tags.prefix(2), id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.system(size: 11))
                                        .foregroundColor(AppTheme.accentLight)
                                }
                            }
                        }
                    }

                    // Subtask progress
                    if !todo.subtasks.isEmpty {
                        HStack(spacing: 6) {
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(AppTheme.elevated).frame(height: 3)
                                    Capsule()
                                        .fill(AppTheme.success)
                                        .frame(width: geo.size.width * todo.subtaskProgress, height: 3)
                                }
                            }
                            .frame(height: 3)

                            Text("\(todo.completedSubtasks)/\(todo.subtasks.count)")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(AppTheme.textTertiary)
                        }
                        .padding(.top, 2)
                    }
                }

                Spacer(minLength: 0)

                // Priority icon
                if !todo.isCompleted {
                    Image(systemName: todo.priority.icon)
                        .font(.system(size: 12))
                        .foregroundColor(todo.priority.color.opacity(0.7))
                }
            }
            .padding(14)
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            .scaleEffect(isPressed ? 0.98 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.easeInOut(duration: 0.1)) { isPressed = true } }
                .onEnded   { _ in withAnimation(.easeInOut(duration: 0.15)) { isPressed = false } }
        )
    }

    private func dueDateLabel(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date)     { return "Today" }
        if Calendar.current.isDateInTomorrow(date)  { return "Tomorrow" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: date)
    }
}

struct CheckButton: View {
    let isCompleted : Bool
    let action      : () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .stroke(isCompleted ? AppTheme.success : AppTheme.elevated, lineWidth: 2)
                    .frame(width: 26, height: 26)

                if isCompleted {
                    Circle()
                        .fill(AppTheme.success)
                        .frame(width: 26, height: 26)
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
