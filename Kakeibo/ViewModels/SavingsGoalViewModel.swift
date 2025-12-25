import Foundation
import SwiftData
import Observation

/// 貯蓄目標管理画面のビューモデル
@Observable
final class SavingsGoalViewModel {
    // MARK: - Input Fields

    var name: String = ""
    var targetAmountText: String = ""
    var currentAmountText: String = ""
    var deadline: Date?
    var hasDeadline: Bool = false

    // MARK: - State

    var showingError: Bool = false
    var errorMessage: String = ""

    // MARK: - Edit Mode

    private var editingGoal: SavingsGoal?

    var isEditMode: Bool {
        editingGoal != nil
    }

    // MARK: - Computed Properties

    var targetAmount: Int {
        Int(targetAmountText) ?? 0
    }

    var currentAmount: Int {
        Int(currentAmountText) ?? 0
    }

    var isValid: Bool {
        SavingsGoal.isValidName(name) &&
        SavingsGoal.isValidTargetAmount(targetAmount) &&
        SavingsGoal.isValidCurrentAmount(currentAmount)
    }

    // MARK: - Initialization

    init() {}

    /// 編集モードで初期化
    init(goal: SavingsGoal) {
        self.editingGoal = goal
        self.name = goal.name
        self.targetAmountText = String(goal.targetAmount)
        self.currentAmountText = String(goal.currentAmount)
        self.deadline = goal.deadline
        self.hasDeadline = goal.deadline != nil
    }

    // MARK: - Actions

    /// 貯蓄目標を保存する
    /// - Parameter modelContext: SwiftData の ModelContext
    /// - Returns: 保存成功した場合は true
    func save(modelContext: ModelContext) -> Bool {
        // バリデーション
        guard SavingsGoal.isValidName(name) else {
            showError("目標名を入力してください")
            return false
        }

        guard SavingsGoal.isValidTargetAmount(targetAmount) else {
            showError("目標金額は1円以上で入力してください")
            return false
        }

        guard SavingsGoal.isValidCurrentAmount(currentAmount) else {
            showError("現在の金額は0円以上で入力してください")
            return false
        }

        let finalDeadline = hasDeadline ? deadline : nil

        if let goal = editingGoal {
            // 編集モード: 既存の目標を更新
            goal.update(
                name: name,
                targetAmount: targetAmount,
                currentAmount: currentAmount,
                deadline: finalDeadline
            )
        } else {
            // 新規作成モード
            let goal = SavingsGoal(
                name: name,
                targetAmount: targetAmount,
                currentAmount: currentAmount,
                deadline: finalDeadline
            )
            modelContext.insert(goal)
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
        name = ""
        targetAmountText = ""
        currentAmountText = ""
        deadline = nil
        hasDeadline = false
        editingGoal = nil
        clearError()
    }

    /// 貯蓄目標を削除する
    /// - Parameters:
    ///   - goal: 削除する目標
    ///   - modelContext: SwiftData の ModelContext
    func delete(goal: SavingsGoal, modelContext: ModelContext) {
        modelContext.delete(goal)
        do {
            try modelContext.save()
        } catch {
            showError("削除に失敗しました: \(error.localizedDescription)")
        }
    }

    /// 貯蓄額を追加する
    /// - Parameters:
    ///   - goal: 対象の目標
    ///   - amount: 追加する金額
    ///   - modelContext: SwiftData の ModelContext
    func addAmount(to goal: SavingsGoal, amount: Int, modelContext: ModelContext) -> Bool {
        guard amount > 0 else {
            showError("追加する金額は1円以上で入力してください")
            return false
        }

        goal.addAmount(amount)

        do {
            try modelContext.save()
            return true
        } catch {
            showError("更新に失敗しました: \(error.localizedDescription)")
            return false
        }
    }

    /// 貯蓄額を減算する
    /// - Parameters:
    ///   - goal: 対象の目標
    ///   - amount: 減算する金額
    ///   - modelContext: SwiftData の ModelContext
    func subtractAmount(from goal: SavingsGoal, amount: Int, modelContext: ModelContext) -> Bool {
        guard amount > 0 else {
            showError("減算する金額は1円以上で入力してください")
            return false
        }

        goal.subtractAmount(amount)

        do {
            try modelContext.save()
            return true
        } catch {
            showError("更新に失敗しました: \(error.localizedDescription)")
            return false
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
