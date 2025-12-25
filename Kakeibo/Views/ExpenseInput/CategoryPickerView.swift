import SwiftUI
import SwiftData

/// カテゴリ選択ビュー
struct CategoryPickerView: View {
    @Query(sort: \Category.displayOrder) private var categories: [Category]
    @Binding var selectedCategory: Category?

    var body: some View {
        Picker("カテゴリ", selection: $selectedCategory) {
            Text("選択してください").tag(nil as Category?)

            ForEach(categories) { category in
                Text(category.name).tag(category as Category?)
            }
        }
        .pickerStyle(.menu)
    }
}

/// カテゴリ選択リストビュー（フルスクリーン版）
struct CategorySelectionListView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.displayOrder) private var categories: [Category]
    @Binding var selectedCategory: Category?

    var body: some View {
        NavigationStack {
            List(categories) { category in
                Button {
                    selectedCategory = category
                    dismiss()
                } label: {
                    HStack {
                        Text(category.name)
                            .foregroundStyle(.primary)

                        Spacer()

                        if selectedCategory?.id == category.id {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }
            .navigationTitle("カテゴリを選択")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var selected: Category? = nil

    CategoryPickerView(selectedCategory: $selected)
        .modelContainer(for: Category.self, inMemory: true)
}
