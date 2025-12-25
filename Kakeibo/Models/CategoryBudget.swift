import Foundation
import SwiftData

/// カテゴリごとの予算を管理するエンティティ
@Model
final class CategoryBudget {
    var id: UUID
    var amount: Int

    @Relationship(deleteRule: .nullify)
    var category: Category?

    @Relationship(deleteRule: .nullify)
    var budget: Budget?

    init(amount: Int, category: Category? = nil, budget: Budget? = nil) {
        self.id = UUID()
        self.amount = amount
        self.category = category
        self.budget = budget
    }
}

// MARK: - Validation

extension CategoryBudget {
    /// 金額が有効かどうかを検証（1円以上）
    static func isValidAmount(_ amount: Int) -> Bool {
        return amount >= 1
    }

    /// カテゴリ名を取得（未設定の場合は「未分類」を返す）
    var categoryName: String {
        category?.name ?? "未分類"
    }
}
