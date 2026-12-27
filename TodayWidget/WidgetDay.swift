import Foundation

/// ウィジェットに表示する一日の区間
struct WidgetDay {
    /// この表示を使い始める日時
    let date: Date
    /// 当日の午前0時から翌日の午前0時まで
    let interval: ClosedRange<Date>

    /// 指定時点から数日分の区間を作成
    /// - Parameters:
    ///   - now: 作成の基準日時
    ///   - calendar: 日付の境界とタイムゾーンを決めるカレンダー
    ///   - count: 作成する日数
    /// - Returns: 先頭が当日、以降が翌日からの区間の配列
    static func days(from now: Date, calendar: Calendar, count: Int) -> [WidgetDay] {
        var days: [WidgetDay] = []
        var date = now
        for _ in 0..<count {
            // 夏時間の日も正しい長さになるよう、カレンダーから区間を取得
            guard let day = calendar.dateInterval(of: .day, for: date) else { break }
            days.append(WidgetDay(date: date, interval: day.start...day.end))
            // 次の表示は翌日の午前0時から
            date = day.end
        }
        return days
    }
}
