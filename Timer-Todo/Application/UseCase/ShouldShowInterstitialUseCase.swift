import Foundation

/// 全画面広告を表示するかを決めるユースケース
///
/// 前回の表示から3分以上たっているときに、30%の確率で表示する
struct ShouldShowInterstitialUseCase {
    /// 前回の表示からあける秒数
    private let minimumInterval: TimeInterval = 180
    /// 表示する確率
    private let probability = 0.3

    /// 表示するかを判定
    /// - Parameters:
    ///   - now: 現在の日時
    ///   - lastShownAt: 前回表示した日時。未表示なら `nil`
    ///   - roll: 0以上1未満の乱数。テストでは固定値を渡す
    /// - Returns: 表示する場合は `true`
    func callAsFunction(
        now: Date, lastShownAt: Date?, roll: Double = .random(in: 0..<1)
    ) -> Bool {
        if let lastShownAt, now.timeIntervalSince(lastShownAt) < minimumInterval {
            return false
        }
        return roll < probability
    }
}
