//
//  BackgroundTimerDelegate.swift
//  Timer-Todo
//
//  Created by kyosuke on 2025/07/05.
//

import Foundation

protocol BackgroundTimerDelegate: AnyObject{
    //バックグラウンドの経過時間を渡す
   func setCurrentTimer(_ elapsedTime:Int)
   //バックグラウンド時にタイマーを破棄
   func deleteTimer()
   //バックグラウンドへの移行を検知
   func checkBackground()
   //バックグラウンド中かどうかを示す
   var timerIsBackground:Bool { set get }
}
