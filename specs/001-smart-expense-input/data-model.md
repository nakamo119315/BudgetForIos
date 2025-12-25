# Data Model: スマート支出入力

**Date**: 2025-12-25
**Feature**: 001-smart-expense-input
**Storage**: SwiftData

## Entity Relationship Diagram

```
┌─────────────────┐       ┌─────────────────┐
│    Category     │       │    Template     │
├─────────────────┤       ├─────────────────┤
│ id: UUID        │       │ id: UUID        │
│ name: String    │◄──────┤ name: String    │
│ displayOrder:Int│       │ defaultAmount:  │
│ isSystem: Bool  │       │   Int?          │
│ createdAt: Date │       │ memo: String    │
└────────┬────────┘       │ createdAt: Date │
         │                │ category:       │
         │                │   Category      │
         │                └─────────────────┘
         │
         │ 1:N
         ▼
┌─────────────────┐
│    Expense      │
├─────────────────┤
│ id: UUID        │
│ amount: Int     │
│ date: Date      │
│ memo: String    │
│ createdAt: Date │
│ updatedAt: Date │
│ category:       │
│   Category?     │
└─────────────────┘
```

## Entities

### Expense (支出)

ユーザーの消費活動1件を表す。

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | UUID | Yes | 一意識別子（自動生成） |
| amount | Int | Yes | 金額（1円以上、上限なし） |
| date | Date | Yes | 支出日（デフォルト: 今日） |
| memo | String | No | メモ（空文字列可） |
| createdAt | Date | Yes | 作成日時（自動設定） |
| updatedAt | Date | Yes | 更新日時（自動更新） |
| category | Category? | No | カテゴリへの参照（削除時はnil） |

**Validation Rules**:
- `amount >= 1` (1円以上の整数)
- `date` は未来日も許可（予定支出の記録用）
- `memo` は空文字列許可、最大長は制限なし

**SwiftData Model**:
```swift
@Model
final class Expense {
    var id: UUID
    var amount: Int
    var date: Date
    var memo: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .nullify)
    var category: Category?

    init(amount: Int, date: Date = .now, memo: String = "", category: Category? = nil) {
        self.id = UUID()
        self.amount = amount
        self.date = date
        self.memo = memo
        self.category = category
        self.createdAt = .now
        self.updatedAt = .now
    }
}
```

---

### Category (カテゴリ)

支出を分類するためのラベル。

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | UUID | Yes | 一意識別子（自動生成） |
| name | String | Yes | カテゴリ名（ユニーク） |
| displayOrder | Int | Yes | 表示順（昇順） |
| isSystem | Bool | Yes | システム定義フラグ |
| createdAt | Date | Yes | 作成日時 |

**Validation Rules**:
- `name` は空文字列不可、ユニーク
- `displayOrder >= 0`
- システムカテゴリ（isSystem = true）は名前変更可、削除不可

**Default Categories** (isSystem = true):
| name | displayOrder |
|------|--------------|
| 食費 | 0 |
| 交通費 | 1 |
| 日用品 | 2 |
| 娯楽 | 3 |
| その他 | 4 |

**Special Category**:
- 「未分類」カテゴリは作成しない
- カテゴリ削除時、関連する Expense の category は nil になる
- UI上では category == nil を「未分類」として表示

**SwiftData Model**:
```swift
@Model
final class Category {
    var id: UUID
    var name: String
    var displayOrder: Int
    var isSystem: Bool
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Expense.category)
    var expenses: [Expense]

    init(name: String, displayOrder: Int, isSystem: Bool = false) {
        self.id = UUID()
        self.name = name
        self.displayOrder = displayOrder
        self.isSystem = isSystem
        self.createdAt = .now
        self.expenses = []
    }
}
```

---

### Template (テンプレート)

繰り返し使う支出パターンの雛形。

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | UUID | Yes | 一意識別子（自動生成） |
| name | String | Yes | テンプレート名（ユニーク） |
| defaultAmount | Int? | No | デフォルト金額（nil可） |
| memo | String | No | メモ（空文字列可） |
| createdAt | Date | Yes | 作成日時 |
| category | Category | Yes | カテゴリへの参照 |

**Validation Rules**:
- `name` は空文字列不可、ユニーク
- `defaultAmount` が設定される場合は >= 1
- `category` は必須（テンプレートにはカテゴリが必要）

**SwiftData Model**:
```swift
@Model
final class Template {
    var id: UUID
    var name: String
    var defaultAmount: Int?
    var memo: String
    var createdAt: Date

    @Relationship(deleteRule: .nullify)
    var category: Category?

    init(name: String, category: Category, defaultAmount: Int? = nil, memo: String = "") {
        self.id = UUID()
        self.name = name
        self.category = category
        self.defaultAmount = defaultAmount
        self.memo = memo
        self.createdAt = .now
    }
}
```

## Relationships

| From | To | Type | Delete Rule |
|------|----|------|-------------|
| Expense | Category | Many-to-One | Nullify |
| Template | Category | Many-to-One | Nullify |
| Category | Expense | One-to-Many | (inverse) |

**Delete Behaviors**:
- Category 削除時: 関連する Expense, Template の category を nil に設定
- Expense 削除時: Category への影響なし
- Template 削除時: 過去の Expense への影響なし（テンプレートと Expense は直接関連しない）

## Indexes & Queries

### Primary Queries

| Query | Fields | Sort | Use Case |
|-------|--------|------|----------|
| 月別支出一覧 | date (year, month) | date DESC | ExpenseListView |
| カテゴリ一覧 | - | displayOrder ASC | CategoryPickerView |
| テンプレート一覧 | - | name ASC | TemplateListView |
| メモサジェスト | memo (prefix match) | 使用頻度 DESC | SuggestionView |

### SwiftData Predicates

```swift
// 月別支出取得
#Predicate<Expense> { expense in
    let calendar = Calendar.current
    let year = calendar.component(.year, from: expense.date)
    let month = calendar.component(.month, from: expense.date)
    return year == targetYear && month == targetMonth
}

// メモのプレフィックス検索（サジェスト用）
#Predicate<Expense> { expense in
    expense.memo.localizedStandardContains(prefix)
}
```

## Data Migration

### Initial Setup (First Launch)

1. Check if Category table is empty
2. If empty, create 5 default categories
3. Mark app as initialized in UserDefaults

```swift
func setupDefaultCategories(modelContext: ModelContext) {
    let descriptor = FetchDescriptor<Category>()
    let count = (try? modelContext.fetchCount(descriptor)) ?? 0

    guard count == 0 else { return }

    let defaults = [
        ("食費", 0), ("交通費", 1), ("日用品", 2), ("娯楽", 3), ("その他", 4)
    ]

    for (name, order) in defaults {
        let category = Category(name: name, displayOrder: order, isSystem: true)
        modelContext.insert(category)
    }
}
```

### Future Migrations

SwiftData handles schema migrations automatically for additive changes.
For breaking changes, implement `VersionedSchema` and `SchemaMigrationPlan`.
