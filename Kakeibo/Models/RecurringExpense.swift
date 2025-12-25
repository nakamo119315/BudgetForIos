import Foundation
import SwiftData

/// 定期的に発生する支出（家賃、光熱費など）を管理するエンティティ
@Model
final class RecurringExpense {
    var id: UUID
    var name: String
    var amount: Int
    var dayOfMonth: Int  // 1-31 (月の何日に実行するか)
    var memo: String
    var isActive: Bool
    var lastProcessedMonth: Date?  // 最後に自動生成を実行した月
    var createdAt: Date

    @Relationship(deleteRule: .nullify)
    var category: Category?

    init(
        name: String,
        amount: Int,
        dayOfMonth: Int,
        memo: String = "",
        category: Category? = nil,
        isActive: Bool = true
    ) {
        self.id = UUID()
        self.name = name
        self.amount = amount
        self.dayOfMonth = dayOfMonth
        self.memo = memo
        self.category = category
        self.isActive = isActive
        self.lastProcessedMonth = nil
        self.createdAt = .now
    }
}

// MARK: - Validation

extension RecurringExpense {
    /// 名前が有効かどうかを検証（空文字でない）
    static func isValidName(_ name: String) -> Bool {
        return !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// 金額が有効かどうかを検証（1円以上）
    static func isValidAmount(_ amount: Int) -> Bool {
        return amount >= 1
    }

    /// 実行日が有効かどうかを検証（1-31の範囲）
    static func isValidDayOfMonth(_ day: Int) -> Bool {
        return day >= 1 && day <= 31
    }
}

// MARK: - Display Helpers

extension RecurringExpense {
    /// カテゴリ名を取得（未分類の場合は「未分類」を返す）
    var categoryName: String {
        category?.name ?? "未分類"
    }

    /// 金額をフォーマットして表示
    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(amount)"
    }

    /// 実行日を日本語で表示（例: "毎月25日"）
    var formattedSchedule: String {
        return "毎月\(dayOfMonth)日"
    }
}

// MARK: - Processing Helpers

extension RecurringExpense {
    /// 今月の処理が必要かどうかを判定
    /// - Returns: 今月まだ処理されていない場合は true
    func needsProcessingForCurrentMonth() -> Bool {
        guard isActive else { return false }

        let calendar = Calendar.current
        let now = Date()

        // lastProcessedMonth が nil の場合は処理が必要
        guard let lastProcessed = lastProcessedMonth else {
            return true
        }

        // 最後に処理した月と現在の月を比較
        let lastMonth = calendar.component(.month, from: lastProcessed)
        let lastYear = calendar.component(.year, from: lastProcessed)
        let currentMonth = calendar.component(.month, from: now)
        let currentYear = calendar.component(.year, from: now)

        // 年月が異なる場合は処理が必要
        return lastYear != currentYear || lastMonth != currentMonth
    }

    /// 今月の実行日が来ているかどうかを判定
    /// - Returns: 今月の実行日以降の場合は true
    func isTimeToProcess() -> Bool {
        let calendar = Calendar.current
        let now = Date()
        let currentDay = calendar.component(.day, from: now)

        return currentDay >= dayOfMonth
    }

    /// 処理済みとしてマーク
    func markAsProcessed() {
        self.lastProcessedMonth = Date()
    }
}
