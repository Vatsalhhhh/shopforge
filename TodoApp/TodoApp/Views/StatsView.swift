import SwiftUI

struct StatsView: View {
    @EnvironmentObject var vm: TodoViewModel

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Statistics")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                            Text("Your productivity overview")
                                .font(.system(size: 14))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 24))
                            .foregroundColor(AppTheme.accentLight)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                    // Completion ring + numbers
                    HStack(spacing: 16) {
                        CompletionRingCard(rate: vm.completionRate, stats: vm.stats)
                        VStack(spacing: 10) {
                            StatMiniCard(value: vm.stats.total,     label: "Total",     color: AppTheme.accentLight)
                            StatMiniCard(value: vm.stats.active,    label: "Active",    color: AppTheme.warning)
                            StatMiniCard(value: vm.stats.completed, label: "Done",      color: AppTheme.success)
                            StatMiniCard(value: vm.stats.overdue,   label: "Overdue",   color: AppTheme.danger)
                        }
                    }
                    .padding(.horizontal, 16)

                    // Weekly bar chart
                    WeeklyChartCard(data: vm.weeklyData)
                        .padding(.horizontal, 16)

                    // Category breakdown
                    if !vm.categories.isEmpty {
                        CategoryBreakdownCard()
                            .padding(.horizontal, 16)
                    }

                    // Sort options
                    SortCard()
                        .padding(.horizontal, 16)

                    Spacer(minLength: 32)
                }
            }
        }
    }
}

// MARK: - Completion Ring

struct CompletionRingCard: View {
    let rate  : Double
    let stats : (total: Int, completed: Int, active: Int, overdue: Int)

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(AppTheme.elevated, lineWidth: 10)
                    .frame(width: 90, height: 90)
                Circle()
                    .trim(from: 0, to: rate)
                    .stroke(AppTheme.success, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 90, height: 90)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: rate)
                VStack(spacing: 0) {
                    Text("\(Int(rate * 100))%")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("done")
                        .font(.system(size: 10))
                        .foregroundColor(AppTheme.textTertiary)
                }
            }
            Text("Completion")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
}

struct StatMiniCard: View {
    let value: Int
    let label: String
    let color: Color

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 4, height: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text("\(value)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(label)
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Weekly Chart

struct WeeklyChartCard: View {
    let data: [DayData]

    private var maxTotal: Int { data.map(\.total).max() ?? 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("This Week")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(data) { day in
                    VStack(spacing: 6) {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(AppTheme.elevated)
                                .frame(width: 28, height: 80)

                            if day.total > 0 {
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(AppTheme.accentLight)
                                    .frame(width: 28, height: CGFloat(day.total) / CGFloat(maxTotal) * 80)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7), value: day.total)
                            }

                            if day.completed > 0 {
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(AppTheme.success)
                                    .frame(width: 28, height: CGFloat(day.completed) / CGFloat(maxTotal) * 80)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7), value: day.completed)
                            }
                        }
                        Text(day.dayLabel)
                            .font(.system(size: 11))
                            .foregroundColor(
                                Calendar.current.isDateInToday(day.date)
                                    ? AppTheme.textPrimary
                                    : AppTheme.textTertiary
                            )
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            HStack(spacing: 16) {
                LegendDot(color: AppTheme.success,    label: "Completed")
                LegendDot(color: AppTheme.accentLight, label: "Total")
            }
        }
        .padding(AppTheme.cardPadding)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
}

struct LegendDot: View {
    let color: Color
    let label: String
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.system(size: 11)).foregroundColor(AppTheme.textSecondary)
        }
    }
}

// MARK: - Category Breakdown

struct CategoryBreakdownCard: View {
    @EnvironmentObject var vm: TodoViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("By Category")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)

            VStack(spacing: 12) {
                ForEach(vm.categories) { cat in
                    let total     = vm.todos.filter { $0.categoryId == cat.id }.count
                    let completed = vm.todos.filter { $0.categoryId == cat.id && $0.isCompleted }.count
                    let rate      = total > 0 ? Double(completed) / Double(total) : 0

                    HStack(spacing: 12) {
                        Image(systemName: cat.icon)
                            .font(.system(size: 14))
                            .foregroundColor(cat.color)
                            .frame(width: 20)

                        Text(cat.name)
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textSecondary)

                        Spacer()

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(AppTheme.elevated).frame(height: 6)
                                Capsule()
                                    .fill(cat.color)
                                    .frame(width: geo.size.width * rate, height: 6)
                                    .animation(.spring(response: 0.6), value: rate)
                            }
                        }
                        .frame(width: 80, height: 6)

                        Text("\(completed)/\(total)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AppTheme.textTertiary)
                            .frame(width: 32, alignment: .trailing)
                    }
                }
            }
        }
        .padding(AppTheme.cardPadding)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
}

// MARK: - Sort Picker

struct SortCard: View {
    @EnvironmentObject var vm: TodoViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sort Tasks By")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)

            VStack(spacing: 0) {
                ForEach(SortOption.allCases) { option in
                    Button {
                        withAnimation { vm.sortOption = option }
                    } label: {
                        HStack {
                            Text(option.rawValue)
                                .font(.system(size: 14))
                                .foregroundColor(vm.sortOption == option ? AppTheme.textPrimary : AppTheme.textSecondary)
                            Spacer()
                            if vm.sortOption == option {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(AppTheme.success)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)

                    if option != SortOption.allCases.last {
                        Divider().background(AppTheme.separator).padding(.leading, 14)
                    }
                }
            }
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        }
    }
}
