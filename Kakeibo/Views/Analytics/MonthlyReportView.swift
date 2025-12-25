import SwiftUI
import SwiftData
import Charts

/// 月次レポート画面 - カテゴリ別支出を円グラフで表示
struct MonthlyReportView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedDate = Date()
    @State private var viewModel: AnalyticsViewModel?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 月選択ピッカー
                    monthPicker

                    // 合計支出カード
                    totalExpenseCard

                    // 前月比較カード
                    monthComparisonCard

                    // カテゴリ別支出円グラフ
                    categoryPieChart

                    // カテゴリ別支出リスト
                    categoryList
                }
                .padding()
            }
            .navigationTitle("月次レポート")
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
                selectedDate = Calendar.current.date(byAdding: .month, value: -1, to: selectedDate) ?? selectedDate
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
                selectedDate = Calendar.current.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate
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

    // MARK: - 合計支出カード

    private var totalExpenseCard: some View {
        VStack(spacing: 8) {
            Text("合計支出")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let viewModel = viewModel {
                let total = viewModel.getTotalExpense(for: selectedDate)
                Text("¥\(total)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.primary)
            } else {
                Text("¥0")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.primary)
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

    // MARK: - 前月比較カード

    private var monthComparisonCard: some View {
        VStack(spacing: 12) {
            Text("前月比")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let viewModel = viewModel {
                let comparison = viewModel.getMonthComparison(for: selectedDate)

                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("差額")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(comparison.formattedDifference)
                            .font(.headline)
                            .foregroundStyle(comparison.isIncreased ? .red : .green)
                    }

                    Divider()
                        .frame(height: 40)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("増減率")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(comparison.formattedPercentage)
                            .font(.headline)
                            .foregroundStyle(comparison.isIncreased ? .red : .green)
                    }
                }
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

    // MARK: - カテゴリ別支出円グラフ

    private var categoryPieChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("カテゴリ別支出")
                .font(.headline)

            if let viewModel = viewModel {
                let data = viewModel.getCategoryExpenseData(for: selectedDate)

                if data.isEmpty {
                    Text("この月の支出データがありません")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 200)
                        .frame(alignment: .center)
                } else {
                    Chart(data) { item in
                        SectorMark(
                            angle: .value("金額", item.totalAmount),
                            innerRadius: .ratio(0.5),
                            angularInset: 2
                        )
                        .foregroundStyle(item.color)
                        .annotation(position: .overlay) {
                            if item.totalAmount > 0 {
                                Text("\(Int(Double(item.totalAmount) / Double(viewModel.getTotalExpense(for: selectedDate)) * 100))%")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                    .frame(height: 250)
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

    // MARK: - カテゴリ別支出リスト

    private var categoryList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("詳細")
                .font(.headline)

            if let viewModel = viewModel {
                let data = viewModel.getCategoryExpenseData(for: selectedDate)

                if data.isEmpty {
                    Text("この月の支出データがありません")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding()
                } else {
                    ForEach(data) { item in
                        HStack {
                            Circle()
                                .fill(item.color)
                                .frame(width: 12, height: 12)

                            Text(item.categoryName)
                                .font(.body)

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text(item.formattedAmount)
                                    .font(.body.bold())

                                if viewModel.getTotalExpense(for: selectedDate) > 0 {
                                    Text("\(Int(Double(item.totalAmount) / Double(viewModel.getTotalExpense(for: selectedDate)) * 100))%")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 8)

                        if item.id != data.last?.id {
                            Divider()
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
}

#Preview {
    MonthlyReportView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
