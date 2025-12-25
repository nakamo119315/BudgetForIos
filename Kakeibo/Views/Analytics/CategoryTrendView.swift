import SwiftUI
import SwiftData
import Charts

/// カテゴリ別推移画面 - 特定カテゴリの月ごとトレンドを表示
struct CategoryTrendView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedCategory: String = "食費"
    @State private var viewModel: AnalyticsViewModel?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // カテゴリ選択ピッカー
                    categoryPicker

                    // 最新月の支出カード
                    currentMonthCard

                    // 過去12ヶ月の推移グラフ
                    trendChart

                    // 統計情報カード
                    statisticsCard

                    // 月別詳細リスト
                    monthlyDetailList
                }
                .padding()
            }
            .navigationTitle("カテゴリ別推移")
            .onAppear {
                if viewModel == nil {
                    viewModel = AnalyticsViewModel(modelContext: modelContext)
                    // 最初のカテゴリを選択
                    if let categories = viewModel?.getAllCategoryNames(),
                       let first = categories.first {
                        selectedCategory = first
                    }
                }
            }
        }
    }

    // MARK: - カテゴリ選択ピッカー

    private var categoryPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("カテゴリ")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let viewModel = viewModel {
                let categories = viewModel.getAllCategoryNames()

                Picker("カテゴリ", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    // MARK: - 最新月の支出カード

    private var currentMonthCard: some View {
        VStack(spacing: 8) {
            Text("今月の支出")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let viewModel = viewModel {
                let data = viewModel.getCategoryTrendData(categoryName: selectedCategory)
                if let latest = data.last {
                    Text("¥\(latest.amount)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(.primary)

                    // 前月との比較
                    if data.count >= 2 {
                        let previous = data[data.count - 2]
                        let difference = latest.amount - previous.amount
                        let isIncreased = difference > 0

                        HStack(spacing: 4) {
                            Image(systemName: isIncreased ? "arrow.up" : "arrow.down")
                                .font(.caption)
                            Text("¥\(abs(difference))")
                                .font(.subheadline)
                        }
                        .foregroundStyle(isIncreased ? .red : .green)
                    }
                } else {
                    Text("¥0")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(.primary)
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

    // MARK: - 過去12ヶ月の推移グラフ

    private var trendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("過去12ヶ月の推移")
                .font(.headline)

            if let viewModel = viewModel {
                let data = viewModel.getCategoryTrendData(categoryName: selectedCategory)

                Chart(data) { item in
                    LineMark(
                        x: .value("月", item.monthName),
                        y: .value("金額", item.amount)
                    )
                    .foregroundStyle(Color.blue)
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("月", item.monthName),
                        y: .value("金額", item.amount)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("月", item.monthName),
                        y: .value("金額", item.amount)
                    )
                    .foregroundStyle(Color.blue)
                }
                .frame(height: 250)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let amount = value.as(Int.self) {
                                if amount >= 1000 {
                                    Text("¥\(amount / 1000)k")
                                        .font(.caption)
                                } else {
                                    Text("¥\(amount)")
                                        .font(.caption)
                                }
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisValueLabel {
                            if let month = value.as(String.self) {
                                // "2024/1" から "1月" を抽出
                                let components = month.split(separator: "/")
                                if components.count == 2 {
                                    Text("\(components[1])月")
                                        .font(.caption2)
                                }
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

    // MARK: - 統計情報カード

    private var statisticsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("統計")
                .font(.headline)

            if let viewModel = viewModel {
                let data = viewModel.getCategoryTrendData(categoryName: selectedCategory)
                let amounts = data.map { $0.amount }

                if !amounts.isEmpty {
                    HStack(spacing: 16) {
                        // 平均
                        VStack(alignment: .leading, spacing: 4) {
                            Text("平均")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            let average = amounts.reduce(0, +) / amounts.count
                            Text("¥\(average)")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Divider()
                            .frame(height: 40)

                        // 最大
                        VStack(alignment: .leading, spacing: 4) {
                            Text("最大")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let max = amounts.max() {
                                Text("¥\(max)")
                                    .font(.headline)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Divider()
                            .frame(height: 40)

                        // 最小
                        VStack(alignment: .leading, spacing: 4) {
                            Text("最小")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let min = amounts.min() {
                                Text("¥\(min)")
                                    .font(.headline)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    Text("データがありません")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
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

    // MARK: - 月別詳細リスト

    private var monthlyDetailList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("詳細")
                .font(.headline)

            if let viewModel = viewModel {
                let data = viewModel.getCategoryTrendData(categoryName: selectedCategory).reversed()

                ForEach(Array(data.enumerated()), id: \.element.id) { index, item in
                    HStack {
                        Text(item.monthName)
                            .font(.body)

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text("¥\(item.amount)")
                                .font(.body.bold())

                            // 前月との差分表示
                            if index < data.count - 1 {
                                let dataArray = Array(data)
                                let previous = dataArray[index + 1]
                                let difference = item.amount - previous.amount
                                if difference != 0 {
                                    let isIncreased = difference > 0
                                    HStack(spacing: 2) {
                                        Image(systemName: isIncreased ? "arrow.up" : "arrow.down")
                                            .font(.caption2)
                                        Text("¥\(abs(difference))")
                                            .font(.caption)
                                    }
                                    .foregroundStyle(isIncreased ? .red : .green)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 8)

                    if index < data.count - 1 {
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
    CategoryTrendView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
