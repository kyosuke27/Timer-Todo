import GoogleMobileAds
import SwiftUI
import UIKit

/// 既存のタイマータブにSwiftUI画面と広告バナーを配置
final class TimerViewController: UIViewController, BannerViewDelegate {
    /// 画面下部の広告バナー
    @IBOutlet private weak var bannerView: BannerView!
    /// 広告表示領域の高さ
    @IBOutlet private weak var bannerHeight: NSLayoutConstraint!

    /// 広告SDKの初期化完了状態
    private var isAdsReady = false
    /// 広告SDKの初期化開始状態
    private var isAdsStarting = false
    /// バナーを要求したときの幅
    private var requestedBannerWidth: CGFloat?
    /// 同じ幅での再要求を次のタブ表示まで保留する状態
    private var bannerLoadFailed = false

    /// SwiftUI画面を埋め込み、広告同意フローを開始
    override func viewDidLoad() {
        super.viewDidLoad()
        installTodayScreen()

        bannerView.adUnitID = Bundle.main.object(
            forInfoDictionaryKey: "AdMobSettingViewBannerAdUnitId"
        ) as? String
        bannerView.rootViewController = self
        bannerView.delegate = self

        let consentManager = GoogleMobileAdsConsentManager.shared
        consentManager.gatherConsent(from: self) { [weak self] consentError in
            if let consentError {
                print("広告同意の取得エラー: \(consentError.localizedDescription)")
            }
            if consentManager.canRequestAds {
                self?.startAdsIfNeeded()
            }
        }
        if consentManager.canRequestAds {
            startAdsIfNeeded()
        }
    }

    /// タブを表示したときに広告の準備状態を確認
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if bannerLoadFailed {
            requestedBannerWidth = nil
        }
        loadBannerIfNeeded()
    }

    /// 回転や画面幅の変化に合わせて広告のサイズを更新
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        loadBannerIfNeeded()
    }

    /// 広告が読み込めたときに表示領域を確保
    /// - Parameter bannerView: 読み込みに成功したバナー
    func bannerViewDidReceiveAd(_ bannerView: BannerView) {
        bannerLoadFailed = false
        bannerHeight.constant = bannerView.adSize.size.height
    }

    /// 広告が読み込めないときは表示領域を閉じる
    /// - Parameters:
    ///   - bannerView: 読み込みに失敗したバナー
    ///   - error: 広告読み込みのエラー
    func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
        bannerLoadFailed = true
        bannerHeight.constant = 0
    }

    /// SwiftUI画面を安全領域からバナーの上端まで配置
    private func installTodayScreen() {
        let viewModel = TodayScreenViewModel(getTodayProgress: GetTodayProgressUseCase())
        let hosting = UIHostingController(rootView: TodayContainer(viewModel: viewModel))
        addChild(hosting)
        let content = hosting.view!
        content.translatesAutoresizingMaskIntoConstraints = false
        view.insertSubview(content, belowSubview: bannerView)
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: safeArea.topAnchor),
            content.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            content.bottomAnchor.constraint(equalTo: bannerView.topAnchor)
        ])
        hosting.didMove(toParent: self)
    }

    /// 広告同意後にSDKの準備を一度だけ開始
    private func startAdsIfNeeded() {
        guard !isAdsStarting else { return }
        isAdsStarting = true
        MobileAds.shared.start { [weak self] _ in
            DispatchQueue.main.async {
                self?.isAdsReady = true
                self?.loadBannerIfNeeded()
            }
        }
    }

    /// 表示可能な幅が確定したときだけバナーを要求
    private func loadBannerIfNeeded() {
        let width = view.safeAreaLayoutGuide.layoutFrame.width.rounded(.down)
        guard isAdsReady, view.window != nil, bannerView.adUnitID != nil,
              width > 0, width != requestedBannerWidth else { return }

        requestedBannerWidth = width
        bannerLoadFailed = false
        bannerHeight.constant = 0
        bannerView.adSize = currentOrientationAnchoredAdaptiveBanner(width: width)
        bannerView.load(Request())
    }
}
