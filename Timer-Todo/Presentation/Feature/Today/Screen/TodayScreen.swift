import SwiftUI

/// 日付と今日の残り時間、経過時間を表示
struct TodayScreen: View {
    /// 指定時点の表示状態
    let state: TodayState

    /// 日付、残り時間、経過時間の順に並べた画面
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("today.title")
                        .font(.largeTitle.bold())
                    Text(state.date.formatted(date: .complete, time: .omitted))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(state.date.formatted(date: .omitted, time: .standard))
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)

                TodayRemainingCard(progress: state.progress)

                VStack(alignment: .leading, spacing: 9) {
                    Label("today.elapsed", systemImage: "clock")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(TimerUtil.convertTimerToFormatString(timeSeconds: state.progress.elapsedSeconds))
                        .font(.title2.monospacedDigit().weight(.semibold))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(
                    Color(uiColor: .secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 24)
                )
                .accessibilityElement(children: .combine)
            }
            .frame(maxWidth: 540)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .accessibilityIdentifier("today.screen")
    }
}
