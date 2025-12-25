import XCTest
import SwiftData
@testable import Kakeibo

final class SavingsGoalViewModelTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([SavingsGoal.self])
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
        let viewModel = SavingsGoalViewModel()

        XCTAssertFalse(viewModel.showingError)
        XCTAssertEqual(viewModel.name, "")
        XCTAssertEqual(viewModel.targetAmountText, "")
        XCTAssertEqual(viewModel.currentAmountText, "")
        XCTAssertFalse(viewModel.isEditMode)
    }

    func testEditModeInitialization() {
        let goal = SavingsGoal(name: "旅行", targetAmount: 500000, currentAmount: 100000)

        let viewModel = SavingsGoalViewModel(goal: goal)

        XCTAssertTrue(viewModel.isEditMode)
        XCTAssertEqual(viewModel.name, "旅行")
        XCTAssertEqual(viewModel.targetAmountText, "500000")
        XCTAssertEqual(viewModel.currentAmountText, "100000")
    }

    // MARK: - バリデーションテスト

    func testIsValidWithValidInput() {
        let viewModel = SavingsGoalViewModel()
        viewModel.name = "旅行"
        viewModel.targetAmountText = "100000"
        viewModel.currentAmountText = "0"

        XCTAssertTrue(viewModel.isValid)
    }

    func testIsValidWithEmptyName() {
        let viewModel = SavingsGoalViewModel()
        viewModel.name = ""
        viewModel.targetAmountText = "100000"
        viewModel.currentAmountText = "0"

        XCTAssertFalse(viewModel.isValid)
    }

    func testIsValidWithZeroTarget() {
        let viewModel = SavingsGoalViewModel()
        viewModel.name = "テスト"
        viewModel.targetAmountText = "0"
        viewModel.currentAmountText = "0"

        XCTAssertFalse(viewModel.isValid)
    }

    func testIsValidWithInvalidTargetText() {
        let viewModel = SavingsGoalViewModel()
        viewModel.name = "テスト"
        viewModel.targetAmountText = "abc"
        viewModel.currentAmountText = "0"

        XCTAssertFalse(viewModel.isValid)
    }

    // MARK: - 金額変換テスト

    func testTargetAmountParsing() {
        let viewModel = SavingsGoalViewModel()

        viewModel.targetAmountText = "100000"
        XCTAssertEqual(viewModel.targetAmount, 100000)

        viewModel.targetAmountText = "abc"
        XCTAssertEqual(viewModel.targetAmount, 0)
    }

    func testCurrentAmountParsing() {
        let viewModel = SavingsGoalViewModel()

        viewModel.currentAmountText = "50000"
        XCTAssertEqual(viewModel.currentAmount, 50000)

        viewModel.currentAmountText = ""
        XCTAssertEqual(viewModel.currentAmount, 0)
    }

    // MARK: - 保存テスト

    func testSaveNewGoal() throws {
        let viewModel = SavingsGoalViewModel()
        viewModel.name = "新規目標"
        viewModel.targetAmountText = "500000"
        viewModel.currentAmountText = "50000"

        let result = viewModel.save(modelContext: modelContext)

        XCTAssertTrue(result)

        let descriptor = FetchDescriptor<SavingsGoal>()
        let goals = try modelContext.fetch(descriptor)
        XCTAssertEqual(goals.count, 1)
        XCTAssertEqual(goals.first?.name, "新規目標")
        XCTAssertEqual(goals.first?.targetAmount, 500000)
        XCTAssertEqual(goals.first?.currentAmount, 50000)
    }

    func testSaveWithDeadline() throws {
        let viewModel = SavingsGoalViewModel()
        viewModel.name = "目標"
        viewModel.targetAmountText = "100000"
        viewModel.currentAmountText = "0"
        viewModel.hasDeadline = true
        viewModel.deadline = Calendar.current.date(byAdding: .month, value: 6, to: Date())

        let result = viewModel.save(modelContext: modelContext)

        XCTAssertTrue(result)

        let descriptor = FetchDescriptor<SavingsGoal>()
        let goals = try modelContext.fetch(descriptor)
        XCTAssertNotNil(goals.first?.deadline)
    }

    func testSaveFailsWithEmptyName() {
        let viewModel = SavingsGoalViewModel()
        viewModel.name = ""
        viewModel.targetAmountText = "100000"
        viewModel.currentAmountText = "0"

        let result = viewModel.save(modelContext: modelContext)

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
        XCTAssertTrue(viewModel.errorMessage.contains("目標名"))
    }

    func testSaveFailsWithInvalidTarget() {
        let viewModel = SavingsGoalViewModel()
        viewModel.name = "テスト"
        viewModel.targetAmountText = "0"
        viewModel.currentAmountText = "0"

        let result = viewModel.save(modelContext: modelContext)

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
        XCTAssertTrue(viewModel.errorMessage.contains("目標金額"))
    }

    // MARK: - 編集テスト

    func testUpdateGoal() throws {
        let goal = SavingsGoal(name: "元の目標", targetAmount: 100000, currentAmount: 10000)
        modelContext.insert(goal)
        try modelContext.save()

        let viewModel = SavingsGoalViewModel(goal: goal)
        viewModel.name = "更新後の目標"
        viewModel.targetAmountText = "200000"

        let result = viewModel.save(modelContext: modelContext)

        XCTAssertTrue(result)
        XCTAssertEqual(goal.name, "更新後の目標")
        XCTAssertEqual(goal.targetAmount, 200000)
    }

    // MARK: - 削除テスト

    func testDeleteGoal() throws {
        let goal = SavingsGoal(name: "削除対象", targetAmount: 100000)
        modelContext.insert(goal)
        try modelContext.save()

        let viewModel = SavingsGoalViewModel()
        viewModel.delete(goal: goal, modelContext: modelContext)

        let descriptor = FetchDescriptor<SavingsGoal>()
        let goals = try modelContext.fetch(descriptor)
        XCTAssertEqual(goals.count, 0)
    }

    // MARK: - 金額追加テスト

    func testAddAmount() throws {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 10000)
        modelContext.insert(goal)
        try modelContext.save()

        let viewModel = SavingsGoalViewModel()
        let result = viewModel.addAmount(to: goal, amount: 5000, modelContext: modelContext)

        XCTAssertTrue(result)
        XCTAssertEqual(goal.currentAmount, 15000)
    }

    func testAddAmountFailsWithZero() throws {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 10000)
        modelContext.insert(goal)
        try modelContext.save()

        let viewModel = SavingsGoalViewModel()
        let result = viewModel.addAmount(to: goal, amount: 0, modelContext: modelContext)

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
    }

    // MARK: - 金額減算テスト

    func testSubtractAmount() throws {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 10000)
        modelContext.insert(goal)
        try modelContext.save()

        let viewModel = SavingsGoalViewModel()
        let result = viewModel.subtractAmount(from: goal, amount: 3000, modelContext: modelContext)

        XCTAssertTrue(result)
        XCTAssertEqual(goal.currentAmount, 7000)
    }

    func testSubtractAmountFailsWithZero() throws {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 10000)
        modelContext.insert(goal)
        try modelContext.save()

        let viewModel = SavingsGoalViewModel()
        let result = viewModel.subtractAmount(from: goal, amount: 0, modelContext: modelContext)

        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.showingError)
    }

    // MARK: - リセットテスト

    func testReset() {
        let viewModel = SavingsGoalViewModel()
        viewModel.name = "テスト"
        viewModel.targetAmountText = "100000"
        viewModel.currentAmountText = "50000"
        viewModel.hasDeadline = true
        viewModel.showingError = true
        viewModel.errorMessage = "エラー"

        viewModel.reset()

        XCTAssertEqual(viewModel.name, "")
        XCTAssertEqual(viewModel.targetAmountText, "")
        XCTAssertEqual(viewModel.currentAmountText, "")
        XCTAssertFalse(viewModel.hasDeadline)
        XCTAssertFalse(viewModel.showingError)
        XCTAssertEqual(viewModel.errorMessage, "")
    }
}
