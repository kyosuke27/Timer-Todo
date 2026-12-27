//
//  SceneDelegate.swift
//  Timer-Todo
//
//  Created by kyosuke on 2025/04/22.
//

import Onboard
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    let ud = UserDefaults.standard

    //デリゲート
    weak var delegate: BackgroundTimerDelegate?

    func scene(
        _ scene: UIScene, willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard (scene as? UIWindowScene) != nil else { return }
        let isFirst = UserDefaults.standard.bool(forKey: "isFirstView")
        if !isFirst {
            // 初回起動なので、Onboardingを表示
            createOnboard()
            // UserDefaultsに初回起動フラグを保存
            UserDefaults.standard.set(true, forKey: "isFirstView")
        }

    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    // バックグラウンドからの復帰
    func sceneDidBecomeActive(_ scene: UIScene) {
        // タイマー起動中にバックグラウンドに移動したか？
        if delegate?.timerIsBackground == true {
            let calender = Calendar(identifier: .gregorian)
            // UserDefaultsからバックグラウンドに移動した時間を取得
            let backgroundTime = ud.value(forKey: "BackgroundTime") as! Date
            // 現在の時刻
            let date2 = Date()
            // 二つの時刻の差からどのくらいバックグラウンドになっていたかを算出
            let elapsedTime = calender.dateComponents(
                [.second], from: backgroundTime, to: date2
            ).second!
            //経過時間（elapsedTime）をbackgroundTimer.swiftに渡す
            delegate?.setCurrentTimer(elapsedTime)
        }
    }

    // バックグラウンドに移動する
    func sceneWillResignActive(_ scene: UIScene) {
        // バックグラウンドに移る時の時刻を記録
        ud.set(Date(), forKey: "BackgroundTime")
        // タイマーが起動中か判定してバックグラウンドのフラグを立てるかどうか判定する
        delegate?.checkBackground()
        // タイマーを破棄する
        delegate?.deleteTimer()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }

    // onboarding
    func createOnboard() {
        // トップオンボーディング画面
        let topPage = OnboardingContentViewController(
            title: String(localized: "onboarding.welcome.title"),
            body: String(localized: "onboarding.welcome.body"),
            image: UIImage(
                systemName: "clock.badge.checkmark",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 96)
            )?.withTintColor(.systemTeal, renderingMode: .alwaysOriginal),
            buttonText: "", action: nil)
        // TopPageのフォント設定
        topPage.titleLabel.font = UIFont(name: "HelveticaNeue-Bold", size: 30)
        topPage.bodyLabel.font = UIFont(name: "HelveticaNeue", size: 20)
        topPage.view.backgroundColor = .white
        // フォント色を黒にする
        topPage.titleLabel.textColor = .black
        topPage.bodyLabel.textColor = .black
        // paddingの設定
        topPage.bottomPadding = 20

        // 時計画面の説明
        let timerPage = OnboardingContentViewController(
            title: String(localized: "today.onboarding.title"),
            body: String(localized: "today.onboarding.body"),
            image: UIImage(
                systemName: "hourglass.circle.fill",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 96)
            )?.withTintColor(.systemTeal, renderingMode: .alwaysOriginal),
            buttonText: "",
            action: nil
        )
        // 時計画面の設定
        timerPage.titleLabel.font = UIFont(name: "HelveticaNeue-Bold", size: 30)
        timerPage.bodyLabel.font = UIFont(name: "HelveticaNeue", size: 20)
        timerPage.view.backgroundColor = .white
        // フォント色を黒にする
        timerPage.titleLabel.textColor = .black
        timerPage.bodyLabel.textColor = .black
        // paddingの設定
        timerPage.topPadding = 50

        // タスク画面の説明
        let taskListPage = OnboardingContentViewController(
            title: String(localized: "onboarding.list.title"),
            body: String(localized: "onboarding.list.body"),
            image: UIImage(named: "TaskList"), buttonText: "", action: nil)
        // タスク画面の設定
        taskListPage.titleLabel.font = UIFont(
            name: "HelveticaNeue-Bold", size: 30)
        taskListPage.bodyLabel.font = UIFont(name: "HelveticaNeue", size: 20)
        taskListPage.view.backgroundColor = .white
        // フォント色を黒にする
        taskListPage.titleLabel.textColor = .black
        taskListPage.bodyLabel.textColor = .black
        // paddingの設定
        taskListPage.topPadding = 50

        // タスク追加画面の説明
        let addTaskPage = OnboardingContentViewController(
            title: String(localized: "onboarding.add.title"),
            body: String(localized: "onboarding.add.body"),
            image: UIImage(named: "AddTask"), buttonText: "", action: nil)
        // タスク追加画面の設定
        addTaskPage.titleLabel.font = UIFont(
            name: "HelveticaNeue-Bold", size: 30)
        addTaskPage.bodyLabel.font = UIFont(name: "HelveticaNeue", size: 20)
        addTaskPage.view.backgroundColor = .white
        // フォント色を黒にする
        addTaskPage.titleLabel.textColor = .black
        addTaskPage.bodyLabel.textColor = .black
        // paddingの設定
        addTaskPage.topPadding = 50

        // タスク実行画面の説明
        let doTaskPage = OnboardingContentViewController(
            title: String(localized: "onboarding.timer.title"),
            body: String(localized: "onboarding.timer.body"),
            image: UIImage(named: "DoTask"), buttonText: "", action: nil)
        // タスク実行画面の設定
        doTaskPage.titleLabel.font = UIFont(
            name: "HelveticaNeue-Bold", size: 30)
        doTaskPage.bodyLabel.font = UIFont(name: "HelveticaNeue", size: 20)
        doTaskPage.view.backgroundColor = .white
        // フォント色を黒にする
        doTaskPage.titleLabel.textColor = .black
        doTaskPage.bodyLabel.textColor = .black
        // paddingの設定
        doTaskPage.topPadding = 50

        // 設定画面の説明
        let settingPage = OnboardingContentViewController(
            title: String(localized: "onboarding.setting.title"),
            body: String(localized: "onboarding.setting.body"),
            image: UIImage(named: "Setting"), buttonText: String(localized: "onboarding.start"),
            action: {
                // 最後のページなのでメイン画面への遷移
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let homeView =
                    storyboard.instantiateViewController(
                        withIdentifier: "TaskTabController")
                    as! TaskTabController
                self.window?.rootViewController = homeView
                self.window?.makeKeyAndVisible()
            })
        // 設定画面の設定
        settingPage.titleLabel.font = UIFont(
            name: "HelveticaNeue-Bold", size: 30)
        settingPage.bodyLabel.font = UIFont(name: "HelveticaNeue", size: 20)
        settingPage.view.backgroundColor = .white
        // フォント色を黒にする
        settingPage.titleLabel.textColor = .black
        settingPage.bodyLabel.textColor = .black
        settingPage.actionButton.setTitleColor(.white, for: .selected)
        settingPage.actionButton.backgroundColor = .gray
        settingPage.actionButton.layer.cornerRadius = 10
        // paddingの設定
        settingPage.topPadding = 50

        // 背景色を設定
        let onboardingVC = OnboardingViewController(
            backgroundImage: UIImage(named: "background"),
            contents: [
                topPage, timerPage, taskListPage, addTaskPage, doTaskPage,
                settingPage,
            ])
        // 白い背景でも見えるよう、ページの目印の色を指定
        onboardingVC?.pageControl.pageIndicatorTintColor = .lightGray
        onboardingVC?.pageControl.currentPageIndicatorTintColor = .black
        // 背景色を白に設定
        window?.rootViewController = onboardingVC
    }

}
