import SwiftUI

/// 表示されている間、現在時刻から画面の状態を更新
struct TodayContainer: View {
    /// 時間計算を表示状態に変換するViewModel
    let viewModel: TodayScreenViewModel

    /// 一秒ごとに進捗を更新する画面
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            TodayScreen(state: viewModel.state(at: context.date))
        }
    }
}
