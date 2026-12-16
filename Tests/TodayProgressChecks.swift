import Foundation

/// Xcodeのテストターゲットに依存しない時間計算の回帰テスト
@main
struct TodayProgressChecks {
    /// 日付の境界と夏時間を固定日時で検証
    static func main() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        check("2026-12-06T00:00:00+09:00", calendar, elapsed: 0, remaining: 86_400)
        check("2026-12-06T12:00:00+09:00", calendar, elapsed: 43_200, remaining: 43_200)
        check("2026-12-06T23:59:59+09:00", calendar, elapsed: 86_399, remaining: 1)
        check("2026-12-07T00:00:00+09:00", calendar, elapsed: 0, remaining: 86_400)

        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        check("2026-03-08T12:00:00-07:00", calendar, elapsed: 39_600, remaining: 43_200)
        check("2026-11-01T12:00:00-08:00", calendar, elapsed: 46_800, remaining: 43_200)
        print("6件の時間計算チェックに成功")
    }

    /// 指定日時の経過時間・残り時間・割合が期待値と一致することを確認
    /// - Parameters:
    ///   - timestamp: ISO 8601形式の日時
    ///   - calendar: 日付境界を決めるカレンダー
    ///   - elapsed: 経過秒数の期待値
    ///   - remaining: 残り秒数の期待値
    private static func check(_ timestamp: String, _ calendar: Calendar, elapsed: Int, remaining: Int) {
        let date = ISO8601DateFormatter().date(from: timestamp)!
        let progress = GetTodayProgressUseCase()(at: date, calendar: calendar)
        precondition(progress.elapsedSeconds == elapsed, timestamp)
        precondition(progress.remainingSeconds == remaining, timestamp)
        precondition(abs(progress.fraction - Double(elapsed) / Double(elapsed + remaining)) < 0.000001, timestamp)
    }
}
