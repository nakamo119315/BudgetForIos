import XCTest
import SwiftData
@testable import Kakeibo

final class CategoryTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([Category.self, Expense.self, Template.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = modelContainer.mainContext
    }

    override func tearDownWithError() throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - 初期化テスト

    func testCategoryInitialization() {
        let category = Category(name: "食費", displayOrder: 0)

        XCTAssertEqual(category.name, "食費")
        XCTAssertEqual(category.displayOrder, 0)
        XCTAssertFalse(category.isSystem)
        XCTAssertNotNil(category.id)
        XCTAssertNotNil(category.createdAt)
    }

    func testSystemCategoryInitialization() {
        let category = Category(name: "その他", displayOrder: 4, isSystem: true)

        XCTAssertTrue(category.isSystem)
    }

    // MARK: - デフォルトカテゴリテスト

    func testDefaultCategoriesDefinition() {
        let defaults = Category.defaultCategories

        XCTAssertEqual(defaults.count, 5)
        XCTAssertEqual(defaults[0].name, "食費")
        XCTAssertEqual(defaults[1].name, "交通費")
        XCTAssertEqual(defaults[2].name, "日用品")
        XCTAssertEqual(defaults[3].name, "娯楽")
        XCTAssertEqual(defaults[4].name, "その他")
    }

    // MARK: - リレーションシップテスト

    func testCategoryExpenseRelationship() throws {
        let category = Category(name: "テスト", displayOrder: 0)
        modelContext.insert(category)

        let expense1 = Expense(amount: 1000, category: category)
        let expense2 = Expense(amount: 2000, category: category)
        modelContext.insert(expense1)
        modelContext.insert(expense2)

        try modelContext.save()

        XCTAssertEqual(category.expenses.count, 2)
    }

    func testCategoryDeletionNullifiesExpenseCategory() throws {
        let category = Category(name: "削除テスト", displayOrder: 0)
        modelContext.insert(category)

        let expense = Expense(amount: 1000, category: category)
        modelContext.insert(expense)
        try modelContext.save()

        modelContext.delete(category)
        try modelContext.save()

        let expenseDescriptor = FetchDescriptor<Expense>()
        let expenses = try modelContext.fetch(expenseDescriptor)

        XCTAssertEqual(expenses.count, 1)
        XCTAssertNil(expenses.first?.category)
    }

    // MARK: - 永続化テスト

    func testCategoryPersistence() throws {
        let category = Category(name: "永続化テスト", displayOrder: 10, isSystem: false)
        modelContext.insert(category)
        try modelContext.save()

        let descriptor = FetchDescriptor<Category>()
        let categories = try modelContext.fetch(descriptor)

        XCTAssertEqual(categories.count, 1)
        XCTAssertEqual(categories.first?.name, "永続化テスト")
        XCTAssertEqual(categories.first?.displayOrder, 10)
    }

    func testCategoryUpdate() throws {
        let category = Category(name: "更新前", displayOrder: 0)
        modelContext.insert(category)
        try modelContext.save()

        category.name = "更新後"
        category.displayOrder = 5
        try modelContext.save()

        let descriptor = FetchDescriptor<Category>()
        let categories = try modelContext.fetch(descriptor)

        XCTAssertEqual(categories.first?.name, "更新後")
        XCTAssertEqual(categories.first?.displayOrder, 5)
    }

    // MARK: - ソートテスト

    func testCategorySortByDisplayOrder() throws {
        let category1 = Category(name: "カテゴリ3", displayOrder: 2)
        let category2 = Category(name: "カテゴリ1", displayOrder: 0)
        let category3 = Category(name: "カテゴリ2", displayOrder: 1)

        modelContext.insert(category1)
        modelContext.insert(category2)
        modelContext.insert(category3)
        try modelContext.save()

        let descriptor = FetchDescriptor<Category>(sortBy: [SortDescriptor(\.displayOrder)])
        let categories = try modelContext.fetch(descriptor)

        XCTAssertEqual(categories[0].name, "カテゴリ1")
        XCTAssertEqual(categories[1].name, "カテゴリ2")
        XCTAssertEqual(categories[2].name, "カテゴリ3")
    }
}
