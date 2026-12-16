import Foundation

/// 今日の画面に表示する状態
struct TodayState {
    /// 現在の日付と時刻
    let date: Date
    /// 一日の進捗
    let progress: TodayProgress
}

/// 現在時刻から今日の表示状態を生成
struct TodayScreenViewModel {
    /// 一日の進捗を取得するユースケース
    let getTodayProgress: GetTodayProgressUseCase

    /// その時点のカレンダー設定で表示状態を更新
    /// - Parameter date: 更新の基準時刻
    /// - Returns: 今日の画面に表示する状態
    func state(at date: Date) -> TodayState {
        TodayState(
            date: date,
            progress: getTodayProgress(at: date, calendar: .autoupdatingCurrent)
        )
    }
}
