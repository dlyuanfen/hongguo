import Foundation
import GnoixPluginKit

@MainActor
public enum HongguoModuleRegistrar: GnoixModuleRegistrar {

    public static var registrationOrder: Int { 40 }

    public static func register(routing: GnoixHostRouting) {
        GnoixRouterAccess.router = routing
        registerModule()
    }

    public static func registerModule() {
        ModuleRegistry.shared.register(
            RegisteredModule(
                descriptor: HongguoModule.descriptor,
                capabilities: HongguoModule.capabilities,
                makeModule: { HongguoModule() }
            )
        )
    }
}
