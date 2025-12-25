import SwiftUI
import SwiftData

/// アプリのルートナビゲーション
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            ExpenseListView()
                .tabItem {
                    Label("支出", systemImage: "yensign.circle")
                }

            TemplateListView()
                .tabItem {
                    Label("テンプレート", systemImage: "doc.on.doc")
                }

            CategoryListView()
                .tabItem {
                    Label("カテゴリ", systemImage: "folder")
                }
        }
        .onAppear {
            // アプリ起動時にデフォルトカテゴリを初期化
            DefaultDataService.setupDefaultCategories(modelContext: modelContext)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
