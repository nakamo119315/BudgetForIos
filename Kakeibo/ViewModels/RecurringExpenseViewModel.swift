import Foundation
import SwiftData
import SwiftUI

/// 定期支出の表示・編集を管理する ViewModel
@Observable
final class RecurringExpenseViewModel {
    var name: String = ""
    var amount: String = ""
    var dayOfMonth: Int = 1
    var memo: String = ""
    var selectedCategory: Category?
    var isActive: Bool = true

    // バリデーションエラー
    var nameError: String?
    var amountError: String?
    var dayError: String?

    init() {}

    init(from recurring: RecurringExpense) {
        self.name = recurring.name
        self.amount = String(recurring.amount)
        self.dayOfMonth = recurring.dayOfMonth
        self.memo = recurring.memo
        self.selectedCategory = recurring.category
        self.isActive = recurring.isActive
    }

    /// 入力内容をバリデーション
    /// - Returns: バリデーション成功時は true
    func validate() -> Bool {
        var isValid = true

        // 名前のバリデーション
        if !RecurringExpense.isValidName(name) {
            nameError = "名前を入力してください"
            isValid = false
        } else {
            nameError = nil
        }

        // 金額のバリデーション
        if let amountInt = Int(amount), RecurringExpense.isValidAmount(amountInt) {
            amountError = nil
        } else {
            amountError = "1円以上の金額を入力してください"
            isValid = false
        }

        // 実行日のバリデーション
        if !RecurringExpense.isValidDayOfMonth(dayOfMonth) {
            dayError = "1〜31の範囲で指定してください"
            isValid = false
        } else {
            dayError = nil
        }

        return isValid
    }

    /// 新規の定期支出を作成
    /// - Parameter modelContext: SwiftData の ModelContext
    /// - Returns: 作成された定期支出（バリデーション失敗時は nil）
    func create(modelContext: ModelContext) -> RecurringExpense? {
        guard validate(),
              let amountInt = Int(amount) else {
            return nil
        }

        let recurring = RecurringExpense(
            name: name,
            amount: amountInt,
            dayOfMonth: dayOfMonth,
            memo: memo,
            category: selectedCategory,
            isActive: isActive
        )

        modelContext.insert(recurring)

        do {
            try modelContext.save()
            return recurring
        } catch {
            print("Failed to create recurring expense: \(error)")
            return nil
        }
    }

    /// 既存の定期支出を更新
    /// - Parameters:
    ///   - recurring: 更新対象の定期支出
    ///   - modelContext: SwiftData の ModelContext
    /// - Returns: 更新成功時は true
    func update(recurring: RecurringExpense, modelContext: ModelContext) -> Bool {
        guard validate(),
              let amountInt = Int(amount) else {
            return false
        }

        recurring.name = name
        recurring.amount = amountInt
        recurring.dayOfMonth = dayOfMonth
        recurring.memo = memo
        recurring.category = selectedCategory
        recurring.isActive = isActive

        do {
            try modelContext.save()
            return true
        } catch {
            print("Failed to update recurring expense: \(error)")
            return false
        }
    }

    /// フォームをリセット
    func reset() {
        name = ""
        amount = ""
        dayOfMonth = 1
        memo = ""
        selectedCategory = nil
        isActive = true
        nameError = nil
        amountError = nil
        dayError = nil
    }
}
