import XCTest
import SwiftData
@testable import Kakeibo

final class TemplateViewModelTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([Template.self, Category.self, Expense.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = modelContainer.mainContext
    }

    override func tearDownWithError() throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - 初期状態テスト

    func testInitialState() {
        let viewModel = TemplateViewModel()

        XCTAssertFalse(viewModel.showingAddSheet)
        XCTAssertFalse(viewModel.showingEditSheet)
        XCTAssertFalse(viewModel.showingError)
        XCTAssertNil(viewModel.templateToEdit)
        XCTAssertEqual(viewModel.name, "")
        XCTAssertEqual(viewModel.amountText, "")
        XCTAssertNil(viewModel.selectedCategory)
        XCTAssertEqual(viewModel.memo, "")
    }

    // MARK: - バリデーションテスト

    func testIsValidWithValidInput() {
        let viewModel = TemplateViewModel()
        viewModel.name = "テンプレート"
        viewModel.amountText = "1000"
        viewModel.selectedCategory = Category(name: "食費", displayOrder: 0)

        XCTAssertTrue(viewModel.isValid)
    }

    func testIsValidWithEmptyName() {
        let viewModel = TemplateViewModel()
        viewModel.name = ""
        viewModel.selectedCategory = Category(name: "食費", displayOrder: 0)

        XCTAssertFalse(viewModel.isValid)
    }

    func testIsValidWithNoCategory() {
        let viewModel = TemplateViewModel()
        viewModel.name = "テンプレート"
        viewModel.selectedCategory = nil

        XCTAssertFalse(viewModel.isValid)
    }

    func testIsValidWithEmptyAmount() {
        let viewModel = TemplateViewModel()
        viewModel.name = "テンプレート"
        viewModel.amountText = ""  // 金額なし（オプショナル）
        viewModel.selectedCategory = Category(name: "食費", displayOrder: 0)

        XCTAssertTrue(viewModel.isValid)  // 金額は任意
    }

    // MARK: - 金額変換テスト

    func testAmountParsing() {
        let viewModel = TemplateViewModel()

        viewModel.amountText = "1000"
        XCTAssertEqual(viewModel.amount, 1000)

        viewModel.amountText = ""
        XCTAssertNil(viewModel.amount)

        viewModel.amountText = "abc"
        XCTAssertNil(viewModel.amount)
    }

    // MARK: - 追加シートテスト

    func testShowAddSheet() {
        let viewModel = TemplateViewModel()
        viewModel.name = "以前の入力"

        viewModel.showAddSheet()

        XCTAssertTrue(viewModel.showingAddSheet)
        XCTAssertEqual(viewModel.name, "")
    }

    // MARK: - 編集シートテスト

    func testShowEditSheet() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let template = Template(name: "既存テンプレート", category: category, defaultAmount: 1500, memo: "メモ")
        modelContext.insert(template)
        try modelContext.save()

        let viewModel = TemplateViewModel()
        viewModel.showEditSheet(for: template)

        XCTAssertTrue(viewModel.showingEditSheet)
        XCTAssertEqual(viewModel.name, "既存テンプレート")
        XCTAssertEqual(viewModel.amountText, "1500")
        XCTAssertEqual(viewModel.memo, "メモ")
        XCTAssertNotNil(viewModel.templateToEdit)
    }

    func testShowEditSheetWithNoAmount() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let template = Template(name: "金額なし", category: category, defaultAmount: nil, memo: "")
        modelContext.insert(template)
        try modelContext.save()

        let viewModel = TemplateViewModel()
        viewModel.showEditSheet(for: template)

        XCTAssertEqual(viewModel.amountText, "")
    }

    // MARK: - シート閉じるテスト

    func testDismissSheet() {
        let viewModel = TemplateViewModel()
        viewModel.showingAddSheet = true
        viewModel.showingEditSheet = true
        viewModel.name = "テスト"
        viewModel.templateToEdit = Template(name: "test", category: Category(name: "test", displayOrder: 0))

        viewModel.dismissSheet()

        XCTAssertFalse(viewModel.showingAddSheet)
        XCTAssertFalse(viewModel.showingEditSheet)
        XCTAssertEqual(viewModel.name, "")
        XCTAssertNil(viewModel.templateToEdit)
    }

    // MARK: - 保存テスト

    func testSaveNewTemplate() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)
        try modelContext.save()

        let viewModel = TemplateViewModel()
        viewModel.name = "新規テンプレート"
        viewModel.amountText = "2000"
        viewModel.selectedCategory = category
        viewModel.memo = "テストメモ"

        let result = viewModel.save(modelContext: modelContext, existingTemplates: [])

        XCTAssertTrue(result)

        let descriptor = FetchDescriptor<Template>()
        let templates = try modelContext.fetch(descriptor)
        XCTAssertEqual(templates.count, 1)
        XCTAssertEqual(templates.first?.name, "新規テンプレート")
        XCTAssertEqual(templates.first?.defaultAmount, 2000)
        XCTAssertEqual(templates.first?.memo, "テストメモ")
    }

    func testSaveFailsWithEmptyName() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let viewModel = TemplateViewModel()
        viewModel.name = ""
        viewModel.selectedCategory = category

        let result = viewModel.save(modelContext: modelContext, existingTemplates: [])

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
        XCTAssertTrue(viewModel.errorMessage.contains("テンプレート名"))
    }

    func testSaveFailsWithNoCategory() throws {
        let viewModel = TemplateViewModel()
        viewModel.name = "テンプレート"
        viewModel.selectedCategory = nil

        let result = viewModel.save(modelContext: modelContext, existingTemplates: [])

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
        XCTAssertTrue(viewModel.errorMessage.contains("カテゴリ"))
    }

    func testSaveFailsWithDuplicateName() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let existingTemplate = Template(name: "既存", category: category)
        modelContext.insert(existingTemplate)
        try modelContext.save()

        let viewModel = TemplateViewModel()
        viewModel.name = "既存"
        viewModel.selectedCategory = category

        let result = viewModel.save(modelContext: modelContext, existingTemplates: [existingTemplate])

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
        XCTAssertTrue(viewModel.errorMessage.contains("同じ名前"))
    }

    func testEditTemplateAllowsSameName() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let template = Template(name: "テスト", category: category)
        modelContext.insert(template)
        try modelContext.save()

        let viewModel = TemplateViewModel()
        viewModel.showEditSheet(for: template)
        viewModel.name = "テスト"  // 同じ名前

        let result = viewModel.save(modelContext: modelContext, existingTemplates: [template])

        XCTAssertTrue(result)  // 自分自身の名前は許可
    }

    func testEditTemplate() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let template = Template(name: "元の名前", category: category, defaultAmount: 1000)
        modelContext.insert(template)
        try modelContext.save()

        let viewModel = TemplateViewModel()
        viewModel.showEditSheet(for: template)
        viewModel.name = "新しい名前"
        viewModel.amountText = "2000"

        let result = viewModel.save(modelContext: modelContext, existingTemplates: [template])

        XCTAssertTrue(result)
        XCTAssertEqual(template.name, "新しい名前")
        XCTAssertEqual(template.defaultAmount, 2000)
    }

    // MARK: - 削除テスト

    func testDeleteTemplate() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let template = Template(name: "削除対象", category: category)
        modelContext.insert(template)
        try modelContext.save()

        let viewModel = TemplateViewModel()
        viewModel.delete(template, from: modelContext)

        let descriptor = FetchDescriptor<Template>()
        let templates = try modelContext.fetch(descriptor)
        XCTAssertEqual(templates.count, 0)
    }

    // MARK: - テンプレートから支出作成テスト

    func testCreateExpenseViewModelFromTemplate() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let template = Template(name: "ランチ", category: category, defaultAmount: 1000, memo: "テストメモ")
        modelContext.insert(template)
        try modelContext.save()

        let viewModel = TemplateViewModel()
        let expenseVM = viewModel.createExpenseViewModel(from: template)

        XCTAssertEqual(expenseVM.amountText, "1000")
        XCTAssertEqual(expenseVM.selectedCategory?.name, "食費")
        XCTAssertEqual(expenseVM.memo, "テストメモ")
    }

    func testCreateExpenseViewModelFromTemplateWithNoAmount() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let template = Template(name: "金額なし", category: category, defaultAmount: nil, memo: "")
        modelContext.insert(template)
        try modelContext.save()

        let viewModel = TemplateViewModel()
        let expenseVM = viewModel.createExpenseViewModel(from: template)

        XCTAssertEqual(expenseVM.amountText, "")
    }
}
