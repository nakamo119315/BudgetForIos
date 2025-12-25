import SwiftUI
import SwiftData

/// 収支バランス表示画面
struct BalanceView: View {
    @Query private var incomes: [Income]
    @Query private var expenses: [Expense]

    // 期間選択の状態
    @State private var selectedPeriod: TimePeriod = .thisMonth

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 期間選択セグメント
                    Picker("期間", selection: $selectedPeriod) {
                        ForEach(TimePeriod.allCases, id: \.self) { period in
                            Text(period.displayName).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    // 収支サマリーカード
                    balanceSummaryCard

                    // 収入詳細
                    incomeDetailCard

                    // 支出詳細
                    expenseDetailCard

                    // 収支グラフ（将来的に追加可能）
                    // chartView
                }
                .padding(.vertical)
            }
            .navigationTitle("収支")
            .background(Color(.systemGroupedBackground))
        }
    }

    // MARK: - Subviews

    /// 収支サマリーカード
    private var balanceSummaryCard: some View {
        VStack(spacing: 16) {
            // 収支差額
            VStack(spacing: 8) {
                Text("収支")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(formattedBalance)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(balance >= 0 ? .green : .red)
            }

            Divider()

            // 収入と支出の概要
            HStack(spacing: 40) {
                VStack(spacing: 4) {
                    Text("収入")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(formattedIncome)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(.green)
                }

                VStack(spacing: 4) {
                    Text("支出")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(formattedExpense)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(.red)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }

    /// 収入詳細カード
    private var incomeDetailCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("収入の内訳", systemImage: "chart.pie.fill")
                    .font(.headline)
                    .foregroundStyle(.green)
                Spacer()
                Text(formattedIncome)
                    .font(.headline)
                    .foregroundStyle(.green)
            }

            Divider()

            if filteredIncomes.isEmpty {
                Text("収入データがありません")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(incomeBreakdown, id: \.type) { item in
                    HStack {
                        Image(systemName: item.icon)
                            .foregroundStyle(.green)
                            .frame(width: 24)
                        Text(item.displayName)
                            .font(.subheadline)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(item.formattedAmount)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("\(item.percentage)%")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }

    /// 支出詳細カード
    private var expenseDetailCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("支出の内訳", systemImage: "chart.pie.fill")
                    .font(.headline)
                    .foregroundStyle(.red)
                Spacer()
                Text(formattedExpense)
                    .font(.headline)
                    .foregroundStyle(.red)
            }

            Divider()

            if filteredExpenses.isEmpty {
                Text("支出データがありません")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(expenseBreakdown, id: \.categoryName) { item in
                    HStack {
                        Text(item.categoryName)
                            .font(.subheadline)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(item.formattedAmount)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("\(item.percentage)%")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }

    // MARK: - Computed Properties

    /// 選択期間でフィルタリングされた収入
    private var filteredIncomes: [Income] {
        incomes.filter { income in
            selectedPeriod.contains(income.date)
        }
    }

    /// 選択期間でフィルタリングされた支出
    private var filteredExpenses: [Expense] {
        expenses.filter { expense in
            selectedPeriod.contains(expense.date)
        }
    }

    /// 総収入
    private var totalIncome: Int {
        filteredIncomes.reduce(0) { $0 + $1.amount }
    }

    /// 総支出
    private var totalExpense: Int {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }

    /// 収支差額
    private var balance: Int {
        totalIncome - totalExpense
    }

    /// フォーマット済み収入
    private var formattedIncome: String {
        formatCurrency(totalIncome)
    }

    /// フォーマット済み支出
    private var formattedExpense: String {
        formatCurrency(totalExpense)
    }

    /// フォーマット済み収支
    private var formattedBalance: String {
        let prefix = balance >= 0 ? "+" : ""
        return prefix + formatCurrency(balance)
    }

    /// 収入タイプ別の内訳
    private var incomeBreakdown: [IncomeBreakdownItem] {
        let grouped = Dictionary(grouping: filteredIncomes) { $0.incomeType }
        return grouped.map { type, incomes in
            let amount = incomes.reduce(0) { $0 + $1.amount }
            let percentage = totalIncome > 0 ? Int(Double(amount) / Double(totalIncome) * 100) : 0
            let incomeType = Income.IncomeTypeEnum(rawValue: type) ?? .other
            return IncomeBreakdownItem(
                type: type,
                displayName: incomeType.displayName,
                icon: incomeType.iconName,
                amount: amount,
                percentage: percentage
            )
        }
        .sorted { $0.amount > $1.amount }
    }

    /// カテゴリ別の支出内訳
    private var expenseBreakdown: [ExpenseBreakdownItem] {
        let grouped = Dictionary(grouping: filteredExpenses) { $0.categoryName }
        return grouped.map { categoryName, expenses in
            let amount = expenses.reduce(0) { $0 + $1.amount }
            let percentage = totalExpense > 0 ? Int(Double(amount) / Double(totalExpense) * 100) : 0
            return ExpenseBreakdownItem(
                categoryName: categoryName,
                amount: amount,
                percentage: percentage
            )
        }
        .sorted { $0.amount > $1.amount }
    }

    // MARK: - Helper Methods

    private func formatCurrency(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(amount)"
    }
}

// MARK: - Supporting Types

/// 期間選択
enum TimePeriod: String, CaseIterable {
    case thisMonth = "今月"
    case lastMonth = "先月"
    case thisYear = "今年"

    var displayName: String {
        self.rawValue
    }

    /// 指定された日付がこの期間に含まれるかを判定
    func contains(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let now = Date()

        switch self {
        case .thisMonth:
            return calendar.isDate(date, equalTo: now, toGranularity: .month)
        case .lastMonth:
            guard let lastMonth = calendar.date(byAdding: .month, value: -1, to: now) else {
                return false
            }
            return calendar.isDate(date, equalTo: lastMonth, toGranularity: .month)
        case .thisYear:
            return calendar.isDate(date, equalTo: now, toGranularity: .year)
        }
    }
}

/// 収入内訳アイテム
struct IncomeBreakdownItem {
    let type: String
    let displayName: String
    let icon: String
    let amount: Int
    let percentage: Int

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(amount)"
    }
}

/// 支出内訳アイテム
struct ExpenseBreakdownItem {
    let categoryName: String
    let amount: Int
    let percentage: Int

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(amount)"
    }
}

#Preview {
    BalanceView()
        .modelContainer(for: [Income.self, Expense.self], inMemory: true)
}
