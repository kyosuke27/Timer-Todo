import Foundation

/// 現在のテーマカラーを取得するユースケース
///
/// 画面はこのユースケースを通してテーマカラーを受け取り、保存先には直接触れない
struct GetThemeColorUseCase {
    /// テーマカラーの保存先
    private let repository: any ThemeColorRepository

    /// ユースケースを生成
    /// - Parameter repository: テーマカラーの保存先
    init(repository: any ThemeColorRepository) {
        self.repository = repository
    }

    /// 現在のテーマカラーを取得
    ///
    /// `callAsFunction` のため、`getThemeColor()` のように関数として呼び出せる
    /// - Returns: 利用者が設定画面で選んだテーマカラー
    func callAsFunction() -> ThemeColor {
        repository.fetchThemeColor()
    }
}
