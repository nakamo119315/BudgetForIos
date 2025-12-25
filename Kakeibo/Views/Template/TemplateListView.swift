import SwiftUI
import SwiftData

/// テンプレート一覧画面
struct TemplateListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Template.name) private var templates: [Template]
    @State private var viewModel = TemplateViewModel()
    @State private var showingExpenseInputFromTemplate: Bool = false
    @State private var expenseViewModelFromTemplate: ExpenseInputViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if templates.isEmpty {
                    emptyStateView
                } else {
                    templateListView
                }
            }
            .navigationTitle("テンプレート")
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
                TemplateEditSheet(viewModel: viewModel, templates: templates)
            }
            .sheet(isPresented: $viewModel.showingEditSheet) {
                TemplateEditSheet(viewModel: viewModel, templates: templates)
            }
            .sheet(isPresented: $showingExpenseInputFromTemplate) {
                if let vm = expenseViewModelFromTemplate {
                    ExpenseInputView(viewModel: vm)
                }
            }
        }
    }

    // MARK: - Subviews

    /// テンプレートがない場合の表示
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("テンプレートがありません", systemImage: "doc.on.doc")
        } description: {
            Text("よく使う支出パターンをテンプレートとして保存しましょう")
        } actions: {
            Button("テンプレートを作成") {
                viewModel.showAddSheet()
            }
            .buttonStyle(.borderedProminent)
        }
    }

    /// テンプレートリスト
    private var templateListView: some View {
        List {
            ForEach(templates) { template in
                TemplateRowView(template: template)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        // テンプレートをタップ → 支出入力画面へ
                        useTemplate(template)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            viewModel.delete(template, from: modelContext)
                        } label: {
                            Label("削除", systemImage: "trash")
                        }

                        Button {
                            viewModel.showEditSheet(for: template)
                        } label: {
                            Label("編集", systemImage: "pencil")
                        }
                        .tint(.orange)
                    }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Actions

    private func useTemplate(_ template: Template) {
        expenseViewModelFromTemplate = viewModel.createExpenseViewModel(from: template)
        showingExpenseInputFromTemplate = true
    }
}

/// テンプレート編集シート
struct TemplateEditSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: TemplateViewModel
    let templates: [Template]

    var body: some View {
        NavigationStack {
            Form {
                Section("テンプレート名") {
                    TextField("名前を入力", text: $viewModel.name)
                }

                Section("デフォルト金額（任意）") {
                    HStack {
                        Text("¥")
                            .foregroundStyle(.secondary)
                        TextField("金額を入力", text: $viewModel.amountText)
                            .keyboardType(.numberPad)
                    }
                }

                Section("カテゴリ") {
                    CategoryPickerView(selectedCategory: $viewModel.selectedCategory)
                }

                Section("メモ（任意）") {
                    TextField("メモを入力", text: $viewModel.memo, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(viewModel.templateToEdit == nil ? "テンプレート作成" : "テンプレート編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        viewModel.dismissSheet()
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        if viewModel.save(modelContext: modelContext, existingTemplates: templates) {
                            viewModel.dismissSheet()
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

#Preview {
    TemplateListView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
