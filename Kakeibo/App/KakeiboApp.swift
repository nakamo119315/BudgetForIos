import SwiftUI
import SwiftData

/// Kakeibo - 家計簿アプリのエントリーポイント
@main
struct KakeiboApp: App {
    @State private var themeService = ThemeService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(themeService.colorScheme)
                .tint(themeService.currentAccentColor)
        }
        .modelContainer(for: [Expense.self, Category.self, Template.self, Budget.self, CategoryBudget.self, RecurringExpense.self, Income.self, SavingsGoal.self])
    }
}
