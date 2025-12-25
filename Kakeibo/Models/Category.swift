import Foundation
import SwiftData

/// 支出を分類するためのカテゴリ
@Model
final class Category {
    var id: UUID
    var name: String
    var displayOrder: Int
    var isSystem: Bool
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Expense.category)
    var expenses: [Expense] = []

    @Relationship(deleteRule: .nullify, inverse: \Template.category)
    var templates: [Template] = []

    init(name: String, displayOrder: Int, isSystem: Bool = false) {
        self.id = UUID()
        self.name = name
        self.displayOrder = displayOrder
        self.isSystem = isSystem
        self.createdAt = .now
    }
}

// MARK: - Default Categories

extension Category {
    /// デフォルトカテゴリの定義
    static let defaultCategories: [(name: String, order: Int)] = [
        ("食費", 0),
        ("交通費", 1),
        ("日用品", 2),
        ("娯楽", 3),
        ("その他", 4)
    ]
}
