# Cloudn Gnoix 插件

把开源 iOS 解析工具 [Cloudn](https://github.com/mengangs/Cloudn)（AGPL-3.0）改成 Gnoix 插件：网盘分享、短视频、GitHub、磁力链接解析预览与下载，全部本地解析。

## 做法

- CI 克隆 Cloudn 源码，`scripts/patch_cloudn.py` 做最小补丁（去掉 `@main`、图片改从插件 framework bundle 加载），界面源码与 CloudnKit 直接编进 `CloudnPlugin.framework`。
- 入口 `CloudnPluginEntry.register()` 注册模块，根视图复刻 Cloudn 的装配（环境/主题/强调色），CloudN 自己的底部标签栏浮在 Gnoix 宿主底栏上方，不重叠。
- 产物 `cloudn.gnoixplugin`（zip，根目录 `manifest.json` + `CloudnPlugin.framework/`），不要解压，Gnoix 设置 → 插件管理 → 从文件导入。需要 iOS 17+。

## 已知差异（插件形态限制）

- 没有 AppDelegate：后台下载会话事件、通知前台展示、主屏幕快捷操作不生效；下载在 Gnoix 前台时正常。
- 实时活动（灵动岛）需要宿主带 Widget 扩展，插件里发不出来。
- 数据存在 Gnoix 的沙盒里（ApplicationSupport/Cloudn、钥匙串），与独立版 Cloudn 不互通。
- 分享扩展 / URL Scheme 唤起不可用，链接靠粘贴或拖放进来。

## 许可

Cloudn 以 GNU AGPL-3.0 发布，本插件同为 AGPL-3.0。Cloudn 与 YunX 项目及其作者没有关联，部分协议实现参考了 YunX（AGPL-3.0）。

v1.4.3: 底部标签栏抬到 Gnoix 宿主底栏上方，不重叠。

v1.4.4: 底部贴着 Gnoix 宿主底栏上方一点点（88pt），不重叠也不悬空。

v1.5.0: 6pt padding + offset 23pt，底部只留约 3pt 缝。
