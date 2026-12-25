// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI
import UserNotifications

/// 红果独立 IPA 入口（1.2.5，与插件同代码同 UI）。
/// 上游 HongguoApp 的 @main 已被 PluginPaths.patch 移除（插件形态
/// 没有自己的场景），这里在 App target 里补回等价场景：根视图走
/// HongguoPluginBridge.makeRootView()，与插件完全同一棵视图树
/// （无 tab bar、继续胶囊 + 小房子导航原样保留）。
/// 存储不注入 override，HongguoPaths 回落独立 App 自己的沙盒，
/// 与 Gnoix 插件里的数据互不相通。
@main
struct HongguoIPAApp: App {
    /// Supplies the orientation lock used by 全屏观看（同上游）。
    @UIApplicationDelegateAdaptor(HongguoAppDelegate.self) private var appDelegate

    init() {
        // 本机预约通知 delegate：上游在 App init 里设置，独立形态恢复。
        UNUserNotificationCenter.current().delegate = LocalReservations.shared
    }

    var body: some Scene {
        WindowGroup { HongguoPluginBridge.makeRootView() }
    }
}
