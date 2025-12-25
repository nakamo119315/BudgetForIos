import Foundation
import SwiftData
import Observation

/// テンプレート管理画面のビューモデル
@Observable
final class TemplateViewModel {
    // MARK: - State

    var showingAddSheet: Bool = false
    var templateToEdit: Template?
    var showingEditSheet: Bool = false
    var showingError: Bool = false
    var errorMessage: String = ""

    // MARK: - Input Fields (for creating/editing templates)

    var name: String = ""
    var amountText: String = ""
    var selectedCategory: Category?
    var memo: String = ""

    // MARK: - Computed Properties

    var amount: Int? {
        guard !amountText.isEmpty else { return nil }
        return Int(amountText)
    }

    var isValid: Bool {
        Template.isValidName(name) &&
        Template.isValidAmount(amount) &&
        selectedCategory != nil
    }

    // MARK: - Actions

    /// 新規テンプレート作成シートを表示
    func showAddSheet() {
        resetInput()
        showingAddSheet = true
    }

    /// テンプレート編集シートを表示
    func showEditSheet(for template: Template) {
        templateToEdit = template
        name = template.name
        amountText = template.defaultAmount.map { String($0) } ?? ""
        selectedCategory = template.category
        memo = template.memo
        showingEditSheet = true
    }

    /// シートを閉じる
    func dismissSheet() {
        showingAddSheet = false
        showingEditSheet = false
        templateToEdit = nil
        resetInput()
    }

    /// テンプレートを保存
    func save(modelContext: ModelContext, existingTemplates: [Template]) -> Bool {
        // バリデーション
        guard Template.isValidName(name) else {
            showError("テンプレート名を入力してください")
            return false
        }

        guard let category = selectedCategory else {
            showError("カテゴリを選択してください")
            return false
        }

        // 名前の重複チェック（編集時は自分自身を除外）
        let isDuplicate = existingTemplates.contains { template in
            template.name == name && template.id != templateToEdit?.id
        }
        if isDuplicate {
            showError("同じ名前のテンプレートが既に存在します")
            return false
        }

        if let template = templateToEdit {
            // 編集モード
            template.name = name
            template.defaultAmount = amount
            template.category = category
            template.memo = memo
        } else {
            // 新規作成モード
            let template = Template(
                name: name,
                category: category,
                defaultAmount: amount,
                memo: memo
            )
            modelContext.insert(template)
        }

        do {
            try modelContext.save()
            return true
        } catch {
            showError("保存に失敗しました: \(error.localizedDescription)")
            return false
        }
    }

    /// テンプレートを削除
    func delete(_ template: Template, from modelContext: ModelContext) {
        modelContext.delete(template)
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete template: \(error)")
        }
    }

    // MARK: - Template to Expense

    /// テンプレートから支出入力用のViewModelを作成
    func createExpenseViewModel(from template: Template) -> ExpenseInputViewModel {
        let vm = ExpenseInputViewModel()
        vm.amountText = template.defaultAmount.map { String($0) } ?? ""
        vm.selectedCategory = template.category
        vm.memo = template.memo
        return vm
    }

    // MARK: - Private Methods

    private func resetInput() {
        name = ""
        amountText = ""
        selectedCategory = nil
        memo = ""
    }

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
}
