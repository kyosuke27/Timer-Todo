import Foundation

/// 今日の画面で大きく表示する時間の種類
///
/// 画面には残り時間と経過時間のどちらか一方だけを表示し、タップで切り替える
enum TodayDisplayMode {
    /// 翌日の開始までの残り時間。起動時の表示
    case remaining
    /// 一日の開始からの経過時間
    case elapsed

    /// もう一方の表示
    ///
    /// タップ時の切り替え先。`remaining` なら `elapsed`、`elapsed` なら `remaining`
    var toggled: TodayDisplayMode {
        self == .remaining ? .elapsed : .remaining
    }
}

/// 今日の画面に表示する状態
///
/// `TodayScreen` はこの値だけを見て描画する。毎秒 `TodayScreenViewModel.state(at:)` で作り直す
struct TodayState {
    /// 現在の日付と時刻。画面上部の日付に使う
    let date: Date
    /// 一日の進捗。大きな数字とプログレスバーに使う
    let progress: TodayProgress
    /// 大きく表示する時間の種類
    let displayMode: TodayDisplayMode
    /// 背景や文字の色を決めるテーマカラー
    let themeColor: ThemeColor
}

/// 今日の画面で発生する操作
///
/// 画面からの操作はすべてこの型で `TodayScreenViewModel.onEvent(_:)` に渡す
enum TodayEvent {
    /// 画面が表示される直前。設定画面で変わったテーマカラーを読み直す
    case willAppear
    /// 残り時間と経過時間の表示を切り替え。画面のどこをタップしても発生
    case toggleDisplayMode
}

/// 今日の画面の状態を管理するViewModel
///
/// 役割は3つ
/// - 現在時刻から、画面に渡す `TodayState` を作る
/// - 画面の操作（`TodayEvent`）を受け取り、表示の種類を切り替える
/// - 画面の表示前にテーマカラーを読み直す
///
/// 時間の計算は `GetTodayProgressUseCase`、テーマカラーの取得は `GetThemeColorUseCase` に任せる
/// `@Published` の値が変わると、SwiftUI が画面を描き直す
@MainActor
final class TodayScreenViewModel: ObservableObject {
    /// 大きく表示する時間の種類
    ///
    /// 外からは読み取りのみ。変更は `onEvent(_:)` を通す
    @Published private(set) var displayMode: TodayDisplayMode = .remaining

    /// 現在のテーマカラー
    ///
    /// 生成時と `TodayEvent.willAppear` のときに読み込む
    @Published private(set) var themeColor: ThemeColor

    /// 一日の進捗を取得するユースケース
    private let getTodayProgress: GetTodayProgressUseCase
    /// 現在のテーマカラーを取得するユースケース
    private let getThemeColor: GetThemeColorUseCase

    /// ViewModelを生成し、現在のテーマカラーを読み込む
    /// - Parameters:
    ///   - getTodayProgress: 一日の進捗を取得するユースケース
    ///   - getThemeColor: 現在のテーマカラーを取得するユースケース
    init(getTodayProgress: GetTodayProgressUseCase, getThemeColor: GetThemeColorUseCase) {
        self.getTodayProgress = getTodayProgress
        self.getThemeColor = getThemeColor
        themeColor = getThemeColor()
    }

    /// 指定時点の表示状態を作成
    ///
    /// `TodayContainer` の `TimelineView` から毎秒呼ばれる
    /// カレンダーは端末の設定に追随する `.autoupdatingCurrent` を使うため、
    /// タイムゾーンを変えても次の更新から反映される
    ///
    /// - Parameter date: 更新の基準時刻
    /// - Returns: 今日の画面に表示する状態
    func state(at date: Date) -> TodayState {
        TodayState(
            date: date,
            progress: getTodayProgress(at: date, calendar: .autoupdatingCurrent),
            displayMode: displayMode,
            themeColor: themeColor
        )
    }

    /// 画面の操作を処理
    ///
    /// 画面の操作はすべてこの関数に集約し、`switch` で処理を振り分ける
    /// - Parameter event: 画面で発生した操作
    func onEvent(_ event: TodayEvent) {
        switch event {
        case .willAppear:
            themeColor = getThemeColor()
        case .toggleDisplayMode:
            displayMode = displayMode.toggled
        }
    }
}
