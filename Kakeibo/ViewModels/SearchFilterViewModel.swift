import Foundation
import SwiftData

/// 検索・フィルター機能のビジネスロジックを管理するViewModel
@Observable
final class SearchFilterViewModel {

    // MARK: - Filter Properties

    /// 開始日
    var startDate: Date = Calendar.current.date(byAdding: .month, value: -1, to: .now) ?? .now

    /// 終了日
    var endDate: Date = .now

    /// 選択されたカテゴリ（nilの場合は全カテゴリ）
    var selectedCategory: Category?

    /// 最小金額
    var minAmount: Int?

    /// 最大金額
    var maxAmount: Int?

    /// メモ検索キーワード
    var searchKeyword: String = ""

    // MARK: - Filtering Logic

    /// フィルター条件に基づいて支出データをフィルタリング
    func filterExpenses(_ expenses: [Expense]) -> [Expense] {
        return expenses.filter { expense in
            // 日付フィルター
            if expense.date < startDate || expense.date > endDate {
                return false
            }

            // カテゴリフィルター
            if let selectedCategory = selectedCategory {
                if expense.category?.id != selectedCategory.id {
                    return false
                }
            }

            // 最小金額フィルター
            if let minAmount = minAmount, expense.amount < minAmount {
                return false
            }

            // 最大金額フィルター
            if let maxAmount = maxAmount, expense.amount > maxAmount {
                return false
            }

            // キーワード検索
            if !searchKeyword.isEmpty {
                let keyword = searchKeyword.lowercased()
                let memoMatch = expense.memo.lowercased().contains(keyword)
                let categoryMatch = expense.categoryName.lowercased().contains(keyword)

                if !memoMatch && !categoryMatch {
                    return false
                }
            }

            return true
        }
    }

    /// フィルター条件をリセット
    func resetFilters() {
        startDate = Calendar.current.date(byAdding: .month, value: -1, to: .now) ?? .now
        endDate = .now
        selectedCategory = nil
        minAmount = nil
        maxAmount = nil
        searchKeyword = ""
    }

    /// フィルターが適用されているかどうか
    var hasActiveFilters: Bool {
        let defaultStartDate = Calendar.current.date(byAdding: .month, value: -1, to: .now) ?? .now
        let defaultEndDate = Date.now

        // 日付が初期値と異なる、または他のフィルターが設定されている
        return !Calendar.current.isDate(startDate, inSameDayAs: defaultStartDate) ||
               !Calendar.current.isDate(endDate, inSameDayAs: defaultEndDate) ||
               selectedCategory != nil ||
               minAmount != nil ||
               maxAmount != nil ||
               !searchKeyword.isEmpty
    }

    // MARK: - Quick Filters

    /// 今月のデータに絞り込み
    func filterThisMonth() {
        let calendar = Calendar.current
        let now = Date.now

        startDate = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        endDate = now
    }

    /// 先月のデータに絞り込み
    func filterLastMonth() {
        let calendar = Calendar.current
        let now = Date.now

        guard let lastMonth = calendar.date(byAdding: .month, value: -1, to: now) else { return }

        let components = calendar.dateComponents([.year, .month], from: lastMonth)
        startDate = calendar.date(from: components) ?? lastMonth

        // 先月の最終日を計算
        if let nextMonth = calendar.date(byAdding: .month, value: 1, to: startDate),
           let lastDay = calendar.date(byAdding: .day, value: -1, to: nextMonth) {
            endDate = lastDay
        }
    }

    /// 今年のデータに絞り込み
    func filterThisYear() {
        let calendar = Calendar.current
        let now = Date.now

        let components = calendar.dateComponents([.year], from: now)
        startDate = calendar.date(from: components) ?? now
        endDate = now
    }

    // MARK: - Statistics

    /// フィルター結果の統計情報
    struct FilterStatistics {
        let totalAmount: Int
        let averageAmount: Int
        let count: Int
        let categoryBreakdown: [(category: String, amount: Int, count: Int)]
    }

    /// フィルター結果の統計を計算
    func calculateStatistics(for expenses: [Expense]) -> FilterStatistics {
        let totalAmount = expenses.reduce(0) { $0 + $1.amount }
        let averageAmount = expenses.isEmpty ? 0 : totalAmount / expenses.count

        // カテゴリ別集計
        var categoryTotals: [String: (amount: Int, count: Int)] = [:]
        for expense in expenses {
            let categoryName = expense.categoryName
            let current = categoryTotals[categoryName] ?? (amount: 0, count: 0)
            categoryTotals[categoryName] = (
                amount: current.amount + expense.amount,
                count: current.count + 1
            )
        }

        let breakdown = categoryTotals.map { (category: $0.key, amount: $0.value.amount, count: $0.value.count) }
            .sorted { $0.amount > $1.amount }

        return FilterStatistics(
            totalAmount: totalAmount,
            averageAmount: averageAmount,
            count: expenses.count,
            categoryBreakdown: breakdown
        )
    }
}
