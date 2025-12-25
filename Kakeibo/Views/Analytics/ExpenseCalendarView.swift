import SwiftUI
import SwiftData

/// 支出カレンダー画面 - カレンダー形式で日別支出額を表示
struct ExpenseCalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedDate = Date()
    @State private var viewModel: AnalyticsViewModel?

    private let calendar = Calendar.current
    private let daysOfWeek = ["日", "月", "火", "水", "木", "金", "土"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 月選択ピッカー
                    monthPicker

                    // 月間合計支出カード
                    totalExpenseCard

                    // カレンダーグリッド
                    calendarGrid
                }
                .padding()
            }
            .navigationTitle("支出カレンダー")
            .onAppear {
                if viewModel == nil {
                    viewModel = AnalyticsViewModel(modelContext: modelContext)
                }
            }
        }
    }

    // MARK: - 月選択ピッカー

    private var monthPicker: some View {
        HStack {
            Button {
                selectedDate = calendar.date(byAdding: .month, value: -1, to: selectedDate) ?? selectedDate
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
                    .foregroundStyle(.blue)
            }

            Spacer()

            Text(selectedDate, format: .dateTime.year().month(.wide))
                .font(.headline)

            Spacer()

            Button {
                selectedDate = calendar.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title3)
                    .foregroundStyle(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    // MARK: - 月間合計支出カード

    private var totalExpenseCard: some View {
        VStack(spacing: 8) {
            Text("月間合計")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let viewModel = viewModel {
                let total = viewModel.getTotalExpense(for: selectedDate)
                Text("¥\(total)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.primary)

                // 日平均
                let days = calendar.range(of: .day, in: .month, for: selectedDate)?.count ?? 30
                let average = total / days
                Text("日平均: ¥\(average)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }

    // MARK: - カレンダーグリッド

    private var calendarGrid: some View {
        VStack(spacing: 12) {
            // 曜日ヘッダー
            HStack(spacing: 0) {
                ForEach(daysOfWeek.indices, id: \.self) { index in
                    Text(daysOfWeek[index])
                        .font(.caption.bold())
                        .foregroundStyle(colorForDayOfWeek(index))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 8)

            if let viewModel = viewModel {
                let dailyData = viewModel.getDailyExpenseData(for: selectedDate)
                let allDays = viewModel.getAllDaysInMonth(for: selectedDate)

                // データをマップに変換
                let expenseMap = Dictionary(uniqueKeysWithValues: dailyData.map { ($0.date, $0.totalAmount) })

                // グリッドを生成
                let weeks = generateWeeks(for: allDays)

                ForEach(weeks.indices, id: \.self) { weekIndex in
                    HStack(spacing: 8) {
                        ForEach(weeks[weekIndex].indices, id: \.self) { dayIndex in
                            if let date = weeks[weekIndex][dayIndex] {
                                calendarDayCell(
                                    date: date,
                                    amount: expenseMap[date] ?? 0
                                )
                            } else {
                                // 空のセル
                                Color.clear
                                    .frame(maxWidth: .infinity)
                                    .aspectRatio(1, contentMode: .fit)
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }

    // MARK: - カレンダー日付セル

    private func calendarDayCell(date: Date, amount: Int) -> some View {
        let day = calendar.component(.day, from: date)
        let isToday = calendar.isDateInToday(date)
        let dayOfWeek = calendar.component(.weekday, from: date) - 1 // 0: 日曜日

        return VStack(spacing: 4) {
            Text("\(day)")
                .font(.caption.bold())
                .foregroundStyle(isToday ? .white : colorForDayOfWeek(dayOfWeek))

            if amount > 0 {
                Text(formatAmount(amount))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            } else {
                Text("-")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isToday ? Color.blue : cellBackgroundColor(for: amount))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isToday ? Color.blue : Color.clear, lineWidth: 2)
        )
    }

    // MARK: - ヘルパーメソッド

    /// 週ごとに日付を配列化（7列 x N行）
    private func generateWeeks(for days: [Date]) -> [[Date?]] {
        guard let firstDay = days.first else { return [] }

        let firstWeekday = calendar.component(.weekday, from: firstDay) - 1 // 0: 日曜日
        var weeks: [[Date?]] = []
        var currentWeek: [Date?] = Array(repeating: nil, count: 7)

        // 最初の週の空白を埋める
        var dayIndex = 0
        for i in firstWeekday..<7 {
            if dayIndex < days.count {
                currentWeek[i] = days[dayIndex]
                dayIndex += 1
            }
        }
        weeks.append(currentWeek)

        // 残りの日付を週ごとに配置
        while dayIndex < days.count {
            currentWeek = Array(repeating: nil, count: 7)
            for i in 0..<7 {
                if dayIndex < days.count {
                    currentWeek[i] = days[dayIndex]
                    dayIndex += 1
                }
            }
            weeks.append(currentWeek)
        }

        return weeks
    }

    /// 金額のフォーマット（簡略版）
    private func formatAmount(_ amount: Int) -> String {
        if amount >= 10000 {
            return "¥\(amount / 1000)k"
        } else if amount >= 1000 {
            let rounded = Double(amount) / 1000.0
            return String(format: "¥%.1fk", rounded)
        } else {
            return "¥\(amount)"
        }
    }

    /// 曜日に応じた色
    private func colorForDayOfWeek(_ dayOfWeek: Int) -> Color {
        switch dayOfWeek {
        case 0: // 日曜日
            return .red
        case 6: // 土曜日
            return .blue
        default:
            return .primary
        }
    }

    /// 支出額に応じた背景色
    private func cellBackgroundColor(for amount: Int) -> Color {
        if amount == 0 {
            return Color(.systemGray6)
        } else if amount < 1000 {
            return Color.green.opacity(0.1)
        } else if amount < 3000 {
            return Color.yellow.opacity(0.2)
        } else if amount < 5000 {
            return Color.orange.opacity(0.2)
        } else {
            return Color.red.opacity(0.2)
        }
    }
}

#Preview {
    ExpenseCalendarView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
