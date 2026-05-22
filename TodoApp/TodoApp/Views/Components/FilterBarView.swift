import SwiftUI

struct FilterBarView: View {
    @EnvironmentObject var vm: TodoViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(FilterOption.allCases) { option in
                    FilterChip(
                        label: option.rawValue,
                        count: count(for: option),
                        isSelected: vm.selectedFilter == option
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            vm.selectedFilter = option
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func count(for option: FilterOption) -> Int {
        switch option {
        case .all:       return vm.todos.count
        case .active:    return vm.todos.filter { !$0.isCompleted }.count
        case .today:     return vm.todos.filter(\.isDueToday).count
        case .overdue:   return vm.todos.filter(\.isOverdue).count
        case .completed: return vm.todos.filter(\.isCompleted).count
        }
    }
}

struct FilterChip: View {
    let label      : String
    let count      : Int
    let isSelected : Bool
    let action     : () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(label)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 11, weight: .semibold))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color.white.opacity(0.25) : AppTheme.elevated)
                        .clipShape(Capsule())
                }
            }
            .foregroundColor(isSelected ? .white : AppTheme.textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? AppTheme.accent : AppTheme.surface)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
