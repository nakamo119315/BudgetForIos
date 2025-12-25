import XCTest
import SwiftData
@testable import Kakeibo

final class SavingsGoalTests: XCTestCase {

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

    // MARK: - 初期化テスト

    func testSavingsGoalInitialization() {
        let goal = SavingsGoal(name: "旅行", targetAmount: 500000)

        XCTAssertEqual(goal.name, "旅行")
        XCTAssertEqual(goal.targetAmount, 500000)
        XCTAssertEqual(goal.currentAmount, 0)
        XCTAssertNil(goal.deadline)
        XCTAssertNotNil(goal.id)
    }

    func testSavingsGoalWithInitialAmount() {
        let goal = SavingsGoal(name: "車", targetAmount: 2000000, currentAmount: 500000)

        XCTAssertEqual(goal.currentAmount, 500000)
    }

    func testSavingsGoalWithDeadline() {
        let deadline = Calendar.current.date(byAdding: .month, value: 6, to: Date())!
        let goal = SavingsGoal(name: "緊急資金", targetAmount: 1000000, deadline: deadline)

        XCTAssertNotNil(goal.deadline)
    }

    // MARK: - バリデーションテスト

    func testValidTargetAmount() {
        XCTAssertTrue(SavingsGoal.isValidTargetAmount(1))
        XCTAssertTrue(SavingsGoal.isValidTargetAmount(10000000))
    }

    func testInvalidTargetAmount() {
        XCTAssertFalse(SavingsGoal.isValidTargetAmount(0))
        XCTAssertFalse(SavingsGoal.isValidTargetAmount(-1))
    }

    func testValidCurrentAmount() {
        XCTAssertTrue(SavingsGoal.isValidCurrentAmount(0))
        XCTAssertTrue(SavingsGoal.isValidCurrentAmount(100))
    }

    func testInvalidCurrentAmount() {
        XCTAssertFalse(SavingsGoal.isValidCurrentAmount(-1))
    }

    func testValidName() {
        XCTAssertTrue(SavingsGoal.isValidName("旅行"))
        XCTAssertTrue(SavingsGoal.isValidName("A"))
    }

    func testInvalidName() {
        XCTAssertFalse(SavingsGoal.isValidName(""))
        XCTAssertFalse(SavingsGoal.isValidName("   "))
    }

    // MARK: - 進捗計算テスト

    func testProgressCalculation() {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 25000)

        XCTAssertEqual(goal.progress, 0.25, accuracy: 0.001)
        XCTAssertEqual(goal.progressPercentage, 25)
    }

    func testProgressCappedAtOne() {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 150000)

        XCTAssertEqual(goal.progress, 1.0, accuracy: 0.001)
        XCTAssertEqual(goal.progressPercentage, 100)
    }

    func testProgressWithZeroTarget() {
        let goal = SavingsGoal(name: "テスト", targetAmount: 0, currentAmount: 100)

        XCTAssertEqual(goal.progress, 0.0)
    }

    func testRemainingAmount() {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 30000)

        XCTAssertEqual(goal.remainingAmount, 70000)
    }

    func testRemainingAmountNeverNegative() {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 150000)

        XCTAssertEqual(goal.remainingAmount, 0)
    }

    // MARK: - 達成判定テスト

    func testIsCompleted() {
        let completedGoal = SavingsGoal(name: "達成", targetAmount: 100000, currentAmount: 100000)
        let overdoneGoal = SavingsGoal(name: "超過", targetAmount: 100000, currentAmount: 150000)
        let incompletedGoal = SavingsGoal(name: "未達成", targetAmount: 100000, currentAmount: 50000)

        XCTAssertTrue(completedGoal.isCompleted)
        XCTAssertTrue(overdoneGoal.isCompleted)
        XCTAssertFalse(incompletedGoal.isCompleted)
    }

    func testIsOverdue() {
        let pastDeadline = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let futureDeadline = Calendar.current.date(byAdding: .day, value: 1, to: Date())!

        let overdueGoal = SavingsGoal(name: "期限切れ", targetAmount: 100000, currentAmount: 50000, deadline: pastDeadline)
        let notOverdueGoal = SavingsGoal(name: "期限内", targetAmount: 100000, currentAmount: 50000, deadline: futureDeadline)
        let completedOverdueGoal = SavingsGoal(name: "達成済み", targetAmount: 100000, currentAmount: 100000, deadline: pastDeadline)
        let noDeadlineGoal = SavingsGoal(name: "期限なし", targetAmount: 100000, currentAmount: 50000)

        XCTAssertTrue(overdueGoal.isOverdue)
        XCTAssertFalse(notOverdueGoal.isOverdue)
        XCTAssertFalse(completedOverdueGoal.isOverdue)
        XCTAssertFalse(noDeadlineGoal.isOverdue)
    }

    // MARK: - 金額操作テスト

    func testAddAmount() {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 10000)
        let originalUpdatedAt = goal.updatedAt

        Thread.sleep(forTimeInterval: 0.01)
        goal.addAmount(5000)

        XCTAssertEqual(goal.currentAmount, 15000)
        XCTAssertGreaterThan(goal.updatedAt, originalUpdatedAt)
    }

    func testSubtractAmount() {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 10000)

        goal.subtractAmount(3000)

        XCTAssertEqual(goal.currentAmount, 7000)
    }

    func testSubtractAmountNeverNegative() {
        let goal = SavingsGoal(name: "テスト", targetAmount: 100000, currentAmount: 10000)

        goal.subtractAmount(20000)

        XCTAssertEqual(goal.currentAmount, 0)
    }

    // MARK: - 永続化テスト

    func testSavingsGoalPersistence() throws {
        let goal = SavingsGoal(name: "マイホーム", targetAmount: 10000000, currentAmount: 1000000)
        modelContext.insert(goal)
        try modelContext.save()

        let descriptor = FetchDescriptor<SavingsGoal>()
        let goals = try modelContext.fetch(descriptor)

        XCTAssertEqual(goals.count, 1)
        XCTAssertEqual(goals.first?.name, "マイホーム")
        XCTAssertEqual(goals.first?.targetAmount, 10000000)
        XCTAssertEqual(goals.first?.currentAmount, 1000000)
    }
}
