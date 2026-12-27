//
//  TaskCell.swift
//  Timer-Todo
//
//  Created by kyosuke on 2025/04/24.
//

import UIKit

/// タスク一覧の1行。左から完了の印、タスク名、残り時間
class TaskCell: UITableViewCell {
    /// タスク名
    @IBOutlet weak var taskLabel: UILabel!
    /// 残り時間。完了したタスクでは「完了」
    @IBOutlet weak var timerLabel: UILabel!
    /// 完了の印
    @IBOutlet weak var cellLabel: UIImageView!

    /// タスクの内容を表示
    /// - Parameters:
    ///   - task: 表示するタスク
    ///   - accentColor: 完了の印の色
    func configure(task: Task, accentColor: UIColor) {
        // 数字の幅をそろえ、行ごとに時間の位置がずれないようにする
        timerLabel.font = .monospacedDigitSystemFont(ofSize: 17, weight: .regular)
        timerLabel.textColor = .secondaryLabel
        cellLabel.image = UIImage(systemName: task.returnIconName())
        cellLabel.tintColor = accentColor

        if task.isDone {
            // 線の色は文字に合わせ、ダークモードでも見えるようにする
            taskLabel.attributedText = NSAttributedString(
                string: task.taskName,
                attributes: [
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .strikethroughColor: UIColor.secondaryLabel,
                    .foregroundColor: UIColor.secondaryLabel,
                ])
            timerLabel.text = String(localized: "task.done")
        } else {
            // 使い回されたセルに残る取り消し線を消してから表示
            taskLabel.attributedText = nil
            taskLabel.textColor = .label
            taskLabel.text = task.taskName
            timerLabel.text = task.formattedTime()
        }
    }
}
