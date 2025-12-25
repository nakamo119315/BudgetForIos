import SwiftUI

/// メモ入力時のサジェスト表示ビュー
struct SuggestionView: View {
    let suggestions: [String]
    let onSelect: (String) -> Void

    var body: some View {
        if !suggestions.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(suggestions, id: \.self) { suggestion in
                        Button {
                            onSelect(suggestion)
                        } label: {
                            Text(suggestion)
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(.systemGray5))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
            .frame(height: 44)
        }
    }
}

/// メモ入力フィールドとサジェストを組み合わせたビュー
struct MemoInputWithSuggestion: View {
    @Binding var memo: String
    let suggestions: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("メモ（任意）", text: $memo, axis: .vertical)
                .lineLimit(3...6)

            if !suggestions.isEmpty {
                Divider()

                SuggestionView(suggestions: suggestions) { selected in
                    memo = selected
                }
            }
        }
    }
}

#Preview {
    VStack {
        SuggestionView(
            suggestions: ["コンビニ", "コーヒー", "コストコ"],
            onSelect: { print("Selected: \($0)") }
        )

        Divider()

        List {
            Section("メモ") {
                MemoInputWithSuggestion(
                    memo: .constant("コン"),
                    suggestions: ["コンビニ", "コーヒー"]
                )
            }
        }
    }
}
