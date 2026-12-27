import GoogleMobileAds
import RealmSwift
import UIKit

class TaskViewController: UIViewController {
    let userDefaults = UserDefaults.standard
    let jsonDecoder = JSONDecoder()

    // Interstitial広告のインスタンス
    var interstitial = Interstitial()
    /// 全画面広告を表示するかを決めるユースケース
    private let shouldShowInterstitial = ShouldShowInterstitialUseCase()
    /// タイマー画面で開いたタスク。一覧に戻ったとき、完了したかの確認に使う
    private var openedTask: Task?

    @IBOutlet weak var tableView: UITableView!
    /// 「タスクを追加」ボタン
    @IBOutlet weak var addTaskButton: UIButton!
    /// 現在のテーマカラーを取得するユースケース
    private let getThemeColor = GetThemeColorUseCase(repository: ThemeColorRepositoryImpl())
    /// 今日のタスク。変わるたびに、0件の案内を切り替える
    var tasks: [Task] = [] {
        didSet { updateEmptyMessage() }
    }
    // 画面が作成される際に一度だけ
    override func viewDidLoad() {
        tableView.register(
            UINib(nibName: "TaskCellView", bundle: nil),
            forCellReuseIdentifier: "TaskCellView")

        // tableViewのセルの高さを変更
        self.tableView.rowHeight = 60
        // todoデータの取得
        // UserDefaultsから取得
        jsonDecoder.keyDecodingStrategy = .convertFromSnakeCase
        // Realmからデータの取得
        getTaskData()
        // NavigationBarのBack文言を変更
        navigationItem.backButtonTitle = "一覧に戻る"

        // tableViewのセルの大きさを可変に
        tableView.estimatedRowHeight = 66
        tableView.rowHeight = UITableView.automaticDimension

        // 広告の初期化
        interstitial.loadInterstitial()

    }

    /// タスクを登録した後の処理。一覧を更新し、条件を満たせば広告を表示
    private func didRegisterTask() {
        getTaskData()
        tableView.reloadData()
        showInterstitialIfNeeded()
    }

    /// 間隔と確率の条件を満たすときだけ、全画面広告を表示
    private func showInterstitialIfNeeded() {
        guard shouldShowInterstitial(now: Date(), lastShownAt: interstitial.lastShownAt) else { return }
        interstitial.presentInterstitial()
    }

    /// タスクを完了して一覧に戻ったときだけ、広告の表示を判定
    ///
    /// タブを切り替えただけのときや、途中で戻ったときは表示しない
    /// - Parameter animated: 表示にアニメーションを伴うか
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let finished = openedTask?.isDone ?? false
        openedTask = nil
        if finished {
            showInterstitialIfNeeded()
        }
    }

    // 再度タスク画面が表示された際に利用
    // タスクの詳細画面から戻ってきた時
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // 設定で変わったテーマカラーを、表示のたびに反映
        addTaskButton.backgroundColor = .clear
        addTaskButton.configuration = getThemeColor().primaryButton(
            title: String(localized: "task.add"), systemImage: "plus")
        getTaskData()
        tableView.reloadData()
    }

    /// タスクが0件のときだけ、一覧の背景に案内を表示
    private func updateEmptyMessage() {
        guard tasks.isEmpty else {
            tableView.backgroundView = nil
            return
        }
        let label = UILabel()
        label.text = String(localized: "task.empty")
        label.font = .preferredFont(forTextStyle: .body)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        tableView.backgroundView = label
    }

    @IBAction func addTaskAction(_ sender: UIButton) {
        // モーダルを表示する処理
        // StoryBoardを取得
        // 別のStoryBoardファイルを使用するので、名前を指定して作成する。
        let storyboard = UIStoryboard(name: "AddTask", bundle: nil)
        // AddTaskViewControllerのインスタンスを取得
        // Viewcontrollerの取得
        // StoryBoardのIdentifierで設定した名前を記載する
        guard
            let addTaskViewController = storyboard.instantiateViewController(
                withIdentifier: "AddTask") as? AddTaskViewController
        else {
            return
        }
        addTaskViewController.onRegister = { [weak self] in
            self?.didRegisterTask()
        }
        // モーダルの表示
        self.present(addTaskViewController, animated: true)

    }

}

// MARK: - Realm関係
extension TaskViewController {
    // realm関係
    // Todoデータ取得
    // deleteFlagがtrueのものは除外する
    func getTaskData() {
        let realm = try! Realm()
        // 当日の日付
        let now = Date()
        let startDay = Calendar.current.startOfDay(for: now)

        // 翌日の00:00:00
        guard
            let endDay = Calendar.current.date(
                byAdding: .day, value: 1, to: startDay)
        else {
            return
        }
        // 登録日付を本日かつ、論理削除false
        // isDoneで並べ替える
        let result = realm.objects(Task.self).filter(
            "registerDate >= %@ AND registerDate < %@ AND deleteFlag == false",
            startDay, endDay
        ).sorted(byKeyPath: "isDone", ascending: true)
            .map {
                $0
            }
        tasks = Array(result)
    }

    // 削除処理
    func deleteTask(indexPath: IndexPath) {
        let task = tasks[indexPath.row]
        let realm = try! Realm()
        try! realm.write {
            // 論理削除
            task.deleteFlag = true
        }
        tasks.remove(at: indexPath.row)
        tableView.deleteRows(at: [indexPath], with: .automatic)
    }
}

// MARK: - UITableViewDelegate
extension TaskViewController: UITableViewDelegate {
    // セルのスライド削除機能をつける
    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        // 削除スワイプ処理
        let deleteAction = UIContextualAction(style: .normal, title: "削除") {
            (action, view, completionHandler) in
            // 論理削除処理
            self.deleteTask(indexPath: indexPath)
            completionHandler(true)
        }
        // ボタンの色を設定
        deleteAction.backgroundColor = .red
        deleteAction.image = UIImage(systemName: "trash")

        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    // セルタップ時の処理
    func tableView(
        _ tableView: UITableView, didSelectRowAt indexPath: IndexPath
    ) {
        let task = tasks[indexPath.row]
        if !task.isDone {
            // タスクの詳細画面に遷移する
            let storyboard = UIStoryboard(name: "Task", bundle: nil)
            let taskDetailViewController =
                storyboard.instantiateViewController(
                    withIdentifier: "TaskDetailViewController")
                as! TaskDetailViewController
            taskDetailViewController.configure(task: task)
            openedTask = task
            tableView.deselectRow(at: indexPath, animated: true)
            // 遷移処理
            navigationController?.pushViewController(
                taskDetailViewController, animated: true)
        } else {
            tableView.deselectRow(at: indexPath, animated: true)
        }
    }
}

// MARK: - UITableViewDataSource
extension TaskViewController: UITableViewDataSource {
    // UiTableViewSourceデリゲートで実装しなければならないもの
    // セルの個数を指定する部分
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        return tasks.count
    }

    // セルに値を設定する
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let task = tasks[indexPath.row]
        let cell =
            tableView.dequeueReusableCell(
                withIdentifier: "TaskCellView", for: indexPath) as! TaskCell

        cell.configure(task: task, accentColor: getThemeColor().accentColor)
        return cell
    }

}
