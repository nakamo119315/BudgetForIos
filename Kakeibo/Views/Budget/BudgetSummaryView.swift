import SwiftUI
import SwiftData

/// 予算のサマリー画面（メイン画面）
struct BudgetSummaryView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var viewModel: BudgetViewModel?
    @State private var selectedMonth: Date = Date()
    @State private var currentBudget: Budget?
    @State private var totalSpent: Int = 0
    @State private var categorySpending: [CategorySpending] = []
    @State private var showBudgetSetting: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 月選択
                    monthSelector

                    if let budget = currentBudget {
                        // 予算設定済みの場合
                        VStack(spacing: 16) {
                            // 全体予算サマリー
                            totalBudgetCard(budget: budget)

                            // カテゴリ別予算
                            if !categorySpending.isEmpty {
                                categoryBudgetsSection
                            }
                        }
                        .padding()
                    } else {
                        // 予算未設定の場合
                        noBudgetView
                    }
                }
            }
            .navigationTitle("予算")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showBudgetSetting = true
                    } label: {
                        Image(systemName: currentBudget == nil ? "plus.circle.fill" : "gearshape.fill")
                    }
                }
            }
            .sheet(isPresented: $showBudgetSetting) {
                BudgetSettingView(month: selectedMonth, existingBudget: currentBudget)
                    .onDisappear {
                        loadBudgetData()
                    }
            }
            .onAppear {
                setupViewModel()
                loadBudgetData()
            }
            .onChange(of: selectedMonth) {
                loadBudgetData()
            }
        }
    }

    // MARK: - View Components

    private var monthSelector: some View {
        HStack {
            Button {
                changeMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
                    .foregroundStyle(.blue)
            }

            Spacer()

            Text(formatMonth(selectedMonth))
                .font(.title2)
                .fontWeight(.semibold)

            Spacer()

            Button {
                changeMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title3)
                    .foregroundStyle(.blue)
            }
        }
        .padding()
    }

    private func totalBudgetCard(budget: Budget) -> some View {
        let alertLevel = viewModel?.getAlertLevel(progressRate: Double(totalSpent) / Double(budget.totalAmount)) ?? .normal
        let remaining = budget.totalAmount - totalSpent

        return VStack(spacing: 16) {
            // ヘッダー
            HStack {
                Text("月間予算")
                    .font(.headline)

                Spacer()

                if alertLevel != .normal {
                    Label(alertLevel.message, systemImage: alertLevel.icon)
                        .font(.caption)
                        .foregroundStyle(alertLevel.color)
                }
            }

            // 進捗バー
            BudgetProgressView(
                spent: totalSpent,
                budget: budget.totalAmount,
                categoryName: nil
            )

            // 残り予算（大きく表示）
            VStack(spacing: 4) {
                Text("残り予算")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if remaining >= 0 {
                    Text("¥\(formatAmount(remaining))")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                } else {
                    VStack(spacing: 2) {
                        Text("予算超過")
                            .font(.caption)
                            .foregroundStyle(.red)
                        Text("¥\(formatAmount(abs(remaining)))")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(.red)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(alertLevel.color.opacity(0.1))
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
        )
    }

    private var categoryBudgetsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("カテゴリ別予算")
                .font(.headline)
                .padding(.horizontal)

            VStack(spacing: 16) {
                ForEach(categorySpending) { spending in
                    BudgetProgressView(
                        spent: spending.spent,
                        budget: spending.budget,
                        categoryName: spending.categoryName
                    )
                    .padding(.horizontal)
                }
            }
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            )
        }
    }

    private var noBudgetView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.doc.horizontal")
                .font(.system(size: 64))
                .foregroundStyle(.gray)

            Text("予算が設定されていません")
                .font(.headline)

            Text("予算を設定して、支出を管理しましょう")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                showBudgetSetting = true
            } label: {
                Label("予算を設定", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            .padding(.top)
        }
        .padding()
        .frame(maxHeight: .infinity)
    }

    // MARK: - Private Methods

    private func setupViewModel() {
        viewModel = BudgetViewModel(modelContext: modelContext)
    }

    private func loadBudgetData() {
        guard let viewModel = viewModel else { return }

        // 指定月の予算を取得
        currentBudget = viewModel.getBudget(for: selectedMonth)

        // 総支出を計算
        totalSpent = viewModel.getTotalExpenses(for: selectedMonth)

        // カテゴリ別支出を計算
        if let budget = currentBudget {
            categorySpending = budget.categoryBudgets.compactMap { categoryBudget in
                guard let category = categoryBudget.category else { return nil }
                let spent = viewModel.getCategoryExpenses(for: selectedMonth, category: category)
                return CategorySpending(
                    categoryName: category.name,
                    budget: categoryBudget.amount,
                    spent: spent
                )
            }
            .sorted { $0.categoryName < $1.categoryName }
        } else {
            categorySpending = []
        }
    }

    private func changeMonth(by value: Int) {
        let calendar = Calendar.current
        if let newMonth = calendar.date(byAdding: .month, value: value, to: selectedMonth) {
            selectedMonth = newMonth
        }
    }

    private func formatMonth(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }

    private func formatAmount(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
    }
}

// MARK: - Supporting Types

/// カテゴリ別支出情報
struct CategorySpending: Identifiable {
    let id = UUID()
    let categoryName: String
    let budget: Int
    let spent: Int
}

// MARK: - Preview

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Budget.self, CategoryBudget.self, Category.self, Expense.self,
        configurations: config
    )

    return BudgetSummaryView()
        .modelContainer(container)
}
