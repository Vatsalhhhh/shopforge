import SwiftUI

struct CategoryFilterView: View {
    @EnvironmentObject var vm: TodoViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                CategoryChip(
                    name: "All",
                    color: AppTheme.accentLight,
                    icon: "tray.fill",
                    isSelected: vm.selectedCatId == nil
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        vm.selectedCatId = nil
                    }
                }

                ForEach(vm.categories) { cat in
                    CategoryChip(
                        name: cat.name,
                        color: cat.color,
                        icon: cat.icon,
                        isSelected: vm.selectedCatId == cat.id
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            vm.selectedCatId = vm.selectedCatId == cat.id ? nil : cat.id
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

struct CategoryChip: View {
    let name       : String
    let color      : Color
    let icon       : String
    let isSelected : Bool
    let action     : () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(name)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
            }
            .foregroundColor(isSelected ? .white : AppTheme.textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? color : AppTheme.surface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? color : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
