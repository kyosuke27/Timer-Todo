import UIKit

extension ThemeColor {
    /// ボタンやバーなど、目立たせたい部分の色
    ///
    /// 標準テーマは背景と同じ白・黒なので、代わりにミントを使う
    var accentColor: UIColor {
        self == .default ? .systemMint : color
    }

    /// `accentColor` の上に載せる文字の色
    var onAccentColor: UIColor {
        self == .default ? .black : .white
    }

    /// 画面の主な操作に使う、塗りつぶしのボタンの見た目
    /// - Parameters:
    ///   - title: ボタンの文言
    ///   - systemImage: 文言の前に置くSF Symbolsの名前。不要なら `nil`
    /// - Returns: テーマカラーで塗ったボタンの設定
    func primaryButton(title: String?, systemImage: String? = nil) -> UIButton.Configuration {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.image = systemImage.flatMap { UIImage(systemName: $0) }
        configuration.imagePadding = 6
        configuration.cornerStyle = .capsule
        configuration.baseBackgroundColor = accentColor
        configuration.baseForegroundColor = onAccentColor
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = .systemFont(ofSize: 18, weight: .semibold)
            return attributes
        }
        return configuration
    }
}
