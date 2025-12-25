import SwiftUI
import SwiftData

/// 収入一覧画面
struct IncomeListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Income.date, order: .reverse) private var incomes: [Income]
    @State private var showingAddSheet = false
    @State private var showingEditSheet = false
    @State private var incomeToEdit: Income?

    var body: some View {
        NavigationStack {
            Group {
                if incomes.isEmpty {
                    emptyStateView
                } else {
                    incomeListView
                }
            }
            .navigationTitle("収入")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                IncomeInputView(viewModel: IncomeViewModel())
            }
            .sheet(isPresented: $showingEditSheet) {
                if let income = incomeToEdit {
                    IncomeInputView(viewModel: IncomeViewModel(income: income))
                }
            }
        }
    }

    // MARK: - Subviews

    /// 収入がない場合の表示
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("収入がありません", systemImage: "yensign.circle")
        } description: {
            Text("右上の + ボタンから収入を追加してください")
        } actions: {
            Button("収入を追加") {
                showingAddSheet = true
            }
            .buttonStyle(.borderedProminent)
        }
    }

    /// 月別にグループ化された収入リスト
    private var incomeListView: some View {
        List {
            ForEach(monthlyIncomes) { monthly in
                Section {
                    ForEach(monthly.incomes) { income in
                        IncomeRowView(income: income)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                incomeToEdit = income
                                showingEditSheet = true
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    delete(income)
                                } label: {
                                    Label("削除", systemImage: "trash")
                                }
                            }
                    }
                } header: {
                    HStack {
                        Text(monthly.monthString)
                        Spacer()
                        Text(monthly.formattedTotalAmount)
                            .fontWeight(.semibold)
                            .foregroundStyle(.green)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    /// 月別にグループ化された収入
    private var monthlyIncomes: [MonthlyIncomes] {
        groupByMonth(incomes)
    }

    // MARK: - Actions

    /// 収入を削除
    private func delete(_ income: Income) {
        modelContext.delete(income)
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete income: \(error)")
        }
    }

    /// 月別にグループ化された収入を作成
    private func groupByMonth(_ incomes: [Income]) -> [MonthlyIncomes] {
        let calendar = Calendar.current

        // 月ごとにグループ化
        let grouped = Dictionary(grouping: incomes) { income -> DateComponents in
            calendar.dateComponents([.year, .month], from: income.date)
        }

        // MonthlyIncomes に変換してソート
        return grouped.map { (key, incomes) -> MonthlyIncomes in
            let sortedIncomes = incomes.sorted { $0.date > $1.date }
            let date = calendar.date(from: key) ?? Date()
            return MonthlyIncomes(month: date, incomes: sortedIncomes)
        }
        .sorted { $0.month > $1.month }
    }
}

/// 月別の収入グループ
struct MonthlyIncomes: Identifiable {
    let id = UUID()
    let month: Date
    let incomes: [Income]

    /// 月の表示用文字列
    var monthString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: month)
    }

    /// 月の合計金額
    var totalAmount: Int {
        incomes.reduce(0) { $0 + $1.amount }
    }

    /// 合計金額のフォーマット済み文字列
    var formattedTotalAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: totalAmount)) ?? "¥\(totalAmount)"
    }
}

/// 収入行のビュー
struct IncomeRowView: View {
    let income: Income

    var body: some View {
        HStack {
            // アイコンと収入タイプ
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: income.incomeTypeIcon)
                        .foregroundStyle(.green)
                        .frame(width: 24)
                    Text(income.incomeTypeDisplayName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // メモ
                if !income.memo.isEmpty {
                    Text(income.memo)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            // 金額と日付
            VStack(alignment: .trailing, spacing: 4) {
                Text(income.formattedAmount)
                    .font(.headline)
                    .foregroundStyle(.green)
                Text(formatDate(income.date))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
}

#Preview {
    IncomeListView()
        .modelContainer(for: [Income.self], inMemory: true)
}
