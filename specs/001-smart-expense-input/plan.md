# Implementation Plan: スマート支出入力

**Branch**: `001-smart-expense-input` | **Date**: 2025-12-25 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-smart-expense-input/spec.md`

## Summary

カスタマイズ性の高い家計簿iOSアプリを実装する。主な機能は：
- 基本的な支出入力（金額、カテゴリ、日付、メモ）
- テンプレートによる繰り返し入力の効率化
- 入力履歴からのサジェスト表示
- カスタムカテゴリの作成・管理

SwiftUIとSwiftDataを使用し、ローカルファーストのネイティブiOSアプリとして構築する。

## Technical Context

**Language/Version**: Swift 5.9+
**Primary Dependencies**: SwiftUI, SwiftData
**Storage**: SwiftData (ローカル永続化)
**Testing**: XCTest, Swift Testing
**Target Platform**: iOS 17.0+
**Project Type**: mobile (iOS single app)
**Performance Goals**: 起動から入力完了まで1分以内、サジェスト表示1秒以内
**Constraints**: オフライン完全対応、ローカル保存のみ
**Scale/Scope**: 個人利用、単一デバイス

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### I. Readable Code ✅

| Rule | Status | Implementation |
|------|--------|----------------|
| 意図を明確に表現する命名 | ✅ | `Expense`, `Category`, `Template` など明確なエンティティ名 |
| 単一責任の原則 | ✅ | View, ViewModel, Model を分離 |
| WHYを説明するコメント | ✅ | 複雑なロジック（サジェストアルゴリズム等）にコメント |
| ネスト最大3階層 | ✅ | SwiftUI の View 構造で遵守 |
| 定数化 | ✅ | デフォルトカテゴリ名等を定数として定義 |

### II. Dependency Integrity ✅

| Rule | Status | Implementation |
|------|--------|----------------|
| 一方向依存 | ✅ | View → ViewModel → Model → SwiftData |
| 循環依存禁止 | ✅ | レイヤー間の明確な分離で防止 |
| 明示的インポート | ✅ | ワイルドカード不使用 |
| 外部依存最小化 | ✅ | SwiftUI + SwiftData のみ（Apple純正） |

## Project Structure

### Documentation (this feature)

```text
specs/001-smart-expense-input/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output (N/A for local-only app)
└── tasks.md             # Phase 2 output (/speckit.tasks command)
```

### Source Code (repository root)

```text
Kakeibo/
├── App/
│   ├── KakeiboApp.swift          # App entry point
│   └── ContentView.swift         # Root navigation
├── Models/
│   ├── Expense.swift             # 支出エンティティ
│   ├── Category.swift            # カテゴリエンティティ
│   └── Template.swift            # テンプレートエンティティ
├── Views/
│   ├── ExpenseList/
│   │   ├── ExpenseListView.swift
│   │   └── ExpenseRowView.swift
│   ├── ExpenseInput/
│   │   ├── ExpenseInputView.swift
│   │   ├── CategoryPickerView.swift
│   │   └── SuggestionView.swift
│   ├── Template/
│   │   ├── TemplateListView.swift
│   │   └── TemplateRowView.swift
│   └── Category/
│       ├── CategoryListView.swift
│       └── CategoryEditView.swift
├── ViewModels/
│   ├── ExpenseListViewModel.swift
│   ├── ExpenseInputViewModel.swift
│   ├── TemplateViewModel.swift
│   └── CategoryViewModel.swift
├── Services/
│   ├── SuggestionService.swift   # サジェストロジック
│   └── DefaultDataService.swift  # 初期データ投入
└── Resources/
    └── Assets.xcassets

KakeiboTests/
├── Models/
│   ├── ExpenseTests.swift
│   ├── CategoryTests.swift
│   └── TemplateTests.swift
├── ViewModels/
│   ├── ExpenseInputViewModelTests.swift
│   └── SuggestionServiceTests.swift
└── Integration/
    └── DataPersistenceTests.swift
```

**Structure Decision**: iOS単体アプリとして構築。SwiftUI + SwiftData によるMVVM構成。
外部APIは使用しないため contracts/ ディレクトリは N/A。

## Complexity Tracking

> Constitution Check に違反はないため、このセクションは空。
