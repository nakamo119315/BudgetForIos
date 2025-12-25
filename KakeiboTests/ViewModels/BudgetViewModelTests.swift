import XCTest
import SwiftData
@testable import Kakeibo

final class BudgetViewModelTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var viewModel: BudgetViewModel!

    override func setUpWithError() throws {
        let schema = Schema([Budget.self, CategoryBudget.self, Category.self, Expense.self, Template.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = modelContainer.mainContext
        viewModel = BudgetViewModel(modelContext: modelContext)
    }

    override func tearDownWithError() throws {
        modelContainer = nil
        modelContext = nil
        viewModel = nil
    }

    // MARK: - 予算取得テスト

    func testGetBudgetForExistingMonth() throws {
        let month = Date().startOfMonth()
        let budget = Budget(month: month, totalAmount: 100000)
        modelContext.insert(budget)
        try modelContext.save()

        let result = viewModel.getBudget(for: month)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.totalAmount, 100000)
    }

    func testGetBudgetForNonExistingMonth() {
        let futureMonth = Calendar.current.date(byAdding: .month, value: 12, to: Date())!

        let result = viewModel.getBudget(for: futureMonth)

        XCTAssertNil(result)
    }

    // MARK: - 予算保存テスト

    func testSaveNewBudget() throws {
        let month = Date()
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        try viewModel.saveBudget(
            month: month,
            totalAmount: 150000,
            categoryBudgets: [(category, 50000)]
        )

        let budget = viewModel.getBudget(for: month)
        XCTAssertNotNil(budget)
        XCTAssertEqual(budget?.totalAmount, 150000)
        XCTAssertEqual(budget?.categoryBudgets.count, 1)
        XCTAssertEqual(budget?.categoryBudgets.first?.amount, 50000)
    }

    func testUpdateExistingBudget() throws {
        let month = Date().startOfMonth()
        let budget = Budget(month: month, totalAmount: 100000)
        modelContext.insert(budget)
        try modelContext.save()

        try viewModel.saveBudget(month: month, totalAmount: 200000, categoryBudgets: [])

        let updated = viewModel.getBudget(for: month)
        XCTAssertEqual(updated?.totalAmount, 200000)
    }

    func testSaveBudgetIgnoresZeroAmountCategories() throws {
        let month = Date()
        let category1 = Category(name: "食費", displayOrder: 0)
        let category2 = Category(name: "交通費", displayOrder: 1)
        modelContext.insert(category1)
        modelContext.insert(category2)

        try viewModel.saveBudget(
            month: month,
            totalAmount: 100000,
            categoryBudgets: [(category1, 30000), (category2, 0)]
        )

        let budget = viewModel.getBudget(for: month)
        XCTAssertEqual(budget?.categoryBudgets.count, 1)
    }

    // MARK: - 予算削除テスト

    func testDeleteBudget() throws {
        let month = Date().startOfMonth()
        let budget = Budget(month: month, totalAmount: 100000)
        modelContext.insert(budget)
        try modelContext.save()

        try viewModel.deleteBudget(budget)

        let result = viewModel.getBudget(for: month)
        XCTAssertNil(result)
    }

    // MARK: - 支出取得テスト

    func testGetExpensesForMonth() throws {
        let month = Date()
        let expense1 = Expense(amount: 1000, date: month)
        let expense2 = Expense(amount: 2000, date: month)
        modelContext.insert(expense1)
        modelContext.insert(expense2)
        try modelContext.save()

        let expenses = viewModel.getExpenses(for: month)

        XCTAssertEqual(expenses.count, 2)
    }

    func testGetExpensesExcludesOtherMonths() throws {
        let thisMonth = Date()
        let lastMonth = Calendar.current.date(byAdding: .month, value: -1, to: thisMonth)!

        let thisMonthExpense = Expense(amount: 1000, date: thisMonth)
        let lastMonthExpense = Expense(amount: 2000, date: lastMonth)
        modelContext.insert(thisMonthExpense)
        modelContext.insert(lastMonthExpense)
        try modelContext.save()

        let expenses = viewModel.getExpenses(for: thisMonth)

        XCTAssertEqual(expenses.count, 1)
        XCTAssertEqual(expenses.first?.amount, 1000)
    }

    // MARK: - 総支出テスト

    func testGetTotalExpenses() throws {
        let month = Date()
        let expense1 = Expense(amount: 1000, date: month)
        let expense2 = Expense(amount: 2500, date: month)
        modelContext.insert(expense1)
        modelContext.insert(expense2)
        try modelContext.save()

        let total = viewModel.getTotalExpenses(for: month)

        XCTAssertEqual(total, 3500)
    }

    // MARK: - カテゴリ別支出テスト

    func testGetCategoryExpenses() throws {
        let month = Date()
        let foodCategory = Category(name: "食費", displayOrder: 0)
        let transportCategory = Category(name: "交通費", displayOrder: 1)
        modelContext.insert(foodCategory)
        modelContext.insert(transportCategory)

        let foodExpense = Expense(amount: 3000, date: month, category: foodCategory)
        let transportExpense = Expense(amount: 1000, date: month, category: transportCategory)
        modelContext.insert(foodExpense)
        modelContext.insert(transportExpense)
        try modelContext.save()

        let foodTotal = viewModel.getCategoryExpenses(for: month, category: foodCategory)

        XCTAssertEqual(foodTotal, 3000)
    }

    // MARK: - 進捗率テスト

    func testGetProgressRate() {
        XCTAssertEqual(viewModel.getProgressRate(spent: 50000, budget: 100000), 0.5, accuracy: 0.001)
        XCTAssertEqual(viewModel.getProgressRate(spent: 100000, budget: 100000), 1.0, accuracy: 0.001)
        XCTAssertEqual(viewModel.getProgressRate(spent: 150000, budget: 100000), 1.5, accuracy: 0.001)
    }

    func testGetProgressRateWithZeroBudget() {
        XCTAssertEqual(viewModel.getProgressRate(spent: 1000, budget: 0), 0.0)
    }

    // MARK: - 残額テスト

    func testGetRemainingBudget() {
        XCTAssertEqual(viewModel.getRemainingBudget(budget: 100000, spent: 30000), 70000)
        XCTAssertEqual(viewModel.getRemainingBudget(budget: 100000, spent: 100000), 0)
        XCTAssertEqual(viewModel.getRemainingBudget(budget: 100000, spent: 120000), -20000)
    }

    // MARK: - アラートレベルテスト

    func testGetAlertLevelNormal() {
        let level = viewModel.getAlertLevel(progressRate: 0.5)
        XCTAssertEqual(level, .normal)
    }

    func testGetAlertLevelWarning() {
        let level = viewModel.getAlertLevel(progressRate: 0.8)
        XCTAssertEqual(level, .warning)

        let level2 = viewModel.getAlertLevel(progressRate: 0.99)
        XCTAssertEqual(level2, .warning)
    }

    func testGetAlertLevelExceeded() {
        let level = viewModel.getAlertLevel(progressRate: 1.0)
        XCTAssertEqual(level, .exceeded)

        let level2 = viewModel.getAlertLevel(progressRate: 1.5)
        XCTAssertEqual(level2, .exceeded)
    }

    // MARK: - BudgetAlertLevel プロパティテスト

    func testBudgetAlertLevelProperties() {
        XCTAssertEqual(BudgetAlertLevel.normal.message, "予算内です")
        XCTAssertEqual(BudgetAlertLevel.warning.message, "予算の80%に達しています")
        XCTAssertEqual(BudgetAlertLevel.exceeded.message, "予算を超過しています")

        XCTAssertEqual(BudgetAlertLevel.normal.icon, "checkmark.circle.fill")
        XCTAssertEqual(BudgetAlertLevel.warning.icon, "exclamationmark.triangle.fill")
        XCTAssertEqual(BudgetAlertLevel.exceeded.icon, "xmark.circle.fill")
    }

    // MARK: - カテゴリ取得テスト

    func testGetAllCategories() throws {
        let category1 = Category(name: "A", displayOrder: 1)
        let category2 = Category(name: "B", displayOrder: 0)
        modelContext.insert(category1)
        modelContext.insert(category2)
        try modelContext.save()

        let categories = viewModel.getAllCategories()

        XCTAssertEqual(categories.count, 2)
        XCTAssertEqual(categories.first?.name, "B")  // displayOrder 順
    }
}
