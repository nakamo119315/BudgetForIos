import XCTest
import SwiftData
@testable import Kakeibo

final class ExportServiceTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([Expense.self, Category.self, Template.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = modelContainer.mainContext
    }

    override func tearDownWithError() throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - CSV エクスポートテスト

    func testExportEmptyExpensesToCSV() {
        let csv = ExportService.exportToCSV(expenses: [])

        XCTAssertEqual(csv, "日付,金額,カテゴリ,メモ\n")
    }

    func testExportSingleExpenseToCSV() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let date = dateFormatter.date(from: "2024-06-15")!

        let expense = Expense(amount: 1500, date: date, memo: "テスト")
        let csv = ExportService.exportToCSV(expenses: [expense])

        XCTAssertTrue(csv.contains("日付,金額,カテゴリ,メモ"))
        XCTAssertTrue(csv.contains("2024-06-15"))
        XCTAssertTrue(csv.contains("1500"))
        XCTAssertTrue(csv.contains("未分類"))
        XCTAssertTrue(csv.contains("テスト"))
    }

    func testExportExpenseWithCategoryToCSV() {
        let category = Category(name: "食費", displayOrder: 0)
        let expense = Expense(amount: 800, memo: "ランチ", category: category)

        let csv = ExportService.exportToCSV(expenses: [expense])

        XCTAssertTrue(csv.contains("食費"))
    }

    func testExportCSVEscapesCommas() {
        let expense = Expense(amount: 1000, memo: "A, B, C")
        let csv = ExportService.exportToCSV(expenses: [expense])

        XCTAssertTrue(csv.contains("\"A, B, C\""))
    }

    func testExportCSVEscapesNewlines() {
        let expense = Expense(amount: 1000, memo: "行1\n行2")
        let csv = ExportService.exportToCSV(expenses: [expense])

        XCTAssertTrue(csv.contains("\"行1\n行2\""))
    }

    func testExportCSVEscapesQuotes() {
        let expense = Expense(amount: 1000, memo: "\"引用\"テスト")
        let csv = ExportService.exportToCSV(expenses: [expense])

        XCTAssertTrue(csv.contains("\"\"\"引用\"\"テスト\""))
    }

    func testExportMultipleExpensesToCSV() {
        let expenses = [
            Expense(amount: 1000, memo: "メモ1"),
            Expense(amount: 2000, memo: "メモ2"),
            Expense(amount: 3000, memo: "メモ3")
        ]

        let csv = ExportService.exportToCSV(expenses: expenses)
        let lines = csv.components(separatedBy: "\n").filter { !$0.isEmpty }

        XCTAssertEqual(lines.count, 4)  // ヘッダー + 3行
    }

    // MARK: - ファイル操作テスト

    func testSaveCSVToTemporaryFile() {
        let csvContent = "日付,金額\n2024-06-15,1000"
        let url = ExportService.saveCSVToTemporaryFile(csvString: csvContent, fileName: "test.csv")

        XCTAssertNotNil(url)
        XCTAssertTrue(FileManager.default.fileExists(atPath: url!.path))

        // クリーンアップ
        if let url = url {
            try? FileManager.default.removeItem(at: url)
        }
    }

    func testSavedCSVContentIsCorrect() throws {
        let csvContent = "test,data\n1,2"
        let url = ExportService.saveCSVToTemporaryFile(csvString: csvContent, fileName: "content_test.csv")

        XCTAssertNotNil(url)

        let savedContent = try String(contentsOf: url!, encoding: .utf8)
        XCTAssertEqual(savedContent, csvContent)

        // クリーンアップ
        try? FileManager.default.removeItem(at: url!)
    }

    // MARK: - PDF エクスポートテスト（基本的なテスト）

    func testExportToPDFReturnsData() {
        let expenses = [Expense(amount: 1000, memo: "テスト")]
        let pdfData = ExportService.exportToPDF(expenses: expenses, year: 2024, month: 6)

        XCTAssertNotNil(pdfData)
        XCTAssertGreaterThan(pdfData?.count ?? 0, 0)
    }

    func testExportEmptyExpensesToPDF() {
        let pdfData = ExportService.exportToPDF(expenses: [], year: 2024, month: 6)

        XCTAssertNotNil(pdfData)
    }

    func testSavePDFToTemporaryFile() {
        let expenses = [Expense(amount: 1000, memo: "テスト")]
        guard let pdfData = ExportService.exportToPDF(expenses: expenses, year: 2024, month: 6) else {
            XCTFail("PDF data should not be nil")
            return
        }

        let url = ExportService.savePDFToTemporaryFile(pdfData: pdfData, fileName: "test.pdf")

        XCTAssertNotNil(url)
        XCTAssertTrue(FileManager.default.fileExists(atPath: url!.path))

        // クリーンアップ
        if let url = url {
            try? FileManager.default.removeItem(at: url)
        }
    }
}
