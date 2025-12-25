import Foundation
import SwiftData

/// 繰り返し使用する支出パターンのテンプレート
@Model
final class Template {
    var id: UUID
    var name: String
    var defaultAmount: Int?
    var memo: String
    var createdAt: Date

    @Relationship(deleteRule: .nullify)
    var category: Category?

    init(name: String, category: Category, defaultAmount: Int? = nil, memo: String = "") {
        self.id = UUID()
        self.name = name
        self.category = category
        self.defaultAmount = defaultAmount
        self.memo = memo
        self.createdAt = .now
    }
}

// MARK: - Validation

extension Template {
    /// テンプレート名が有効かどうかを検証（空文字でない）
    static func isValidName(_ name: String) -> Bool {
        return !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// デフォルト金額が有効かどうかを検証（nilまたは1以上）
    static func isValidAmount(_ amount: Int?) -> Bool {
        guard let amount = amount else { return true }
        return amount >= 1
    }
}

// MARK: - Display Helpers

extension Template {
    /// カテゴリ名を取得
    var categoryName: String {
        category?.name ?? "未分類"
    }

    /// デフォルト金額をフォーマットして表示
    var formattedDefaultAmount: String? {
        guard let amount = defaultAmount else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount))
    }
}
