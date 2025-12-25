import Foundation
import SwiftData
import Observation

/// カテゴリ管理画面のビューモデル
@Observable
final class CategoryViewModel {
    // MARK: - State

    var showingAddSheet: Bool = false
    var categoryToEdit: Category?
    var showingEditSheet: Bool = false
    var showingError: Bool = false
    var errorMessage: String = ""
    var showingDeleteConfirmation: Bool = false
    var categoryToDelete: Category?

    // MARK: - Input Fields

    var name: String = ""

    // MARK: - Computed Properties

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Actions

    /// 新規カテゴリ作成シートを表示
    func showAddSheet() {
        resetInput()
        showingAddSheet = true
    }

    /// カテゴリ編集シートを表示
    func showEditSheet(for category: Category) {
        categoryToEdit = category
        name = category.name
        showingEditSheet = true
    }

    /// シートを閉じる
    func dismissSheet() {
        showingAddSheet = false
        showingEditSheet = false
        categoryToEdit = nil
        resetInput()
    }

    /// カテゴリを保存
    func save(modelContext: ModelContext, existingCategories: [Category]) -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else {
            showError("カテゴリ名を入力してください")
            return false
        }

        // 名前の重複チェック（編集時は自分自身を除外）
        let isDuplicate = existingCategories.contains { category in
            category.name == trimmedName && category.id != categoryToEdit?.id
        }
        if isDuplicate {
            showError("同じ名前のカテゴリが既に存在します")
            return false
        }

        if let category = categoryToEdit {
            // 編集モード
            category.name = trimmedName
        } else {
            // 新規作成モード
            let maxOrder = existingCategories.map { $0.displayOrder }.max() ?? -1
            let category = Category(
                name: trimmedName,
                displayOrder: maxOrder + 1,
                isSystem: false
            )
            modelContext.insert(category)
        }

        do {
            try modelContext.save()
            return true
        } catch {
            showError("保存に失敗しました: \(error.localizedDescription)")
            return false
        }
    }

    /// 削除確認を表示
    func confirmDelete(_ category: Category) {
        // システムカテゴリは削除不可
        if category.isSystem {
            showError("システムカテゴリは削除できません")
            return
        }
        categoryToDelete = category
        showingDeleteConfirmation = true
    }

    /// カテゴリを削除
    /// - Note: 関連する支出は自動的に未分類（category = nil）になる
    func delete(from modelContext: ModelContext) {
        guard let category = categoryToDelete else { return }

        modelContext.delete(category)
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete category: \(error)")
        }

        categoryToDelete = nil
    }

    /// 表示順を更新
    func updateDisplayOrder(_ categories: [Category], modelContext: ModelContext) {
        for (index, category) in categories.enumerated() {
            category.displayOrder = index
        }

        do {
            try modelContext.save()
        } catch {
            print("Failed to update display order: \(error)")
        }
    }

    // MARK: - Private Methods

    private func resetInput() {
        name = ""
    }

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
}
