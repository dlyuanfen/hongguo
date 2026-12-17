import Foundation
import GnoixPluginKit

// 插件入口：宿主按 manifest.json 的 entryClass 用 ObjC 运行时找这个类
//（形态同 imusic 的 AntunesPluginEntry）。
@objc(HongguoPluginEntry)
@MainActor
public final class HongguoPluginEntry: NSObject, GnoixPluginEntryPoint {

    /// 宿主加载 framework 后调用。只做登记，不建视图、不碰网络。
    @objc public static func register() {
        HongguoModuleRegistrar.registerModule()
    }
}
