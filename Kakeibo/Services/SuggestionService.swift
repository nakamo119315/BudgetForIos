import Foundation
import SwiftData

/// メモ入力時のサジェスト機能を提供するサービス
final class SuggestionService {
    /// サジェストの最大表示件数
    private static let maxSuggestions = 5

    /// 過去のメモからプレフィックスに一致するサジェストを取得
    /// - Parameters:
    ///   - prefix: 検索するプレフィックス文字列
    ///   - expenses: 検索対象の支出データ
    /// - Returns: 頻度順でソートされたサジェスト文字列の配列（最大5件）
    /// - Note: 空のメモや入力中のプレフィックスと完全一致するものは除外される
    static func suggest(prefix: String, from expenses: [Expense]) -> [String] {
        // プレフィックスが空の場合は空配列を返す
        guard !prefix.isEmpty else { return [] }

        let lowercasedPrefix = prefix.lowercased()

        // メモをフィルタリングしてユニークなものを抽出
        let matchingMemos = expenses
            .map { $0.memo }
            .filter { memo in
                // 空でない、かつプレフィックスで始まる（完全一致は除外）
                !memo.isEmpty &&
                memo.lowercased().hasPrefix(lowercasedPrefix) &&
                memo.lowercased() != lowercasedPrefix
            }

        // 頻度をカウント
        var frequencyMap: [String: Int] = [:]
        for memo in matchingMemos {
            frequencyMap[memo, default: 0] += 1
        }

        // 頻度でソートして上位5件を返す
        let sortedSuggestions = frequencyMap
            .sorted { $0.value > $1.value }
            .prefix(maxSuggestions)
            .map { $0.key }

        return Array(sortedSuggestions)
    }

    /// カテゴリに基づくサジェストも提供（将来の拡張用）
    /// - Parameters:
    ///   - category: 選択中のカテゴリ
    ///   - expenses: 検索対象の支出データ
    /// - Returns: そのカテゴリでよく使われるメモの配列
    static func suggestByCategory(_ category: Category?, from expenses: [Expense]) -> [String] {
        guard let category = category else { return [] }

        let categoryMemos = expenses
            .filter { $0.category?.id == category.id }
            .map { $0.memo }
            .filter { !$0.isEmpty }

        // 頻度をカウント
        var frequencyMap: [String: Int] = [:]
        for memo in categoryMemos {
            frequencyMap[memo, default: 0] += 1
        }

        // 頻度でソートして上位5件を返す
        return frequencyMap
            .sorted { $0.value > $1.value }
            .prefix(maxSuggestions)
            .map { $0.key }
    }
}
