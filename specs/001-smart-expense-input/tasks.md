# Tasks: スマート支出入力

**Input**: Design documents from `/specs/001-smart-expense-input/`
**Prerequisites**: plan.md, spec.md, data-model.md, research.md, quickstart.md

**Tests**: Tests are not explicitly requested in the feature specification. Test tasks are omitted.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3, US4)
- Include exact file paths in descriptions

## Path Conventions

- **iOS App**: `Kakeibo/` for source, `KakeiboTests/` for tests

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Xcode プロジェクト初期化と基本構造の作成

- [x] T001 Create Xcode project with SwiftUI and SwiftData in Kakeibo/
- [x] T002 [P] Create folder structure: App/, Models/, Views/, ViewModels/, Services/, Resources/ in Kakeibo/
- [x] T003 [P] Configure deployment target iOS 17.0+ in project settings
- [x] T004 [P] Create Assets.xcassets with app icon placeholder in Kakeibo/Resources/

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: 全ユーザーストーリーが依存するコアインフラストラクチャ

**⚠️ CRITICAL**: このフェーズが完了するまでユーザーストーリーの実装は開始不可

- [x] T005 Create Category model with SwiftData @Model in Kakeibo/Models/Category.swift
- [x] T006 Create Expense model with SwiftData @Model in Kakeibo/Models/Expense.swift
- [x] T007 Create DefaultDataService for initial category setup in Kakeibo/Services/DefaultDataService.swift
- [x] T008 Configure ModelContainer in KakeiboApp.swift for Expense, Category, Template
- [x] T009 Create ContentView with TabView navigation structure in Kakeibo/App/ContentView.swift

**Checkpoint**: Foundation ready - user story implementation can now begin

---

## Phase 3: User Story 1 - 基本的な支出入力 (Priority: P1) 🎯 MVP

**Goal**: ユーザーが金額、カテゴリ、日付、メモを入力して支出を記録できる

**Independent Test**: 支出を1件入力し、保存された内容が一覧に正しく表示されることを確認

### Implementation for User Story 1

- [x] T010 [P] [US1] Create ExpenseInputViewModel with validation logic in Kakeibo/ViewModels/ExpenseInputViewModel.swift
- [x] T011 [P] [US1] Create ExpenseListViewModel with monthly grouping in Kakeibo/ViewModels/ExpenseListViewModel.swift
- [x] T012 [US1] Create CategoryPickerView for category selection in Kakeibo/Views/ExpenseInput/CategoryPickerView.swift
- [x] T013 [US1] Create ExpenseInputView with amount, category, date, memo fields in Kakeibo/Views/ExpenseInput/ExpenseInputView.swift
- [x] T014 [US1] Add validation: amount >= 1, show error for invalid input in ExpenseInputViewModel
- [x] T015 [US1] Create ExpenseRowView for single expense display in Kakeibo/Views/ExpenseList/ExpenseRowView.swift
- [x] T016 [US1] Create ExpenseListView with monthly sections, date DESC order in Kakeibo/Views/ExpenseList/ExpenseListView.swift
- [x] T017 [US1] Add edit functionality: tap expense to open edit sheet in ExpenseListView
- [x] T018 [US1] Add delete functionality: swipe to delete expense in ExpenseListView
- [x] T019 [US1] Integrate ExpenseListView and ExpenseInputView in ContentView navigation

**Checkpoint**: User Story 1 完了 - 基本的な支出入力・表示・編集・削除が動作

---

## Phase 4: User Story 2 - テンプレートからの入力 (Priority: P2)

**Goal**: よく使う支出パターンをテンプレート保存し、ワンタップで入力開始

**Independent Test**: テンプレートを作成し、そのテンプレートから支出を入力できることを確認

### Implementation for User Story 2

- [x] T020 [US2] Create Template model with SwiftData @Model in Kakeibo/Models/Template.swift
- [x] T021 [US2] Update ModelContainer to include Template model in KakeiboApp.swift
- [x] T022 [US2] Create TemplateViewModel for template CRUD operations in Kakeibo/ViewModels/TemplateViewModel.swift
- [x] T023 [US2] Create TemplateRowView for single template display in Kakeibo/Views/Template/TemplateRowView.swift
- [x] T024 [US2] Create TemplateListView with template list and tap-to-use in Kakeibo/Views/Template/TemplateListView.swift
- [x] T025 [US2] Add "Save as Template" button in ExpenseInputView
- [x] T026 [US2] Create SaveTemplateSheet for template name input in Kakeibo/Views/Template/SaveTemplateSheet.swift
- [x] T027 [US2] Implement template-to-expense flow: tap template → prefill ExpenseInputView
- [x] T028 [US2] Add template name uniqueness validation in TemplateViewModel
- [x] T029 [US2] Add template edit and delete functionality in TemplateListView

**Checkpoint**: User Story 2 完了 - テンプレート作成・使用・編集・削除が動作

---

## Phase 5: User Story 3 - 入力履歴からのサジェスト (Priority: P3)

**Goal**: 過去の入力履歴に基づいてメモ欄に入力候補を表示

**Independent Test**: 過去に入力したメモと同じ文字を入力し始めるとサジェストが表示されることを確認

### Implementation for User Story 3

- [x] T030 [US3] Create SuggestionService with prefix matching logic in Kakeibo/Services/SuggestionService.swift
- [x] T031 [US3] Implement frequency-based sorting in SuggestionService (top 5 results)
- [x] T032 [US3] Create SuggestionView for displaying suggestion list in Kakeibo/Views/ExpenseInput/SuggestionView.swift
- [x] T033 [US3] Integrate SuggestionService into ExpenseInputViewModel
- [x] T034 [US3] Add SuggestionView below memo TextField in ExpenseInputView
- [x] T035 [US3] Implement tap-to-select: tap suggestion → fill memo field

**Checkpoint**: User Story 3 完了 - メモ入力時にサジェストが表示・選択可能

---

## Phase 6: User Story 4 - カテゴリのカスタマイズ (Priority: P4)

**Goal**: ユーザーが独自のカテゴリを追加・編集・削除できる

**Independent Test**: 新しいカテゴリを作成し、支出入力時にそのカテゴリを選択できることを確認

### Implementation for User Story 4

- [x] T036 [US4] Create CategoryViewModel for category CRUD operations in Kakeibo/ViewModels/CategoryViewModel.swift
- [x] T037 [US4] Create CategoryEditView for add/edit category form in Kakeibo/Views/Category/CategoryEditView.swift
- [x] T038 [US4] Create CategoryListView with category management UI in Kakeibo/Views/Category/CategoryListView.swift
- [x] T039 [US4] Add category name uniqueness validation in CategoryViewModel
- [x] T040 [US4] Implement system category protection (isSystem = true cannot be deleted)
- [x] T041 [US4] Handle category deletion: related expenses become "未分類" (category = nil)
- [x] T042 [US4] Add CategoryListView to settings/navigation in ContentView
- [x] T043 [US4] Implement displayOrder reordering with drag-and-drop in CategoryListView

**Checkpoint**: User Story 4 完了 - カテゴリのカスタマイズが動作

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: 全体的な改善とクロスカッティング

- [x] T044 [P] Add app launch default categories initialization via DefaultDataService
- [x] T045 [P] Add empty state views for ExpenseListView and TemplateListView
- [x] T046 [P] Verify 3-tap template input flow meets SC-001 success criteria
- [x] T047 [P] Verify 30-second new expense input meets SC-002 success criteria
- [x] T048 Run quickstart.md validation checklist
- [x] T049 Final code review for Constitution compliance (readable code, dependency integrity)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3-6)**: All depend on Foundational phase completion
  - User stories can proceed sequentially in priority order (P1 → P2 → P3 → P4)
  - Note: US2 depends on Category and Expense models from US1
  - Note: US3 depends on Expense data from US1
- **Polish (Phase 7)**: Depends on all user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Depends on US1 for Expense/Category models, but independently testable
- **User Story 3 (P3)**: Depends on US1 for Expense data, but independently testable
- **User Story 4 (P4)**: Can run in parallel with US2/US3 after Foundational - No story dependencies

### Within Each User Story

- ViewModels before Views (business logic first)
- Views depend on ViewModels and Models
- Integration tasks last

### Parallel Opportunities

- T002, T003, T004 can run in parallel (Setup phase)
- T010, T011 can run in parallel (US1 ViewModels)
- T044, T045, T046, T047 can run in parallel (Polish phase)

---

## Parallel Example: User Story 1

```bash
# Launch US1 ViewModels together:
Task: "Create ExpenseInputViewModel in Kakeibo/ViewModels/ExpenseInputViewModel.swift"
Task: "Create ExpenseListViewModel in Kakeibo/ViewModels/ExpenseListViewModel.swift"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test expense input/list/edit/delete independently
5. Build and run on simulator to verify

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → **MVP Ready!**
3. Add User Story 2 → Test template flow → Demo
4. Add User Story 3 → Test suggestion flow → Demo
5. Add User Story 4 → Test category management → Full Feature

### Sequential Strategy (Single Developer)

1. Phase 1 → Phase 2 → Phase 3 (US1) → MVP
2. Phase 4 (US2) → Phase 5 (US3) → Phase 6 (US4)
3. Phase 7 → Final validation

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- iOS 17.0+ required for SwiftData
