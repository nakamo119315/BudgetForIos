import Foundation
import SwiftData

/// 定期支出の自動生成を管理するサービス
final class RecurringExpenseService {

    /// すべてのアクティブな定期支出を処理し、必要に応じて支出を自動生成する
    /// - Parameter modelContext: SwiftData の ModelContext
    /// - Returns: 生成された支出の件数
    @discardableResult
    static func processRecurringExpenses(modelContext: ModelContext) -> Int {
        let descriptor = FetchDescriptor<RecurringExpense>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.dayOfMonth)]
        )

        do {
            let recurringExpenses = try modelContext.fetch(descriptor)
            var generatedCount = 0

            for recurring in recurringExpenses {
                // 今月の処理が必要かつ実行日が来ている場合のみ処理
                if recurring.needsProcessingForCurrentMonth() && recurring.isTimeToProcess() {
                    let expense = createExpenseFrom(recurring: recurring)
                    modelContext.insert(expense)
                    recurring.markAsProcessed()
                    generatedCount += 1
                }
            }

            if generatedCount > 0 {
                try modelContext.save()
            }

            return generatedCount
        } catch {
            print("Failed to process recurring expenses: \(error)")
            return 0
        }
    }

    /// 特定の定期支出から支出レコードを生成する
    /// - Parameter recurring: 定期支出
    /// - Returns: 生成された支出レコード
    static func createExpenseFrom(recurring: RecurringExpense) -> Expense {
        let calendar = Calendar.current
        let now = Date()

        // 今月の指定日を計算
        var components = calendar.dateComponents([.year, .month], from: now)
        components.day = recurring.dayOfMonth

        // 指定日が存在しない場合（例: 2月31日）は月末にフォールバック
        let expenseDate: Date
        if let targetDate = calendar.date(from: components) {
            expenseDate = targetDate
        } else {
            // 月末を取得
            let range = calendar.range(of: .day, in: .month, for: now)!
            components.day = range.upperBound - 1
            expenseDate = calendar.date(from: components) ?? now
        }

        // メモに自動生成であることを記載
        let autoMemo = recurring.memo.isEmpty
            ? "[\(recurring.name) - 自動生成]"
            : "[\(recurring.name) - 自動生成] \(recurring.memo)"

        return Expense(
            amount: recurring.amount,
            date: expenseDate,
            memo: autoMemo,
            category: recurring.category
        )
    }

    /// 指定した定期支出を今すぐ実行（手動実行）
    /// - Parameters:
    ///   - recurring: 実行する定期支出
    ///   - modelContext: SwiftData の ModelContext
    /// - Returns: 生成された支出レコード
    @discardableResult
    static func executeNow(recurring: RecurringExpense, modelContext: ModelContext) throws -> Expense {
        let expense = createExpenseFrom(recurring: recurring)
        modelContext.insert(expense)
        recurring.markAsProcessed()
        try modelContext.save()
        return expense
    }

    /// 定期支出のプレビュー（実際には生成しない）
    /// - Parameter recurring: プレビューする定期支出
    /// - Returns: 生成される予定の支出レコード（永続化されない）
    static func preview(recurring: RecurringExpense) -> Expense {
        return createExpenseFrom(recurring: recurring)
    }

    /// 次回実行予定日を取得
    /// - Parameter recurring: 定期支出
    /// - Returns: 次回実行される日付
    static func nextExecutionDate(for recurring: RecurringExpense) -> Date? {
        let calendar = Calendar.current
        let now = Date()
        let currentDay = calendar.component(.day, from: now)

        // 今月の実行日がまだ来ていない場合は今月
        if currentDay < recurring.dayOfMonth {
            var components = calendar.dateComponents([.year, .month], from: now)
            components.day = recurring.dayOfMonth
            return calendar.date(from: components)
        }

        // 今月の実行日を過ぎている場合は来月
        guard let nextMonth = calendar.date(byAdding: .month, value: 1, to: now) else {
            return nil
        }

        var components = calendar.dateComponents([.year, .month], from: nextMonth)
        components.day = recurring.dayOfMonth

        // 指定日が存在しない場合は月末
        if let targetDate = calendar.date(from: components) {
            return targetDate
        } else {
            let range = calendar.range(of: .day, in: .month, for: nextMonth)!
            components.day = range.upperBound - 1
            return calendar.date(from: components)
        }
    }
}
