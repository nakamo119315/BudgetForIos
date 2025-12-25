import SwiftUI
import SwiftData

/// クイック入力画面 - よく使う金額をショートカットボタンで素早く入力
struct QuickInputView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var showingFullInput = false
    @State private var selectedAmount: Int?
    @State private var showingSuccessAlert = false

    // よく使う金額のプリセット
    private let presetAmounts: [Int] = [
        500, 1000, 1500, 2000, 3000, 5000, 10000
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // ヘッダー
                headerView

                // プリセットボタングリッド
                presetButtonsView

                Spacer()

                // 手動入力ボタン
                manualInputButton
            }
            .padding()
            .navigationTitle("クイック入力")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingFullInput) {
                ExpenseInputView(viewModel: ExpenseInputViewModel())
            }
            .alert("登録完了", isPresented: $showingSuccessAlert) {
                Button("OK") {}
            } message: {
                if let amount = selectedAmount {
                    Text("\(amount)円を登録しました")
                }
            }
        }
    }

    // MARK: - View Components

    private var headerView: some View {
        VStack(spacing: 8) {
            Image(systemName: "bolt.circle.fill")
                .font(.system(size: 50))
                .foregroundStyle(.blue)

            Text("よく使う金額を選択")
                .font(.headline)

            Text("タップするだけで支出を記録できます")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 20)
    }

    private var presetButtonsView: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 16
        ) {
            ForEach(presetAmounts, id: \.self) { amount in
                PresetAmountButton(amount: amount) {
                    quickSave(amount: amount)
                }
            }
        }
    }

    private var manualInputButton: some View {
        Button {
            showingFullInput = true
        } label: {
            Label("詳細入力", systemImage: "pencil.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor.opacity(0.1))
                .foregroundStyle(.accentColor)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Actions

    /// プリセット金額で即座に支出を保存
    private func quickSave(amount: Int) {
        let expense = Expense(
            amount: amount,
            date: .now,
            memo: "クイック入力"
        )

        modelContext.insert(expense)

        do {
            try modelContext.save()
            selectedAmount = amount
            showingSuccessAlert = true

            // ハプティックフィードバック
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } catch {
            print("Failed to save quick expense: \(error)")
        }
    }
}

// MARK: - Preset Amount Button

/// プリセット金額ボタンコンポーネント
struct PresetAmountButton: View {
    let amount: Int
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            VStack(spacing: 8) {
                Text(formattedAmount)
                    .font(.title2)
                    .fontWeight(.bold)

                Text("円")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(Color.accentColor.opacity(0.1))
            .foregroundStyle(.accentColor)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
    }
}

// MARK: - Advanced Quick Input View

/// 拡張版クイック入力 - カテゴリ選択付き
struct AdvancedQuickInputView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.displayOrder) private var categories: [Category]
    @State private var selectedCategory: Category?
    @State private var showingFullInput = false
    @State private var showingSuccessAlert = false
    @State private var lastSavedAmount: Int?

    private let presetAmounts: [Int] = [
        300, 500, 800, 1000, 1500, 2000, 3000, 5000
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // カテゴリ選択
                    categorySelector

                    // プリセットボタン
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ],
                        spacing: 12
                    ) {
                        ForEach(presetAmounts, id: \.self) { amount in
                            CompactPresetButton(amount: amount) {
                                quickSave(amount: amount)
                            }
                        }
                    }

                    // 詳細入力ボタン
                    Button {
                        showingFullInput = true
                    } label: {
                        Label("詳細入力", systemImage: "pencil")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.secondary.opacity(0.1))
                            .foregroundStyle(.secondary)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding()
            }
            .navigationTitle("クイック入力")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingFullInput) {
                ExpenseInputView(viewModel: ExpenseInputViewModel())
            }
            .alert("登録完了", isPresented: $showingSuccessAlert) {
                Button("OK") {}
            } message: {
                if let amount = lastSavedAmount {
                    Text("\(amount)円を登録しました")
                }
            }
        }
    }

    private var categorySelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("カテゴリ")
                .font(.caption)
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // 未分類ボタン
                    CategoryChip(
                        name: "未分類",
                        isSelected: selectedCategory == nil
                    ) {
                        selectedCategory = nil
                    }

                    // カテゴリボタン
                    ForEach(categories) { category in
                        CategoryChip(
                            name: category.name,
                            isSelected: selectedCategory?.id == category.id
                        ) {
                            selectedCategory = category
                        }
                    }
                }
            }
        }
    }

    private func quickSave(amount: Int) {
        let expense = Expense(
            amount: amount,
            date: .now,
            memo: "クイック入力",
            category: selectedCategory
        )

        modelContext.insert(expense)

        do {
            try modelContext.save()
            lastSavedAmount = amount
            showingSuccessAlert = true

            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } catch {
            print("Failed to save quick expense: \(error)")
        }
    }
}

// MARK: - Supporting Components

/// カテゴリチップ
struct CategoryChip: View {
    let name: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            Text(name)
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color.secondary.opacity(0.1))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// コンパクトなプリセットボタン
struct CompactPresetButton: View {
    let amount: Int
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            VStack(spacing: 4) {
                Text(formattedAmount)
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(Color.accentColor.opacity(0.1))
            .foregroundStyle(.accentColor)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private var formattedAmount: String {
        if amount >= 1000 {
            return "¥\(amount / 1000)k"
        } else {
            return "¥\(amount)"
        }
    }
}

#Preview("基本版") {
    QuickInputView()
        .modelContainer(for: [Expense.self, Category.self], inMemory: true)
}

#Preview("拡張版") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Expense.self, Category.self,
        configurations: config
    )

    let categories = [
        Category(name: "食費", displayOrder: 0),
        Category(name: "交通費", displayOrder: 1),
        Category(name: "娯楽", displayOrder: 2)
    ]

    for category in categories {
        container.mainContext.insert(category)
    }

    return AdvancedQuickInputView()
        .modelContainer(container)
}
