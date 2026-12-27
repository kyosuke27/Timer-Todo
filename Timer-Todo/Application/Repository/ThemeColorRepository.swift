import Foundation

/// テーマカラーの保存先を読み書きするリポジトリ
///
/// 保存方法（UserDefaultsなど）を隠し、UseCaseからは「今のテーマカラー」だけを扱えるようにする
protocol ThemeColorRepository {
    /// 保存されているテーマカラーを取得
    /// - Returns: 利用者が設定画面で選んだテーマカラー。未設定や不正な値の場合は `.default`
    func fetchThemeColor() -> ThemeColor
}
