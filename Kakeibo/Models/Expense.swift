import Foundation
import SwiftData

/// ユーザーの支出記録を表すエンティティ
@Model
final class Expense {
    var id: UUID
    var amount: Int
    var date: Date
    var memo: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .nullify)
    var category: Category?

    init(amount: Int, date: Date = .now, memo: String = "", category: Category? = nil) {
        self.id = UUID()
        self.amount = amount
        self.date = date
        self.memo = memo
        self.category = category
        self.createdAt = .now
        self.updatedAt = .now
    }

    /// 支出を更新する際に updatedAt を自動更新
    func update(amount: Int? = nil, date: Date? = nil, memo: String? = nil, category: Category? = nil) {
        if let amount = amount {
            self.amount = amount
        }
        if let date = date {
            self.date = date
        }
        if let memo = memo {
            self.memo = memo
        }
        if let category = category {
            self.category = category
        }
        self.updatedAt = .now
    }
}

// MARK: - Validation

extension Expense {
    /// 金額が有効かどうかを検証（1円以上）
    static func isValidAmount(_ amount: Int) -> Bool {
        return amount >= 1
    }
}

// MARK: - Display Helpers

extension Expense {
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
}
