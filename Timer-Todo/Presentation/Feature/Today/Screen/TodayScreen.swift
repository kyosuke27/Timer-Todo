import SwiftUI

/// 今日の残り時間か経過時間のどちらかを全画面で表示する画面
///
/// 表示に専念し、時間の計算や状態の変更は行わない
/// 受け取った `state` をそのまま描画し、タップされたら `onEvent` で ViewModel に知らせる
///
/// 画面構成（上から）
/// 1. 日付
/// 2. 選択中の時間（`TodayTimeDisplay`）
/// 3. 切り替えの案内
struct TodayScreen: View {
    /// 描画する時点の表示状態
    let state: TodayState
    /// 画面の操作の通知先。`TodayScreenViewModel.onEvent(_:)` が渡される
    let onEvent: (TodayEvent) -> Void
    /// 横方向の画面の広さ
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    /// 縦方向の画面の広さ
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    /// 縦横ともに広い画面か。横向きのiPhoneは縦が狭いため含めない
    private var isWide: Bool {
        horizontalSizeClass == .regular && verticalSizeClass == .regular
    }

    /// 画面全体をひとつのボタンにした今日の画面
    ///
    /// 画面のどこをタップしても表示が切り替わるよう、全体を `Button` で包む
    /// `Button` にすることで、VoiceOver でも「ボタン」として読み上げられ、ダブルタップで切り替えられる
    var body: some View {
        // テーマカラーから背景と文字の色を決める
        let palette = TodayPalette(theme: state.themeColor)

        Button {
            // 数字の入れ替えをフェードで見せる
            withAnimation(.snappy) {
                onEvent(.toggleDisplayMode)
            }
        } label: {
            VStack(alignment: isWide ? .center : .leading, spacing: 0) {
                // 例：2026年12月19日 土曜日
                Text(state.date.formatted(date: .complete, time: .omitted))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(palette.secondary)

                // 時間の表示を縦方向の中央に寄せるための余白
                Spacer(minLength: 24)

                // 表示の種類が変わったら別のビューとして扱い、フェードで入れ替える
                TodayTimeDisplay(mode: state.displayMode, progress: state.progress, accent: palette.accent, isWide: isWide)
                    .id(state.displayMode)
                    .transition(.opacity)

                Spacer(minLength: 24)

                // タップで切り替えられることを伝える案内
                Label("today.switchHint", systemImage: "hand.tap")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(palette.secondary)
                    .frame(maxWidth: .infinity)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: isWide ? .center : .leading)
            // 余白部分もタップの対象にする
            .contentShape(Rectangle())
        }
        // ボタンの標準の色や押下時の見た目を使わない
        .buttonStyle(.plain)
        .foregroundStyle(palette.primary)
        // タブバーと同じテーマカラーで塗る。ステータスバーの裏まで広げ、文字は安全領域の内側に置く
        .background(palette.background.ignoresSafeArea())
        // テーマカラーを変えたときに色をなめらかに切り替える
        .animation(.easeInOut, value: state.themeColor)
        .accessibilityHint(Text("today.switchHint"))
        .accessibilityIdentifier("today.screen")
    }
}
