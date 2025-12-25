import XCTest
import SwiftData
@testable import Kakeibo

final class ExpenseTests: XCTestCase {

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

    // MARK: - 初期化テスト

    func testExpenseInitialization() {
        let expense = Expense(amount: 1000, memo: "ランチ")

        XCTAssertEqual(expense.amount, 1000)
        XCTAssertEqual(expense.memo, "ランチ")
        XCTAssertNotNil(expense.id)
        XCTAssertNotNil(expense.createdAt)
        XCTAssertNil(expense.category)
    }

    func testExpenseInitializationWithCategory() {
        let category = Category(name: "食費", displayOrder: 0)
        let expense = Expense(amount: 500, category: category)

        XCTAssertEqual(expense.amount, 500)
        XCTAssertEqual(expense.category?.name, "食費")
    }

    // MARK: - バリデーションテスト

    func testValidAmountValidation() {
        XCTAssertTrue(Expense.isValidAmount(1))
        XCTAssertTrue(Expense.isValidAmount(100))
        XCTAssertTrue(Expense.isValidAmount(999999))
    }

    func testInvalidAmountValidation() {
        XCTAssertFalse(Expense.isValidAmount(0))
        XCTAssertFalse(Expense.isValidAmount(-1))
        XCTAssertFalse(Expense.isValidAmount(-100))
    }

    // MARK: - 更新テスト

    func testExpenseUpdate() {
        let expense = Expense(amount: 1000)
        let originalUpdatedAt = expense.updatedAt

        // 少し待機して時間を進める
        Thread.sleep(forTimeInterval: 0.01)

        expense.update(amount: 2000, memo: "更新されたメモ")

        XCTAssertEqual(expense.amount, 2000)
        XCTAssertEqual(expense.memo, "更新されたメモ")
        XCTAssertGreaterThan(expense.updatedAt, originalUpdatedAt)
    }

    func testPartialUpdate() {
        let expense = Expense(amount: 1000, memo: "元のメモ")

        expense.update(amount: 2000)

        XCTAssertEqual(expense.amount, 2000)
        XCTAssertEqual(expense.memo, "元のメモ")
    }

    // MARK: - 表示ヘルパーテスト

    func testCategoryNameWithCategory() {
        let category = Category(name: "交通費", displayOrder: 1)
        let expense = Expense(amount: 500, category: category)

        XCTAssertEqual(expense.categoryName, "交通費")
    }

    func testCategoryNameWithoutCategory() {
        let expense = Expense(amount: 500)

        XCTAssertEqual(expense.categoryName, "未分類")
    }

    func testFormattedAmount() {
        let expense = Expense(amount: 1234)

        XCTAssertTrue(expense.formattedAmount.contains("1,234") || expense.formattedAmount.contains("1234"))
    }

    // MARK: - SwiftData 永続化テスト

    func testExpensePersistence() throws {
        let expense = Expense(amount: 3000, memo: "テスト支出")
        modelContext.insert(expense)
        try modelContext.save()

        let descriptor = FetchDescriptor<Expense>()
        let expenses = try modelContext.fetch(descriptor)

        XCTAssertEqual(expenses.count, 1)
        XCTAssertEqual(expenses.first?.amount, 3000)
        XCTAssertEqual(expenses.first?.memo, "テスト支出")
    }

    func testExpenseWithCategoryPersistence() throws {
        let category = Category(name: "娯楽", displayOrder: 3)
        modelContext.insert(category)

        let expense = Expense(amount: 5000, category: category)
        modelContext.insert(expense)
        try modelContext.save()

        let descriptor = FetchDescriptor<Expense>()
        let expenses = try modelContext.fetch(descriptor)

        XCTAssertEqual(expenses.first?.category?.name, "娯楽")
    }

    func testExpenseDeletion() throws {
        let expense = Expense(amount: 1000)
        modelContext.insert(expense)
        try modelContext.save()

        modelContext.delete(expense)
        try modelContext.save()

        let descriptor = FetchDescriptor<Expense>()
        let expenses = try modelContext.fetch(descriptor)

        XCTAssertEqual(expenses.count, 0)
    }
}
