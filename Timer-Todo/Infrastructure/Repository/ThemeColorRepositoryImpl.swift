import Foundation

/// UserDefaultsに保存されたテーマカラーを読み取るリポジトリの実装
///
/// 設定画面が `TaskUserDefaults.saveThemeColor(type:)` で保存した値を読む
struct ThemeColorRepositoryImpl: ThemeColorRepository {
    /// 保存されているテーマカラーを取得
    /// - Returns: 保存値に対応するテーマカラー。対応する値がない場合は `.default`
    func fetchThemeColor() -> ThemeColor {
        ThemeColor(rawValue: TaskUserDefaults.getThemeColor()) ?? .default
    }
}
