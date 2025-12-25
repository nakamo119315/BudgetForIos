import SwiftUI
import SwiftData

/// 検索・フィルター機能のUI
struct SearchFilterView: View {
    @Bindable var viewModel: SearchFilterViewModel
    @Query private var categories: [Category]

    var body: some View {
        Form {
            // クイックフィルターセクション
            Section("クイックフィルター") {
                HStack(spacing: 12) {
                    Button("今月") {
                        viewModel.filterThisMonth()
                    }
                    .buttonStyle(.bordered)

                    Button("先月") {
                        viewModel.filterLastMonth()
                    }
                    .buttonStyle(.bordered)

                    Button("今年") {
                        viewModel.filterThisYear()
                    }
                    .buttonStyle(.bordered)
                }
            }

            // 日付フィルター
            Section("期間") {
                DatePicker("開始日", selection: $viewModel.startDate, displayedComponents: .date)

                DatePicker("終了日", selection: $viewModel.endDate, displayedComponents: .date)
            }

            // カテゴリフィルター
            Section("カテゴリ") {
                Picker("カテゴリ", selection: $viewModel.selectedCategory) {
                    Text("すべて").tag(nil as Category?)

                    ForEach(categories.sorted(by: { $0.displayOrder < $1.displayOrder })) { category in
                        Text(category.name).tag(category as Category?)
                    }
                }
                .pickerStyle(.menu)
            }

            // 金額フィルター
            Section("金額範囲") {
                HStack {
                    Text("最小")
                    Spacer()
                    TextField("金額", value: $viewModel.minAmount, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 120)
                    Text("円")
                }

                HStack {
                    Text("最大")
                    Spacer()
                    TextField("金額", value: $viewModel.maxAmount, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 120)
                    Text("円")
                }
            }

            // キーワード検索
            Section("キーワード検索") {
                TextField("メモやカテゴリを検索", text: $viewModel.searchKeyword)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            // リセットボタン
            Section {
                Button(role: .destructive) {
                    viewModel.resetFilters()
                } label: {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("フィルターをリセット")
                    }
                    .frame(maxWidth: .infinity)
                }
                .disabled(!viewModel.hasActiveFilters)
            }
        }
        .navigationTitle("検索・フィルター")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SearchFilterView(viewModel: SearchFilterViewModel())
            .modelContainer(for: [Expense.self, Category.self], inMemory: true)
    }
}
