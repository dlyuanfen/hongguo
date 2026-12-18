import SwiftUI
import UIKit

// 红果搜索入口的插件侧适配。上游 v0.2.3-beta.1 没有
// SearchViewController（搜索页是 SwiftUI 的 SearchView，
// 入口胶囊是 SharedViews 里的 SearchEntry），这里做最小等价：
// 入口视图与可独立呈现的搜索页控制器，环境对象与根视图一致注入。
@MainActor
public enum HGSearchPlugin {

    /// 搜索入口胶囊（点按进入搜索页），供宿主/模块在需要时嵌入。
    public static func makeSearchEntryView() -> AnyView {
        AnyView(HGSearchEntryView())
    }

    /// 独立呈现的搜索页。调用方负责 present，存储目录须已由
    /// HongguoPluginBridge.configureStorage 注入（模块根视图创建时已做）。
    public static func makeSearchViewController() -> UIViewController {
        UIHostingController(rootView: HGSearchRootView())
    }
}

private struct HGSearchEntryView: View {
    @StateObject private var model = AppModel()
    @StateObject private var library = LibraryStore.shared

    var body: some View {
        NavigationStack {
            SearchEntry()
                .padding(.horizontal, 16)
        }
        .environmentObject(model)
        .environmentObject(library)
    }
}

private struct HGSearchRootView: View {
    @StateObject private var model = AppModel()
    @StateObject private var library = LibraryStore.shared

    var body: some View {
        NavigationStack {
            SearchView()
        }
        .environmentObject(model)
        .environmentObject(library)
    }
}
