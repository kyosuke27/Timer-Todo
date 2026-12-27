import SwiftUI

/// 今日の画面の入口
///
/// ViewModelを保持し、表示されている間は毎秒、現在時刻から画面の状態を作り直す
/// `TodayScreen` には状態（`state`）と操作の通知先（`onEvent`）だけを渡す
struct TodayContainer: View {
    /// 時間計算と表示の切り替えを管理するViewModel
    ///
    /// `@StateObject` のため、画面が再描画されても同じインスタンスを使い続ける
    /// タップで選んだ表示の種類が毎秒の更新で元に戻らないのはこのため
    @StateObject private var viewModel: TodayScreenViewModel

    /// コンテナを生成
    /// - Parameter viewModel: 今日の画面のViewModel。`TimerViewController` で生成して渡す
    init(viewModel: TodayScreenViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    /// 毎秒更新される今日の画面
    ///
    /// `TimelineView(.periodic)` が1秒ごとに `context.date` を新しい時刻にして中身を描き直す
    /// 更新のタイミングは `TimelineView` が管理するため、自前の `Timer` の生成や停止は不要
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            TodayScreen(state: viewModel.state(at: context.date), onEvent: viewModel.onEvent)
        }
    }
}
