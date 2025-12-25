import SwiftUI
import SwiftData

/// 支出入力画面
struct ExpenseInputView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var allExpenses: [Expense]
    @Bindable var viewModel: ExpenseInputViewModel

    /// テンプレートとして保存するためのコールバック
    var onSaveAsTemplate: (() -> Void)?

    var body: some View {
        NavigationStack {
            Form {
                // 金額入力
                Section("金額") {
                    HStack {
                        Text("¥")
                            .foregroundStyle(.secondary)
                        TextField("金額を入力", text: $viewModel.amountText)
                            .keyboardType(.numberPad)
                    }
                }

                // カテゴリ選択
                Section("カテゴリ") {
                    CategoryPickerView(selectedCategory: $viewModel.selectedCategory)
                }

                // 日付選択
                Section("日付") {
                    DatePicker(
                        "日付",
                        selection: $viewModel.date,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                }

                // メモ入力とサジェスト
                Section("メモ") {
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("メモ（任意）", text: $viewModel.memo, axis: .vertical)
                            .lineLimit(3...6)
                            .onChange(of: viewModel.memo) { _, _ in
                                viewModel.updateSuggestions(from: allExpenses)
                            }

                        if !viewModel.suggestions.isEmpty {
                            Divider()
                            SuggestionView(suggestions: viewModel.suggestions) { selected in
                                viewModel.selectSuggestion(selected)
                            }
                        }
                    }
                }

                // テンプレート保存ボタン（新規作成時のみ）
                if !viewModel.isEditMode && onSaveAsTemplate != nil {
                    Section {
                        Button {
                            onSaveAsTemplate?()
                        } label: {
                            Label("テンプレートとして保存", systemImage: "doc.badge.plus")
                        }
                        .disabled(!viewModel.isValid)
                    }
                }
            }
            .navigationTitle(viewModel.isEditMode ? "支出を編集" : "支出を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        if viewModel.save(modelContext: modelContext) {
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.isValid)
                }
            }
            .alert("エラー", isPresented: $viewModel.showingError) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
}

#Preview("新規作成") {
    ExpenseInputView(viewModel: ExpenseInputViewModel())
        .modelContainer(for: [Expense.self, Category.self], inMemory: true)
}
