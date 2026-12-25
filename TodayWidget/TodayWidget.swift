import SwiftUI
import WidgetKit

/// タイムラインの1件分
struct TodayEntry: TimelineEntry {
    /// 表示を切り替える日時
    let date: Date
    /// 当日の区間
    let interval: ClosedRange<Date>

    /// 区間からエントリを作成
    /// - Parameter day: 一日の区間
    init(day: WidgetDay) {
        date = day.date
        interval = day.interval
    }
}

/// 一週間分の表示をまとめて渡すプロバイダー
///
/// 秒の更新はシステムのタイマー表示に任せ、エントリは午前0時の切り替えだけに使う
struct TodayProvider: TimelineProvider {
    /// 読み込み中の仮表示
    /// - Parameter context: 表示環境
    /// - Returns: 当日のエントリ
    func placeholder(in context: Context) -> TodayEntry {
        currentEntry()
    }

    /// ウィジェット追加画面の見本
    /// - Parameters:
    ///   - context: 表示環境
    ///   - completion: エントリの受け取り先
    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        completion(currentEntry())
    }

    /// 表示予定の作成
    /// - Parameters:
    ///   - context: 表示環境
    ///   - completion: タイムラインの受け取り先
    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        let days = WidgetDay.days(from: Date(), calendar: .autoupdatingCurrent, count: 7)
        completion(Timeline(entries: days.map(TodayEntry.init), policy: .atEnd))
    }

    /// 現在時刻のエントリ
    /// - Returns: 当日のエントリ
    private func currentEntry() -> TodayEntry {
        let now = Date()
        let day = WidgetDay.days(from: now, calendar: .autoupdatingCurrent, count: 1).first
        return TodayEntry(day: day ?? WidgetDay(date: now, interval: now...now))
    }
}

/// サイズごとの逆時計の表示
struct TodayWidgetView: View {
    /// 表示中のウィジェットの種類
    @Environment(\.widgetFamily) private var family
    /// 表示内容
    let entry: TodayEntry

    /// 種類に応じた画面
    var body: some View {
        switch family {
        case .accessoryInline:
            countdown
        case .accessoryCircular:
            // 一日の残りを円で表示
            ProgressView(timerInterval: entry.interval, countsDown: true) {
                Image(systemName: "hourglass")
            } currentValueLabel: {
                Image(systemName: "hourglass")
            }
            .progressViewStyle(.circular)
            .widgetBackground()
        default:
            VStack(alignment: .leading, spacing: 6) {
                Text("widget.remaining")
                    .font(.caption.weight(.semibold))
                countdown
                    .font(.system(size: family == .accessoryRectangular ? 22 : 32, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                // 残り時間に合わせて減るバー
                ProgressView(timerInterval: entry.interval, countsDown: true) {
                    EmptyView()
                } currentValueLabel: {
                    EmptyView()
                }
                .tint(.mint)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .widgetBackground()
        }
    }

    /// 翌日の午前0時までの自動カウントダウン
    private var countdown: Text {
        Text(timerInterval: entry.interval, countsDown: true)
    }
}

private extension View {
    /// OSに応じたウィジェット背景の指定
    /// - Returns: 背景を設定した画面
    @ViewBuilder
    func widgetBackground() -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(.background, for: .widget)
        } else {
            padding(8)
        }
    }
}

/// 今日の逆時計ウィジェット
struct TodayWidget: Widget {
    /// ホーム画面とロック画面の定義
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TodayCountdown", provider: TodayProvider()) { entry in
            TodayWidgetView(entry: entry)
        }
        .configurationDisplayName("widget.name")
        .description("widget.description")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

/// ウィジェット拡張の入口
@main
struct TodayWidgetBundle: WidgetBundle {
    /// 提供するウィジェット
    var body: some Widget {
        TodayWidget()
    }
}
