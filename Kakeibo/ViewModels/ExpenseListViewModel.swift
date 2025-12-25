import Foundation
import SwiftData
import Observation

/// 支出一覧画面のビューモデル
@Observable
final class ExpenseListViewModel {
    // MARK: - State

    var showingAddSheet: Bool = false
    var expenseToEdit: Expense?
    var showingEditSheet: Bool = false

    // MARK: - Computed Properties

    var showingSheet: Bool {
        showingAddSheet || showingEditSheet
    }

    // MARK: - Actions

    /// 新規追加シートを表示
    func showAddSheet() {
        showingAddSheet = true
    }

    /// 編集シートを表示
    func showEditSheet(for expense: Expense) {
        expenseToEdit = expense
        showingEditSheet = true
    }

    /// シートを閉じる
    func dismissSheet() {
        showingAddSheet = false
        showingEditSheet = false
        expenseToEdit = nil
    }

    /// 支出を削除
    func delete(_ expense: Expense, from modelContext: ModelContext) {
        modelContext.delete(expense)
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete expense: \(error)")
        }
    }
}

// MARK: - Monthly Grouping

extension ExpenseListViewModel {
    /// 月別にグループ化された支出を作成
    /// - Parameter expenses: 支出の配列
    /// - Returns: 月ごとにグループ化された配列（新しい月から順）
    static func groupByMonth(_ expenses: [Expense]) -> [MonthlyExpenses] {
        let calendar = Calendar.current

        // 月ごとにグループ化
        let grouped = Dictionary(grouping: expenses) { expense -> DateComponents in
            calendar.dateComponents([.year, .month], from: expense.date)
        }

        // MonthlyExpenses に変換してソート
        return grouped.map { (key, expenses) -> MonthlyExpenses in
            let sortedExpenses = expenses.sorted { $0.date > $1.date }
            let date = calendar.date(from: key) ?? Date()
            return MonthlyExpenses(month: date, expenses: sortedExpenses)
        }
        .sorted { $0.month > $1.month }
    }
}

/// 月別の支出グループ
struct MonthlyExpenses: Identifiable {
    let id = UUID()
    let month: Date
    let expenses: [Expense]

    /// 月の表示用文字列
    var monthString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: month)
    }

    /// 月の合計金額
    var totalAmount: Int {
        expenses.reduce(0) { $0 + $1.amount }
    }

    /// 合計金額のフォーマット済み文字列
    var formattedTotalAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: totalAmount)) ?? "¥\(totalAmount)"
    }
}
