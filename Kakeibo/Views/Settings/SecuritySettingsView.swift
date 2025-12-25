import SwiftUI
import LocalAuthentication

/// セキュリティ設定画面
/// Face ID / Touch ID の設定を行う
struct SecuritySettingsView: View {
    @Bindable var viewModel: SettingsViewModel
    @State private var showingBiometricAlert = false
    @State private var alertMessage = ""
    @State private var isTesting = false

    var body: some View {
        List {
            // MARK: - 生体認証設定

            Section {
                if viewModel.biometricAvailable {
                    // 生体認証が利用可能な場合
                    Toggle(isOn: Binding(
                        get: { viewModel.biometricEnabled },
                        set: { newValue in
                            if newValue {
                                // 有効にする前に認証をテスト
                                Task {
                                    isTesting = true
                                    let success = await viewModel.testBiometricAuthentication()
                                    isTesting = false

                                    if success {
                                        viewModel.toggleBiometric(true)
                                        alertMessage = "\(viewModel.biometricTypeName)が有効になりました。"
                                    } else {
                                        alertMessage = viewModel.lastError ?? "認証に失敗しました。"
                                    }
                                    showingBiometricAlert = true
                                }
                            } else {
                                // 無効にする
                                viewModel.toggleBiometric(false)
                                alertMessage = "\(viewModel.biometricTypeName)が無効になりました。"
                                showingBiometricAlert = true
                            }
                        }
                    )) {
                        HStack {
                            Image(systemName: viewModel.biometricType.iconName)
                                .foregroundStyle(viewModel.currentAccentColor)
                                .frame(width: 24)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(viewModel.biometricTypeName)
                                    .font(.body)

                                Text("アプリ起動時に認証を要求")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .disabled(isTesting)

                    // テストボタン
                    if viewModel.biometricEnabled {
                        Button {
                            Task {
                                isTesting = true
                                let success = await viewModel.testBiometricAuthentication()
                                isTesting = false

                                if success {
                                    alertMessage = "認証に成功しました。"
                                } else {
                                    alertMessage = viewModel.lastError ?? "認証に失敗しました。"
                                }
                                showingBiometricAlert = true
                            }
                        } label: {
                            HStack {
                                Image(systemName: "checkmark.shield")
                                    .foregroundStyle(viewModel.currentAccentColor)
                                    .frame(width: 24)

                                Text("認証をテスト")

                                Spacer()

                                if isTesting {
                                    ProgressView()
                                }
                            }
                        }
                        .disabled(isTesting)
                    }

                } else {
                    // 生体認証が利用不可の場合
                    HStack {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundStyle(.orange)
                            .frame(width: 24)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("生体認証が利用できません")
                                .font(.body)

                            Text("このデバイスでは生体認証がサポートされていないか、設定されていません。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

            } header: {
                Text("生体認証")
            } footer: {
                if viewModel.biometricAvailable {
                    Text("\(viewModel.biometricTypeName)を有効にすると、アプリを起動するたびに認証が必要になります。これにより家計簿のデータを保護できます。")
                } else {
                    Text("生体認証を使用するには、デバイスの設定で\(viewModel.biometricTypeName)をセットアップしてください。")
                }
            }

            // MARK: - セキュリティ情報

            Section {
                InfoRow(
                    icon: "lock.shield",
                    title: "データの保護",
                    description: "すべてのデータはデバイス内に安全に保存されます",
                    accentColor: viewModel.currentAccentColor
                )

                InfoRow(
                    icon: "icloud.slash",
                    title: "プライバシー",
                    description: "データは外部に送信されません",
                    accentColor: viewModel.currentAccentColor
                )

                InfoRow(
                    icon: "checkmark.seal",
                    title: "ローカルストレージ",
                    description: "SwiftDataを使用してローカルに保存",
                    accentColor: viewModel.currentAccentColor
                )

            } header: {
                Text("セキュリティについて")
            }
        }
        .navigationTitle("セキュリティ")
        .navigationBarTitleDisplayMode(.inline)
        .tint(viewModel.currentAccentColor)
        .alert("生体認証", isPresented: $showingBiometricAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
}

// MARK: - Info Row

/// 情報表示行
private struct InfoRow: View {
    let icon: String
    let title: String
    let description: String
    let accentColor: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(accentColor)
                .frame(width: 24)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body)

                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SecuritySettingsView(viewModel: SettingsViewModel())
    }
}
