import SwiftUI
import GnoixPluginKit

// 红果在 Gnoix 里的模块本体。上游源码与本 target 同模块编译
//（project.yml 把 ../Hongguo/Sources 并进来），HongguoPluginBridge
// 是上游树里经 PluginPaths.patch 加入的桥。
@MainActor
public final class HongguoModule: GnoixModule {

    public static var descriptor: GnoixModuleDescriptor {
        GnoixModuleDescriptor(
            id: "hongguo",
            title: "红果",
            iconSystemName: "play.rectangle.fill",
            order: 40,
            version: "1.0.3"
        )
    }

    // 后台音频对应后台播放/锁屏控制；largeCache 对应视频分块缓存。
    public static var capabilities: Set<GnoixCapability> {
        [.backgroundAudio, .largeCache]
    }

    private var context: GnoixModuleContext?

    public init() {}

    public func makeRootView(context: GnoixModuleContext) -> AnyView {
        self.context = context
        // 必须在根视图创建前注入存储目录：上游各 store
        // 首次访问就把路径定死了。
        HongguoPluginBridge.configureStorage(
            dataDirectory: context.storage.dataDirectory,
            cacheDirectory: context.storage.cacheDirectory
        )
        context.logger.log("Hongguo module root view created", level: .info, tag: "hongguo")
        return HongguoPluginBridge.makeRootView()
    }

    public func makeSettingsView(context: GnoixModuleContext) -> AnyView? {
        // 设置在插件内「我的 › 软件设置」，宿主设置页不另开。
        nil
    }

    public func moduleDidActivate() {
        context?.logger.log("Hongguo module activated", level: .info, tag: "hongguo")
    }

    public func moduleDidDeactivate() {
        // 切走 tab 不断播，只落盘一次历史/收藏。
        HongguoPluginBridge.checkpoint()
        context?.logger.log("Hongguo module deactivated", level: .info, tag: "hongguo")
    }

    public func moduleWillUnload() {
        HongguoPluginBridge.checkpoint()
        context?.logger.log("Hongguo module unloading", level: .info, tag: "hongguo")
        context = nil
    }
}
