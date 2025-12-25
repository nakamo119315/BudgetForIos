import SwiftUI
import SwiftData

/// カテゴリ編集シート
struct CategoryEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: CategoryViewModel
    let categories: [Category]

    var body: some View {
        NavigationStack {
            Form {
                Section("カテゴリ名") {
                    TextField("名前を入力", text: $viewModel.name)
                }

                if let category = viewModel.categoryToEdit, category.isSystem {
                    Section {
                        Label("システムカテゴリは削除できません", systemImage: "info.circle")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(viewModel.categoryToEdit == nil ? "カテゴリ作成" : "カテゴリ編集")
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
                        if viewModel.save(modelContext: modelContext, existingCategories: categories) {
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
    CategoryEditView(
        viewModel: CategoryViewModel(),
        categories: []
    )
    .modelContainer(for: Category.self, inMemory: true)
}
