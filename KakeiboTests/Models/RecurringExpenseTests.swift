import XCTest
import SwiftData
@testable import Kakeibo

final class RecurringExpenseTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([RecurringExpense.self, Category.self, Expense.self, Template.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = modelContainer.mainContext
    }

    override func tearDownWithError() throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - 初期化テスト

    func testRecurringExpenseInitialization() {
        let recurring = RecurringExpense(name: "家賃", amount: 100000, dayOfMonth: 25)

        XCTAssertEqual(recurring.name, "家賃")
        XCTAssertEqual(recurring.amount, 100000)
        XCTAssertEqual(recurring.dayOfMonth, 25)
        XCTAssertTrue(recurring.isActive)
        XCTAssertNil(recurring.lastProcessedMonth)
        XCTAssertNotNil(recurring.id)
    }

    func testRecurringExpenseWithCategory() {
        let category = Category(name: "住居費", displayOrder: 0)
        let recurring = RecurringExpense(name: "家賃", amount: 100000, dayOfMonth: 25, category: category)

        XCTAssertEqual(recurring.category?.name, "住居費")
    }

    // MARK: - バリデーションテスト

    func testValidName() {
        XCTAssertTrue(RecurringExpense.isValidName("家賃"))
        XCTAssertTrue(RecurringExpense.isValidName("A"))
    }

    func testInvalidName() {
        XCTAssertFalse(RecurringExpense.isValidName(""))
        XCTAssertFalse(RecurringExpense.isValidName("   "))
    }

    func testValidAmount() {
        XCTAssertTrue(RecurringExpense.isValidAmount(1))
        XCTAssertTrue(RecurringExpense.isValidAmount(1000000))
    }

    func testInvalidAmount() {
        XCTAssertFalse(RecurringExpense.isValidAmount(0))
        XCTAssertFalse(RecurringExpense.isValidAmount(-1))
    }

    func testValidDayOfMonth() {
        XCTAssertTrue(RecurringExpense.isValidDayOfMonth(1))
        XCTAssertTrue(RecurringExpense.isValidDayOfMonth(15))
        XCTAssertTrue(RecurringExpense.isValidDayOfMonth(31))
    }

    func testInvalidDayOfMonth() {
        XCTAssertFalse(RecurringExpense.isValidDayOfMonth(0))
        XCTAssertFalse(RecurringExpense.isValidDayOfMonth(-1))
        XCTAssertFalse(RecurringExpense.isValidDayOfMonth(32))
    }

    // MARK: - 表示ヘルパーテスト

    func testCategoryName() {
        let category = Category(name: "光熱費", displayOrder: 0)
        let withCategory = RecurringExpense(name: "電気代", amount: 8000, dayOfMonth: 10, category: category)
        let withoutCategory = RecurringExpense(name: "水道代", amount: 3000, dayOfMonth: 10)

        XCTAssertEqual(withCategory.categoryName, "光熱費")
        XCTAssertEqual(withoutCategory.categoryName, "未分類")
    }

    func testFormattedSchedule() {
        let recurring = RecurringExpense(name: "テスト", amount: 1000, dayOfMonth: 25)

        XCTAssertEqual(recurring.formattedSchedule, "毎月25日")
    }

    func testFormattedAmount() {
        let recurring = RecurringExpense(name: "テスト", amount: 12345, dayOfMonth: 1)

        XCTAssertTrue(recurring.formattedAmount.contains("12,345") || recurring.formattedAmount.contains("12345"))
    }

    // MARK: - 処理判定テスト

    func testNeedsProcessingForCurrentMonth_NeverProcessed() {
        let recurring = RecurringExpense(name: "テスト", amount: 1000, dayOfMonth: 1)

        XCTAssertTrue(recurring.needsProcessingForCurrentMonth())
    }

    func testNeedsProcessingForCurrentMonth_AlreadyProcessedThisMonth() {
        let recurring = RecurringExpense(name: "テスト", amount: 1000, dayOfMonth: 1)
        recurring.markAsProcessed()

        XCTAssertFalse(recurring.needsProcessingForCurrentMonth())
    }

    func testNeedsProcessingForCurrentMonth_InactiveRecurring() {
        let recurring = RecurringExpense(name: "テスト", amount: 1000, dayOfMonth: 1, isActive: false)

        XCTAssertFalse(recurring.needsProcessingForCurrentMonth())
    }

    func testIsTimeToProcess() {
        let calendar = Calendar.current
        let currentDay = calendar.component(.day, from: Date())

        // 今日より前の日
        let pastRecurring = RecurringExpense(name: "過去", amount: 1000, dayOfMonth: max(1, currentDay - 1))
        // 今日の日
        let todayRecurring = RecurringExpense(name: "今日", amount: 1000, dayOfMonth: currentDay)
        // 今日より後の日
        let futureRecurring = RecurringExpense(name: "未来", amount: 1000, dayOfMonth: min(31, currentDay + 1))

        XCTAssertTrue(pastRecurring.isTimeToProcess())
        XCTAssertTrue(todayRecurring.isTimeToProcess())

        // 未来の日は処理時間になっていない（ただし月末の場合は例外）
        if currentDay < 31 {
            XCTAssertFalse(futureRecurring.isTimeToProcess())
        }
    }

    func testMarkAsProcessed() {
        let recurring = RecurringExpense(name: "テスト", amount: 1000, dayOfMonth: 1)
        XCTAssertNil(recurring.lastProcessedMonth)

        recurring.markAsProcessed()

        XCTAssertNotNil(recurring.lastProcessedMonth)
    }

    // MARK: - 永続化テスト

    func testRecurringExpensePersistence() throws {
        let recurring = RecurringExpense(name: "サブスク", amount: 980, dayOfMonth: 15, memo: "音楽配信")
        modelContext.insert(recurring)
        try modelContext.save()

        let descriptor = FetchDescriptor<RecurringExpense>()
        let expenses = try modelContext.fetch(descriptor)

        XCTAssertEqual(expenses.count, 1)
        XCTAssertEqual(expenses.first?.name, "サブスク")
        XCTAssertEqual(expenses.first?.amount, 980)
        XCTAssertEqual(expenses.first?.memo, "音楽配信")
    }

    func testRecurringExpenseWithCategoryNullifyOnDelete() throws {
        let category = Category(name: "サブスク", displayOrder: 0)
        modelContext.insert(category)

        let recurring = RecurringExpense(name: "Netflix", amount: 1980, dayOfMonth: 1, category: category)
        modelContext.insert(recurring)
        try modelContext.save()

        modelContext.delete(category)
        try modelContext.save()

        let descriptor = FetchDescriptor<RecurringExpense>()
        let expenses = try modelContext.fetch(descriptor)

        XCTAssertEqual(expenses.count, 1)
        XCTAssertNil(expenses.first?.category)
    }
}
