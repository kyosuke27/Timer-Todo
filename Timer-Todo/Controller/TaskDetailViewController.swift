//.
//  TaskDetailViewController.swift
//  Timer-Todo
//
//  Created by kyosuke on 2025/04/29.
//

import Foundation
import KDCircularProgress
import RealmSwift
import UIKit

class TaskDetailViewController: UIViewController {
    @IBOutlet weak var taskLabel: UILabel!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var timerButton: UIButton!
    @IBOutlet weak var progressBar: KDCircularProgress!
    var task: Task!
    var timer: Timer?
    // バックグラウンド並行したか確認するためのフラグ
    var timerIsBackground: Bool = false
    // 残り時間
    var remainingTime: Int = 0
    /// 画面を開いた時点の残り時間。円形バーの満タンの基準
    private var initialTime: Int = 0
    var previousProgressAmout = 360.0
    /// 現在のテーマカラーを取得するユースケース
    private let getThemeColor = GetThemeColorUseCase(repository: ThemeColorRepositoryImpl())
    override func viewDidLoad() {
        //SceneDelegateを取得
        guard
            let windowScene = UIApplication.shared.connectedScenes.first
                as? UIWindowScene,
            let sceneDelegate = windowScene.delegate as? SceneDelegate
        else {
            return
        }
        //デリゲートを設定
        sceneDelegate.delegate = self
        taskLabel.text = task.taskName
        remainingTime = task.taskTime
        initialTime = task.taskTime
        timerLabel.text = TimerUtil.convertTimerToFormatString(
            timeSeconds: remainingTime)
        setProgressBarOption()
    }

    /// 円形バーの太さと、画面の配置を設定
    func setProgressBarOption() {
        progressBar.trackThickness = 0.2
        progressBar.progressThickness = 0.2
        progressBar.glowMode = .constant
        progressBar.backgroundColor = .clear
        // ライトとダークのどちらでも、減った部分が薄く見える色
        progressBar.trackColor = UIColor.systemGray.withAlphaComponent(0.25)

        taskLabel.backgroundColor = .clear
        taskLabel.textColor = .label
        placeTimerInRing()
        if UIDevice.current.userInterfaceIdiom == .pad {
            fitRingToPad()
        }
        // 押しやすいよう、ボタンを円形バーと同じ幅に広げる
        timerButton.widthAnchor.constraint(equalTo: progressBar.widthAnchor).isActive = true
    }

    /// iPadで円形バーが大きくなりすぎないよう、幅を抑える
    ///
    /// 円の大きさは幅で決まるため、横向きでも縦にはみ出さないよう高さ以下にする
    private func fitRingToPad() {
        guard let stack = progressBar.superview else { return }
        // Storyboardで画面幅いっぱいに広げている左右の制約（余白25）を外す
        let sides: [NSLayoutConstraint.Attribute] = [.leading, .trailing]
        NSLayoutConstraint.deactivate(stack.constraints.filter {
            ($0.firstItem === progressBar || $0.secondItem === progressBar)
                && sides.contains($0.firstAttribute) && $0.constant == 25
        })
        let fill = progressBar.widthAnchor.constraint(equalTo: stack.widthAnchor, constant: -50)
        fill.priority = .defaultHigh
        NSLayoutConstraint.activate([
            fill,
            progressBar.widthAnchor.constraint(lessThanOrEqualToConstant: 600),
            progressBar.widthAnchor.constraint(lessThanOrEqualTo: progressBar.heightAnchor)
        ])
    }

    /// 残り時間を円形バーの中央に移す
    private func placeTimerInRing() {
        // outletは弱参照なので、移動中に消えないよう保持
        guard let label = timerLabel else { return }
        label.removeFromSuperview()
        progressBar.addSubview(label)

        label.backgroundColor = .clear
        label.textColor = .label
        // 時計の画面と同じ、丸みのある等幅数字
        let size: CGFloat = UIDevice.current.userInterfaceIdiom == .pad ? 76 : 44
        let base = UIFont.monospacedDigitSystemFont(ofSize: size, weight: .semibold)
        label.font = base.fontDescriptor.withDesign(.rounded).map { UIFont(descriptor: $0, size: size) } ?? base
        // 小さい画面でも輪の内側に収める
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.3
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: progressBar.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: progressBar.centerYAnchor),
            label.widthAnchor.constraint(lessThanOrEqualTo: progressBar.widthAnchor, multiplier: 0.62)
        ])
    }

    /// 画面が表示される直前に、テーマカラーをバーとボタンへ反映
    /// - Parameter animated: 表示にアニメーションを伴うか
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let theme = getThemeColor()
        progressBar.set(colors: theme.accentColor)
        timerButton.backgroundColor = .clear
        // 動作中に別のタブから戻っても、ボタンの文言は変えない
        timerButton.configuration = theme.primaryButton(title: timerButton.configuration?.title)
    }

    @IBAction func StartButtonAction(_ sender: UIButton) {
        if remainingTime > 0 {
            // タイマーが起動している場合には停止する
            // 条件：タイマーが起動している
            if timer?.isValid ?? false {
                stopTimer()
                updateTask(totalTime: remainingTime, isDone: false)
            } else {
                startTimer()
            }
        } else {
            // タスク完了ボタンの際の処理
            // タスクの完了フラグの更新
            // navigationControllerのpushで遷移しているのでpopで戻る
            navigationController?.popViewController(animated: true)
        }
    }

    /// タイマーを開始し、ボタンを「ストップ」に変更
    private func startTimer() {
        // 二重に動かないよう、前のタイマーを破棄してから開始
        timer?.invalidate()
        timer = Timer.scheduledTimer(
            timeInterval: 1,
            target: self,
            selector: #selector(decreaseTimer),
            userInfo: nil,
            repeats: true)
        timerButton.configuration?.title = "ストップ"
    }

    /// タイマーを破棄し、ボタンを「スタート」に戻す
    private func stopTimer() {
        timer?.invalidate()
        // 停止中と判定できるよう、参照も消す
        timer = nil
        timerButton.configuration?.title = "スタート"
    }

    /// 1秒ごとの残り時間とプログレスバーの更新
    @objc func decreaseTimer() {
        remainingTime -= 1
        if remainingTime <= 0 {
            finishTask()
        } else {
            updateProgressBar()
            updateTimerLabel()
        }
    }

    /// 残り時間を0にしてタスクを完了し、完了のポップアップを表示
    private func finishTask() {
        stopTimer()
        timerButton.configuration?.title = "タスク完了"
        remainingTime = 0
        updateTimerLabel()
        progressBar.animate(
            fromAngle: progressBar.angle,
            toAngle: 0,
            duration: 0,
            completion: nil)
        updateTask(totalTime: remainingTime, isDone: true)
        // タスクの完了ポップアップを出す
        let storyboard = UIStoryboard(name: "Task", bundle: nil)
        let popupView: PopupViewController =
            storyboard.instantiateViewController(
                identifier: "PopupViewController") as! PopupViewController
        popupView.modalPresentationStyle = .overFullScreen
        popupView.modalTransitionStyle = .crossDissolve
        self.present(popupView, animated: true, completion: nil)
    }

    /// 残り時間の表示を更新
    private func updateTimerLabel() {
        timerLabel.text = TimerUtil.convertTimerToFormatString(
            timeSeconds: remainingTime)
    }

    func updateProgressBar() {
        // 保存のたびに変わる task.taskTime ではなく、開いた時点の時間を基準にする
        let ratio = Double(max(remainingTime - 1, 0)) / Double(max(initialTime, 1))
        // アニメーションをしながら減少
        progressBar.animate(
            fromAngle: previousProgressAmout,
            toAngle: 360 * ratio,
            duration: 1.0,
            completion: nil)
        previousProgressAmout = 360 * ratio

    }

    func configure(task: Task) {
        self.task = task
    }
}

// MARK: - Realm
extension TaskDetailViewController {
    func updateTask(totalTime: Int, isDone: Bool) {
        // realmへのデータ登録
        let realm = try! Realm()
        try! realm.write {
            task.taskTime = totalTime
            task.isDone = isDone
            realm.add(task)
        }
    }

    // 画面遷移時
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 一覧に戻るときは、裏で動き続けないようタイマーを止める
        // 別のタブを見ている間は動かしたままにする
        if isMovingFromParent, timer != nil {
            stopTimer()
        }
        var isDone = false
        // 値を保存する
        // タスクが終了している場合には、完了状態にして保存
        if remainingTime <= 0 {
            isDone = true
            remainingTime = 0
        }
        // updateTaskを呼び出す
        updateTask(totalTime: remainingTime, isDone: isDone)
    }

}

extension TaskDetailViewController: BackgroundTimerDelegate {
    /// アプリを離れていた時間を残り時間に反映し、タイマーを再開
    /// - Parameter elapsedTime: アプリを離れていた秒数
    func setCurrentTimer(_ elapsedTime: Int) {
        // 次に離れるときに判定し直すため、目印を戻す
        timerIsBackground = false
        remainingTime -= elapsedTime
        guard remainingTime > 0 else {
            // 離れている間に時間切れになった場合
            finishTask()
            return
        }
        updateTimerLabel()
        updateProgressBar()
        startTimer()
    }

    /// アプリを離れるときのタイマーの破棄
    func deleteTimer() {
        timer?.invalidate()
        timer = nil
    }

    // バックグラウンドへの移行を確認する
    func checkBackground() {
        // バックグラウンドに移行する際に呼ばれるメソッド
        // タイマーが起動しているか確認する
        // 動いている場合だけフラグを立て、停止中なら戻す
        timerIsBackground = timer?.isValid ?? false
    }

}
