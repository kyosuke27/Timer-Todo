import Foundation

/// 現地時間における一日の進捗
struct TodayProgress {
    /// 一日の開始から経過した秒数
    let elapsedSeconds: Int
    /// 翌日の開始までに残っている秒数
    let remainingSeconds: Int
    /// 0〜1の経過割合
    let fraction: Double
}

/// 指定したカレンダーの一日を基準に経過時間と残り時間を計算
struct GetTodayProgressUseCase {
    /// 指定時点の一日の進捗を取得
    /// - Parameters:
    ///   - date: 計算対象の日時
    ///   - calendar: 日付境界とタイムゾーンを決めるカレンダー
    /// - Returns: 一日の進捗
    func callAsFunction(at date: Date, calendar: Calendar) -> TodayProgress {
        guard let day = calendar.dateInterval(of: .day, for: date) else {
            return TodayProgress(elapsedSeconds: 0, remainingSeconds: 0, fraction: 0)
        }

        let elapsed = date.timeIntervalSince(day.start)
        return TodayProgress(
            elapsedSeconds: Int(elapsed.rounded(.down)),
            remainingSeconds: Int(day.end.timeIntervalSince(date).rounded(.up)),
            fraction: elapsed / day.duration
        )
    }
}
