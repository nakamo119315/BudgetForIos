import SwiftUI
import LocalAuthentication

/// 設定画面のビューモデル
/// テーマ設定とセキュリティ設定を管理
@Observable
class SettingsViewModel {
    // MARK: - Services

    private let themeService = ThemeService.shared
    private let authService = AuthenticationService.shared

    // MARK: - Appearance Settings

    /// 外観モード
    var appearanceMode: AppearanceMode {
        get { themeService.appearanceMode }
        set { themeService.appearanceMode = newValue }
    }

    /// アクセントカラー
    var accentColor: AccentColorOption {
        get { themeService.accentColor }
        set { themeService.accentColor = newValue }
    }

    /// 現在のアクセントカラー（Color）
    var currentAccentColor: Color {
        themeService.currentAccentColor
    }

    // MARK: - Security Settings

    /// 生体認証が有効かどうか
    var biometricEnabled: Bool {
        get { authService.biometricEnabled }
        set { authService.setBiometricEnabled(newValue) }
    }

    /// 生体認証が利用可能かどうか
    var biometricAvailable: Bool {
        authService.checkBiometricAvailability().available
    }

    /// 生体認証の種類
    var biometricType: LABiometryType {
        authService.biometricType
    }

    /// 生体認証の種類名
    var biometricTypeName: String {
        authService.biometricTypeName
    }

    /// 最後のエラーメッセージ
    var lastError: String? {
        authService.lastError
    }

    // MARK: - App Information

    /// アプリバージョン
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "不明"
    }

    /// ビルドナンバー
    var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "不明"
    }

    /// バージョン表記（バージョン + ビルド番号）
    var versionText: String {
        "バージョン \(appVersion) (\(buildNumber))"
    }

    // MARK: - Methods

    /// 生体認証をテスト
    func testBiometricAuthentication() async -> Bool {
        await authService.authenticate(reason: "生体認証の動作を確認します")
    }

    /// 外観モードを変更
    func setAppearanceMode(_ mode: AppearanceMode) {
        appearanceMode = mode
    }

    /// アクセントカラーを変更
    func setAccentColor(_ color: AccentColorOption) {
        accentColor = color
    }

    /// 生体認証の有効/無効を切り替え
    func toggleBiometric(_ enabled: Bool) {
        biometricEnabled = enabled
    }
}
