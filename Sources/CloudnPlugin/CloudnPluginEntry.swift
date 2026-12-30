// Cloudn Gnoix 插件入口
// Cloudn 本体源码来自开源项目 mengangs/Cloudn（AGPL-3.0），CI 构建时克隆并打补丁后编入本 framework。
import CoreText
import Foundation
import SwiftUI
import GnoixPluginKit

extension Bundle {
    /// 插件 framework 的 bundle：Cloudn 的图标/Logo 资源在 Assets.car 里随 framework 打包，
    /// SwiftUI Image 默认只查主 bundle，补丁把图片加载改到这里。
    static var cloudnPlugin: Bundle { Bundle(for: CloudnPluginEntry.self) }
}

/// 宿主 dlopen 后按 manifest.entryClass 找到本类并调用 register()。
@objc(CloudnPluginEntry)
@MainActor
public final class CloudnPluginEntry: NSObject, GnoixPluginEntryPoint {
    public static func register() {
        registerBundledFont()
        Typeface.applyNavigationBarFonts()
        ModuleRegistry.shared.register(
            RegisteredModule(
                descriptor: CloudnModule.descriptor,
                capabilities: CloudnModule.capabilities,
                makeModule: { CloudnModule() }
            )
        )
    }

    /// 原 app 靠 Info.plist 的 UIAppFonts 注册思源宋体；插件里手动注册 framework 内的字体文件。
    private static func registerBundledFont() {
        guard let url = Bundle.cloudnPlugin.url(forResource: "NotoSerifSC-SemiBold", withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
}

@MainActor
public final class CloudnModule: GnoixModule {
    public static var descriptor = GnoixModuleDescriptor(
        id: "cloudn",
        title: "Cloudn",
        iconSystemName: "link.circle.fill",
        order: 150,
        version: "1.5.1"
    )
    public static var capabilities: Set<GnoixCapability> = [.largeCache, .localNetwork]

    public init() {}

    public func makeRootView(context: GnoixModuleContext) -> AnyView {
        AnyView(CloudnRootContainer())
    }

    public func makeSettingsView(context: GnoixModuleContext) -> AnyView? {
        AnyView(CloudnRootContainer())
    }
}

/// 复刻 CloudnApp 的 WindowGroup 装配（环境注入/主题/强调色）。
/// 保留 CloudN 自己的底部 TabView；Gnoix 的浮动底栏会盖住 0 padding 的 CloudN 标签栏，
/// 6pt bottom padding 会触发嵌套 TabView 的额外安全区，实际仍留约 26pt；
/// 实测 offset 23 会多下移约 17pt 导致重叠，offset 14 预计把缝隙收窄到约 3pt。
struct CloudnRootContainer: View {
    @State private var model = AppModel.shared

    var body: some View {
        RootView()
            .environment(model)
            .preferredColorScheme(model.settings.appearance.colorScheme)
            .tint(model.settings.accentColor)
            .environment(\.accentTint, model.settings.accentUIColor)
            .padding(.bottom, 6)
            .offset(y: 14)
            .background(Color.paper)
    }
}
