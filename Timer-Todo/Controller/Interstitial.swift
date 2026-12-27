import GoogleMobileAds

class Interstitial: NSObject, FullScreenContentDelegate, ObservableObject {
    @Published var interstitialAdLoaded: Bool = false

    var interstitialAd: InterstitialAd?
    /// 最後に広告を表示した日時。未表示なら `nil`
    private(set) var lastShownAt: Date?

    override init() {
        super.init()
    }

    // リワード広告の読み込み
    func loadInterstitial() {
        InterstitialAd.load(
            with: Bundle.main.object(
                forInfoDictionaryKey: "AdmobUnitInterStitialId") as! String,
            request: Request()
        ) { (ad, error) in
            if error != nil {
                print("😭: 読み込みに失敗しました")
                self.interstitialAdLoaded = false
                return
            }
            print("😍: 読み込みに成功しました")
            self.interstitialAdLoaded = true
            self.interstitialAd = ad
            self.interstitialAd?.fullScreenContentDelegate = self
        }
    }

    // インタースティシャル広告の表示
    func presentInterstitial() {
        let root = UIApplication.shared.windows.first?.rootViewController
        if let ad = interstitialAd {
            ad.present(from: root!)
            self.interstitialAdLoaded = false
        } else {
            print("😭: 広告の準備ができていませんでした")
            self.interstitialAdLoaded = false
            self.loadInterstitial()
        }
    }
    // 失敗通知
    func ad(
        _ ad: FullScreenPresentingAd,
        didFailToPresentFullScreenContentWithError error: Error
    ) {
        print("インタースティシャル広告の表示に失敗しました")
        print("エラー: \(error.localizedDescription)")
        self.interstitialAdLoaded = false
        self.loadInterstitial()
    }

    // 表示通知
    func adWillPresentFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("インタースティシャル広告を表示しました")
        lastShownAt = Date()
        self.interstitialAdLoaded = false
    }

    // クローズ通知
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("インタースティシャル広告を閉じました")
        self.interstitialAdLoaded = false
        // 広告は1回しか使えないため、表示したものを破棄して次を読み込む
        interstitialAd = nil
        self.loadInterstitial()
    }
}
