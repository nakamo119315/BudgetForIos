import SwiftUI
import SwiftData

/// 支出入力画面からテンプレートを保存するためのシート
struct SaveTemplateSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Template.name) private var existingTemplates: [Template]

    let amount: Int?
    let category: Category?
    let memo: String

    @State private var templateName: String = ""
    @State private var showingError: Bool = false
    @State private var errorMessage: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("テンプレート名") {
                    TextField("名前を入力", text: $templateName)
                }

                Section("保存される内容") {
                    LabeledContent("カテゴリ") {
                        Text(category?.name ?? "未選択")
                    }

                    if let amount = amount {
                        LabeledContent("デフォルト金額") {
                            Text("¥\(amount)")
                        }
                    }

                    if !memo.isEmpty {
                        LabeledContent("メモ") {
                            Text(memo)
                                .lineLimit(2)
                        }
                    }
                }
            }
            .navigationTitle("テンプレートとして保存")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveTemplate()
                    }
                    .disabled(!isValid)
                }
            }
            .alert("エラー", isPresented: $showingError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private var isValid: Bool {
        Template.isValidName(templateName) && category != nil
    }

    private func saveTemplate() {
        guard let category = category else {
            showError("カテゴリが選択されていません")
            return
        }

        // 名前の重複チェック
        if existingTemplates.contains(where: { $0.name == templateName }) {
            showError("同じ名前のテンプレートが既に存在します")
            return
        }

        let template = Template(
            name: templateName,
            category: category,
            defaultAmount: amount,
            memo: memo
        )
        modelContext.insert(template)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            showError("保存に失敗しました: \(error.localizedDescription)")
        }
    }

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
}

#Preview {
    let category = Category(name: "食費", displayOrder: 0, isSystem: true)

    SaveTemplateSheet(
        amount: 500,
        category: category,
        memo: "コンビニ"
    )
    .modelContainer(for: [Template.self, Category.self], inMemory: true)
}
