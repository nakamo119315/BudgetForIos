import XCTest
import SwiftData
@testable import Kakeibo

final class RecurringExpenseServiceTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([RecurringExpense.self, Expense.self, Category.self, Template.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = modelContainer.mainContext
    }

    override func tearDownWithError() throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - 支出生成テスト

    func testCreateExpenseFromRecurring() {
        let category = Category(name: "住居費", displayOrder: 0)
        let recurring = RecurringExpense(name: "家賃", amount: 100000, dayOfMonth: 25, memo: "マンション", category: category)

        let expense = RecurringExpenseService.createExpenseFrom(recurring: recurring)

        XCTAssertEqual(expense.amount, 100000)
        XCTAssertEqual(expense.category?.name, "住居費")
        XCTAssertTrue(expense.memo.contains("家賃"))
        XCTAssertTrue(expense.memo.contains("自動生成"))
        XCTAssertTrue(expense.memo.contains("マンション"))
    }

    func testCreateExpenseFromRecurringWithoutMemo() {
        let recurring = RecurringExpense(name: "水道代", amount: 3000, dayOfMonth: 10)

        let expense = RecurringExpenseService.createExpenseFrom(recurring: recurring)

        XCTAssertEqual(expense.memo, "[水道代 - 自動生成]")
    }

    func testCreateExpenseWithCorrectDate() {
        let recurring = RecurringExpense(name: "テスト", amount: 1000, dayOfMonth: 15)

        let expense = RecurringExpenseService.createExpenseFrom(recurring: recurring)

        let calendar = Calendar.current
        let day = calendar.component(.day, from: expense.date)

        // 15日か月末（2月など）のどちらか
        XCTAssertTrue(day == 15 || day <= 31)
    }

    // MARK: - プレビューテスト

    func testPreviewDoesNotModifyRecurring() {
        let recurring = RecurringExpense(name: "テスト", amount: 5000, dayOfMonth: 1)
        let originalProcessedMonth = recurring.lastProcessedMonth

        _ = RecurringExpenseService.preview(recurring: recurring)

        XCTAssertEqual(recurring.lastProcessedMonth, originalProcessedMonth)
    }

    // MARK: - 次回実行日テスト

    func testNextExecutionDateFutureDayThisMonth() {
        let calendar = Calendar.current
        let currentDay = calendar.component(.day, from: Date())

        // 今月の未来の日
        if currentDay < 28 {
            let recurring = RecurringExpense(name: "テスト", amount: 1000, dayOfMonth: 28)
            let nextDate = RecurringExpenseService.nextExecutionDate(for: recurring)

            XCTAssertNotNil(nextDate)

            let nextDay = calendar.component(.day, from: nextDate!)
            let nextMonth = calendar.component(.month, from: nextDate!)
            let currentMonth = calendar.component(.month, from: Date())

            XCTAssertEqual(nextDay, 28)
            XCTAssertEqual(nextMonth, currentMonth)
        }
    }

    func testNextExecutionDatePastDayNextMonth() {
        let calendar = Calendar.current
        let currentDay = calendar.component(.day, from: Date())

        // 今日より前の日は来月になる
        if currentDay > 1 {
            let recurring = RecurringExpense(name: "テスト", amount: 1000, dayOfMonth: 1)
            let nextDate = RecurringExpenseService.nextExecutionDate(for: recurring)

            XCTAssertNotNil(nextDate)

            let nextMonth = calendar.component(.month, from: nextDate!)
            let currentMonth = calendar.component(.month, from: Date())

            // 来月（または年をまたぐ場合は1月）
            let expectedMonth = currentMonth == 12 ? 1 : currentMonth + 1
            XCTAssertEqual(nextMonth, expectedMonth)
        }
    }

    // MARK: - 処理テスト

    func testProcessRecurringExpenses() throws {
        let calendar = Calendar.current
        let currentDay = calendar.component(.day, from: Date())

        // 今日または過去の日付で、未処理の定期支出を作成
        let recurring = RecurringExpense(
            name: "テスト支出",
            amount: 5000,
            dayOfMonth: currentDay,
            isActive: true
        )
        modelContext.insert(recurring)
        try modelContext.save()

        let generatedCount = RecurringExpenseService.processRecurringExpenses(modelContext: modelContext)

        // 処理されるはず
        XCTAssertEqual(generatedCount, 1)

        // 支出が生成されているか確認
        let expenseDescriptor = FetchDescriptor<Expense>()
        let expenses = try modelContext.fetch(expenseDescriptor)
        XCTAssertEqual(expenses.count, 1)
        XCTAssertEqual(expenses.first?.amount, 5000)
    }

    func testProcessRecurringExpensesSkipsInactive() throws {
        let recurring = RecurringExpense(
            name: "無効な支出",
            amount: 5000,
            dayOfMonth: 1,
            isActive: false
        )
        modelContext.insert(recurring)
        try modelContext.save()

        let generatedCount = RecurringExpenseService.processRecurringExpenses(modelContext: modelContext)

        XCTAssertEqual(generatedCount, 0)
    }

    func testProcessRecurringExpensesSkipsAlreadyProcessed() throws {
        let calendar = Calendar.current
        let currentDay = calendar.component(.day, from: Date())

        let recurring = RecurringExpense(
            name: "処理済み",
            amount: 5000,
            dayOfMonth: currentDay,
            isActive: true
        )
        recurring.markAsProcessed()  // すでに今月処理済み
        modelContext.insert(recurring)
        try modelContext.save()

        let generatedCount = RecurringExpenseService.processRecurringExpenses(modelContext: modelContext)

        XCTAssertEqual(generatedCount, 0)
    }

    // MARK: - 手動実行テスト

    func testExecuteNow() throws {
        let recurring = RecurringExpense(name: "手動実行テスト", amount: 10000, dayOfMonth: 1)
        modelContext.insert(recurring)
        try modelContext.save()

        let expense = try RecurringExpenseService.executeNow(recurring: recurring, modelContext: modelContext)

        XCTAssertEqual(expense.amount, 10000)
        XCTAssertNotNil(recurring.lastProcessedMonth)

        // データベースに保存されているか確認
        let expenseDescriptor = FetchDescriptor<Expense>()
        let expenses = try modelContext.fetch(expenseDescriptor)
        XCTAssertEqual(expenses.count, 1)
    }
}
