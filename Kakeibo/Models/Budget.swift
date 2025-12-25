import Foundation
import SwiftData

/// 月次の予算を管理するエンティティ
@Model
final class Budget {
    var id: UUID
    var month: Date  // 月の1日を格納
    var totalAmount: Int  // 全体予算
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \CategoryBudget.budget)
    var categoryBudgets: [CategoryBudget] = []

    init(month: Date, totalAmount: Int) {
        self.id = UUID()
        self.month = month.startOfMonth()
        self.totalAmount = totalAmount
        self.createdAt = .now
    }
}

// MARK: - Helpers

extension Budget {
    /// 予算が有効かどうかを検証（1円以上）
    static func isValidAmount(_ amount: Int) -> Bool {
        return amount >= 1
    }

    /// カテゴリ別予算の合計を計算
    var categoryBudgetsTotal: Int {
        categoryBudgets.reduce(0) { $0 + $1.amount }
    }
}

// MARK: - Date Extension

extension Date {
    /// 月の初日を取得
    func startOfMonth() -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }

    /// 月の最終日を取得
    func endOfMonth() -> Date {
        let calendar = Calendar.current
        guard let nextMonth = calendar.date(byAdding: .month, value: 1, to: self.startOfMonth()),
              let lastDay = calendar.date(byAdding: .day, value: -1, to: nextMonth) else {
            return self
        }
        return lastDay
    }

    /// 同じ月かどうかを判定
    func isSameMonth(as date: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(self, equalTo: date, toGranularity: .month)
    }
}
