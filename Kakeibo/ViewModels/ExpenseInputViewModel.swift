import Foundation
import SwiftData
import Observation

/// 支出入力画面のビューモデル
@Observable
final class ExpenseInputViewModel {
    // MARK: - Input Fields

    var amountText: String = ""
    var selectedCategory: Category?
    var date: Date = .now
    var memo: String = ""

    // MARK: - State

    var showingError: Bool = false
    var errorMessage: String = ""

    // MARK: - Suggestions

    var suggestions: [String] = []

    // MARK: - Edit Mode

    private var editingExpense: Expense?

    var isEditMode: Bool {
        editingExpense != nil
    }

    // MARK: - Computed Properties

    var amount: Int {
        Int(amountText) ?? 0
    }

    var isValid: Bool {
        Expense.isValidAmount(amount) && selectedCategory != nil
    }

    // MARK: - Initialization

    init() {}

    /// 編集モードで初期化
    init(expense: Expense) {
        self.editingExpense = expense
        self.amountText = String(expense.amount)
        self.selectedCategory = expense.category
        self.date = expense.date
        self.memo = expense.memo
    }

    // MARK: - Actions

    /// 支出を保存する
    /// - Parameter modelContext: SwiftData の ModelContext
    /// - Returns: 保存成功した場合は true
    func save(modelContext: ModelContext) -> Bool {
        // バリデーション
        guard Expense.isValidAmount(amount) else {
            showError("金額は1円以上で入力してください")
            return false
        }

        guard let category = selectedCategory else {
            showError("カテゴリを選択してください")
            return false
        }

        if let expense = editingExpense {
            // 編集モード: 既存の支出を更新
            expense.update(
                amount: amount,
                date: date,
                memo: memo,
                category: category
            )
        } else {
            // 新規作成モード
            let expense = Expense(
                amount: amount,
                date: date,
                memo: memo,
                category: category
            )
            modelContext.insert(expense)
        }

        do {
            try modelContext.save()
            return true
        } catch {
            showError("保存に失敗しました: \(error.localizedDescription)")
            return false
        }
    }

    /// 入力をリセットする
    func reset() {
        amountText = ""
        selectedCategory = nil
        date = .now
        memo = ""
        editingExpense = nil
        clearError()
    }

    // MARK: - Private Methods

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }

    private func clearError() {
        errorMessage = ""
        showingError = false
    }

    // MARK: - Suggestion Methods

    /// メモの入力に基づいてサジェストを更新
    func updateSuggestions(from expenses: [Expense]) {
        suggestions = SuggestionService.suggest(prefix: memo, from: expenses)
    }

    /// サジェストを選択してメモに設定
    func selectSuggestion(_ suggestion: String) {
        memo = suggestion
        suggestions = []
    }
}
