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
        version: "1.4.4"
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
/// 底部用 padding 把整个界面（含 Cloudn 自己的 TabView 标签栏）抬到
/// Gnoix 宿主底栏上方：safeAreaInset 挪不动 UITabBar，只会在上面盖一层
/// 空白把标签栏和输入框下半截挡住（v1.4.2 真机截图即此问题）。
/// 宿主底栏是悬浮胶囊，高约 58pt、距底约 22pt，顶边距底约 81pt，
/// v1.4.3 真机截图显示 96 抬太高（标签栏离宿主底栏很远），v1.4.4 改 72。
struct CloudnRootContainer: View {
    @State private var model = AppModel.shared

    var body: some View {
        RootView()
            .environment(model)
            .preferredColorScheme(model.settings.appearance.colorScheme)
            .tint(model.settings.accentColor)
            .environment(\.accentTint, model.settings.accentUIColor)
            .padding(.bottom, 72)
            .background(Color.paper)
    }
}
