import SwiftUI
import SwiftData
import Charts

/// 年次レポート画面 - 月別支出推移を棒グラフで表示
struct YearlyReportView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())
    @State private var viewModel: AnalyticsViewModel?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 年選択ピッカー
                    yearPicker

                    // 年間合計支出カード
                    totalExpenseCard

                    // 月別支出棒グラフ
                    monthlyBarChart

                    // 月別支出リスト
                    monthlyList
                }
                .padding()
            }
            .navigationTitle("年次レポート")
            .onAppear {
                if viewModel == nil {
                    viewModel = AnalyticsViewModel(modelContext: modelContext)
                }
            }
        }
    }

    // MARK: - 年選択ピッカー

    private var yearPicker: some View {
        HStack {
            Button {
                selectedYear -= 1
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
                    .foregroundStyle(.blue)
            }

            Spacer()

            Text("\(selectedYear)年")
                .font(.headline)

            Spacer()

            Button {
                selectedYear += 1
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

    // MARK: - 年間合計支出カード

    private var totalExpenseCard: some View {
        VStack(spacing: 8) {
            Text("年間合計支出")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let viewModel = viewModel {
                let data = viewModel.getMonthlyExpenseData(for: selectedYear)
                let total = data.reduce(0) { $0 + $1.totalAmount }

                Text("¥\(total)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.primary)

                // 月平均
                if data.count > 0 {
                    let average = total / 12
                    Text("月平均: ¥\(average)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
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

    // MARK: - 月別支出棒グラフ

    private var monthlyBarChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("月別支出推移")
                .font(.headline)

            if let viewModel = viewModel {
                let data = viewModel.getMonthlyExpenseData(for: selectedYear)

                Chart(data) { item in
                    BarMark(
                        x: .value("月", item.monthName),
                        y: .value("金額", item.totalAmount)
                    )
                    .foregroundStyle(Color.blue.gradient)
                    .cornerRadius(4)
                }
                .frame(height: 300)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let amount = value.as(Int.self) {
                                Text("¥\(amount / 1000)k")
                                    .font(.caption)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisValueLabel {
                            if let month = value.as(String.self) {
                                Text(month)
                                    .font(.caption)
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

    // MARK: - 月別支出リスト

    private var monthlyList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("詳細")
                .font(.headline)

            if let viewModel = viewModel {
                let data = viewModel.getMonthlyExpenseData(for: selectedYear)
                let total = data.reduce(0) { $0 + $1.totalAmount }

                ForEach(data) { item in
                    HStack {
                        Text(item.monthName)
                            .font(.body)

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(item.formattedAmount)
                                .font(.body.bold())

                            if total > 0 {
                                let percentage = Int(Double(item.totalAmount) / Double(total) * 100)
                                Text("\(percentage)%")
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
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }
}

#Preview {
    YearlyReportView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
