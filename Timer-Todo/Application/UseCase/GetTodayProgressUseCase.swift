import Foundation

/// 現地時間における一日の進捗
///
/// `GetTodayProgressUseCase` が返す計算結果
/// 画面はこの値を整形して表示するだけで、時間の計算は行わない
struct TodayProgress {
    /// 一日の開始（午前0時）から経過した秒数
    ///
    /// 小数点以下は切り捨て。0:00:00.9 は 0 秒
    let elapsedSeconds: Int
    /// 翌日の開始（次の午前0時）までに残っている秒数
    ///
    /// 小数点以下は切り上げ。23:59:59.1 は残り 1 秒
    let remainingSeconds: Int
    /// 一日のうち経過した割合
    ///
    /// 0 が一日の開始、1 が翌日の開始。プログレスバーにそのまま渡す
    let fraction: Double
}

/// 指定したカレンダーの一日を基準に、経過時間と残り時間を計算するユースケース
///
/// 一日の長さを 86,400 秒に固定せず、カレンダーが返す「その日」の区間を使う
/// そのため夏時間で 23 時間や 25 時間になる日でも、経過と残りの合計がその日の長さに一致する
///
/// 現在時刻とカレンダーを引数で受け取るので、固定した日時とタイムゾーンでテストできる
/// （`Tests/TodayProgressChecks.swift`）
struct GetTodayProgressUseCase {
    /// 指定時点の一日の進捗を取得
    ///
    /// `callAsFunction` のため、インスタンスを関数のように呼び出せる
    /// ```swift
    /// let progress = getTodayProgress(at: Date(), calendar: .autoupdatingCurrent)
    /// ```
    ///
    /// - Parameters:
    ///   - date: 計算対象の日時。通常は現在時刻
    ///   - calendar: 日付の境界とタイムゾーンを決めるカレンダー。通常は端末の設定に追随する `.autoupdatingCurrent`
    /// - Returns: 経過秒数・残り秒数・経過割合。カレンダーが一日の区間を返せない場合はすべて 0
    func callAsFunction(at date: Date, calendar: Calendar) -> TodayProgress {
        // その日の開始（start）と翌日の開始（end）を取得
        guard let day = calendar.dateInterval(of: .day, for: date) else {
            return TodayProgress(elapsedSeconds: 0, remainingSeconds: 0, fraction: 0)
        }

        // 一日の開始から指定時点までの秒数（小数を含む）
        let elapsed = date.timeIntervalSince(day.start)
        return TodayProgress(
            // 表示が先に進みすぎないよう経過は切り捨て
            elapsedSeconds: Int(elapsed.rounded(.down)),
            // 残りが 0 になるのは翌日の開始ちょうどだけにするため切り上げ
            remainingSeconds: Int(day.end.timeIntervalSince(date).rounded(.up)),
            // その日の実際の長さで割る
            fraction: elapsed / day.duration
        )
    }
}
