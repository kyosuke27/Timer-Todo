import Foundation

/// ウィジェットの日付区間の回帰テスト
@main
struct WidgetDayChecks {
    /// 日付の切り替えと夏時間を固定日時で検証
    static func main() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        let now = ISO8601DateFormatter().date(from: "2026-03-07T12:00:00-08:00")!
        let days = WidgetDay.days(from: now, calendar: calendar, count: 3)
        precondition(days.count == 3)
        precondition(days[0].date == now)
        precondition(days[1].date == days[0].interval.upperBound)
        precondition(days[1].interval.upperBound.timeIntervalSince(days[1].interval.lowerBound) == 82_800)
        print("ウィジェットの日付区間チェックに成功")
    }
}
