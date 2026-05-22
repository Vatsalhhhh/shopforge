import SwiftUI

struct DetailView: View {
    @EnvironmentObject var vm: TodoViewModel
    @Environment(\.dismiss) var dismiss

    let todo: TodoItem
    @State private var showEdit = false
    @State private var localTodo: TodoItem

    init(todo: TodoItem) {
        self.todo = todo
        _localTodo = State(initialValue: todo)
    }

    private var category: TodoCategory? { vm.category(for: localTodo.categoryId) }

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {

                        // Header card
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                CheckButton(isCompleted: localTodo.isCompleted) {
                                    vm.toggleComplete(localTodo)
                                    if let updated = vm.todos.first(where: { $0.id == localTodo.id }) {
                                        localTodo = updated
                                    }
                                }
                                Spacer()
                                PriorityBadge(priority: localTodo.priority)
                            }

                            Text(localTodo.title)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(localTodo.isCompleted ? AppTheme.textTertiary : AppTheme.textPrimary)
                                .strikethrough(localTodo.isCompleted)

                            if !localTodo.notes.isEmpty {
                                Text(localTodo.notes)
                                    .font(.system(size: 14))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(AppTheme.cardPadding)
                        .background(AppTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))

                        // Meta info
                        VStack(spacing: 0) {
                            if let cat = category {
                                DetailRow(icon: cat.icon, iconColor: cat.color, label: "Category", value: cat.name)
                                Divider().background(AppTheme.separator).padding(.leading, 44)
                            }

                            if let due = localTodo.dueDate {
                                DetailRow(
                                    icon: "calendar",
                                    iconColor: localTodo.isOverdue ? AppTheme.danger : AppTheme.accentLight,
                                    label: "Due",
                                    value: dateFormatter.string(from: due),
                                    valueColor: localTodo.isOverdue ? AppTheme.danger : AppTheme.textSecondary
                                )
                                Divider().background(AppTheme.separator).padding(.leading, 44)
                            }

                            DetailRow(icon: "calendar.badge.plus", iconColor: AppTheme.accentLight, label: "Created", value: dateFormatter.string(from: localTodo.createdAt))

                            if let completed = localTodo.completedAt {
                                Divider().background(AppTheme.separator).padding(.leading, 44)
                                DetailRow(icon: "checkmark.circle.fill", iconColor: AppTheme.success, label: "Completed", value: dateFormatter.string(from: completed))
                            }
                        }
                        .background(AppTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))

                        // Tags
                        if !localTodo.tags.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                SectionLabel("Tags")
                                FlowLayout(spacing: 6) {
                                    ForEach(localTodo.tags, id: \.self) { tag in
                                        Text("#\(tag)")
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundColor(AppTheme.accentLight)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(AppTheme.surface)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }

                        // Subtasks
                        if !localTodo.subtasks.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    SectionLabel("Subtasks")
                                    Spacer()
                                    Text("\(localTodo.completedSubtasks)/\(localTodo.subtasks.count)")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(AppTheme.textTertiary)
                                }

                                // Progress
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(AppTheme.elevated).frame(height: 4)
                                        Capsule()
                                            .fill(AppTheme.success)
                                            .frame(width: geo.size.width * localTodo.subtaskProgress, height: 4)
                                    }
                                }
                                .frame(height: 4)

                                VStack(spacing: 0) {
                                    ForEach(localTodo.subtasks) { sub in
                                        HStack(spacing: 12) {
                                            Button {
                                                vm.toggleSubtask(todoId: localTodo.id, subtaskId: sub.id)
                                                if let updated = vm.todos.first(where: { $0.id == localTodo.id }) {
                                                    localTodo = updated
                                                }
                                            } label: {
                                                Image(systemName: sub.isCompleted ? "checkmark.circle.fill" : "circle")
                                                    .foregroundColor(sub.isCompleted ? AppTheme.success : AppTheme.textTertiary)
                                                    .font(.system(size: 20))
                                            }
                                            Text(sub.title)
                                                .font(.system(size: 14))
                                                .foregroundColor(sub.isCompleted ? AppTheme.textTertiary : AppTheme.textPrimary)
                                                .strikethrough(sub.isCompleted)
                                            Spacer()
                                        }
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 12)
                                        if sub.id != localTodo.subtasks.last?.id {
                                            Divider().background(AppTheme.separator).padding(.leading, 46)
                                        }
                                    }
                                }
                                .background(AppTheme.surface)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                            }
                        }

                        // Delete
                        Button {
                            vm.delete(localTodo)
                            dismiss()
                        } label: {
                            Label("Delete Task", systemImage: "trash")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(AppTheme.danger)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(AppTheme.danger.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                        }
                        .padding(.top, 4)
                        .padding(.bottom, 32)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
            }
            .navigationTitle("Task Detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }.foregroundColor(AppTheme.accentLight)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") { showEdit = true }.foregroundColor(AppTheme.accentLight)
                }
            }
            .toolbarBackground(AppTheme.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .sheet(isPresented: $showEdit, onDismiss: {
            if let updated = vm.todos.first(where: { $0.id == localTodo.id }) {
                localTodo = updated
            }
        }) {
            AddTodoView(editingTodo: localTodo)
        }
    }
}

struct PriorityBadge: View {
    let priority: Priority
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: priority.icon).font(.system(size: 11))
            Text(priority.rawValue).font(.system(size: 12, weight: .semibold))
        }
        .foregroundColor(priority.color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(priority.color.opacity(0.15))
        .clipShape(Capsule())
    }
}

struct DetailRow: View {
    let icon      : String
    let iconColor : Color
    let label     : String
    let value     : String
    var valueColor: Color = AppTheme.textSecondary

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .font(.system(size: 16))
                .frame(width: 20)
                .padding(.leading, 14)
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(valueColor)
                .padding(.trailing, 14)
        }
        .padding(.vertical, 13)
    }
}
