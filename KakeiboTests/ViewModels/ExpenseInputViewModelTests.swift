import XCTest
import SwiftData
@testable import Kakeibo

final class ExpenseInputViewModelTests: XCTestCase {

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

    func testDefaultInitialization() {
        let viewModel = ExpenseInputViewModel()

        XCTAssertEqual(viewModel.amountText, "")
        XCTAssertNil(viewModel.selectedCategory)
        XCTAssertEqual(viewModel.memo, "")
        XCTAssertFalse(viewModel.isEditMode)
        XCTAssertFalse(viewModel.showingError)
    }

    func testEditModeInitialization() {
        let category = Category(name: "食費", displayOrder: 0)
        let expense = Expense(amount: 1500, memo: "ランチ", category: category)

        let viewModel = ExpenseInputViewModel(expense: expense)

        XCTAssertEqual(viewModel.amountText, "1500")
        XCTAssertEqual(viewModel.selectedCategory?.name, "食費")
        XCTAssertEqual(viewModel.memo, "ランチ")
        XCTAssertTrue(viewModel.isEditMode)
    }

    // MARK: - バリデーションテスト

    func testIsValidWithValidInput() {
        let viewModel = ExpenseInputViewModel()
        viewModel.amountText = "1000"
        viewModel.selectedCategory = Category(name: "食費", displayOrder: 0)

        XCTAssertTrue(viewModel.isValid)
    }

    func testIsValidWithZeroAmount() {
        let viewModel = ExpenseInputViewModel()
        viewModel.amountText = "0"
        viewModel.selectedCategory = Category(name: "食費", displayOrder: 0)

        XCTAssertFalse(viewModel.isValid)
    }

    func testIsValidWithNoCategory() {
        let viewModel = ExpenseInputViewModel()
        viewModel.amountText = "1000"
        viewModel.selectedCategory = nil

        XCTAssertFalse(viewModel.isValid)
    }

    func testIsValidWithInvalidAmountText() {
        let viewModel = ExpenseInputViewModel()
        viewModel.amountText = "abc"
        viewModel.selectedCategory = Category(name: "食費", displayOrder: 0)

        XCTAssertFalse(viewModel.isValid)
    }

    // MARK: - 金額変換テスト

    func testAmountParsing() {
        let viewModel = ExpenseInputViewModel()

        viewModel.amountText = "1000"
        XCTAssertEqual(viewModel.amount, 1000)

        viewModel.amountText = "0"
        XCTAssertEqual(viewModel.amount, 0)

        viewModel.amountText = "abc"
        XCTAssertEqual(viewModel.amount, 0)

        viewModel.amountText = ""
        XCTAssertEqual(viewModel.amount, 0)
    }

    // MARK: - 保存テスト

    func testSaveNewExpense() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)
        try modelContext.save()

        let viewModel = ExpenseInputViewModel()
        viewModel.amountText = "1500"
        viewModel.selectedCategory = category
        viewModel.memo = "テストメモ"

        let result = viewModel.save(modelContext: modelContext)

        XCTAssertTrue(result)

        let descriptor = FetchDescriptor<Expense>()
        let expenses = try modelContext.fetch(descriptor)
        XCTAssertEqual(expenses.count, 1)
        XCTAssertEqual(expenses.first?.amount, 1500)
        XCTAssertEqual(expenses.first?.memo, "テストメモ")
    }

    func testSaveFailsWithInvalidAmount() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let viewModel = ExpenseInputViewModel()
        viewModel.amountText = "0"
        viewModel.selectedCategory = category

        let result = viewModel.save(modelContext: modelContext)

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
        XCTAssertTrue(viewModel.errorMessage.contains("1円以上"))
    }

    func testSaveFailsWithNoCategory() throws {
        let viewModel = ExpenseInputViewModel()
        viewModel.amountText = "1000"
        viewModel.selectedCategory = nil

        let result = viewModel.save(modelContext: modelContext)

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
        XCTAssertTrue(viewModel.errorMessage.contains("カテゴリ"))
    }

    func testEditExpense() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let expense = Expense(amount: 1000, memo: "元のメモ", category: category)
        modelContext.insert(expense)
        try modelContext.save()

        let viewModel = ExpenseInputViewModel(expense: expense)
        viewModel.amountText = "2000"
        viewModel.memo = "更新されたメモ"

        let result = viewModel.save(modelContext: modelContext)

        XCTAssertTrue(result)
        XCTAssertEqual(expense.amount, 2000)
        XCTAssertEqual(expense.memo, "更新されたメモ")
    }

    // MARK: - リセットテスト

    func testReset() {
        let viewModel = ExpenseInputViewModel()
        viewModel.amountText = "1000"
        viewModel.selectedCategory = Category(name: "食費", displayOrder: 0)
        viewModel.memo = "テスト"
        viewModel.showingError = true
        viewModel.errorMessage = "エラー"

        viewModel.reset()

        XCTAssertEqual(viewModel.amountText, "")
        XCTAssertNil(viewModel.selectedCategory)
        XCTAssertEqual(viewModel.memo, "")
        XCTAssertFalse(viewModel.showingError)
        XCTAssertEqual(viewModel.errorMessage, "")
    }

    // MARK: - サジェストテスト

    func testUpdateSuggestions() {
        let viewModel = ExpenseInputViewModel()
        let expenses = [
            Expense(amount: 1000, memo: "ランチ - 和食"),
            Expense(amount: 800, memo: "ランチ - 中華")
        ]

        viewModel.memo = "ランチ"
        viewModel.updateSuggestions(from: expenses)

        XCTAssertEqual(viewModel.suggestions.count, 2)
    }

    func testSelectSuggestion() {
        let viewModel = ExpenseInputViewModel()
        viewModel.suggestions = ["テスト1", "テスト2"]

        viewModel.selectSuggestion("テスト1")

        XCTAssertEqual(viewModel.memo, "テスト1")
        XCTAssertTrue(viewModel.suggestions.isEmpty)
    }
}
