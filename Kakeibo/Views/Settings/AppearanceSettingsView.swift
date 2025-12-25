import SwiftUI

/// 外観設定画面
/// ダークモードとアクセントカラーの設定を行う
struct AppearanceSettingsView: View {
    @Bindable var viewModel: SettingsViewModel

    var body: some View {
        List {
            // MARK: - 外観モード設定

            Section {
                ForEach(AppearanceMode.allCases) { mode in
                    Button {
                        withAnimation {
                            viewModel.setAppearanceMode(mode)
                        }
                    } label: {
                        HStack {
                            Image(systemName: mode.icon)
                                .foregroundStyle(viewModel.appearanceMode == mode ? viewModel.currentAccentColor : .secondary)
                                .frame(width: 24)

                            Text(mode.displayName)
                                .foregroundStyle(.primary)

                            Spacer()

                            if viewModel.appearanceMode == mode {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(viewModel.currentAccentColor)
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                }
            } header: {
                Text("外観")
            } footer: {
                Text("システム設定を選択すると、デバイスの設定に従って自動的にライトモードとダークモードが切り替わります。")
            }

            // MARK: - アクセントカラー設定

            Section {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 60), spacing: 16)
                ], spacing: 16) {
                    ForEach(AccentColorOption.allCases) { colorOption in
                        ColorButton(
                            colorOption: colorOption,
                            isSelected: viewModel.accentColor == colorOption
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.setAccentColor(colorOption)
                            }
                        }
                    }
                }
                .padding(.vertical, 8)
            } header: {
                Text("アクセントカラー")
            } footer: {
                Text("アプリ全体で使用されるアクセントカラーを選択できます。")
            }

            // MARK: - プレビュー

            Section {
                VStack(spacing: 16) {
                    // ボタンプレビュー
                    HStack(spacing: 12) {
                        Button("プライマリ") {}
                            .buttonStyle(.borderedProminent)

                        Button("セカンダリ") {}
                            .buttonStyle(.bordered)

                        Button("ターシャリ") {}
                            .buttonStyle(.borderless)
                    }

                    // トグルプレビュー
                    Toggle("トグルスイッチ", isOn: .constant(true))

                    // プログレスビュープレビュー
                    HStack {
                        ProgressView(value: 0.7)
                        Text("70%")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
            } header: {
                Text("プレビュー")
            } footer: {
                Text("選択したアクセントカラーがUI要素にどのように適用されるかを確認できます。")
            }
        }
        .navigationTitle("外観")
        .navigationBarTitleDisplayMode(.inline)
        .tint(viewModel.currentAccentColor)
    }
}

// MARK: - Color Button

/// カラー選択ボタン
private struct ColorButton: View {
    let colorOption: AccentColorOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(colorOption.color)
                        .frame(width: 50, height: 50)

                    if isSelected {
                        Circle()
                            .strokeBorder(.white, lineWidth: 3)
                            .frame(width: 50, height: 50)

                        Image(systemName: "checkmark")
                            .foregroundStyle(.white)
                            .fontWeight(.bold)
                            .font(.title3)
                    }
                }

                Text(colorOption.displayName)
                    .font(.caption)
                    .foregroundStyle(isSelected ? colorOption.color : .secondary)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        AppearanceSettingsView(viewModel: SettingsViewModel())
    }
}
