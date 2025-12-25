import XCTest
import SwiftData
@testable import Kakeibo

final class CategoryViewModelTests: XCTestCase {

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

    func testDefaultState() {
        let viewModel = CategoryViewModel()

        XCTAssertFalse(viewModel.showingAddSheet)
        XCTAssertFalse(viewModel.showingEditSheet)
        XCTAssertFalse(viewModel.showingError)
        XCTAssertFalse(viewModel.showingDeleteConfirmation)
        XCTAssertNil(viewModel.categoryToEdit)
        XCTAssertNil(viewModel.categoryToDelete)
        XCTAssertEqual(viewModel.name, "")
    }

    // MARK: - バリデーションテスト

    func testIsValidWithValidName() {
        let viewModel = CategoryViewModel()
        viewModel.name = "新しいカテゴリ"

        XCTAssertTrue(viewModel.isValid)
    }

    func testIsValidWithEmptyName() {
        let viewModel = CategoryViewModel()
        viewModel.name = ""

        XCTAssertFalse(viewModel.isValid)
    }

    func testIsValidWithWhitespaceName() {
        let viewModel = CategoryViewModel()
        viewModel.name = "   "

        XCTAssertFalse(viewModel.isValid)
    }

    // MARK: - 追加シートテスト

    func testShowAddSheet() {
        let viewModel = CategoryViewModel()
        viewModel.name = "以前の入力"

        viewModel.showAddSheet()

        XCTAssertTrue(viewModel.showingAddSheet)
        XCTAssertEqual(viewModel.name, "")
    }

    // MARK: - 編集シートテスト

    func testShowEditSheet() {
        let viewModel = CategoryViewModel()
        let category = Category(name: "既存カテゴリ", displayOrder: 0)

        viewModel.showEditSheet(for: category)

        XCTAssertTrue(viewModel.showingEditSheet)
        XCTAssertEqual(viewModel.name, "既存カテゴリ")
        XCTAssertNotNil(viewModel.categoryToEdit)
    }

    // MARK: - シート閉じるテスト

    func testDismissSheet() {
        let viewModel = CategoryViewModel()
        viewModel.showingAddSheet = true
        viewModel.showingEditSheet = true
        viewModel.name = "テスト"
        viewModel.categoryToEdit = Category(name: "テスト", displayOrder: 0)

        viewModel.dismissSheet()

        XCTAssertFalse(viewModel.showingAddSheet)
        XCTAssertFalse(viewModel.showingEditSheet)
        XCTAssertEqual(viewModel.name, "")
        XCTAssertNil(viewModel.categoryToEdit)
    }

    // MARK: - 保存テスト

    func testSaveNewCategory() throws {
        let viewModel = CategoryViewModel()
        viewModel.name = "新規カテゴリ"

        let result = viewModel.save(modelContext: modelContext, existingCategories: [])

        XCTAssertTrue(result)

        let descriptor = FetchDescriptor<Category>()
        let categories = try modelContext.fetch(descriptor)
        XCTAssertEqual(categories.count, 1)
        XCTAssertEqual(categories.first?.name, "新規カテゴリ")
        XCTAssertFalse(categories.first?.isSystem ?? true)
    }

    func testSaveFailsWithEmptyName() {
        let viewModel = CategoryViewModel()
        viewModel.name = ""

        let result = viewModel.save(modelContext: modelContext, existingCategories: [])

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
    }

    func testSaveFailsWithDuplicateName() throws {
        let existingCategory = Category(name: "既存", displayOrder: 0)
        modelContext.insert(existingCategory)
        try modelContext.save()

        let viewModel = CategoryViewModel()
        viewModel.name = "既存"

        let result = viewModel.save(modelContext: modelContext, existingCategories: [existingCategory])

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
        XCTAssertTrue(viewModel.errorMessage.contains("同じ名前"))
    }

    func testEditCategoryAllowsSameName() throws {
        let category = Category(name: "テスト", displayOrder: 0)
        modelContext.insert(category)
        try modelContext.save()

        let viewModel = CategoryViewModel()
        viewModel.showEditSheet(for: category)
        viewModel.name = "テスト"  // 同じ名前

        let result = viewModel.save(modelContext: modelContext, existingCategories: [category])

        XCTAssertTrue(result)  // 自分自身の名前は許可
    }

    func testEditCategoryName() throws {
        let category = Category(name: "元の名前", displayOrder: 0)
        modelContext.insert(category)
        try modelContext.save()

        let viewModel = CategoryViewModel()
        viewModel.showEditSheet(for: category)
        viewModel.name = "新しい名前"

        let result = viewModel.save(modelContext: modelContext, existingCategories: [category])

        XCTAssertTrue(result)
        XCTAssertEqual(category.name, "新しい名前")
    }

    // MARK: - 削除確認テスト

    func testConfirmDeleteUserCategory() {
        let viewModel = CategoryViewModel()
        let category = Category(name: "ユーザーカテゴリ", displayOrder: 0, isSystem: false)

        viewModel.confirmDelete(category)

        XCTAssertTrue(viewModel.showingDeleteConfirmation)
        XCTAssertNotNil(viewModel.categoryToDelete)
    }

    func testConfirmDeleteSystemCategoryShowsError() {
        let viewModel = CategoryViewModel()
        let category = Category(name: "システムカテゴリ", displayOrder: 0, isSystem: true)

        viewModel.confirmDelete(category)

        XCTAssertFalse(viewModel.showingDeleteConfirmation)
        XCTAssertTrue(viewModel.showingError)
        XCTAssertTrue(viewModel.errorMessage.contains("システムカテゴリ"))
    }

    // MARK: - 削除テスト

    func testDeleteCategory() throws {
        let category = Category(name: "削除対象", displayOrder: 0)
        modelContext.insert(category)
        try modelContext.save()

        let viewModel = CategoryViewModel()
        viewModel.categoryToDelete = category

        viewModel.delete(from: modelContext)

        let descriptor = FetchDescriptor<Category>()
        let categories = try modelContext.fetch(descriptor)
        XCTAssertEqual(categories.count, 0)
        XCTAssertNil(viewModel.categoryToDelete)
    }

    // MARK: - 表示順更新テスト

    func testUpdateDisplayOrder() throws {
        let category1 = Category(name: "A", displayOrder: 0)
        let category2 = Category(name: "B", displayOrder: 1)
        let category3 = Category(name: "C", displayOrder: 2)
        modelContext.insert(category1)
        modelContext.insert(category2)
        modelContext.insert(category3)
        try modelContext.save()

        let viewModel = CategoryViewModel()
        // 順序を逆にする
        viewModel.updateDisplayOrder([category3, category2, category1], modelContext: modelContext)

        XCTAssertEqual(category3.displayOrder, 0)
        XCTAssertEqual(category2.displayOrder, 1)
        XCTAssertEqual(category1.displayOrder, 2)
    }

    // MARK: - 新規カテゴリの表示順テスト

    func testNewCategoryDisplayOrder() throws {
        let existing1 = Category(name: "A", displayOrder: 0)
        let existing2 = Category(name: "B", displayOrder: 5)
        modelContext.insert(existing1)
        modelContext.insert(existing2)
        try modelContext.save()

        let viewModel = CategoryViewModel()
        viewModel.name = "新規"

        let result = viewModel.save(modelContext: modelContext, existingCategories: [existing1, existing2])

        XCTAssertTrue(result)

        let descriptor = FetchDescriptor<Category>(
            predicate: #Predicate { $0.name == "新規" }
        )
        let categories = try modelContext.fetch(descriptor)
        XCTAssertEqual(categories.first?.displayOrder, 6)  // 最大 + 1
    }
}
