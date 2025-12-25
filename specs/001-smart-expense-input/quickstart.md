# Quickstart: Kakeibo アプリ

**Date**: 2025-12-25
**Feature**: 001-smart-expense-input

## Prerequisites

- macOS 14.0+ (Sonoma)
- Xcode 15.0+
- iOS 17.0+ シミュレーターまたは実機

## Setup

### 1. プロジェクト作成

```bash
# Xcode で新規プロジェクト作成
# Template: App
# Interface: SwiftUI
# Language: Swift
# Storage: SwiftData (チェック)
# Product Name: Kakeibo
# Bundle Identifier: com.yourname.kakeibo
```

### 2. プロジェクト構造の作成

```bash
# Xcode のプロジェクトナビゲータで以下のグループを作成
Kakeibo/
├── App/
├── Models/
├── Views/
│   ├── ExpenseList/
│   ├── ExpenseInput/
│   ├── Template/
│   └── Category/
├── ViewModels/
├── Services/
└── Resources/
```

### 3. Deployment Target 設定

1. プロジェクト設定を開く
2. "Minimum Deployments" を `iOS 17.0` に設定

## Running the App

### シミュレーターで実行

1. Xcode でプロジェクトを開く
2. スキームを選択（例: iPhone 15 Pro）
3. `Cmd + R` で実行

### 実機で実行

1. iPhone を Mac に接続
2. デバイスを選択
3. 開発者署名を設定（Signing & Capabilities）
4. `Cmd + R` で実行

## Testing

### ユニットテスト実行

```bash
# Xcode から
Cmd + U

# または CLI から
xcodebuild test -scheme Kakeibo -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

### UI テスト実行

```bash
xcodebuild test -scheme KakeiboUITests -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## Key User Flows

### 1. 支出を記録する

1. アプリを起動
2. 「+」ボタンをタップ
3. 金額を入力（例: 500）
4. カテゴリを選択（例: 食費）
5. 日付を確認（デフォルト: 今日）
6. メモを入力（任意）
7. 「保存」をタップ
8. → 支出一覧に新しい記録が表示される

### 2. テンプレートを作成する

1. 支出入力画面で内容を入力
2. 「テンプレートとして保存」をタップ
3. テンプレート名を入力（例: 朝のコーヒー）
4. 「保存」をタップ
5. → テンプレート一覧に追加される

### 3. テンプレートから入力する

1. テンプレート一覧を開く
2. 使用したいテンプレートをタップ
3. 金額を確認・変更
4. 「保存」をタップ
5. → 支出が記録される

### 4. カテゴリを追加する

1. 設定 → カテゴリ管理を開く
2. 「+」ボタンをタップ
3. カテゴリ名を入力（例: ペット）
4. 「保存」をタップ
5. → カテゴリ一覧に追加される

## Validation Checklist

開発中に以下を確認:

- [ ] 金額0円以下で保存を試みるとエラーが表示される
- [ ] 金額なしで保存を試みるとエラーが表示される
- [ ] メモなしで保存できる
- [ ] 支出一覧が月別にグループ化されている
- [ ] 各月内で日付の新しい順に並んでいる
- [ ] テンプレートから支出を作成できる
- [ ] 過去のメモがサジェストされる
- [ ] カスタムカテゴリを追加できる
- [ ] デフォルトカテゴリは削除できない
- [ ] カテゴリ削除時、関連する支出は「未分類」になる

## Troubleshooting

### SwiftData エラー

**症状**: `Failed to find a currently active container`

**解決策**:
```swift
// KakeiboApp.swift で ModelContainer を正しく設定
@main
struct KakeiboApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Expense.self, Category.self, Template.self])
    }
}
```

### プレビューが動かない

**症状**: SwiftUI プレビューでクラッシュ

**解決策**:
```swift
// プレビュー用の ModelContainer を作成
#Preview {
    ExpenseListView()
        .modelContainer(for: [Expense.self, Category.self, Template.self], inMemory: true)
}
```

## Next Steps

1. `/speckit.tasks` を実行してタスク一覧を生成
2. Phase 1 (Setup) から順に実装開始
3. 各ユーザーストーリー完了後にテストを実行
