import Foundation
import SwiftData

/// ユーザーの収入記録を表すエンティティ
@Model
final class Income {
    var id: UUID
    var amount: Int
    var date: Date
    var memo: String
    var incomeType: String  // "salary", "sidejob", "investment", "other"
    var createdAt: Date
    var updatedAt: Date

    init(amount: Int, date: Date = .now, memo: String = "", incomeType: String = "other") {
        self.id = UUID()
        self.amount = amount
        self.date = date
        self.memo = memo
        self.incomeType = incomeType
        self.createdAt = .now
        self.updatedAt = .now
    }

    /// 収入を更新する際に updatedAt を自動更新
    func update(amount: Int? = nil, date: Date? = nil, memo: String? = nil, incomeType: String? = nil) {
        if let amount = amount {
            self.amount = amount
        }
        if let date = date {
            self.date = date
        }
        if let memo = memo {
            self.memo = memo
        }
        if let incomeType = incomeType {
            self.incomeType = incomeType
        }
        self.updatedAt = .now
    }
}

// MARK: - Income Type

extension Income {
    /// 収入タイプの定義
    enum IncomeTypeEnum: String, CaseIterable {
        case salary = "salary"
        case sidejob = "sidejob"
        case investment = "investment"
        case other = "other"

        /// 表示用のラベル
        var displayName: String {
            switch self {
            case .salary:
                return "給与"
            case .sidejob:
                return "副業"
            case .investment:
                return "投資"
            case .other:
                return "その他"
            }
        }

        /// アイコン名
        var iconName: String {
            switch self {
            case .salary:
                return "briefcase.fill"
            case .sidejob:
                return "person.fill"
            case .investment:
                return "chart.line.uptrend.xyaxis"
            case .other:
                return "dollarsign.circle.fill"
            }
        }
    }

    /// 収入タイプの表示名を取得
    var incomeTypeDisplayName: String {
        IncomeTypeEnum(rawValue: incomeType)?.displayName ?? "その他"
    }

    /// 収入タイプのアイコン名を取得
    var incomeTypeIcon: String {
        IncomeTypeEnum(rawValue: incomeType)?.iconName ?? "dollarsign.circle.fill"
    }
}

// MARK: - Validation

extension Income {
    /// 金額が有効かどうかを検証（1円以上）
    static func isValidAmount(_ amount: Int) -> Bool {
        return amount >= 1
    }
}

// MARK: - Display Helpers

extension Income {
    /// 金額をフォーマットして表示
    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(amount)"
    }
}
