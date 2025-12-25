import SwiftUI
import SwiftData

/// Kakeibo - 家計簿アプリのエントリーポイント
@main
struct KakeiboApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Expense.self, Category.self, Template.self])
    }
}
