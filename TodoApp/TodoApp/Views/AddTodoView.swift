import SwiftUI

struct AddTodoView: View {
    @EnvironmentObject var vm: TodoViewModel
    @Environment(\.dismiss) var dismiss

    var editingTodo: TodoItem?

    @State private var title       = ""
    @State private var notes       = ""
    @State private var priority    : Priority      = .medium
    @State private var categoryId  : UUID?         = nil
    @State private var hasDueDate  = false
    @State private var dueDate     = Date()
    @State private var tagInput    = ""
    @State private var tags        : [String]      = []
    @State private var subtasks    : [SubTask]     = []
    @State private var newSubtask  = ""
    @FocusState private var titleFocused: Bool

    private var isEditing: Bool { editingTodo != nil }

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {

                        // Title
                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel("Task Name")
                            TextField("What needs to be done?", text: $title)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(AppTheme.textPrimary)
                                .tint(AppTheme.accentLight)
                                .focused($titleFocused)
                                .padding(14)
                                .background(AppTheme.surface)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                        }

                        // Notes
                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel("Notes")
                            ZStack(alignment: .topLeading) {
                                if notes.isEmpty {
                                    Text("Add details, links, anything…")
                                        .font(.system(size: 14))
                                        .foregroundColor(AppTheme.textTertiary)
                                        .padding(14)
                                }
                                TextEditor(text: $notes)
                                    .font(.system(size: 14))
                                    .foregroundColor(AppTheme.textPrimary)
                                    .tint(AppTheme.accentLight)
                                    .frame(minHeight: 80)
                                    .scrollContentBackground(.hidden)
                                    .padding(10)
                            }
                            .background(AppTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                        }

                        // Priority
                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel("Priority")
                            HStack(spacing: 10) {
                                ForEach(Priority.allCases) { p in
                                    PriorityButton(priority: p, isSelected: priority == p) {
                                        withAnimation(.spring(response: 0.3)) { priority = p }
                                    }
                                }
                            }
                        }

                        // Category
                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel("Category")
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    NoneChip(isSelected: categoryId == nil) { categoryId = nil }
                                    ForEach(vm.categories) { cat in
                                        CategorySelectChip(cat: cat, isSelected: categoryId == cat.id) {
                                            categoryId = categoryId == cat.id ? nil : cat.id
                                        }
                                    }
                                }
                            }
                        }

                        // Due Date
                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel("Due Date")
                            VStack(spacing: 0) {
                                Toggle(isOn: $hasDueDate.animation()) {
                                    HStack(spacing: 10) {
                                        Image(systemName: "calendar")
                                            .foregroundColor(AppTheme.accentLight)
                                        Text("Set due date")
                                            .font(.system(size: 15))
                                            .foregroundColor(AppTheme.textPrimary)
                                    }
                                }
                                .tint(AppTheme.success)
                                .padding(14)

                                if hasDueDate {
                                    Divider().background(AppTheme.separator)
                                    DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                        .datePickerStyle(.graphical)
                                        .colorScheme(.dark)
                                        .tint(AppTheme.accentLight)
                                        .padding(.horizontal, 8)
                                }
                            }
                            .background(AppTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                        }

                        // Tags
                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel("Tags")
                            VStack(alignment: .leading, spacing: 10) {
                                if !tags.isEmpty {
                                    FlowLayout(spacing: 6) {
                                        ForEach(tags, id: \.self) { tag in
                                            TagBadge(tag: tag) { tags.removeAll { $0 == tag } }
                                        }
                                    }
                                }
                                HStack(spacing: 8) {
                                    Image(systemName: "tag.fill")
                                        .font(.system(size: 13))
                                        .foregroundColor(AppTheme.textTertiary)
                                    TextField("Add tag and press return", text: $tagInput)
                                        .font(.system(size: 14))
                                        .foregroundColor(AppTheme.textPrimary)
                                        .tint(AppTheme.accentLight)
                                        .onSubmit { addTag() }
                                }
                                .padding(14)
                                .background(AppTheme.surface)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                            }
                        }

                        // Subtasks
                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel("Subtasks")
                            VStack(spacing: 0) {
                                ForEach($subtasks) { $sub in
                                    HStack(spacing: 10) {
                                        Button {
                                            withAnimation { sub.isCompleted.toggle() }
                                        } label: {
                                            Image(systemName: sub.isCompleted ? "checkmark.circle.fill" : "circle")
                                                .foregroundColor(sub.isCompleted ? AppTheme.success : AppTheme.textTertiary)
                                        }
                                        TextField("Subtask", text: $sub.title)
                                            .font(.system(size: 14))
                                            .foregroundColor(sub.isCompleted ? AppTheme.textTertiary : AppTheme.textPrimary)
                                            .strikethrough(sub.isCompleted)
                                        Spacer()
                                        Button {
                                            withAnimation { subtasks.removeAll { $0.id == sub.id } }
                                        } label: {
                                            Image(systemName: "minus.circle.fill")
                                                .foregroundColor(AppTheme.danger.opacity(0.7))
                                                .font(.system(size: 16))
                                        }
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                    if sub.id != subtasks.last?.id {
                                        Divider().background(AppTheme.separator).padding(.leading, 44)
                                    }
                                }

                                if !subtasks.isEmpty { Divider().background(AppTheme.separator) }

                                HStack(spacing: 10) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(AppTheme.accentLight)
                                    TextField("Add a subtask", text: $newSubtask)
                                        .font(.system(size: 14))
                                        .foregroundColor(AppTheme.textPrimary)
                                        .tint(AppTheme.accentLight)
                                        .onSubmit { addSubtask() }
                                }
                                .padding(14)
                            }
                            .background(AppTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                        }

                        // Save button
                        Button(action: save) {
                            Text(isEditing ? "Save Changes" : "Create Task")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(title.trimmingCharacters(in: .whitespaces).isEmpty ? AppTheme.elevated : AppTheme.accent)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                        }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                        .padding(.top, 4)
                        .padding(.bottom, 32)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
            }
            .navigationTitle(isEditing ? "Edit Task" : "New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppTheme.accentLight)
                }
            }
            .toolbarBackground(AppTheme.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear { populate(); titleFocused = !isEditing }
    }

    private func populate() {
        guard let t = editingTodo else { return }
        title      = t.title
        notes      = t.notes
        priority   = t.priority
        categoryId = t.categoryId
        tags       = t.tags
        subtasks   = t.subtasks
        if let d = t.dueDate { hasDueDate = true; dueDate = d }
    }

    private func addTag() {
        let t = tagInput.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !t.isEmpty && !tags.contains(t) { tags.append(t) }
        tagInput = ""
    }

    private func addSubtask() {
        let t = newSubtask.trimmingCharacters(in: .whitespacesAndNewlines)
        if !t.isEmpty { subtasks.append(SubTask(title: t)) }
        newSubtask = ""
    }

    private func save() {
        var todo = editingTodo ?? TodoItem(title: "")
        todo.title      = title.trimmingCharacters(in: .whitespacesAndNewlines)
        todo.notes      = notes
        todo.priority   = priority
        todo.categoryId = categoryId
        todo.dueDate    = hasDueDate ? dueDate : nil
        todo.tags       = tags
        todo.subtasks   = subtasks

        if isEditing { vm.update(todo) } else { vm.add(todo) }
        dismiss()
    }
}

// MARK: - Sub-components

struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(AppTheme.textTertiary)
            .textCase(.uppercase)
            .tracking(0.5)
    }
}

struct PriorityButton: View {
    let priority   : Priority
    let isSelected : Bool
    let action     : () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: priority.icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(priority.rawValue)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
            }
            .foregroundColor(isSelected ? .white : AppTheme.textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(isSelected ? priority.color : AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

struct NoneChip: View {
    let isSelected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text("None")
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : AppTheme.textSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? AppTheme.accent : AppTheme.surface)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct CategorySelectChip: View {
    let cat        : TodoCategory
    let isSelected : Bool
    let action     : () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: cat.icon).font(.system(size: 11))
                Text(cat.name).font(.system(size: 13, weight: isSelected ? .semibold : .regular))
            }
            .foregroundColor(isSelected ? .white : AppTheme.textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? cat.color : AppTheme.surface)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct TagBadge: View {
    let tag    : String
    let onRemove: () -> Void
    var body: some View {
        HStack(spacing: 4) {
            Text("#\(tag)")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(AppTheme.accentLight)
            Button(action: onRemove) {
                Image(systemName: "xmark").font(.system(size: 9, weight: .bold))
                    .foregroundColor(AppTheme.textTertiary)
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(AppTheme.surface)
        .clipShape(Capsule())
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(in: proposal.width ?? 0, subviews: subviews).size
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(in: bounds.width, subviews: subviews)
        for (view, frame) in zip(subviews, result.frames) {
            view.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: .unspecified)
        }
    }
    private func layout(in width: CGFloat, subviews: Subviews) -> (size: CGSize, frames: [CGRect]) {
        var frames: [CGRect] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > width && x > 0 { x = 0; y += rowH + spacing; rowH = 0 }
            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + spacing
            rowH = max(rowH, size.height)
        }
        return (CGSize(width: width, height: y + rowH), frames)
    }
}
