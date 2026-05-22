import SwiftUI

struct HomeView: View {
    @EnvironmentObject var vm: TodoViewModel
    @State private var showAdd    = false
    @State private var detailTodo : TodoItem? = nil

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good morning" }
        if h < 17 { return "Good afternoon" }
        return "Good evening"
    }

    private var todayProgress: Double {
        let t = vm.todayTodos
        guard !t.isEmpty else { return 0 }
        return Double(t.filter(\.isCompleted).count) / Double(t.count)
    }

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // ── Header ──────────────────────────────────────
                VStack(spacing: 12) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(greeting)
                                .font(.system(size: 13))
                                .foregroundColor(AppTheme.textSecondary)
                            Text("Your Tasks")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                        }
                        Spacer()
                        // Today ring
                        VStack(spacing: 4) {
                            ZStack {
                                Circle()
                                    .stroke(AppTheme.elevated, lineWidth: 4)
                                    .frame(width: 44, height: 44)
                                Circle()
                                    .trim(from: 0, to: todayProgress)
                                    .stroke(AppTheme.success, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                    .frame(width: 44, height: 44)
                                    .rotationEffect(.degrees(-90))
                                    .animation(.easeInOut(duration: 0.8), value: todayProgress)
                                VStack(spacing: 0) {
                                    Text("\(vm.todayTodos.filter(\.isCompleted).count)")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(AppTheme.textPrimary)
                                }
                            }
                            Text("Today")
                                .font(.system(size: 10))
                                .foregroundColor(AppTheme.textTertiary)
                        }
                    }

                    // Overdue banner
                    if vm.stats.overdue > 0 {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(AppTheme.danger)
                                .font(.system(size: 13))
                            Text("\(vm.stats.overdue) task\(vm.stats.overdue == 1 ? "" : "s") overdue")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(AppTheme.danger)
                            Spacer()
                            Button {
                                withAnimation { vm.selectedFilter = .overdue }
                            } label: {
                                Text("View")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(AppTheme.danger)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(AppTheme.danger.opacity(0.15))
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(AppTheme.danger.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.danger.opacity(0.2), lineWidth: 1))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 12)

                // ── Search ──────────────────────────────────────
                SearchBarView(text: $vm.searchText)
                    .padding(.horizontal, 16)

                // ── Filters ─────────────────────────────────────
                FilterBarView()
                    .padding(.top, 10)

                // ── Category Filter ─────────────────────────────
                CategoryFilterView()
                    .padding(.top, 6)
                    .padding(.bottom, 8)

                Divider().background(AppTheme.separator)

                // ── List ────────────────────────────────────────
                if vm.filteredTodos.isEmpty {
                    EmptyStateView(filter: vm.selectedFilter)
                } else {
                    List {
                        ForEach(vm.filteredTodos) { todo in
                            TodoRowView(todo: todo) { detailTodo = todo }
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                                .listRowSeparator(.hidden)
                        }
                        .onDelete { vm.delete(at: $0) }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(AppTheme.background)
                }
            }

            // ── FAB ─────────────────────────────────────────────
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button { showAdd = true } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 56, height: 56)
                            .background(AppTheme.accent)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.4), radius: 12, x: 0, y: 6)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 12)
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            AddTodoView()
        }
        .sheet(item: $detailTodo) { todo in
            DetailView(todo: todo)
        }
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    let filter: FilterOption

    private var message: (icon: String, title: String, subtitle: String) {
        switch filter {
        case .all:       return ("checkmark.circle", "All clear!", "Tap + to add your first task")
        case .active:    return ("sparkles", "All done!", "No active tasks right now")
        case .today:     return ("sun.max", "Nothing today", "No tasks due today")
        case .overdue:   return ("checkmark.seal.fill", "On track!", "No overdue tasks")
        case .completed: return ("tray", "Nothing here", "Complete a task to see it here")
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: message.icon)
                .font(.system(size: 48))
                .foregroundColor(AppTheme.elevated)
            Text(message.title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(AppTheme.textSecondary)
            Text(message.subtitle)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textTertiary)
                .multilineTextAlignment(.center)
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(32)
    }
}
