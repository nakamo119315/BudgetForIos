import Foundation
import SwiftData

/// データ管理機能全体のビジネスロジックを管理するViewModel
@Observable
final class DataManagementViewModel {

    // MARK: - Properties

    /// モデルコンテキスト
    var modelContext: ModelContext

    /// 検索・フィルタービューモデル
    var searchFilterViewModel = SearchFilterViewModel()

    /// エクスポート処理中フラグ
    var isExporting = false

    /// インポート処理中フラグ
    var isImporting = false

    /// エクスポートされたファイルのURL
    var exportedFileURL: URL?

    /// エクスポートタイプ
    enum ExportType {
        case csv
        case pdf
    }

    /// 最後のエクスポートタイプ
    var lastExportType: ExportType = .csv

    /// アラート表示用のメッセージ
    var alertMessage: String?

    /// アラート表示フラグ
    var showAlert = false

    // MARK: - Initialization

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Fetch Data

    /// 全支出データを取得
    func fetchAllExpenses() -> [Expense] {
        let descriptor = FetchDescriptor<Expense>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("支出データ取得エラー: \(error)")
            return []
        }
    }

    /// フィルター適用済みの支出データを取得
    func fetchFilteredExpenses() -> [Expense] {
        let allExpenses = fetchAllExpenses()
        return searchFilterViewModel.filterExpenses(allExpenses)
    }

    // MARK: - Export Operations

    /// CSVエクスポートを実行
    func exportToCSV() {
        isExporting = true
        lastExportType = .csv

        let expenses = fetchFilteredExpenses()

        guard !expenses.isEmpty else {
            showAlertMessage("エクスポートするデータがありません")
            isExporting = false
            return
        }

        let csvString = ExportService.exportToCSV(expenses: expenses)

        // ファイル名を生成
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd"
        let dateString = dateFormatter.string(from: Date.now)
        let fileName = "kakeibo_export_\(dateString).csv"

        if let url = ExportService.saveCSVToTemporaryFile(csvString: csvString, fileName: fileName) {
            exportedFileURL = url
            isExporting = false
        } else {
            showAlertMessage("CSVファイルの作成に失敗しました")
            isExporting = false
        }
    }

    /// PDFエクスポートを実行
    func exportToPDF(year: Int, month: Int) {
        isExporting = true
        lastExportType = .pdf

        // 指定された年月でフィルター
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = year
        components.month = month

        guard let startDate = calendar.date(from: components),
              let endDate = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startDate) else {
            showAlertMessage("日付の計算に失敗しました")
            isExporting = false
            return
        }

        // 一時的にフィルター条件を設定
        let originalStartDate = searchFilterViewModel.startDate
        let originalEndDate = searchFilterViewModel.endDate

        searchFilterViewModel.startDate = startDate
        searchFilterViewModel.endDate = endDate

        let expenses = fetchFilteredExpenses()

        // フィルター条件を元に戻す
        searchFilterViewModel.startDate = originalStartDate
        searchFilterViewModel.endDate = originalEndDate

        guard !expenses.isEmpty else {
            showAlertMessage("エクスポートするデータがありません")
            isExporting = false
            return
        }

        if let pdfData = ExportService.exportToPDF(expenses: expenses, year: year, month: month) {
            let fileName = "kakeibo_report_\(year)_\(month).pdf"

            if let url = ExportService.savePDFToTemporaryFile(pdfData: pdfData, fileName: fileName) {
                exportedFileURL = url
                isExporting = false
            } else {
                showAlertMessage("PDFファイルの作成に失敗しました")
                isExporting = false
            }
        } else {
            showAlertMessage("PDFの生成に失敗しました")
            isExporting = false
        }
    }

    // MARK: - Import Operations

    /// CSVインポートを実行
    func importFromCSV(url: URL) {
        isImporting = true

        // まずフォーマットを検証
        let validation = ImportService.validateCSVFormat(url: url)
        guard validation.isValid else {
            showAlertMessage(validation.message)
            isImporting = false
            return
        }

        // インポート実行
        let result = ImportService.importFromCSV(url: url, modelContext: modelContext)

        var message = "インポート完了\n成功: \(result.successCount)件"

        if result.failureCount > 0 {
            message += "\n失敗: \(result.failureCount)件"

            // 最初の3件のエラーを表示
            let errorSample = result.errors.prefix(3).joined(separator: "\n")
            if !errorSample.isEmpty {
                message += "\n\nエラー例:\n\(errorSample)"
            }
        }

        showAlertMessage(message)
        isImporting = false
    }

    // MARK: - Data Cleanup

    /// 古いデータを削除
    func deleteOldExpenses(olderThan date: Date) {
        let descriptor = FetchDescriptor<Expense>(
            predicate: #Predicate { expense in
                expense.date < date
            }
        )

        do {
            let expensesToDelete = try modelContext.fetch(descriptor)
            let count = expensesToDelete.count

            for expense in expensesToDelete {
                modelContext.delete(expense)
            }

            try modelContext.save()
            showAlertMessage("\(count)件のデータを削除しました")

        } catch {
            showAlertMessage("削除に失敗しました: \(error.localizedDescription)")
        }
    }

    /// 全データを削除（確認が必要）
    func deleteAllExpenses() {
        let descriptor = FetchDescriptor<Expense>()

        do {
            let allExpenses = try modelContext.fetch(descriptor)
            let count = allExpenses.count

            for expense in allExpenses {
                modelContext.delete(expense)
            }

            try modelContext.save()
            showAlertMessage("\(count)件のデータを削除しました")

        } catch {
            showAlertMessage("削除に失敗しました: \(error.localizedDescription)")
        }
    }

    // MARK: - iCloud Sync (UI Only)

    /// iCloud同期の状態（実装はUIのみ）
    var iCloudSyncEnabled = false

    /// iCloud同期のトグル
    func toggleiCloudSync() {
        iCloudSyncEnabled.toggle()
        // 実際の同期処理は未実装（UIのみ）
        let status = iCloudSyncEnabled ? "有効" : "無効"
        showAlertMessage("iCloud同期を\(status)にしました（※UI表示のみ）")
    }

    // MARK: - Helper Methods

    /// アラートメッセージを表示
    private func showAlertMessage(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}
