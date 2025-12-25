import Foundation
import SwiftData

/// ユーザーの貯蓄目標を表すエンティティ
@Model
final class SavingsGoal {
    var id: UUID
    var name: String
    var targetAmount: Int
    var currentAmount: Int
    var deadline: Date?
    var createdAt: Date
    var updatedAt: Date

    init(name: String, targetAmount: Int, currentAmount: Int = 0, deadline: Date? = nil) {
        self.id = UUID()
        self.name = name
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.deadline = deadline
        self.createdAt = .now
        self.updatedAt = .now
    }

    /// 貯蓄目標を更新する際に updatedAt を自動更新
    func update(name: String? = nil, targetAmount: Int? = nil, currentAmount: Int? = nil, deadline: Date? = nil) {
        if let name = name {
            self.name = name
        }
        if let targetAmount = targetAmount {
            self.targetAmount = targetAmount
        }
        if let currentAmount = currentAmount {
            self.currentAmount = currentAmount
        }
        if deadline != nil {
            self.deadline = deadline
        }
        self.updatedAt = .now
    }

    /// 貯蓄額を追加
    func addAmount(_ amount: Int) {
        self.currentAmount += amount
        self.updatedAt = .now
    }

    /// 貯蓄額を減算
    func subtractAmount(_ amount: Int) {
        self.currentAmount = max(0, self.currentAmount - amount)
        self.updatedAt = .now
    }
}

// MARK: - Progress Calculation

extension SavingsGoal {
    /// 達成率を計算（0.0〜1.0）
    var progress: Double {
        guard targetAmount > 0 else { return 0.0 }
        return min(Double(currentAmount) / Double(targetAmount), 1.0)
    }

    /// 達成率をパーセントで計算（0〜100）
    var progressPercentage: Int {
        return Int(progress * 100)
    }

    /// 残り金額を計算
    var remainingAmount: Int {
        return max(0, targetAmount - currentAmount)
    }

    /// 目標達成済みかどうか
    var isCompleted: Bool {
        return currentAmount >= targetAmount
    }

    /// 期限切れかどうか
    var isOverdue: Bool {
        guard let deadline = deadline else { return false }
        return !isCompleted && deadline < Date()
    }

    /// 期限までの残り日数
    var daysUntilDeadline: Int? {
        guard let deadline = deadline else { return nil }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: deadline)
        return components.day
    }
}

// MARK: - Validation

extension SavingsGoal {
    /// 目標金額が有効かどうかを検証（1円以上）
    static func isValidTargetAmount(_ amount: Int) -> Bool {
        return amount >= 1
    }

    /// 現在の金額が有効かどうかを検証（0円以上）
    static func isValidCurrentAmount(_ amount: Int) -> Bool {
        return amount >= 0
    }

    /// 名前が有効かどうかを検証（空でない）
    static func isValidName(_ name: String) -> Bool {
        return !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
}

// MARK: - Display Helpers

extension SavingsGoal {
    /// 目標金額をフォーマットして表示
    var formattedTargetAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: targetAmount)) ?? "¥\(targetAmount)"
    }

    /// 現在の金額をフォーマットして表示
    var formattedCurrentAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: currentAmount)) ?? "¥\(currentAmount)"
    }

    /// 残り金額をフォーマットして表示
    var formattedRemainingAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: remainingAmount)) ?? "¥\(remainingAmount)"
    }

    /// 期限をフォーマットして表示
    var formattedDeadline: String? {
        guard let deadline = deadline else { return nil }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: deadline)
    }
}
