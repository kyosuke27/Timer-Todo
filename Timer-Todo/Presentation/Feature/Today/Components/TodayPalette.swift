import SwiftUI

/// テーマカラーから決まる、今日の画面の配色
///
/// タブバーと同じ考え方で色を決める
/// - デフォルト：背景は白（ダークモードでは黒）、文字は標準色、強調色はミント
/// - それ以外：背景はテーマカラー、文字と強調色は白
struct TodayPalette {
    /// 画面全体の背景色
    let background: Color
    /// 時間の数字など、主な文字の色
    let primary: Color
    /// 日付や案内など、控えめな文字の色
    let secondary: Color
    /// プログレスバーの色
    let accent: Color

    /// テーマカラーから配色を作成
    /// - Parameter theme: 利用者が選んだテーマカラー
    init(theme: ThemeColor) {
        background = Color(uiColor: theme.color)
        if theme == .default {
            primary = .primary
            secondary = .secondary
            accent = .mint
        } else {
            primary = .white
            secondary = .white.opacity(0.75)
            accent = .white
        }
    }
}
