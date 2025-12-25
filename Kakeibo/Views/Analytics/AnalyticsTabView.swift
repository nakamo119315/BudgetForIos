import SwiftUI

/// アナリティクス画面のメインタブビュー
struct AnalyticsTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            MonthlyReportView()
                .tabItem {
                    Label("月次", systemImage: "chart.pie")
                }
                .tag(0)

            YearlyReportView()
                .tabItem {
                    Label("年次", systemImage: "chart.bar")
                }
                .tag(1)

            CategoryTrendView()
                .tabItem {
                    Label("推移", systemImage: "chart.xyaxis.line")
                }
                .tag(2)

            ExpenseCalendarView()
                .tabItem {
                    Label("カレンダー", systemImage: "calendar")
                }
                .tag(3)
        }
    }
}

#Preview {
    AnalyticsTabView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
