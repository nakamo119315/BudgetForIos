import SwiftUI
import SwiftData

/// アプリのルートナビゲーション
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var authService = AuthenticationService.shared
    @State private var showingAuthenticationView = false

    var body: some View {
        ZStack {
            // メインコンテンツ
            TabView {
                ExpenseListView()
                    .tabItem {
                        Label("支出", systemImage: "yensign.circle")
                    }

                IncomeListView()
                    .tabItem {
                        Label("収入", systemImage: "banknote")
                    }

                BalanceView()
                    .tabItem {
                        Label("収支", systemImage: "chart.line.uptrend.xyaxis")
                    }

                SavingsGoalView()
                    .tabItem {
                        Label("貯蓄", systemImage: "target")
                    }

                QuickInputView()
                    .tabItem {
                        Label("クイック", systemImage: "bolt.circle")
                    }

                RecurringExpenseListView()
                    .tabItem {
                        Label("定期支出", systemImage: "calendar.badge.clock")
                    }

                AnalyticsTabView()
                    .tabItem {
                        Label("分析", systemImage: "chart.bar.xaxis")
                    }

                BudgetSummaryView()
                    .tabItem {
                        Label("予算", systemImage: "chart.bar.fill")
                    }

                TemplateListView()
                    .tabItem {
                        Label("テンプレート", systemImage: "doc.on.doc")
                    }

                CategoryListView()
                    .tabItem {
                        Label("カテゴリ", systemImage: "folder")
                    }

                DataManagementView()
                    .tabItem {
                        Label("データ", systemImage: "externaldrive")
                    }

                SettingsView()
                    .tabItem {
                        Label("設定", systemImage: "gear")
                    }
            }
            .blur(radius: showingAuthenticationView ? 10 : 0)

            // 生体認証ビュー（オーバーレイ）
            if showingAuthenticationView {
                AuthenticationOverlayView(authService: authService) {
                    await authenticate()
                }
            }
        }
        .onAppear {
            // アプリ起動時にデフォルトカテゴリを初期化
            DefaultDataService.setupDefaultCategories(modelContext: modelContext)

            // 定期支出の自動処理を実行
            RecurringExpenseService.processRecurringExpenses(modelContext: modelContext)

            // 生体認証が有効な場合は認証を要求
            if authService.biometricEnabled && !authService.isAuthenticated {
                showingAuthenticationView = true
            }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            // アプリがバックグラウンドから復帰した時の処理
            if newPhase == .active && authService.biometricEnabled && !authService.isAuthenticated {
                showingAuthenticationView = true
            } else if newPhase == .background {
                // バックグラウンドに移動したら認証状態をリセット
                authService.resetAuthentication()
            }
        }
    }

    /// 生体認証を実行
    private func authenticate() async {
        let success = await authService.authenticate()

        await MainActor.run {
            if success {
                withAnimation {
                    showingAuthenticationView = false
                }
            }
        }
    }
}

// MARK: - Authentication Overlay View

/// 生体認証オーバーレイビュー
private struct AuthenticationOverlayView: View {
    let authService: AuthenticationService
    let onAuthenticate: () async -> Void

    var body: some View {
        ZStack {
            // 背景
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            // 認証カード
            VStack(spacing: 24) {
                Image(systemName: authService.biometricType.iconName)
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)

                VStack(spacing: 8) {
                    Text("\(authService.biometricTypeName)で認証")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("家計簿を開くには認証が必要です")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Button {
                    Task {
                        await onAuthenticate()
                    }
                } label: {
                    Text("認証する")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)

                if let error = authService.lastError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(32)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(radius: 20)
            .padding(32)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Expense.self, Category.self, Template.self, Budget.self, CategoryBudget.self, RecurringExpense.self, Income.self, SavingsGoal.self], inMemory: true)
}
