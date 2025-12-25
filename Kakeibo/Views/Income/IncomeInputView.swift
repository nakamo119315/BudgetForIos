import SwiftUI
import SwiftData

/// 収入入力画面
struct IncomeInputView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: IncomeViewModel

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

                // 収入タイプ選択
                Section("収入タイプ") {
                    Picker("タイプ", selection: $viewModel.selectedIncomeType) {
                        ForEach(Income.IncomeTypeEnum.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.iconName)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.menu)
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

                // メモ入力
                Section("メモ") {
                    TextField("メモ（任意）", text: $viewModel.memo, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(viewModel.isEditMode ? "収入を編集" : "収入を追加")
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
    IncomeInputView(viewModel: IncomeViewModel())
        .modelContainer(for: [Income.self], inMemory: true)
}
