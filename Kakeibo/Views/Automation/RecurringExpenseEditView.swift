import SwiftUI
import SwiftData

/// 定期支出の追加・編集画面
struct RecurringExpenseEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: RecurringExpenseViewModel

    /// 編集対象の定期支出（編集モードの場合のみ設定）
    var recurringExpense: RecurringExpense?

    private var isEditMode: Bool {
        recurringExpense != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                // 名前入力
                Section {
                    TextField("名前", text: $viewModel.name)

                    if let error = viewModel.nameError {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("名前")
                } footer: {
                    Text("例: 家賃、電気代、ジム会費")
                }

                // 金額入力
                Section("金額") {
                    HStack {
                        Text("¥")
                            .foregroundStyle(.secondary)
                        TextField("金額を入力", text: $viewModel.amount)
                            .keyboardType(.numberPad)
                    }

                    if let error = viewModel.amountError {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                // 実行日選択
                Section {
                    Picker("実行日", selection: $viewModel.dayOfMonth) {
                        ForEach(1...31, id: \.self) { day in
                            Text("\(day)日").tag(day)
                        }
                    }

                    if let error = viewModel.dayError {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("毎月の実行日")
                } footer: {
                    Text("指定した日に自動で支出が登録されます。月末を超える日付を指定した場合は、その月の最終日に実行されます。")
                }

                // カテゴリ選択
                Section("カテゴリ") {
                    CategoryPickerView(selectedCategory: $viewModel.selectedCategory)
                }

                // メモ入力
                Section("メモ") {
                    TextField("メモ（任意）", text: $viewModel.memo, axis: .vertical)
                        .lineLimit(3...6)
                }

                // アクティブ/非アクティブ切り替え
                Section {
                    Toggle("有効", isOn: $viewModel.isActive)
                } footer: {
                    Text("無効にすると自動登録されなくなります")
                }

                // プレビュー（編集モードのみ）
                if isEditMode, let recurring = recurringExpense {
                    Section("プレビュー") {
                        let preview = RecurringExpenseService.preview(recurring: recurring)
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("金額")
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(preview.formattedAmount)
                                    .font(.headline)
                            }

                            HStack {
                                Text("日付")
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(preview.date, formatter: dateFormatter)
                            }

                            HStack {
                                Text("カテゴリ")
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(preview.categoryName)
                            }

                            if !preview.memo.isEmpty {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("メモ")
                                        .foregroundStyle(.secondary)
                                    Text(preview.memo)
                                        .font(.caption)
                                }
                            }
                        }
                        .font(.subheadline)
                    }
                }
            }
            .navigationTitle(isEditMode ? "定期支出を編集" : "定期支出を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save()
                    }
                }
            }
        }
    }

    // MARK: - Actions

    /// 保存処理
    private func save() {
        if isEditMode, let recurring = recurringExpense {
            // 更新
            if viewModel.update(recurring: recurring, modelContext: modelContext) {
                dismiss()
            }
        } else {
            // 新規作成
            if viewModel.create(modelContext: modelContext) != nil {
                dismiss()
            }
        }
    }

    // MARK: - Helpers

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter
    }
}

#Preview("新規作成") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Category.self,
        configurations: config
    )

    let category = Category(name: "固定費", displayOrder: 0)
    container.mainContext.insert(category)

    return RecurringExpenseEditView(viewModel: RecurringExpenseViewModel())
        .modelContainer(container)
}

#Preview("編集") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: RecurringExpense.self, Category.self,
        configurations: config
    )

    let category = Category(name: "固定費", displayOrder: 0)
    container.mainContext.insert(category)

    let recurring = RecurringExpense(
        name: "家賃",
        amount: 80000,
        dayOfMonth: 27,
        memo: "マンション家賃",
        category: category
    )
    container.mainContext.insert(recurring)

    return RecurringExpenseEditView(
        viewModel: RecurringExpenseViewModel(from: recurring),
        recurringExpense: recurring
    )
    .modelContainer(container)
}
