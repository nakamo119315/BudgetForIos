import Foundation
import SwiftData

/// CSVインポート機能を提供するサービス
final class ImportService {

    /// インポート結果を表す構造体
    struct ImportResult {
        let successCount: Int
        let failureCount: Int
        let errors: [String]
    }

    /// CSVファイルから支出データをインポート
    /// - Parameters:
    ///   - url: CSVファイルのURL
    ///   - modelContext: SwiftDataのモデルコンテキスト
    /// - Returns: インポート結果
    static func importFromCSV(url: URL, modelContext: ModelContext) -> ImportResult {
        var successCount = 0
        var failureCount = 0
        var errors: [String] = []

        do {
            let csvString = try String(contentsOf: url, encoding: .utf8)
            let lines = csvString.components(separatedBy: .newlines)

            // ヘッダー行をスキップ
            let dataLines = lines.dropFirst().filter { !$0.isEmpty }

            // カテゴリマップを作成（名前からカテゴリを検索）
            let categoryMap = createCategoryMap(modelContext: modelContext)

            for (index, line) in dataLines.enumerated() {
                let lineNumber = index + 2 // ヘッダー分+1を加算

                do {
                    let fields = parseCSVLine(line)

                    guard fields.count >= 3 else {
                        errors.append("行\(lineNumber): フィールド数が不足しています")
                        failureCount += 1
                        continue
                    }

                    // データのパース
                    let dateString = fields[0]
                    let amountString = fields[1]
                    let categoryName = fields[2]
                    let memo = fields.count > 3 ? fields[3] : ""

                    // 日付のパース
                    guard let date = parseDate(dateString) else {
                        errors.append("行\(lineNumber): 日付フォーマットが不正です (\(dateString))")
                        failureCount += 1
                        continue
                    }

                    // 金額のパース
                    guard let amount = Int(amountString), amount > 0 else {
                        errors.append("行\(lineNumber): 金額が不正です (\(amountString))")
                        failureCount += 1
                        continue
                    }

                    // カテゴリの検索
                    let category = categoryMap[categoryName]

                    // 支出データの作成
                    let expense = Expense(
                        amount: amount,
                        date: date,
                        memo: memo,
                        category: category
                    )

                    modelContext.insert(expense)
                    successCount += 1

                } catch {
                    errors.append("行\(lineNumber): \(error.localizedDescription)")
                    failureCount += 1
                }
            }

            // 保存を試行
            if successCount > 0 {
                try modelContext.save()
            }

        } catch {
            errors.append("ファイル読み込みエラー: \(error.localizedDescription)")
            failureCount = 1
        }

        return ImportResult(
            successCount: successCount,
            failureCount: failureCount,
            errors: errors
        )
    }

    // MARK: - Private Helpers

    /// CSV行をパースしてフィールドの配列を返す
    private static func parseCSVLine(_ line: String) -> [String] {
        var fields: [String] = []
        var currentField = ""
        var insideQuotes = false

        for char in line {
            if char == "\"" {
                insideQuotes.toggle()
            } else if char == "," && !insideQuotes {
                fields.append(currentField.trimmingCharacters(in: .whitespaces))
                currentField = ""
            } else {
                currentField.append(char)
            }
        }

        fields.append(currentField.trimmingCharacters(in: .whitespaces))
        return fields
    }

    /// 日付文字列をDateオブジェクトにパース
    private static func parseDate(_ dateString: String) -> Date? {
        let formatters = [
            "yyyy-MM-dd",
            "yyyy/MM/dd",
            "yyyy年MM月dd日"
        ]

        for format in formatters {
            let formatter = DateFormatter()
            formatter.dateFormat = format
            formatter.locale = Locale(identifier: "ja_JP")

            if let date = formatter.date(from: dateString) {
                return date
            }
        }

        return nil
    }

    /// カテゴリ名からカテゴリオブジェクトへのマップを作成
    private static func createCategoryMap(modelContext: ModelContext) -> [String: Category] {
        let descriptor = FetchDescriptor<Category>()

        do {
            let categories = try modelContext.fetch(descriptor)
            var map: [String: Category] = [:]

            for category in categories {
                map[category.name] = category
            }

            return map
        } catch {
            print("カテゴリ取得エラー: \(error)")
            return [:]
        }
    }

    // MARK: - Validation

    /// CSVファイルの形式を検証
    static func validateCSVFormat(url: URL) -> (isValid: Bool, message: String) {
        do {
            let csvString = try String(contentsOf: url, encoding: .utf8)
            let lines = csvString.components(separatedBy: .newlines).filter { !$0.isEmpty }

            guard lines.count > 1 else {
                return (false, "CSVファイルにデータが含まれていません")
            }

            let header = lines[0]
            if !header.contains("日付") || !header.contains("金額") {
                return (false, "CSVのヘッダーが正しくありません（日付,金額,カテゴリ,メモ の形式が必要です）")
            }

            return (true, "CSVファイルは正しい形式です")

        } catch {
            return (false, "ファイルの読み込みに失敗しました: \(error.localizedDescription)")
        }
    }
}
