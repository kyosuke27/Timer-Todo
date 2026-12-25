import Foundation

/// 全画面広告の表示条件の回帰テスト
@main
struct InterstitialChecks {
    /// 間隔と確率の境界を検証
    static func main() {
        let shouldShow = ShouldShowInterstitialUseCase()
        let now = Date(timeIntervalSince1970: 1_000_000)
        precondition(shouldShow(now: now, lastShownAt: nil, roll: 0.29))
        precondition(!shouldShow(now: now, lastShownAt: nil, roll: 0.3))
        precondition(!shouldShow(now: now, lastShownAt: now.addingTimeInterval(-179), roll: 0))
        precondition(shouldShow(now: now, lastShownAt: now.addingTimeInterval(-180), roll: 0))
        print("全画面広告の表示条件チェックに成功")
    }
}
