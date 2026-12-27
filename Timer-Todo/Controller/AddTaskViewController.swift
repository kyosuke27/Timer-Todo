import FSCalendar
import RealmSwift
import StoreKit
import UIKit

class AddTaskViewController: UIViewController, UIPickerViewDelegate,
    UIPickerViewDataSource
{
    let userDefault = UserDefaults.standard
    let jsonDecoder = JSONDecoder()
    @IBOutlet weak var timerPickerView: UIPickerView!
    @IBOutlet weak var taskText: UITextField!
    /// 右上の「登録」ボタン
    @IBOutlet weak var registerButton: UIButton!
    /// 登録して画面が閉じた後の処理。登録せずに閉じたときは呼ばない
    var onRegister: (() -> Void)?

    let hourArray = Array(0...23)
    let minuteArray = Array(0...59)
    let secondArray = Array(0...59)


    let dataList = [Array(0...23), Array(0...59), Array(0...59)]
    override func viewDidLoad() {
        timerPickerView.delegate = self
        timerPickerView.dataSource = self
        // timerPickerのラベルを作成
        // 時間ラベル作成
        let hourLabel = UILabel()
        hourLabel.text = "時間"
        hourLabel.sizeToFit()
        hourLabel.frame = CGRectMake(
            timerPickerView.bounds.width / 4 - hourLabel.bounds.width / 2,
            timerPickerView.bounds.height / 2 - (hourLabel.bounds.height / 2),
            hourLabel.bounds.width, hourLabel.bounds.height)
        timerPickerView.addSubview(hourLabel)
        // 分ラベル作成
        let minuteLabel = UILabel()
        minuteLabel.text = "分"
        minuteLabel.sizeToFit()
        minuteLabel.frame = CGRectMake(
            timerPickerView.bounds.width / 2 - minuteLabel.bounds.width / 2,
            timerPickerView.bounds.height / 2 - (minuteLabel.bounds.height / 2),
            minuteLabel.bounds.width, minuteLabel.bounds.height)
        timerPickerView.addSubview(minuteLabel)
        // 秒ラベル作成
        let secondLabel = UILabel()
        secondLabel.text = "秒"
        secondLabel.sizeToFit()
        secondLabel.frame = CGRectMake(
            timerPickerView.bounds.width * 3 / 4 - secondLabel.bounds.width
                / 2,
            timerPickerView.bounds.height / 2 - (secondLabel.bounds.height / 2),
            secondLabel.bounds.width, secondLabel.bounds.height)
        timerPickerView.addSubview(secondLabel)
        jsonDecoder.keyDecodingStrategy = .convertFromSnakeCase
        setUpForm()
    }

    /// 見出しの配置と、入力内容に応じた「登録」ボタンの切り替えの準備
    private func setUpForm() {
        taskText.placeholder = String(localized: "task.name.placeholder")
        taskText.returnKeyType = .done
        // 入力のたびに登録できるかを判定
        taskText.addTarget(self, action: #selector(updateRegisterButton), for: .editingChanged)
        // 「完了」キーでキーボードを閉じ、下に隠れる時間の選択を見せる
        taskText.addTarget(self, action: #selector(closeKeyboard), for: .editingDidEndOnExit)

        addHeading(String(localized: "task.name"), above: taskText, spacing: 8)
        addHeading(String(localized: "task.duration"), above: timerPickerView, spacing: 2)
        updateRegisterButton()
    }

    /// 入力欄の上に見出しを追加
    /// - Parameters:
    ///   - text: 見出しの文言
    ///   - field: 見出しを付ける入力欄
    ///   - spacing: 見出しと入力欄の間隔
    private func addHeading(_ text: String, above field: UIView, spacing: CGFloat) {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            // 2つの見出しの左端を、タスク名の入力欄にそろえる
            label.leadingAnchor.constraint(equalTo: taskText.leadingAnchor),
            label.bottomAnchor.constraint(equalTo: field.topAnchor, constant: -spacing)
        ])
    }

    /// 前後の空白を除いたタスク名
    private var trimmedTaskName: String {
        (taskText.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 選択中の所要時間の合計秒数
    private var selectedSeconds: Int {
        // 未選択の列は -1 が返るため、0番目として扱う
        let rows = (0..<3).map { max(timerPickerView.selectedRow(inComponent: $0), 0) }
        return hourArray[rows[0]] * 3600 + minuteArray[rows[1]] * 60 + secondArray[rows[2]]
    }

    /// タスク名と1秒以上の所要時間がそろったときだけ「登録」を有効化
    @objc private func updateRegisterButton() {
        registerButton.isEnabled = !trimmedTaskName.isEmpty && selectedSeconds > 0
    }

    /// キーボードを閉じる
    @objc private func closeKeyboard() {
        taskText.resignFirstResponder()
    }

    /// 所要時間を選んだときに登録できるかを判定
    /// - Parameters:
    ///   - pickerView: 所要時間の選択
    ///   - row: 選択した行
    ///   - component: 時・分・秒の列
    func pickerView(
        _ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int
    ) {
        updateRegisterButton()
    }

    @IBAction func tapXmark(_ sender: UIButton) {
        // モーダルを閉じる
        self.dismiss(animated: true, completion: nil)

    }

    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return dataList.count
    }

    func pickerView(
        _ pickerView: UIPickerView, numberOfRowsInComponent component: Int
    ) -> Int {
        return dataList[component].count
    }

    // Pickerの大きさを設定
    func pickerView(
        _ pickerView: UIPickerView, widthForComponent component: Int
    ) -> CGFloat {
        return timerPickerView.bounds.width * 1 / 4
    }

    func pickerView(
        _ pickerView: UIPickerView, viewForRow row: Int,
        forComponent component: Int, reusing view: UIView?
    ) -> UIView {
        let pickerLabel = UILabel()
        pickerLabel.textAlignment = .left
        pickerLabel.text = String(dataList[component][row])
        return pickerLabel

    }

    @IBAction func registerTaskAction(_ sender: UIButton) {
        // 選択の動きが止まる前に押された場合に備えて、保存の直前にも確認
        let taskText = trimmedTaskName
        let totalSecond = selectedSeconds
        guard !taskText.isEmpty, totalSecond > 0 else {
            updateRegisterButton()
            return
        }
        // realmへ保存する
        saveTaskData(taskText: taskText, totalSecond: totalSecond)
        checkRequestReview()
        // モーダルを閉じる
        // 閉じる途中では広告を表示できないため、閉じ終わってから通知
        self.dismiss(animated: true, completion: onRegister)
    }

    // Realmへデータの登録
    func saveTaskData(taskText: String, totalSecond: Int) {
        let task = Task()
        // realmへのデータ登録
        let realm = try! Realm()
        try! realm.write {
            task.taskName = taskText
            task.taskTime = totalSecond
            realm.add(task)
        }
    }

    // realmからデータを取得する
    func getTaskData() -> [Task] {
        let realm = try! Realm()
        // 当日の日付
        let now = Date()
        let startDay = Calendar.current.startOfDay(for: now)

        // 翌日の00:00:00
        guard
            let endDay = Calendar.current.date(
                byAdding: .day, value: 1, to: startDay)
        else {
            return []
        }
        // 登録日付を本日かつ、論理削除false
        // isDoneで並べ替える
        let result = realm.objects(Task.self).filter(
            "registerDate >= %@ AND registerDate < %@",
            startDay, endDay
        )
        .map {
            $0
        }
        return Array(result)
    }

    func checkRequestReview() {
        // レビューリクエストの条件を満たしているか確認
        // 登録データ数を取得
        let taskCount = getTaskData().count
        // レビューリクエストを以前表示させた日付を取得
        let showDisplayDay =
            UserDefaults.standard.object(
                forKey: "AppStoreReviewDate") as? Date
        // 本日日付
        let today = Date()
        // レビューリクエストを表示させた日付がnilか、日付が今日より前かつtaskDataが5件以上だった場合
        if (showDisplayDay == nil || showDisplayDay! < today) && taskCount > 5 {
            if let scene = UIApplication.shared.connectedScenes.first
                as? UIWindowScene
            {
                AppStore.requestReview(in: scene)
                // 本日日付をUserDefaultsに保存
                // 3ヶ月後の日付を指定
                let calendar = Calendar.current
                let threeMonthsLater = calendar.date(
                    byAdding: .month, value: 3, to: today)
                let oneSecondsLater = calendar.date(
                    byAdding: .second, value: 1, to: today)
                UserDefaults.standard.set(
                    oneSecondsLater, forKey: "AppStoreReviewDate")

            }

        }

    }

}
