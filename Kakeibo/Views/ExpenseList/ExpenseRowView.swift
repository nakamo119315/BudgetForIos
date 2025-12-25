import SwiftUI

/// 支出一覧の1行を表示するビュー
struct ExpenseRowView: View {
    let expense: Expense

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                // カテゴリ名
                Text(expense.categoryName)
                    .font(.headline)

                // メモ（存在する場合のみ）
                if !expense.memo.isEmpty {
                    Text(expense.memo)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                // 日付
                Text(formattedDate)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            // 金額
            Text(expense.formattedAmount)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 4)
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d (E)"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: expense.date)
    }
}

#Preview {
    let category = Category(name: "食費", displayOrder: 0, isSystem: true)
    let expense = Expense(amount: 1500, memo: "コンビニでお昼ご飯", category: category)

    List {
        ExpenseRowView(expense: expense)
    }
}
