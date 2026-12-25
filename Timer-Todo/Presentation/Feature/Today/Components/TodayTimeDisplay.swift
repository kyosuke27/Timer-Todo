import SwiftUI

/// 選択中の時間を、見出し・大きな数字・経過割合のバーで表示するコンポーネント
///
/// `mode` に応じて、残り時間と経過時間のどちらを出すかを切り替える
/// プログレスバーは表示に合わせ、残り時間では減る向き、経過時間では増える向きになる
struct TodayTimeDisplay: View {
    /// 表示する時間の種類
    let mode: TodayDisplayMode
    /// 経過時間と残り時間
    let progress: TodayProgress
    /// プログレスバーの色。テーマカラーから決まる
    let accent: Color
    /// iPadなどの広い画面か。数字を大きくして中央に置く
    let isWide: Bool

    /// 時間の数字のフォントサイズ
    ///
    /// `@ScaledMetric` のため、端末の文字サイズ設定に合わせて拡大縮小される
    @ScaledMetric(relativeTo: .largeTitle) private var timeSize = 76.0

    /// 見出し、時間、プログレスバーを縦に並べた表示
    var body: some View {
        VStack(alignment: isWide ? .center : .leading, spacing: isWide ? 24 : 16) {
            // 例：⌛ 今日の残り時間
            Label(title, systemImage: symbol)
                .font(.title3.weight(.semibold))
            // 例：23:42:20。等幅数字にして、毎秒の更新で横に揺れないようにする
            Text(TimerUtil.convertTimerToFormatString(timeSeconds: seconds))
                .font(.system(size: isWide ? timeSize * 2.2 : timeSize, weight: .semibold, design: .rounded).monospacedDigit())
                .lineLimit(1)
                // 文字を大きくした設定でも1行に収まるよう縮小を許可
                .minimumScaleFactor(0.4)
            // 選択中の表示に合わせた割合
            ProgressView(value: ratio) {
                Text(ratioTitle)
                    .font(.footnote.weight(.medium))
            } currentValueLabel: {
                // 残りは切り上げ、経過は切り捨てにして、合計を100%にそろえる
                Text(ratio, format: .percent.precision(.fractionLength(0)).rounded(rule: mode == .remaining ? .up : .down))
                    .font(.footnote.monospacedDigit().weight(.semibold))
            }
            .tint(accent)
        }
        // 広い画面では、バーが間延びしないよう幅を抑える
        .frame(maxWidth: isWide ? 760 : .infinity, alignment: isWide ? .center : .leading)
        // VoiceOver では見出し・時間・割合をまとめて1回で読み上げる
        .accessibilityElement(children: .combine)
    }

    /// 見出しの文言のローカライズキー
    private var title: LocalizedStringKey {
        mode == .remaining ? "today.remaining" : "today.elapsed"
    }

    /// バーに表示する割合。残り時間は1から0へ、経過時間は0から1へ変化
    private var ratio: Double {
        mode == .remaining ? 1 - progress.fraction : progress.fraction
    }

    /// バーの見出しのローカライズキー
    private var ratioTitle: LocalizedStringKey {
        mode == .remaining ? "today.progressRemaining" : "today.progress"
    }

    /// 見出しに付けるSF Symbolsの名前
    private var symbol: String {
        mode == .remaining ? "hourglass" : "clock"
    }

    /// 大きく表示する秒数
    private var seconds: Int {
        mode == .remaining ? progress.remainingSeconds : progress.elapsedSeconds
    }
}
