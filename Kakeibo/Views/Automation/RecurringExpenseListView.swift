import SwiftUI
import SwiftData

/// 定期支出の一覧画面
struct RecurringExpenseListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RecurringExpense.dayOfMonth) private var recurringExpenses: [RecurringExpense]
    @State private var showingAddSheet = false
    @State private var selectedRecurring: RecurringExpense?
    @State private var showingDeleteAlert = false
    @State private var recurringToDelete: RecurringExpense?

    var body: some View {
        NavigationStack {
            Group {
                if recurringExpenses.isEmpty {
                    emptyStateView
                } else {
                    listView
                }
            }
            .navigationTitle("定期支出")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Label("追加", systemImage: "plus")
                    }
                }

                ToolbarItem(placement: .secondaryAction) {
                    Button {
                        processAllRecurring()
                    } label: {
                        Label("自動処理を実行", systemImage: "arrow.clockwise")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                RecurringExpenseEditView(viewModel: RecurringExpenseViewModel())
            }
            .sheet(item: $selectedRecurring) { recurring in
                RecurringExpenseEditView(
                    viewModel: RecurringExpenseViewModel(from: recurring),
                    recurringExpense: recurring
                )
            }
            .alert("削除の確認", isPresented: $showingDeleteAlert, presenting: recurringToDelete) { recurring in
                Button("削除", role: .destructive) {
                    deleteRecurring(recurring)
                }
                Button("キャンセル", role: .cancel) {}
            } message: { recurring in
                Text("\(recurring.name) を削除してもよろしいですか？")
            }
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)

            Text("定期支出が登録されていません")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("家賃や光熱費など、毎月決まった日に発生する支出を登録すると自動で支出に追加されます")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button {
                showingAddSheet = true
            } label: {
                Label("定期支出を追加", systemImage: "plus.circle.fill")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 8)
        }
        .padding()
    }

    // MARK: - List View

    private var listView: some View {
        List {
            ForEach(recurringExpenses) { recurring in
                RecurringExpenseRow(recurring: recurring)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedRecurring = recurring
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            recurringToDelete = recurring
                            showingDeleteAlert = true
                        } label: {
                            Label("削除", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                        Button {
                            executeNow(recurring)
                        } label: {
                            Label("今すぐ実行", systemImage: "play.fill")
                        }
                        .tint(.green)
                    }
            }
        }
    }

    // MARK: - Actions

    /// すべての定期支出を処理
    private func processAllRecurring() {
        let count = RecurringExpenseService.processRecurringExpenses(modelContext: modelContext)
        if count > 0 {
            // 処理完了を通知（今回はログ出力のみ）
            print("定期支出を \(count) 件処理しました")
        }
    }

    /// 定期支出を今すぐ実行
    private func executeNow(_ recurring: RecurringExpense) {
        do {
            try RecurringExpenseService.executeNow(recurring: recurring, modelContext: modelContext)
            print("\(recurring.name) を実行しました")
        } catch {
            print("実行に失敗しました: \(error)")
        }
    }

    /// 定期支出を削除
    private func deleteRecurring(_ recurring: RecurringExpense) {
        modelContext.delete(recurring)
        do {
            try modelContext.save()
        } catch {
            print("削除に失敗しました: \(error)")
        }
    }
}

// MARK: - Row Component

/// 定期支出の行コンポーネント
struct RecurringExpenseRow: View {
    let recurring: RecurringExpense

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(recurring.name)
                    .font(.headline)

                Spacer()

                if !recurring.isActive {
                    Text("無効")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.secondary.opacity(0.2))
                        .clipShape(Capsule())
                }

                Text(recurring.formattedAmount)
                    .font(.headline)
                    .foregroundStyle(.primary)
            }

            HStack {
                Label(recurring.formattedSchedule, systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let category = recurring.category {
                    Label(category.name, systemImage: "folder")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if !recurring.memo.isEmpty {
                Text(recurring.memo)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }

            // 次回実行予定
            if recurring.isActive,
               let nextDate = RecurringExpenseService.nextExecutionDate(for: recurring) {
                Text("次回: \(nextDate, formatter: dateFormatter)")
                    .font(.caption2)
                    .foregroundStyle(.blue)
                    .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter
    }
}

#Preview("リストあり") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: RecurringExpense.self, Category.self,
        configurations: config
    )

    let category = Category(name: "固定費", displayOrder: 0)
    container.mainContext.insert(category)

    let recurring1 = RecurringExpense(
        name: "家賃",
        amount: 80000,
        dayOfMonth: 27,
        memo: "マンション家賃",
        category: category
    )
    let recurring2 = RecurringExpense(
        name: "電気代",
        amount: 5000,
        dayOfMonth: 15,
        category: category
    )
    let recurring3 = RecurringExpense(
        name: "ジム会費",
        amount: 8000,
        dayOfMonth: 1,
        isActive: false
    )

    container.mainContext.insert(recurring1)
    container.mainContext.insert(recurring2)
    container.mainContext.insert(recurring3)

    return RecurringExpenseListView()
        .modelContainer(container)
}

#Preview("空の状態") {
    RecurringExpenseListView()
        .modelContainer(for: [RecurringExpense.self, Category.self], inMemory: true)
}
