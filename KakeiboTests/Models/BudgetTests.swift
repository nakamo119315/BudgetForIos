import XCTest
import SwiftData
@testable import Kakeibo

final class BudgetTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([Budget.self, CategoryBudget.self, Category.self, Expense.self, Template.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = modelContainer.mainContext
    }

    override func tearDownWithError() throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - 初期化テスト

    func testBudgetInitialization() {
        let date = Date()
        let budget = Budget(month: date, totalAmount: 100000)

        XCTAssertEqual(budget.totalAmount, 100000)
        XCTAssertNotNil(budget.id)
        XCTAssertNotNil(budget.createdAt)
        XCTAssertEqual(budget.categoryBudgets.count, 0)
    }

    // MARK: - バリデーションテスト

    func testValidBudgetAmount() {
        XCTAssertTrue(Budget.isValidAmount(1))
        XCTAssertTrue(Budget.isValidAmount(100000))
        XCTAssertTrue(Budget.isValidAmount(999999999))
    }

    func testInvalidBudgetAmount() {
        XCTAssertFalse(Budget.isValidAmount(0))
        XCTAssertFalse(Budget.isValidAmount(-1))
        XCTAssertFalse(Budget.isValidAmount(-100000))
    }

    // MARK: - カテゴリ別予算合計テスト

    func testCategoryBudgetsTotal() throws {
        let category1 = Category(name: "食費", displayOrder: 0)
        let category2 = Category(name: "交通費", displayOrder: 1)
        modelContext.insert(category1)
        modelContext.insert(category2)

        let budget = Budget(month: Date(), totalAmount: 100000)
        modelContext.insert(budget)

        let catBudget1 = CategoryBudget(amount: 30000, budget: budget, category: category1)
        let catBudget2 = CategoryBudget(amount: 20000, budget: budget, category: category2)
        modelContext.insert(catBudget1)
        modelContext.insert(catBudget2)

        try modelContext.save()

        XCTAssertEqual(budget.categoryBudgetsTotal, 50000)
    }

    // MARK: - Date Extension テスト

    func testStartOfMonth() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        let date = dateFormatter.date(from: "2024-06-15 14:30:00")!
        let startOfMonth = date.startOfMonth()

        let calendar = Calendar.current
        XCTAssertEqual(calendar.component(.year, from: startOfMonth), 2024)
        XCTAssertEqual(calendar.component(.month, from: startOfMonth), 6)
        XCTAssertEqual(calendar.component(.day, from: startOfMonth), 1)
    }

    func testEndOfMonth() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        // 6月は30日まで
        let juneDate = dateFormatter.date(from: "2024-06-15")!
        let endOfJune = juneDate.endOfMonth()

        let calendar = Calendar.current
        XCTAssertEqual(calendar.component(.day, from: endOfJune), 30)

        // 2月（うるう年）は29日まで
        let febDate = dateFormatter.date(from: "2024-02-15")!
        let endOfFeb = febDate.endOfMonth()
        XCTAssertEqual(calendar.component(.day, from: endOfFeb), 29)
    }

    func testIsSameMonth() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let date1 = dateFormatter.date(from: "2024-06-01")!
        let date2 = dateFormatter.date(from: "2024-06-30")!
        let date3 = dateFormatter.date(from: "2024-07-01")!

        XCTAssertTrue(date1.isSameMonth(as: date2))
        XCTAssertFalse(date1.isSameMonth(as: date3))
    }

    // MARK: - 永続化テスト

    func testBudgetPersistence() throws {
        let budget = Budget(month: Date(), totalAmount: 150000)
        modelContext.insert(budget)
        try modelContext.save()

        let descriptor = FetchDescriptor<Budget>()
        let budgets = try modelContext.fetch(descriptor)

        XCTAssertEqual(budgets.count, 1)
        XCTAssertEqual(budgets.first?.totalAmount, 150000)
    }

    func testBudgetCascadeDelete() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let budget = Budget(month: Date(), totalAmount: 100000)
        modelContext.insert(budget)

        let catBudget = CategoryBudget(amount: 30000, budget: budget, category: category)
        modelContext.insert(catBudget)
        try modelContext.save()

        // 予算を削除
        modelContext.delete(budget)
        try modelContext.save()

        // CategoryBudget も削除されているはず（cascade）
        let catBudgetDescriptor = FetchDescriptor<CategoryBudget>()
        let catBudgets = try modelContext.fetch(catBudgetDescriptor)

        XCTAssertEqual(catBudgets.count, 0)
    }
}
