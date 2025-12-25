import Foundation
import SwiftData
import SwiftUI

/// 予算管理のビジネスロジックを担当するViewModel
@Observable
final class BudgetViewModel {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Budget Operations

    /// 指定月の予算を取得（存在しない場合はnil）
    func getBudget(for month: Date) -> Budget? {
        let startOfMonth = month.startOfMonth()
        let descriptor = FetchDescriptor<Budget>(
            predicate: #Predicate<Budget> { budget in
                budget.month == startOfMonth
            }
        )

        return try? modelContext.fetch(descriptor).first
    }

    /// 指定月の予算を作成または更新
    func saveBudget(month: Date, totalAmount: Int, categoryBudgets: [(Category, Int)]) throws {
        let startOfMonth = month.startOfMonth()

        // 既存の予算を取得または新規作成
        let budget = getBudget(for: month) ?? Budget(month: startOfMonth, totalAmount: totalAmount)
        budget.totalAmount = totalAmount

        // 既存のカテゴリ別予算を削除
        budget.categoryBudgets.forEach { modelContext.delete($0) }
        budget.categoryBudgets.removeAll()

        // 新しいカテゴリ別予算を作成
        for (category, amount) in categoryBudgets where amount > 0 {
            let categoryBudget = CategoryBudget(amount: amount, category: category, budget: budget)
            budget.categoryBudgets.append(categoryBudget)
            modelContext.insert(categoryBudget)
        }

        modelContext.insert(budget)
        try modelContext.save()
    }

    /// 指定月の予算を削除
    func deleteBudget(_ budget: Budget) throws {
        modelContext.delete(budget)
        try modelContext.save()
    }

    // MARK: - Expense Calculations

    /// 指定月の全支出を取得
    func getExpenses(for month: Date) -> [Expense] {
        let startOfMonth = month.startOfMonth()
        let endOfMonth = month.endOfMonth()

        let descriptor = FetchDescriptor<Expense>(
            predicate: #Predicate<Expense> { expense in
                expense.date >= startOfMonth && expense.date <= endOfMonth
            },
            sortBy: [SortDescriptor(\Expense.date, order: .reverse)]
        )

        return (try? modelContext.fetch(descriptor)) ?? []
    }

    /// 指定月の総支出額を計算
    func getTotalExpenses(for month: Date) -> Int {
        let expenses = getExpenses(for: month)
        return expenses.reduce(0) { $0 + $1.amount }
    }

    /// 指定月の特定カテゴリの支出額を計算
    func getCategoryExpenses(for month: Date, category: Category) -> Int {
        let expenses = getExpenses(for: month)
        return expenses
            .filter { $0.category?.id == category.id }
            .reduce(0) { $0 + $1.amount }
    }

    /// 予算に対する支出の進捗率を計算（0.0〜1.0以上）
    func getProgressRate(spent: Int, budget: Int) -> Double {
        guard budget > 0 else { return 0.0 }
        return Double(spent) / Double(budget)
    }

    /// 予算の残額を計算
    func getRemainingBudget(budget: Int, spent: Int) -> Int {
        return budget - spent
    }

    // MARK: - Alert Levels

    /// 予算のアラートレベルを判定
    func getAlertLevel(progressRate: Double) -> BudgetAlertLevel {
        if progressRate >= 1.0 {
            return .exceeded
        } else if progressRate >= 0.8 {
            return .warning
        } else {
            return .normal
        }
    }

    // MARK: - Categories

    /// すべてのカテゴリを取得
    func getAllCategories() -> [Category] {
        let descriptor = FetchDescriptor<Category>(
            sortBy: [SortDescriptor(\Category.displayOrder)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }
}

// MARK: - Alert Level

/// 予算アラートのレベル
enum BudgetAlertLevel {
    case normal      // 正常（80%未満）
    case warning     // 警告（80%以上）
    case exceeded    // 超過（100%以上）

    var color: Color {
        switch self {
        case .normal:
            return .green
        case .warning:
            return .orange
        case .exceeded:
            return .red
        }
    }

    var icon: String {
        switch self {
        case .normal:
            return "checkmark.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        case .exceeded:
            return "xmark.circle.fill"
        }
    }

    var message: String {
        switch self {
        case .normal:
            return "予算内です"
        case .warning:
            return "予算の80%に達しています"
        case .exceeded:
            return "予算を超過しています"
        }
    }
}
