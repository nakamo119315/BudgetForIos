import SwiftUI
import SwiftData

/// 貯蓄目標管理画面
struct SavingsGoalView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavingsGoal.createdAt, order: .reverse) private var goals: [SavingsGoal]
    @State private var showingAddSheet = false
    @State private var showingEditSheet = false
    @State private var goalToEdit: SavingsGoal?
    @State private var showingAmountSheet = false
    @State private var selectedGoal: SavingsGoal?
    @State private var isAddingAmount = true

    var body: some View {
        NavigationStack {
            Group {
                if goals.isEmpty {
                    emptyStateView
                } else {
                    goalListView
                }
            }
            .navigationTitle("貯蓄目標")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                SavingsGoalEditView(viewModel: SavingsGoalViewModel())
            }
            .sheet(isPresented: $showingEditSheet) {
                if let goal = goalToEdit {
                    SavingsGoalEditView(viewModel: SavingsGoalViewModel(goal: goal))
                }
            }
            .sheet(isPresented: $showingAmountSheet) {
                if let goal = selectedGoal {
                    AmountAdjustmentView(
                        goal: goal,
                        isAdding: isAddingAmount
                    )
                }
            }
        }
    }

    // MARK: - Subviews

    /// 目標がない場合の表示
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("貯蓄目標がありません", systemImage: "target")
        } description: {
            Text("右上の + ボタンから貯蓄目標を追加してください")
        } actions: {
            Button("貯蓄目標を追加") {
                showingAddSheet = true
            }
            .buttonStyle(.borderedProminent)
        }
    }

    /// 貯蓄目標リスト
    private var goalListView: some View {
        List {
            ForEach(goals) { goal in
                SavingsGoalRowView(goal: goal)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        goalToEdit = goal
                        showingEditSheet = true
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            delete(goal)
                        } label: {
                            Label("削除", systemImage: "trash")
                        }

                        Button {
                            selectedGoal = goal
                            isAddingAmount = false
                            showingAmountSheet = true
                        } label: {
                            Label("減額", systemImage: "minus.circle")
                        }
                        .tint(.orange)

                        Button {
                            selectedGoal = goal
                            isAddingAmount = true
                            showingAmountSheet = true
                        } label: {
                            Label("追加", systemImage: "plus.circle")
                        }
                        .tint(.green)
                    }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Actions

    /// 目標を削除
    private func delete(_ goal: SavingsGoal) {
        modelContext.delete(goal)
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete goal: \(error)")
        }
    }
}

/// 貯蓄目標行のビュー
struct SavingsGoalRowView: View {
    let goal: SavingsGoal

    var body: some View {
        VStack(spacing: 12) {
            // 目標名と金額
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.name)
                        .font(.headline)

                    if let formattedDeadline = goal.formattedDeadline {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                            Text(formattedDeadline)
                            if goal.isOverdue {
                                Text("(期限切れ)")
                                    .foregroundStyle(.red)
                            } else if let days = goal.daysUntilDeadline, days >= 0 {
                                Text("(残り\(days)日)")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(goal.isOverdue ? .red : .secondary)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(goal.formattedCurrentAmount)
                        .font(.headline)
                        .foregroundStyle(.green)
                    Text("/ \(goal.formattedTargetAmount)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // 進捗バー
            VStack(alignment: .leading, spacing: 4) {
                ProgressView(value: goal.progress)
                    .tint(goal.isCompleted ? .green : .blue)

                HStack {
                    Text("\(goal.progressPercentage)%")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer()

                    if goal.isCompleted {
                        Label("達成", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    } else {
                        Text("残り \(goal.formattedRemainingAmount)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
}

/// 貯蓄目標編集ビュー
struct SavingsGoalEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: SavingsGoalViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("目標名") {
                    TextField("例: 新しいMacBook購入", text: $viewModel.name)
                }

                Section("目標金額") {
                    HStack {
                        Text("¥")
                            .foregroundStyle(.secondary)
                        TextField("金額を入力", text: $viewModel.targetAmountText)
                            .keyboardType(.numberPad)
                    }
                }

                Section("現在の金額") {
                    HStack {
                        Text("¥")
                            .foregroundStyle(.secondary)
                        TextField("金額を入力", text: $viewModel.currentAmountText)
                            .keyboardType(.numberPad)
                    }
                }

                Section {
                    Toggle("期限を設定", isOn: $viewModel.hasDeadline)

                    if viewModel.hasDeadline {
                        DatePicker(
                            "期限",
                            selection: Binding(
                                get: { viewModel.deadline ?? Date() },
                                set: { viewModel.deadline = $0 }
                            ),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.compact)
                    }
                } header: {
                    Text("期限（任意）")
                }
            }
            .navigationTitle(viewModel.isEditMode ? "目標を編集" : "目標を追加")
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

/// 金額調整ビュー
struct AmountAdjustmentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let goal: SavingsGoal
    let isAdding: Bool
    @State private var amountText = ""
    @State private var showingError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(goal.name)
                            .font(.headline)
                        HStack {
                            Text("現在: \(goal.formattedCurrentAmount)")
                            Spacer()
                            Text("目標: \(goal.formattedTargetAmount)")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("貯蓄目標")
                }

                Section {
                    HStack {
                        Text(isAdding ? "+" : "-")
                            .foregroundStyle(isAdding ? .green : .red)
                        Text("¥")
                            .foregroundStyle(.secondary)
                        TextField("金額を入力", text: $amountText)
                            .keyboardType(.numberPad)
                    }
                } header: {
                    Text(isAdding ? "追加する金額" : "減額する金額")
                }
            }
            .navigationTitle(isAdding ? "貯蓄額を追加" : "貯蓄額を減額")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("確定") {
                        adjustAmount()
                    }
                    .disabled(amountText.isEmpty || (Int(amountText) ?? 0) <= 0)
                }
            }
            .alert("エラー", isPresented: $showingError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func adjustAmount() {
        guard let amount = Int(amountText), amount > 0 else {
            errorMessage = "有効な金額を入力してください"
            showingError = true
            return
        }

        if isAdding {
            goal.addAmount(amount)
        } else {
            goal.subtractAmount(amount)
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = "更新に失敗しました: \(error.localizedDescription)"
            showingError = true
        }
    }
}

#Preview {
    SavingsGoalView()
        .modelContainer(for: [SavingsGoal.self], inMemory: true)
}
