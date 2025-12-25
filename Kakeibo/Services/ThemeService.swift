import SwiftUI

/// テーマ管理サービス
/// アプリ全体のテーマ（ダークモード、アクセントカラー）を管理
@Observable
class ThemeService {
    static let shared = ThemeService()

    // MARK: - Properties

    /// 外観モード（system, light, dark）
    var appearanceMode: AppearanceMode {
        didSet {
            UserDefaults.standard.set(appearanceMode.rawValue, forKey: "appearanceMode")
        }
    }

    /// アクセントカラー
    var accentColor: AccentColorOption {
        didSet {
            UserDefaults.standard.set(accentColor.rawValue, forKey: "accentColor")
        }
    }

    // MARK: - Initialization

    private init() {
        // UserDefaults から設定を読み込み
        let appearanceModeString = UserDefaults.standard.string(forKey: "appearanceMode") ?? "system"
        self.appearanceMode = AppearanceMode(rawValue: appearanceModeString) ?? .system

        let accentColorString = UserDefaults.standard.string(forKey: "accentColor") ?? "blue"
        self.accentColor = AccentColorOption(rawValue: accentColorString) ?? .blue
    }

    // MARK: - Computed Properties

    /// 現在のカラースキーム（ColorScheme?）
    var colorScheme: ColorScheme? {
        switch appearanceMode {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }

    /// 現在のアクセントカラー（Color）
    var currentAccentColor: Color {
        accentColor.color
    }
}

// MARK: - Appearance Mode

/// 外観モード
enum AppearanceMode: String, CaseIterable, Identifiable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system:
            return "システム設定"
        case .light:
            return "ライト"
        case .dark:
            return "ダーク"
        }
    }

    var icon: String {
        switch self {
        case .system:
            return "circle.lefthalf.filled"
        case .light:
            return "sun.max"
        case .dark:
            return "moon"
        }
    }
}

// MARK: - Accent Color Options

/// アクセントカラーのオプション
enum AccentColorOption: String, CaseIterable, Identifiable {
    case blue = "blue"
    case purple = "purple"
    case pink = "pink"
    case red = "red"
    case orange = "orange"
    case yellow = "yellow"
    case green = "green"
    case teal = "teal"
    case indigo = "indigo"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .blue:
            return "ブルー"
        case .purple:
            return "パープル"
        case .pink:
            return "ピンク"
        case .red:
            return "レッド"
        case .orange:
            return "オレンジ"
        case .yellow:
            return "イエロー"
        case .green:
            return "グリーン"
        case .teal:
            return "ティール"
        case .indigo:
            return "インディゴ"
        }
    }

    var color: Color {
        switch self {
        case .blue:
            return .blue
        case .purple:
            return .purple
        case .pink:
            return .pink
        case .red:
            return .red
        case .orange:
            return .orange
        case .yellow:
            return .yellow
        case .green:
            return .green
        case .teal:
            return .teal
        case .indigo:
            return .indigo
        }
    }
}
