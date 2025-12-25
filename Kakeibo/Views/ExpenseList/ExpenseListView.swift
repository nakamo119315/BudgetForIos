import SwiftUI
import SwiftData

/// 支出一覧画面
struct ExpenseListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @State private var viewModel = ExpenseListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if expenses.isEmpty {
                    emptyStateView
                } else {
                    expenseListView
                }
            }
            .navigationTitle("支出")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.showAddSheet()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingAddSheet) {
                ExpenseInputView(viewModel: ExpenseInputViewModel())
            }
            .sheet(isPresented: $viewModel.showingEditSheet) {
                if let expense = viewModel.expenseToEdit {
                    ExpenseInputView(viewModel: ExpenseInputViewModel(expense: expense))
                }
            }
        }
    }

    // MARK: - Subviews

    /// 支出がない場合の表示
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("支出がありません", systemImage: "yensign.circle")
        } description: {
            Text("右上の + ボタンから支出を追加してください")
        } actions: {
            Button("支出を追加") {
                viewModel.showAddSheet()
            }
            .buttonStyle(.borderedProminent)
        }
    }

    /// 月別にグループ化された支出リスト
    private var expenseListView: some View {
        List {
            ForEach(monthlyExpenses) { monthly in
                Section {
                    ForEach(monthly.expenses) { expense in
                        ExpenseRowView(expense: expense)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                viewModel.showEditSheet(for: expense)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    viewModel.delete(expense, from: modelContext)
                                } label: {
                                    Label("削除", systemImage: "trash")
                                }
                            }
                    }
                } header: {
                    HStack {
                        Text(monthly.monthString)
                        Spacer()
                        Text(monthly.formattedTotalAmount)
                            .fontWeight(.semibold)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    /// 月別にグループ化された支出
    private var monthlyExpenses: [MonthlyExpenses] {
        ExpenseListViewModel.groupByMonth(expenses)
    }
}

#Preview {
    ExpenseListView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
