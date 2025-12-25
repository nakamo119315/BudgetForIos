import Foundation
import SwiftData
import Observation

/// 収入入力・管理画面のビューモデル
@Observable
final class IncomeViewModel {
    // MARK: - Input Fields

    var amountText: String = ""
    var selectedIncomeType: Income.IncomeTypeEnum = .other
    var date: Date = .now
    var memo: String = ""

    // MARK: - State

    var showingError: Bool = false
    var errorMessage: String = ""

    // MARK: - Edit Mode

    private var editingIncome: Income?

    var isEditMode: Bool {
        editingIncome != nil
    }

    // MARK: - Computed Properties

    var amount: Int {
        Int(amountText) ?? 0
    }

    var isValid: Bool {
        Income.isValidAmount(amount)
    }

    // MARK: - Initialization

    init() {}

    /// 編集モードで初期化
    init(income: Income) {
        self.editingIncome = income
        self.amountText = String(income.amount)
        self.selectedIncomeType = Income.IncomeTypeEnum(rawValue: income.incomeType) ?? .other
        self.date = income.date
        self.memo = income.memo
    }

    // MARK: - Actions

    /// 収入を保存する
    /// - Parameter modelContext: SwiftData の ModelContext
    /// - Returns: 保存成功した場合は true
    func save(modelContext: ModelContext) -> Bool {
        // バリデーション
        guard Income.isValidAmount(amount) else {
            showError("金額は1円以上で入力してください")
            return false
        }

        if let income = editingIncome {
            // 編集モード: 既存の収入を更新
            income.update(
                amount: amount,
                date: date,
                memo: memo,
                incomeType: selectedIncomeType.rawValue
            )
        } else {
            // 新規作成モード
            let income = Income(
                amount: amount,
                date: date,
                memo: memo,
                incomeType: selectedIncomeType.rawValue
            )
            modelContext.insert(income)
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
        selectedIncomeType = .other
        date = .now
        memo = ""
        editingIncome = nil
        clearError()
    }

    /// 収入を削除する
    /// - Parameters:
    ///   - income: 削除する収入
    ///   - modelContext: SwiftData の ModelContext
    func delete(income: Income, modelContext: ModelContext) {
        modelContext.delete(income)
        do {
            try modelContext.save()
        } catch {
            showError("削除に失敗しました: \(error.localizedDescription)")
        }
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
}
