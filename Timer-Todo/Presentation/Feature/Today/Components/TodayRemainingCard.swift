import SwiftUI

/// 今日の残り時間と経過割合を表示するカード
struct TodayRemainingCard: View {
    /// 経過時間と残り時間
    let progress: TodayProgress

    /// 文字サイズの設定に追随する残り時間のフォントサイズ
    @ScaledMetric(relativeTo: .largeTitle) private var countdownSize = 58.0

    /// 残り時間とプログレスバー
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("today.remaining", systemImage: "hourglass")
                .font(.subheadline.weight(.semibold))
            Text(TimerUtil.convertTimerToFormatString(timeSeconds: progress.remainingSeconds))
                .font(.system(size: countdownSize, weight: .semibold, design: .rounded).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.45)
            ProgressView(value: progress.fraction) {
                Text("today.progress")
                    .font(.footnote.weight(.medium))
            } currentValueLabel: {
                Text(progress.fraction, format: .percent.precision(.fractionLength(0)).rounded(rule: .down))
                    .font(.footnote.monospacedDigit().weight(.semibold))
            }
            .tint(Color(red: 0.44, green: 0.89, blue: 0.75))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .foregroundStyle(.white)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.06, green: 0.16, blue: 0.21),
                    Color(red: 0.09, green: 0.31, blue: 0.31)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 26)
        )
        .accessibilityElement(children: .contain)
    }
}
