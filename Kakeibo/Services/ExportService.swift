import Foundation
import PDFKit
import SwiftData

/// CSVおよびPDFのエクスポート機能を提供するサービス
final class ExportService {

    // MARK: - CSV Export

    /// 支出データをCSV形式でエクスポート
    /// - Parameter expenses: エクスポートする支出データの配列
    /// - Returns: CSV文字列
    static func exportToCSV(expenses: [Expense]) -> String {
        var csv = "日付,金額,カテゴリ,メモ\n"

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        for expense in expenses {
            let date = dateFormatter.string(from: expense.date)
            let amount = "\(expense.amount)"
            let category = expense.categoryName
            let memo = escapedCSVField(expense.memo)

            csv += "\(date),\(amount),\(category),\(memo)\n"
        }

        return csv
    }

    /// CSVフィールドのエスケープ処理（カンマや改行を含む場合にダブルクォートで囲む）
    private static func escapedCSVField(_ field: String) -> String {
        if field.contains(",") || field.contains("\n") || field.contains("\"") {
            let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return field
    }

    // MARK: - PDF Export

    /// 月次レポートをPDF形式でエクスポート
    /// - Parameters:
    ///   - expenses: エクスポートする支出データ
    ///   - year: 年
    ///   - month: 月
    /// - Returns: PDFデータ
    static func exportToPDF(expenses: [Expense], year: Int, month: Int) -> Data? {
        let pdfMetaData = [
            kCGPDFContextCreator: "Kakeibo",
            kCGPDFContextTitle: "\(year)年\(month)月 支出レポート"
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        // A4サイズ
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { context in
            context.beginPage()

            // タイトル
            let title = "\(year)年\(month)月 支出レポート"
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24)
            ]
            title.draw(at: CGPoint(x: 50, y: 50), withAttributes: titleAttributes)

            // 合計金額
            let totalAmount = expenses.reduce(0) { $0 + $1.amount }
            let totalText = "合計: ¥\(formatNumber(totalAmount))"
            let totalAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 18)
            ]
            totalText.draw(at: CGPoint(x: 50, y: 90), withAttributes: totalAttributes)

            // カテゴリ別集計
            var categoryTotals: [String: Int] = [:]
            for expense in expenses {
                let categoryName = expense.categoryName
                categoryTotals[categoryName, default: 0] += expense.amount
            }

            let categoryTitle = "カテゴリ別集計"
            let sectionAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 16)
            ]
            categoryTitle.draw(at: CGPoint(x: 50, y: 140), withAttributes: sectionAttributes)

            var yPosition: CGFloat = 170
            let itemAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14)
            ]

            for (category, amount) in categoryTotals.sorted(by: { $0.value > $1.value }) {
                let percentage = totalAmount > 0 ? Double(amount) / Double(totalAmount) * 100 : 0
                let text = "\(category): ¥\(formatNumber(amount)) (\(String(format: "%.1f", percentage))%)"
                text.draw(at: CGPoint(x: 70, y: yPosition), withAttributes: itemAttributes)
                yPosition += 25
            }

            // 支出一覧
            yPosition += 20
            let expenseListTitle = "支出一覧"
            expenseListTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: sectionAttributes)
            yPosition += 30

            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MM/dd"

            for expense in expenses.sorted(by: { $0.date > $1.date }) {
                if yPosition > 780 { // ページの下部に達したら新しいページ
                    context.beginPage()
                    yPosition = 50
                }

                let date = dateFormatter.string(from: expense.date)
                let amount = "¥\(formatNumber(expense.amount))"
                let category = expense.categoryName
                let memo = expense.memo.isEmpty ? "-" : expense.memo

                let text = "\(date)  \(category)  \(amount)  \(memo)"
                text.draw(at: CGPoint(x: 70, y: yPosition), withAttributes: itemAttributes)
                yPosition += 20
            }
        }

        return data
    }

    /// 数値をカンマ区切りでフォーマット
    private static func formatNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }

    // MARK: - File Operations

    /// CSVデータを一時ファイルに保存
    static func saveCSVToTemporaryFile(csvString: String, fileName: String) -> URL? {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)

        do {
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("CSV保存エラー: \(error)")
            return nil
        }
    }

    /// PDFデータを一時ファイルに保存
    static func savePDFToTemporaryFile(pdfData: Data, fileName: String) -> URL? {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)

        do {
            try pdfData.write(to: fileURL)
            return fileURL
        } catch {
            print("PDF保存エラー: \(error)")
            return nil
        }
    }
}
