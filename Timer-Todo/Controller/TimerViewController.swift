import GoogleMobileAds
import SwiftUI
import UIKit

/// タイマータブの画面
///
/// 既存のUIKitとStoryboardの構成はそのままに、中身をSwiftUIの今日の画面（`TodayContainer`）に差し替える
/// 画面下部には広告バナーを置き、広告の同意が取れてから読み込む
///
/// 画面の配置
/// - 上端からバナーの上端まで：SwiftUIの今日の画面
/// - 下端：広告バナー（読み込めないときは高さ 0）
final class TimerViewController: UIViewController, BannerViewDelegate {
    /// 画面下部の広告バナー。Storyboardで配置
    @IBOutlet private weak var bannerView: BannerView!
    /// 広告表示領域の高さの制約。広告の読み込み結果に合わせて変更
    @IBOutlet private weak var bannerHeight: NSLayoutConstraint!

    /// 広告SDKの初期化が完了したか
    private var isAdsReady = false
    /// 広告SDKの初期化を開始したか。二重の初期化を防ぐ
    private var isAdsStarting = false
    /// 最後にバナーを要求したときの画面幅。同じ幅での再要求を防ぐ
    private var requestedBannerWidth: CGFloat?
    /// 直前のバナーの読み込みに失敗したか。次にタブを表示したとき再要求する
    private var bannerLoadFailed = false

    /// 今日の画面のViewModel
    ///
    /// タブを表示するたびにテーマカラーを読み直させるため、SwiftUI側と同じインスタンスを持つ
    private let todayViewModel = TodayScreenViewModel(
        getTodayProgress: GetTodayProgressUseCase(),
        getThemeColor: GetThemeColorUseCase(repository: ThemeColorRepositoryImpl())
    )

    /// 画面の初期化
    ///
    /// 1. SwiftUIの今日の画面を埋め込む
    /// 2. バナーの広告IDと通知先を設定する
    /// 3. 広告の同意を確認し、同意済みなら広告SDKを起動する
    override func viewDidLoad() {
        super.viewDidLoad()
        installTodayScreen()

        // 広告IDはビルド設定からInfo.plist経由で読み込む
        bannerView.adUnitID = Bundle.main.object(
            forInfoDictionaryKey: "AdMobSettingViewBannerAdUnitId"
        ) as? String
        bannerView.rootViewController = self
        bannerView.delegate = self

        let consentManager = GoogleMobileAdsConsentManager.shared
        // 必要な場合だけ同意フォームを表示し、終わったら広告SDKを起動
        consentManager.gatherConsent(from: self) { [weak self] consentError in
            if let consentError {
                print("広告同意の取得エラー: \(consentError.localizedDescription)")
            }
            if consentManager.canRequestAds {
                self?.startAdsIfNeeded()
            }
        }
        // 前回までに同意済みなら、フォームの完了を待たずに起動
        if consentManager.canRequestAds {
            startAdsIfNeeded()
        }
    }

    /// タブが表示される直前の処理
    ///
    /// 今日の画面を上端まで広げるため、ナビゲーションバーを隠す
    /// 設定タブでテーマカラーが変わっている場合に備えて、今日の画面に色を読み直させる
    /// - Parameter animated: 表示にアニメーションを伴うか
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        todayViewModel.onEvent(.willAppear)
    }

    /// タブが表示された直後の処理
    ///
    /// 前回の読み込みに失敗していれば、同じ幅でも再要求できるようにしてからバナーを読み込む
    /// - Parameter animated: 表示にアニメーションを伴うか
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if bannerLoadFailed {
            requestedBannerWidth = nil
        }
        loadBannerIfNeeded()
    }

    /// レイアウトが確定した後の処理
    ///
    /// 回転などで画面幅が変わったとき、その幅に合ったバナーを読み込み直す
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        loadBannerIfNeeded()
    }

    /// バナー広告の読み込みに成功したときの処理
    ///
    /// 広告の高さに合わせて表示領域を広げる
    /// - Parameter bannerView: 読み込みに成功したバナー
    func bannerViewDidReceiveAd(_ bannerView: BannerView) {
        print("広告バナー: 読み込み成功")
        bannerLoadFailed = false
        bannerHeight.constant = bannerView.adSize.size.height
    }

    /// バナー広告の読み込みに失敗したときの処理
    ///
    /// 表示領域を閉じ、今日の画面を下端まで広げる
    /// - Parameters:
    ///   - bannerView: 読み込みに失敗したバナー
    ///   - error: 広告読み込みのエラー
    func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
        // 表示されない原因をXcodeのコンソールで確認するためのログ
        print("広告バナー: 読み込み失敗 \(error.localizedDescription)")
        bannerLoadFailed = true
        bannerHeight.constant = 0
    }

    /// SwiftUIの今日の画面を、画面上端からバナーの上端まで配置
    ///
    /// `UIHostingController` を子ビューコントローラとして追加し、Auto Layoutで位置を決める
    /// 安全領域（ステータスバーなど）は SwiftUI 側で扱うため、制約は画面の端に合わせる
    private func installTodayScreen() {
        // 依存関係は `todayViewModel` の生成時に組み立て済み（Repository → UseCase → ViewModel）
        let hosting = UIHostingController(rootView: TodayContainer(viewModel: todayViewModel))

        // 子ビューコントローラの追加は addChild → addSubview → didMove の順
        addChild(hosting)
        let content = hosting.view!
        content.translatesAutoresizingMaskIntoConstraints = false
        // バナーより下の階層に置き、バナーが隠れないようにする
        view.insertSubview(content, belowSubview: bannerView)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: view.topAnchor),
            content.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            content.bottomAnchor.constraint(equalTo: bannerView.topAnchor)
        ])
        hosting.didMove(toParent: self)
    }

    /// 広告SDKを一度だけ起動
    ///
    /// 同意の完了時と、同意済みの起動時の両方から呼ばれるため、二回目以降は何もしない
    /// 起動が終わったらメインスレッドでバナーを読み込む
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

    /// 条件がそろったときだけバナーを要求
    ///
    /// 次のすべてを満たすときに読み込む
    /// - 広告SDKの起動が完了している
    /// - 画面が表示されている
    /// - 広告IDが設定されている
    /// - 画面幅が確定していて、前回要求した幅と違う
    private func loadBannerIfNeeded() {
        let width = view.safeAreaLayoutGuide.layoutFrame.width.rounded(.down)
        guard isAdsReady, view.window != nil, bannerView.adUnitID != nil,
              width > 0, width != requestedBannerWidth else { return }

        requestedBannerWidth = width
        bannerLoadFailed = false
        // 画面幅に合わせた高さのアダプティブバナーを使う
        bannerView.adSize = currentOrientationAnchoredAdaptiveBanner(width: width)
        // 高さ0のまま要求するとサイズ不正で失敗するため、先に表示領域を確保
        bannerHeight.constant = bannerView.adSize.size.height
        view.layoutIfNeeded()
        print("広告バナー: 読み込み開始 幅\(width) 高さ\(bannerView.adSize.size.height)")
        bannerView.load(Request())
    }
}
