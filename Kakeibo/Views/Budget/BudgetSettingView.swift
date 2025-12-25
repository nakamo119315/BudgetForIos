import SwiftUI
import SwiftData

/// 予算設定画面
struct BudgetSettingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let month: Date
    let existingBudget: Budget?

    @State private var viewModel: BudgetViewModel?
    @State private var totalBudget: String = ""
    @State private var categoryBudgets: [CategoryBudgetInput] = []
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""

    var body: some View {
        NavigationStack {
            Form {
                // 月表示セクション
                Section {
                    HStack {
                        Text("対象月")
                        Spacer()
                        Text(formatMonth(month))
                            .foregroundStyle(.secondary)
                    }
                }

                // 全体予算セクション
                Section {
                    HStack {
                        Text("月間予算")
                        Spacer()
                        TextField("0", text: $totalBudget)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 150)
                        Text("円")
                    }
                } header: {
                    Text("全体予算")
                }

                // カテゴリ別予算セクション
                Section {
                    ForEach($categoryBudgets) { $categoryBudget in
                        HStack {
                            Text(categoryBudget.categoryName)
                            Spacer()
                            TextField("0", text: $categoryBudget.amountText)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(maxWidth: 150)
                            Text("円")
                        }
                    }

                    // カテゴリ別予算の合計
                    HStack {
                        Text("カテゴリ別合計")
                            .fontWeight(.semibold)
                        Spacer()
                        Text("\(categoryBudgetsTotal)円")
                            .fontWeight(.semibold)
                            .foregroundStyle(categoryBudgetsTotal > totalBudgetInt ? .red : .primary)
                    }
                } header: {
                    Text("カテゴリ別予算")
                } footer: {
                    if categoryBudgetsTotal > totalBudgetInt && totalBudgetInt > 0 {
                        Text("カテゴリ別予算の合計が月間予算を超えています")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("予算設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveBudget()
                    }
                    .disabled(!isValid)
                }
            }
            .alert("エラー", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
            .onAppear {
                setupViewModel()
                loadExistingBudget()
            }
        }
    }

    // MARK: - Private Methods

    private func setupViewModel() {
        viewModel = BudgetViewModel(modelContext: modelContext)
    }

    private func loadExistingBudget() {
        guard let viewModel = viewModel else { return }

        // 既存の予算を読み込み
        if let budget = existingBudget {
            totalBudget = "\(budget.totalAmount)"

            // カテゴリ別予算を読み込み
            let categories = viewModel.getAllCategories()
            categoryBudgets = categories.map { category in
                let existingAmount = budget.categoryBudgets.first(where: { $0.category?.id == category.id })?.amount ?? 0
                return CategoryBudgetInput(
                    category: category,
                    categoryName: category.name,
                    amountText: existingAmount > 0 ? "\(existingAmount)" : ""
                )
            }
        } else {
            // 新規作成の場合、カテゴリを初期化
            let categories = viewModel.getAllCategories()
            categoryBudgets = categories.map { category in
                CategoryBudgetInput(
                    category: category,
                    categoryName: category.name,
                    amountText: ""
                )
            }
        }
    }

    private func saveBudget() {
        guard let viewModel = viewModel else { return }

        let categoryBudgetsData: [(Category, Int)] = categoryBudgets.compactMap { input in
            guard let amount = Int(input.amountText), amount > 0 else { return nil }
            return (input.category, amount)
        }

        do {
            try viewModel.saveBudget(
                month: month,
                totalAmount: totalBudgetInt,
                categoryBudgets: categoryBudgetsData
            )
            dismiss()
        } catch {
            errorMessage = "予算の保存に失敗しました: \(error.localizedDescription)"
            showError = true
        }
    }

    private func formatMonth(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }

    // MARK: - Computed Properties

    private var totalBudgetInt: Int {
        Int(totalBudget) ?? 0
    }

    private var categoryBudgetsTotal: Int {
        categoryBudgets.reduce(0) { total, input in
            total + (Int(input.amountText) ?? 0)
        }
    }

    private var isValid: Bool {
        return totalBudgetInt > 0
    }
}

// MARK: - Supporting Types

/// カテゴリ別予算の入力用モデル
struct CategoryBudgetInput: Identifiable {
    let id = UUID()
    let category: Category
    let categoryName: String
    var amountText: String
}

// MARK: - Preview

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Budget.self, Category.self, CategoryBudget.self, configurations: config)

    return BudgetSettingView(month: Date(), existingBudget: nil)
        .modelContainer(container)
}
