import SwiftUI

/// テンプレート一覧の1行を表示するビュー
struct TemplateRowView: View {
    let template: Template

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                // テンプレート名
                Text(template.name)
                    .font(.headline)

                // カテゴリ名
                Text(template.categoryName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                // メモ（存在する場合のみ）
                if !template.memo.isEmpty {
                    Text(template.memo)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }

            Spacer()

            // デフォルト金額（設定されている場合のみ）
            if let formattedAmount = template.formattedDefaultAmount {
                Text(formattedAmount)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let category = Category(name: "食費", displayOrder: 0, isSystem: true)
    let template = Template(
        name: "朝のコーヒー",
        category: category,
        defaultAmount: 350,
        memo: "スタバで"
    )

    List {
        TemplateRowView(template: template)
    }
}
