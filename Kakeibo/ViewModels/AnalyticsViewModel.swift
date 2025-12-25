import Foundation
import SwiftData
import SwiftUI

/// 分析・可視化機能のビジネスロジックを管理するViewModel
@Observable
final class AnalyticsViewModel {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - 月次レポート用データ

    /// カテゴリ別支出データ
    struct CategoryExpenseData: Identifiable {
        let id = UUID()
        let categoryName: String
        let totalAmount: Int
        let color: Color

        var formattedAmount: String {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencyCode = "JPY"
            formatter.maximumFractionDigits = 0
            return formatter.string(from: NSNumber(value: totalAmount)) ?? "¥\(totalAmount)"
        }
    }

    /// 指定された月のカテゴリ別支出データを取得
    func getCategoryExpenseData(for date: Date) -> [CategoryExpenseData] {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
        let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth)!

        let descriptor = FetchDescriptor<Expense>(
            predicate: #Predicate<Expense> { expense in
                expense.date >= startOfMonth && expense.date <= endOfMonth
            }
        )

        guard let expenses = try? modelContext.fetch(descriptor) else {
            return []
        }

        // カテゴリ別に集計
        var categoryTotals: [String: Int] = [:]
        for expense in expenses {
            let categoryName = expense.categoryName
            categoryTotals[categoryName, default: 0] += expense.amount
        }

        // カラーマップ
        let colorMap: [String: Color] = [
            "食費": .green,
            "交通費": .blue,
            "日用品": .orange,
            "娯楽": .purple,
            "その他": .gray,
            "未分類": .gray
        ]

        return categoryTotals.map { (key, value) in
            CategoryExpenseData(
                categoryName: key,
                totalAmount: value,
                color: colorMap[key] ?? .gray
            )
        }.sorted { $0.totalAmount > $1.totalAmount }
    }

    /// 指定された月の合計支出額を取得
    func getTotalExpense(for date: Date) -> Int {
        let data = getCategoryExpenseData(for: date)
        return data.reduce(0) { $0 + $1.totalAmount }
    }

    // MARK: - 年次レポート用データ

    /// 月別支出データ
    struct MonthlyExpenseData: Identifiable {
        let id = UUID()
        let month: Date
        let totalAmount: Int

        var monthName: String {
            let formatter = DateFormatter()
            formatter.dateFormat = "M月"
            return formatter.string(from: month)
        }

        var formattedAmount: String {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencyCode = "JPY"
            formatter.maximumFractionDigits = 0
            return formatter.string(from: NSNumber(value: totalAmount)) ?? "¥\(totalAmount)"
        }
    }

    /// 指定された年の月別支出データを取得
    func getMonthlyExpenseData(for year: Int) -> [MonthlyExpenseData] {
        let calendar = Calendar.current
        var monthlyData: [MonthlyExpenseData] = []

        for month in 1...12 {
            guard let startOfMonth = calendar.date(from: DateComponents(year: year, month: month, day: 1)),
                  let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) else {
                continue
            }

            let descriptor = FetchDescriptor<Expense>(
                predicate: #Predicate<Expense> { expense in
                    expense.date >= startOfMonth && expense.date <= endOfMonth
                }
            )

            let expenses = (try? modelContext.fetch(descriptor)) ?? []
            let totalAmount = expenses.reduce(0) { $0 + $1.amount }

            monthlyData.append(MonthlyExpenseData(
                month: startOfMonth,
                totalAmount: totalAmount
            ))
        }

        return monthlyData
    }

    // MARK: - カテゴリ別推移データ

    /// 特定カテゴリの月別推移データ
    struct CategoryTrendData: Identifiable {
        let id = UUID()
        let month: Date
        let amount: Int

        var monthName: String {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy/M"
            return formatter.string(from: month)
        }
    }

    /// 指定されたカテゴリの過去12ヶ月の推移データを取得
    func getCategoryTrendData(categoryName: String, endDate: Date = Date()) -> [CategoryTrendData] {
        let calendar = Calendar.current
        var trendData: [CategoryTrendData] = []

        for i in (0..<12).reversed() {
            guard let targetDate = calendar.date(byAdding: .month, value: -i, to: endDate),
                  let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: targetDate)),
                  let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) else {
                continue
            }

            let descriptor = FetchDescriptor<Expense>(
                predicate: #Predicate<Expense> { expense in
                    expense.date >= startOfMonth && expense.date <= endOfMonth
                }
            )

            let expenses = (try? modelContext.fetch(descriptor)) ?? []
            let categoryExpenses = expenses.filter { $0.categoryName == categoryName }
            let totalAmount = categoryExpenses.reduce(0) { $0 + $1.amount }

            trendData.append(CategoryTrendData(
                month: startOfMonth,
                amount: totalAmount
            ))
        }

        return trendData
    }

    // MARK: - 前月比較データ

    /// 前月比較データ
    struct MonthComparisonData {
        let currentMonthTotal: Int
        let previousMonthTotal: Int
        let difference: Int
        let percentageChange: Double

        var isIncreased: Bool {
            difference > 0
        }

        var formattedDifference: String {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencyCode = "JPY"
            formatter.maximumFractionDigits = 0
            let absValue = abs(difference)
            let formatted = formatter.string(from: NSNumber(value: absValue)) ?? "¥\(absValue)"
            return isIncreased ? "+\(formatted)" : "-\(formatted)"
        }

        var formattedPercentage: String {
            let formatted = String(format: "%.1f", abs(percentageChange))
            return isIncreased ? "+\(formatted)%" : "-\(formatted)%"
        }
    }

    /// 前月との比較データを取得
    func getMonthComparison(for date: Date) -> MonthComparisonData {
        let calendar = Calendar.current
        let currentTotal = getTotalExpense(for: date)

        guard let previousMonth = calendar.date(byAdding: .month, value: -1, to: date) else {
            return MonthComparisonData(
                currentMonthTotal: currentTotal,
                previousMonthTotal: 0,
                difference: currentTotal,
                percentageChange: 0
            )
        }

        let previousTotal = getTotalExpense(for: previousMonth)
        let difference = currentTotal - previousTotal
        let percentageChange = previousTotal > 0 ? (Double(difference) / Double(previousTotal)) * 100 : 0

        return MonthComparisonData(
            currentMonthTotal: currentTotal,
            previousMonthTotal: previousTotal,
            difference: difference,
            percentageChange: percentageChange
        )
    }

    // MARK: - カレンダー用データ

    /// 日別支出データ
    struct DailyExpenseData: Identifiable {
        let id = UUID()
        let date: Date
        let totalAmount: Int

        var day: Int {
            Calendar.current.component(.day, from: date)
        }

        var formattedAmount: String {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencyCode = "JPY"
            formatter.maximumFractionDigits = 0
            return formatter.string(from: NSNumber(value: totalAmount)) ?? "¥\(totalAmount)"
        }
    }

    /// 指定された月の日別支出データを取得
    func getDailyExpenseData(for date: Date) -> [DailyExpenseData] {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        let endOfMonth = calendar.date(byAdding: DateComponents(day: range.count - 1), to: startOfMonth)!

        let descriptor = FetchDescriptor<Expense>(
            predicate: #Predicate<Expense> { expense in
                expense.date >= startOfMonth && expense.date <= endOfMonth
            }
        )

        guard let expenses = try? modelContext.fetch(descriptor) else {
            return []
        }

        // 日付ごとに集計
        var dailyTotals: [Date: Int] = [:]
        for expense in expenses {
            let dayStart = calendar.startOfDay(for: expense.date)
            dailyTotals[dayStart, default: 0] += expense.amount
        }

        return dailyTotals.map { (date, amount) in
            DailyExpenseData(date: date, totalAmount: amount)
        }.sorted { $0.date < $1.date }
    }

    /// 指定された月のすべての日付を取得（支出がない日も含む）
    func getAllDaysInMonth(for date: Date) -> [Date] {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!

        return (0..<range.count).compactMap { day in
            calendar.date(byAdding: .day, value: day, to: startOfMonth)
        }
    }

    /// 利用可能なすべてのカテゴリ名を取得
    func getAllCategoryNames() -> [String] {
        let descriptor = FetchDescriptor<Category>(
            sortBy: [SortDescriptor(\.displayOrder)]
        )

        guard let categories = try? modelContext.fetch(descriptor) else {
            return []
        }

        return categories.map { $0.name }
    }
}
