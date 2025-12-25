<!--
SYNC IMPACT REPORT
==================
Version change: N/A → 1.0.0
Modified principles: N/A (initial constitution)
Added sections:
  - I. Readable Code
  - II. Dependency Integrity
  - Code Quality Standards
  - Development Workflow
  - Governance
Removed sections: N/A
Templates requiring updates:
  - .specify/templates/plan-template.md: ✅ Compatible (Constitution Check section)
  - .specify/templates/spec-template.md: ✅ Compatible
  - .specify/templates/tasks-template.md: ✅ Compatible
  - .specify/templates/checklist-template.md: ✅ Compatible
  - .specify/templates/agent-file-template.md: ✅ Compatible
Follow-up TODOs: None
-->

# Kakeibo Constitution

## Core Principles

### I. Readable Code

コードは書く時間より読まれる時間の方が圧倒的に長い。読みやすさを最優先とする。

**Non-negotiable rules:**

- 変数名・関数名は意図を明確に表現する名前を使用する（略語・暗号的な名前は禁止）
- 関数は単一責任の原則に従い、1つの関数は1つのことだけを行う
- 複雑なロジックには適切なコメントを付与する（WHYを説明する）
- ネストは最大3階層までとし、それ以上は早期リターンまたは関数抽出で対応する
- マジックナンバー・マジックストリングは定数として定義する

**Rationale:** 保守性の高いコードベースを維持し、将来の開発者（自分自身を含む）が
素早くコードを理解し変更できるようにするため。

### II. Dependency Integrity

依存関係は常に一方向とし、循環依存を絶対に作らない。

**Non-negotiable rules:**

- モジュール間の依存は上位層から下位層への一方向のみ許可する
- 循環依存（A→B→A）は発見次第、即座に修正する
- 依存関係の追加時は既存のアーキテクチャとの整合性を確認する
- インポート文は明示的に記述し、ワイルドカードインポートは避ける
- 外部ライブラリへの依存は必要最小限に抑え、追加時は理由を明記する

**Rationale:** 依存関係の健全性はコードベースの長期的な保守性に直結する。
循環依存はテスト困難・リファクタリング困難の原因となり、技術的負債を増大させる。

## Code Quality Standards

コード品質を維持するための追加基準。

**Standards:**

- ファイルサイズは原則300行以下を目安とする（超える場合は分割を検討）
- 関数サイズは原則30行以下を目安とする
- パラメータ数は原則4つ以下とし、多い場合はオブジェクトにまとめる
- 同じコードの重複は3回以上で抽出を検討する（DRY原則）
- エラーハンドリングは適切に行い、サイレントに失敗させない

## Development Workflow

開発時のワークフロー規定。

**Process:**

- 新機能追加・バグ修正前に既存コードを十分に理解する
- 変更は最小限に留め、関係ない箇所の「ついで」の修正は避ける
- コミットは論理的な単位で小さく行う
- レビュー可能な差分サイズを意識する

## Governance

本Constitution は全ての開発作業において最上位の指針として機能する。

**Amendment procedure:**

1. Constitution の変更提案は明文化して記録する
2. 変更は既存コードへの影響を評価した上で適用する
3. バージョン番号を更新し、変更履歴を残す

**Versioning policy:**

- MAJOR: 原則の削除・根本的な再定義
- MINOR: 新しい原則・セクションの追加
- PATCH: 文言の修正・明確化

**Compliance:**

- すべてのコード変更は本 Constitution の原則に準拠すること
- 原則に違反する場合は、正当な理由と代替案を明記すること

**Version**: 1.0.0 | **Ratified**: 2025-12-25 | **Last Amended**: 2025-12-25
