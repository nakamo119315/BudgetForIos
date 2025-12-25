import SwiftUI

/// 設定画面
/// アプリの各種設定を管理するメイン画面
struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()

    var body: some View {
        NavigationStack {
            List {
                // MARK: - 外観設定

                Section {
                    NavigationLink {
                        AppearanceSettingsView(viewModel: viewModel)
                    } label: {
                        SettingRow(
                            icon: "paintbrush.fill",
                            iconColor: .purple,
                            title: "外観",
                            subtitle: viewModel.appearanceMode.displayName
                        )
                    }

                    NavigationLink {
                        SecuritySettingsView(viewModel: viewModel)
                    } label: {
                        SettingRow(
                            icon: viewModel.biometricType.iconName,
                            iconColor: .blue,
                            title: "セキュリティ",
                            subtitle: viewModel.biometricEnabled ? "\(viewModel.biometricTypeName)が有効" : "無効"
                        )
                    }

                } header: {
                    Text("設定")
                }

                // MARK: - アプリ情報

                Section {
                    HStack {
                        SettingRow(
                            icon: "info.circle.fill",
                            iconColor: .gray,
                            title: "バージョン",
                            subtitle: nil
                        )

                        Spacer()

                        Text(viewModel.versionText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Link(destination: URL(string: "https://github.com/yourusername/kakeibo")!) {
                        SettingRow(
                            icon: "link.circle.fill",
                            iconColor: viewModel.currentAccentColor,
                            title: "GitHubリポジトリ",
                            subtitle: nil
                        )
                    }

                } header: {
                    Text("アプリ情報")
                } footer: {
                    VStack(spacing: 8) {
                        Text("Kakeibo")
                            .font(.headline)

                        Text("シンプルで使いやすい家計簿アプリ")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)
                }

                // MARK: - クレジット

                Section {
                    VStack(alignment: .center, spacing: 8) {
                        Text("Made with")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        HStack(spacing: 4) {
                            Text("SwiftUI")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(viewModel.currentAccentColor)

                            Text("&")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text("SwiftData")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(viewModel.currentAccentColor)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("設定")
            .tint(viewModel.currentAccentColor)
        }
    }
}

// MARK: - Setting Row

/// 設定項目の行
private struct SettingRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(iconColor)
                .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)

                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
}
