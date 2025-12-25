import Foundation
import SwiftData

/// 初期データの投入を担当するサービス
final class DefaultDataService {

    /// デフォルトカテゴリを作成する
    /// - Parameter modelContext: SwiftData の ModelContext
    /// - Note: カテゴリが0件の場合のみ実行される
    static func setupDefaultCategories(modelContext: ModelContext) {
        let descriptor = FetchDescriptor<Category>()

        do {
            let count = try modelContext.fetchCount(descriptor)

            // 既にカテゴリが存在する場合は何もしない
            guard count == 0 else { return }

            // デフォルトカテゴリを作成
            for (name, order) in Category.defaultCategories {
                let category = Category(name: name, displayOrder: order, isSystem: true)
                modelContext.insert(category)
            }

            try modelContext.save()
        } catch {
            // 初期化エラーはログ出力のみ（アプリは続行可能）
            print("Failed to setup default categories: \(error)")
        }
    }
}
