import SwiftUI

/// 予算進捗を表示するプログレスバーコンポーネント
struct BudgetProgressView: View {
    let spent: Int
    let budget: Int
    let categoryName: String?

    private var progressRate: Double {
        guard budget > 0 else { return 0.0 }
        return min(Double(spent) / Double(budget), 1.0)
    }

    private var alertLevel: BudgetAlertLevel {
        let rate = Double(spent) / Double(budget)
        if rate >= 1.0 {
            return .exceeded
        } else if rate >= 0.8 {
            return .warning
        } else {
            return .normal
        }
    }

    private var remaining: Int {
        budget - spent
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // カテゴリ名とアラートアイコン
            HStack {
                if let categoryName = categoryName {
                    Text(categoryName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }

                Spacer()

                if alertLevel != .normal {
                    Image(systemName: alertLevel.icon)
                        .foregroundStyle(alertLevel.color)
                        .font(.caption)
                }
            }

            // 進捗バー
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // 背景
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)

                    // 進捗
                    RoundedRectangle(cornerRadius: 4)
                        .fill(alertLevel.color.gradient)
                        .frame(width: geometry.size.width * progressRate, height: 8)
                }
            }
            .frame(height: 8)

            // 金額表示
            HStack {
                // 支出/予算
                Text("\(formatAmount(spent)) / \(formatAmount(budget))")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                // 残り予算
                if remaining >= 0 {
                    Text("残り\(formatAmount(remaining))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(formatAmount(abs(remaining)))超過")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
    }

    // MARK: - Private Methods

    private func formatAmount(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        BudgetProgressView(spent: 30000, budget: 100000, categoryName: "食費")
        BudgetProgressView(spent: 85000, budget: 100000, categoryName: "交通費")
        BudgetProgressView(spent: 120000, budget: 100000, categoryName: "娯楽")
    }
    .padding()
}
