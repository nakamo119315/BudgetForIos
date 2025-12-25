# Research: スマート支出入力

**Date**: 2025-12-25
**Feature**: 001-smart-expense-input

## Technology Decisions

### 1. Data Persistence: SwiftData

**Decision**: SwiftData を使用

**Rationale**:
- iOS 17+ をターゲットとするため、最新のApple純正フレームワークを活用
- Core Data より宣言的でSwiftUIとの親和性が高い
- `@Model` マクロによりボイラープレートが大幅削減
- iCloud同期は本スコープ外だが、将来拡張時にシームレスに対応可能

**Alternatives considered**:
- Core Data: 成熟しているが、SwiftUI との統合がやや複雑
- Realm: サードパーティ依存が増える、Constitution の「外部依存最小化」に反する
- SQLite直接: 低レベルすぎ、開発効率が悪い

### 2. Architecture: MVVM

**Decision**: MVVM (Model-View-ViewModel) パターンを採用

**Rationale**:
- SwiftUI の `@Observable` マクロと自然に統合
- View と ビジネスロジックの分離により、テスタビリティ向上
- Constitution の「単一責任の原則」「一方向依存」に適合
- iOS開発の業界標準パターン

**Alternatives considered**:
- MVC: View と Controller の分離が曖昧になりやすい
- TCA (The Composable Architecture): 学習コストが高く、小規模アプリには過剰
- VIPER: モジュール数が多すぎ、シンプルなアプリには複雑すぎる

### 3. UI Framework: SwiftUI

**Decision**: SwiftUI のみ使用（UIKit 不使用）

**Rationale**:
- iOS 17+ ターゲットにより、SwiftUI の機能が十分成熟
- 宣言的UIにより開発速度向上
- プレビュー機能による迅速なUI開発
- Constitution の「読みやすいコード」に適合

**Alternatives considered**:
- UIKit: 成熟しているが、コード量が多い
- SwiftUI + UIKit hybrid: 複雑性が増す、必要なし

### 4. Suggestion Algorithm

**Decision**: ローカルの前方一致検索 + 使用頻度ソート

**Rationale**:
- シンプルで予測可能な動作
- パフォーマンス要件（1秒以内）を容易に達成
- ユーザーデータがローカルのみのため、複雑なアルゴリズムは不要

**Implementation approach**:
```swift
// メモ欄の過去入力をユニーク化し、頻度でソート
// 前方一致で最大5件を返す
func suggest(prefix: String, from expenses: [Expense]) -> [String]
```

**Alternatives considered**:
- 機械学習ベース: オーバーエンジニアリング、ローカルモデルの管理が複雑
- 全文検索: 前方一致で十分、複雑性不要

### 5. Default Categories

**Decision**: アプリ初回起動時に5つのデフォルトカテゴリを作成

**Categories**:
1. 食費
2. 交通費
3. 日用品
4. 娯楽
5. その他

**Rationale**:
- 仕様書の Assumptions に記載の通り
- ユーザーが即座に利用開始可能
- システムフラグで区別し、削除時の動作を制御

## iOS 17+ Specific Features

### SwiftData Integration

```swift
@Model
final class Expense {
    var amount: Int
    var date: Date
    var memo: String
    var createdAt: Date

    @Relationship var category: Category?
}
```

### Observable ViewModel

```swift
@Observable
final class ExpenseInputViewModel {
    var amount: Int = 0
    var selectedCategory: Category?
    var date: Date = .now
    var memo: String = ""

    var isValid: Bool {
        amount > 0 && selectedCategory != nil
    }
}
```

## Performance Considerations

| Metric | Target | Strategy |
|--------|--------|----------|
| App launch to input ready | < 1 min | Lazy loading, minimal init work |
| Suggestion display | < 1 sec | In-memory cache of recent memos |
| Save operation | Immediate | SwiftData auto-save |
| List scroll | 60 fps | LazyVStack, efficient diffing |

## Security & Privacy

- すべてのデータはデバイス上のみに保存
- iCloud同期は本スコープ外
- 生体認証・パスコード保護は本スコープ外（将来拡張可能）
- App Sandbox により他アプリからのアクセス不可

## Open Questions (Resolved)

| Question | Resolution |
|----------|------------|
| iOS minimum version | iOS 17.0+ (SwiftData 必須) |
| Data persistence | SwiftData |
| Architecture pattern | MVVM with @Observable |
| External dependencies | None (Apple frameworks only) |
