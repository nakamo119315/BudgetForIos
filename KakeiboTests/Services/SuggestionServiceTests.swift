import XCTest
import SwiftData
@testable import Kakeibo

final class SuggestionServiceTests: XCTestCase {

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

    // MARK: - プレフィックスサジェストテスト

    func testSuggestWithEmptyPrefix() {
        let expenses = [Expense(amount: 1000, memo: "ランチ")]
        let suggestions = SuggestionService.suggest(prefix: "", from: expenses)

        XCTAssertTrue(suggestions.isEmpty)
    }

    func testSuggestWithMatchingPrefix() {
        let expenses = [
            Expense(amount: 1000, memo: "ランチ - イタリアン"),
            Expense(amount: 800, memo: "ランチ - 和食"),
            Expense(amount: 500, memo: "ラーメン")
        ]

        let suggestions = SuggestionService.suggest(prefix: "ランチ", from: expenses)

        XCTAssertEqual(suggestions.count, 2)
        XCTAssertTrue(suggestions.contains("ランチ - イタリアン"))
        XCTAssertTrue(suggestions.contains("ランチ - 和食"))
    }

    func testSuggestExcludesExactMatch() {
        let expenses = [
            Expense(amount: 1000, memo: "ランチ"),
            Expense(amount: 800, memo: "ランチ定食")
        ]

        let suggestions = SuggestionService.suggest(prefix: "ランチ", from: expenses)

        XCTAssertEqual(suggestions.count, 1)
        XCTAssertEqual(suggestions.first, "ランチ定食")
    }

    func testSuggestExcludesEmptyMemos() {
        let expenses = [
            Expense(amount: 1000, memo: ""),
            Expense(amount: 800, memo: "コーヒー")
        ]

        let suggestions = SuggestionService.suggest(prefix: "コ", from: expenses)

        XCTAssertEqual(suggestions.count, 1)
        XCTAssertEqual(suggestions.first, "コーヒー")
    }

    func testSuggestIsCaseInsensitive() {
        let expenses = [
            Expense(amount: 1000, memo: "Coffee Shop"),
            Expense(amount: 800, memo: "COFFEE BREAK")
        ]

        let suggestions = SuggestionService.suggest(prefix: "coffee", from: expenses)

        XCTAssertEqual(suggestions.count, 2)
    }

    func testSuggestLimitedToFiveResults() {
        var expenses: [Expense] = []
        for i in 1...10 {
            expenses.append(Expense(amount: 100 * i, memo: "テスト\(i)"))
        }

        let suggestions = SuggestionService.suggest(prefix: "テスト", from: expenses)

        XCTAssertEqual(suggestions.count, 5)
    }

    func testSuggestSortedByFrequency() {
        let expenses = [
            Expense(amount: 1000, memo: "コンビニA"),
            Expense(amount: 1000, memo: "コンビニB"),
            Expense(amount: 1000, memo: "コンビニB"),
            Expense(amount: 1000, memo: "コンビニC"),
            Expense(amount: 1000, memo: "コンビニC"),
            Expense(amount: 1000, memo: "コンビニC")
        ]

        let suggestions = SuggestionService.suggest(prefix: "コンビニ", from: expenses)

        XCTAssertEqual(suggestions.count, 3)
        XCTAssertEqual(suggestions[0], "コンビニC")  // 3回
        XCTAssertEqual(suggestions[1], "コンビニB")  // 2回
        XCTAssertEqual(suggestions[2], "コンビニA")  // 1回
    }

    // MARK: - カテゴリベースサジェストテスト

    func testSuggestByCategoryWithNilCategory() {
        let expenses = [Expense(amount: 1000, memo: "テスト")]
        let suggestions = SuggestionService.suggestByCategory(nil, from: expenses)

        XCTAssertTrue(suggestions.isEmpty)
    }

    func testSuggestByCategoryFiltersCorrectly() throws {
        let foodCategory = Category(name: "食費", displayOrder: 0)
        let transportCategory = Category(name: "交通費", displayOrder: 1)
        modelContext.insert(foodCategory)
        modelContext.insert(transportCategory)

        let expense1 = Expense(amount: 1000, memo: "ランチ", category: foodCategory)
        let expense2 = Expense(amount: 800, memo: "ディナー", category: foodCategory)
        let expense3 = Expense(amount: 500, memo: "電車", category: transportCategory)
        modelContext.insert(expense1)
        modelContext.insert(expense2)
        modelContext.insert(expense3)
        try modelContext.save()

        let suggestions = SuggestionService.suggestByCategory(foodCategory, from: [expense1, expense2, expense3])

        XCTAssertEqual(suggestions.count, 2)
        XCTAssertTrue(suggestions.contains("ランチ"))
        XCTAssertTrue(suggestions.contains("ディナー"))
    }

    func testSuggestByCategoryExcludesEmptyMemos() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let expense1 = Expense(amount: 1000, memo: "", category: category)
        let expense2 = Expense(amount: 800, memo: "ランチ", category: category)
        modelContext.insert(expense1)
        modelContext.insert(expense2)
        try modelContext.save()

        let suggestions = SuggestionService.suggestByCategory(category, from: [expense1, expense2])

        XCTAssertEqual(suggestions.count, 1)
        XCTAssertEqual(suggestions.first, "ランチ")
    }

    func testSuggestByCategorySortedByFrequency() throws {
        let category = Category(name: "食費", displayOrder: 0)
        modelContext.insert(category)

        let expense1 = Expense(amount: 1000, memo: "ラーメン", category: category)
        let expense2 = Expense(amount: 1000, memo: "ランチ", category: category)
        let expense3 = Expense(amount: 1000, memo: "ランチ", category: category)
        modelContext.insert(expense1)
        modelContext.insert(expense2)
        modelContext.insert(expense3)
        try modelContext.save()

        let suggestions = SuggestionService.suggestByCategory(category, from: [expense1, expense2, expense3])

        XCTAssertEqual(suggestions.first, "ランチ")  // 2回
    }
}
