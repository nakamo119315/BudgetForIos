import SwiftUI
import SwiftData

/// データ管理機能のメインビュー
struct DataManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DataManagementViewModel?
    @Query private var allExpenses: [Expense]

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel = viewModel {
                    dataManagementContent(viewModel: viewModel)
                } else {
                    ProgressView()
                        .onAppear {
                            viewModel = DataManagementViewModel(modelContext: modelContext)
                        }
                }
            }
        }
    }

    // MARK: - Content Views

    @ViewBuilder
    private func dataManagementContent(viewModel: DataManagementViewModel) -> some View {
        List {
            // 統計情報セクション
            statisticsSection(viewModel: viewModel)

            // 検索・フィルターセクション
            searchFilterSection(viewModel: viewModel)

            // エクスポートセクション
            exportSection(viewModel: viewModel)

            // インポートセクション
            importSection(viewModel: viewModel)
        }
        .navigationTitle("データ管理")
        .alert("通知", isPresented: $viewModel.showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            if let message = viewModel.alertMessage {
                Text(message)
            }
        }
    }

    // MARK: - Statistics Section

    @ViewBuilder
    private func statisticsSection(viewModel: DataManagementViewModel) -> some View {
        Section("データ統計") {
            let filteredExpenses = viewModel.fetchFilteredExpenses()
            let statistics = viewModel.searchFilterViewModel.calculateStatistics(for: filteredExpenses)

            VStack(alignment: .leading, spacing: 12) {
                // 総件数
                HStack {
                    Image(systemName: "list.bullet")
                        .foregroundStyle(.blue)
                        .frame(width: 24)
                    Text("総件数")
                    Spacer()
                    Text("\(statistics.count)件")
                        .bold()
                }

                Divider()

                // 合計金額
                HStack {
                    Image(systemName: "yensign.circle")
                        .foregroundStyle(.green)
                        .frame(width: 24)
                    Text("合計金額")
                    Spacer()
                    Text(formatCurrency(statistics.totalAmount))
                        .bold()
                }

                Divider()

                // 平均金額
                HStack {
                    Image(systemName: "chart.bar")
                        .foregroundStyle(.orange)
                        .frame(width: 24)
                    Text("平均金額")
                    Spacer()
                    Text(formatCurrency(statistics.averageAmount))
                        .bold()
                }

                // カテゴリ内訳（上位3件）
                if !statistics.categoryBreakdown.isEmpty {
                    Divider()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("カテゴリ別トップ3")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        ForEach(statistics.categoryBreakdown.prefix(3), id: \.category) { item in
                            HStack {
                                Text(item.category)
                                    .font(.caption)
                                Spacer()
                                Text(formatCurrency(item.amount))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Search Filter Section

    @ViewBuilder
    private func searchFilterSection(viewModel: DataManagementViewModel) -> some View {
        Section("検索・フィルター") {
            NavigationLink {
                SearchFilterView(viewModel: viewModel.searchFilterViewModel)
            } label: {
                HStack {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .foregroundStyle(.blue)
                    Text("フィルター設定")

                    Spacer()

                    if viewModel.searchFilterViewModel.hasActiveFilters {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.caption)
                    }
                }
            }

            // アクティブなフィルター表示
            if viewModel.searchFilterViewModel.hasActiveFilters {
                VStack(alignment: .leading, spacing: 4) {
                    Text("適用中のフィルター")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let category = viewModel.searchFilterViewModel.selectedCategory {
                        Text("• カテゴリ: \(category.name)")
                            .font(.caption)
                    }

                    if !viewModel.searchFilterViewModel.searchKeyword.isEmpty {
                        Text("• キーワード: \(viewModel.searchFilterViewModel.searchKeyword)")
                            .font(.caption)
                    }

                    if viewModel.searchFilterViewModel.minAmount != nil || viewModel.searchFilterViewModel.maxAmount != nil {
                        let minText = viewModel.searchFilterViewModel.minAmount.map { "¥\($0)" } ?? "-"
                        let maxText = viewModel.searchFilterViewModel.maxAmount.map { "¥\($0)" } ?? "-"
                        Text("• 金額: \(minText) 〜 \(maxText)")
                            .font(.caption)
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }

    // MARK: - Export Section

    @ViewBuilder
    private func exportSection(viewModel: DataManagementViewModel) -> some View {
        Section("エクスポート") {
            NavigationLink {
                ExportView(viewModel: viewModel)
            } label: {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(.green)
                    Text("データをエクスポート")
                }
            }

            HStack {
                Image(systemName: "info.circle")
                    .foregroundStyle(.blue)
                    .font(.caption)
                Text("CSV・PDF形式でエクスポートできます")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Import Section

    @ViewBuilder
    private func importSection(viewModel: DataManagementViewModel) -> some View {
        Section("インポート・削除") {
            NavigationLink {
                ImportView(viewModel: viewModel)
            } label: {
                HStack {
                    Image(systemName: "square.and.arrow.down")
                        .foregroundStyle(.orange)
                    Text("データをインポート・管理")
                }
            }

            HStack {
                Image(systemName: "info.circle")
                    .foregroundStyle(.blue)
                    .font(.caption)
                Text("CSV形式のファイルをインポートできます")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Helper Methods

    /// 金額をフォーマット
    private func formatCurrency(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(amount)"
    }
}

#Preview {
    DataManagementView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
