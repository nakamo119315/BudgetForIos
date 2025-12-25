import XCTest
import SwiftData
@testable import Kakeibo

final class IncomeTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([Income.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = modelContainer.mainContext
    }

    override func tearDownWithError() throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - 初期化テスト

    func testIncomeInitialization() {
        let income = Income(amount: 300000, memo: "給料", incomeType: "salary")

        XCTAssertEqual(income.amount, 300000)
        XCTAssertEqual(income.memo, "給料")
        XCTAssertEqual(income.incomeType, "salary")
        XCTAssertNotNil(income.id)
        XCTAssertNotNil(income.createdAt)
    }

    func testIncomeDefaultValues() {
        let income = Income(amount: 50000)

        XCTAssertEqual(income.memo, "")
        XCTAssertEqual(income.incomeType, "other")
    }

    // MARK: - バリデーションテスト

    func testValidAmount() {
        XCTAssertTrue(Income.isValidAmount(1))
        XCTAssertTrue(Income.isValidAmount(1000000))
    }

    func testInvalidAmount() {
        XCTAssertFalse(Income.isValidAmount(0))
        XCTAssertFalse(Income.isValidAmount(-1))
    }

    // MARK: - 更新テスト

    func testIncomeUpdate() {
        let income = Income(amount: 100000)
        let originalUpdatedAt = income.updatedAt

        Thread.sleep(forTimeInterval: 0.01)
        income.update(amount: 200000, memo: "昇給", incomeType: "salary")

        XCTAssertEqual(income.amount, 200000)
        XCTAssertEqual(income.memo, "昇給")
        XCTAssertEqual(income.incomeType, "salary")
        XCTAssertGreaterThan(income.updatedAt, originalUpdatedAt)
    }

    // MARK: - IncomeTypeEnum テスト

    func testIncomeTypeDisplayName() {
        XCTAssertEqual(Income.IncomeTypeEnum.salary.displayName, "給与")
        XCTAssertEqual(Income.IncomeTypeEnum.sidejob.displayName, "副業")
        XCTAssertEqual(Income.IncomeTypeEnum.investment.displayName, "投資")
        XCTAssertEqual(Income.IncomeTypeEnum.other.displayName, "その他")
    }

    func testIncomeTypeIconName() {
        XCTAssertEqual(Income.IncomeTypeEnum.salary.iconName, "briefcase.fill")
        XCTAssertEqual(Income.IncomeTypeEnum.sidejob.iconName, "person.fill")
        XCTAssertEqual(Income.IncomeTypeEnum.investment.iconName, "chart.line.uptrend.xyaxis")
        XCTAssertEqual(Income.IncomeTypeEnum.other.iconName, "dollarsign.circle.fill")
    }

    func testIncomeTypeDisplayNameFromInstance() {
        let salaryIncome = Income(amount: 300000, incomeType: "salary")
        let unknownIncome = Income(amount: 10000, incomeType: "unknown")

        XCTAssertEqual(salaryIncome.incomeTypeDisplayName, "給与")
        XCTAssertEqual(unknownIncome.incomeTypeDisplayName, "その他")
    }

    // MARK: - 表示ヘルパーテスト

    func testFormattedAmount() {
        let income = Income(amount: 123456)

        XCTAssertTrue(income.formattedAmount.contains("123,456") || income.formattedAmount.contains("123456"))
    }

    // MARK: - 永続化テスト

    func testIncomePersistence() throws {
        let income = Income(amount: 500000, memo: "ボーナス", incomeType: "salary")
        modelContext.insert(income)
        try modelContext.save()

        let descriptor = FetchDescriptor<Income>()
        let incomes = try modelContext.fetch(descriptor)

        XCTAssertEqual(incomes.count, 1)
        XCTAssertEqual(incomes.first?.amount, 500000)
        XCTAssertEqual(incomes.first?.memo, "ボーナス")
    }

    func testIncomeAllTypesCases() {
        let allTypes = Income.IncomeTypeEnum.allCases

        XCTAssertEqual(allTypes.count, 4)
        XCTAssertTrue(allTypes.contains(.salary))
        XCTAssertTrue(allTypes.contains(.sidejob))
        XCTAssertTrue(allTypes.contains(.investment))
        XCTAssertTrue(allTypes.contains(.other))
    }
}
