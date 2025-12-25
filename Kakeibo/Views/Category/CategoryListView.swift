import SwiftUI
import SwiftData

/// カテゴリ管理画面
struct CategoryListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.displayOrder) private var categories: [Category]
    @State private var viewModel = CategoryViewModel()

    var body: some View {
        NavigationStack {
            List {
                // システムカテゴリセクション
                Section("システムカテゴリ") {
                    ForEach(systemCategories) { category in
                        CategoryRowView(category: category)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                viewModel.showEditSheet(for: category)
                            }
                    }
                }

                // ユーザー定義カテゴリセクション
                Section("カスタムカテゴリ") {
                    if userCategories.isEmpty {
                        Text("カスタムカテゴリはありません")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(userCategories) { category in
                            CategoryRowView(category: category)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    viewModel.showEditSheet(for: category)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        viewModel.confirmDelete(category)
                                    } label: {
                                        Label("削除", systemImage: "trash")
                                    }
                                }
                        }
                        .onMove(perform: moveUserCategories)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("カテゴリ")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.showAddSheet()
                    } label: {
                        Image(systemName: "plus")
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
            }
            .sheet(isPresented: $viewModel.showingAddSheet) {
                CategoryEditView(viewModel: viewModel, categories: categories)
            }
            .sheet(isPresented: $viewModel.showingEditSheet) {
                CategoryEditView(viewModel: viewModel, categories: categories)
            }
            .alert("カテゴリを削除", isPresented: $viewModel.showingDeleteConfirmation) {
                Button("削除", role: .destructive) {
                    viewModel.delete(from: modelContext)
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                if let category = viewModel.categoryToDelete {
                    Text("\(category.name) を削除しますか？\nこのカテゴリに属する支出は「未分類」になります。")
                }
            }
            .alert("エラー", isPresented: $viewModel.showingError) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }

    // MARK: - Computed Properties

    private var systemCategories: [Category] {
        categories.filter { $0.isSystem }
    }

    private var userCategories: [Category] {
        categories.filter { !$0.isSystem }
    }

    // MARK: - Actions

    private func moveUserCategories(from source: IndexSet, to destination: Int) {
        var reorderedCategories = userCategories
        reorderedCategories.move(fromOffsets: source, toOffset: destination)

        // displayOrder を更新（システムカテゴリの後ろに配置）
        let systemCategoryCount = systemCategories.count
        for (index, category) in reorderedCategories.enumerated() {
            category.displayOrder = systemCategoryCount + index
        }

        do {
            try modelContext.save()
        } catch {
            print("Failed to save reordered categories: \(error)")
        }
    }
}

/// カテゴリ行の表示
struct CategoryRowView: View {
    let category: Category

    var body: some View {
        HStack {
            Text(category.name)
                .font(.body)

            Spacer()

            if category.isSystem {
                Text("システム")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.systemGray5))
                    .clipShape(Capsule())
            }

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
    }
}

#Preview {
    CategoryListView()
        .modelContainer(for: [Category.self, Expense.self, Template.self], inMemory: true)
}
