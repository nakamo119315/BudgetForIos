import Foundation
import LocalAuthentication

/// 生体認証サービス
/// Face ID / Touch ID を使った認証機能を提供
@Observable
class AuthenticationService {
    static let shared = AuthenticationService()

    // MARK: - Properties

    /// 生体認証が有効かどうか
    var biometricEnabled: Bool {
        didSet {
            UserDefaults.standard.set(biometricEnabled, forKey: "biometricEnabled")
        }
    }

    /// 認証済みかどうか
    var isAuthenticated: Bool = false

    /// 最後のエラーメッセージ
    var lastError: String?

    // MARK: - Initialization

    private init() {
        self.biometricEnabled = UserDefaults.standard.bool(forKey: "biometricEnabled")
    }

    // MARK: - Biometric Availability

    /// 生体認証が利用可能かどうかを確認
    /// - Returns: (利用可能か, 生体認証の種類, エラーメッセージ)
    func checkBiometricAvailability() -> (available: Bool, biometryType: LABiometryType, error: String?) {
        let context = LAContext()
        var error: NSError?

        let canEvaluate = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)

        if let error = error {
            return (false, .none, error.localizedDescription)
        }

        return (canEvaluate, context.biometryType, nil)
    }

    /// 生体認証の種類を取得
    var biometricType: LABiometryType {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        return context.biometryType
    }

    /// 生体認証の種類を表示名で取得
    var biometricTypeName: String {
        switch biometricType {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        case .opticID:
            return "Optic ID"
        case .none:
            return "生体認証"
        @unknown default:
            return "生体認証"
        }
    }

    // MARK: - Authentication

    /// 生体認証を実行
    /// - Parameter reason: 認証理由（ユーザーに表示される）
    /// - Returns: 認証成功したかどうか
    func authenticate(reason: String = "家計簿を開くには認証が必要です") async -> Bool {
        let context = LAContext()
        var error: NSError?

        // 生体認証が利用可能か確認
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            if let error = error {
                await MainActor.run {
                    self.lastError = error.localizedDescription
                }
            }
            return false
        }

        // 認証を実行
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )

            await MainActor.run {
                self.isAuthenticated = success
                if success {
                    self.lastError = nil
                }
            }

            return success
        } catch let error {
            await MainActor.run {
                self.isAuthenticated = false
                self.lastError = error.localizedDescription
            }
            return false
        }
    }

    /// 認証状態をリセット（アプリをバックグラウンドに移動した時などに使用）
    func resetAuthentication() {
        isAuthenticated = false
        lastError = nil
    }

    // MARK: - Settings

    /// 生体認証の有効/無効を切り替え
    /// - Parameter enabled: 有効にするかどうか
    func setBiometricEnabled(_ enabled: Bool) {
        biometricEnabled = enabled

        // 無効にした場合は認証状態をリセット
        if !enabled {
            resetAuthentication()
        }
    }
}

// MARK: - LABiometryType Extension

extension LABiometryType {
    /// 生体認証の種類を表示用の文字列に変換
    var displayName: String {
        switch self {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        case .opticID:
            return "Optic ID"
        case .none:
            return "なし"
        @unknown default:
            return "不明"
        }
    }

    /// 生体認証の種類に応じたアイコン名
    var iconName: String {
        switch self {
        case .faceID:
            return "faceid"
        case .touchID:
            return "touchid"
        case .opticID:
            return "opticid"
        case .none:
            return "lock"
        @unknown default:
            return "lock"
        }
    }
}
