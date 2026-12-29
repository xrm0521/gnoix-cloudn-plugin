#!/usr/bin/env python3
"""把 Cloudn app 源码打成可编进 Gnoix 插件 framework 的形态。

用法: python3 scripts/patch_cloudn.py CloudnSrc
补丁（每处都校验命中次数，Cloudn 上游改了结构就让构建直接失败，别悄悄编出坏包）:
1. 去掉 @main（插件没有自己的 App 入口，入口是 CloudnPluginEntry.register）。
2. SwiftUI 图片改从插件 framework bundle 加载（Assets.car 随 framework 打包，不在宿主主 bundle）。
"""
import pathlib
import sys

root = pathlib.Path(sys.argv[1]) / "Cloudn"
assert root.is_dir(), f"not found: {root}"

total = {}


def patch(rel: str, old: str, new: str, expect: int) -> None:
    path = root / rel
    text = path.read_text(encoding="utf-8")
    count = text.count(old)
    assert count == expect, f"{rel}: expected {expect} x {old!r}, found {count}"
    path.write_text(text.replace(old, new), encoding="utf-8")
    total[rel] = total.get(rel, 0) + count


patch("App/CloudnApp.swift", "@main\nstruct CloudnApp", "struct CloudnApp", 1)
patch("App/CloudnApp.swift", 'Image("Logo")', 'Image("Logo", bundle: .cloudnPlugin)', 1)
patch("Views/Settings/SettingsView.swift", 'Image("Logo")', 'Image("Logo", bundle: .cloudnPlugin)', 1)
patch("Views/Settings/SettingsView.swift", "Image(mark.asset(style))",
      "Image(mark.asset(style), bundle: .cloudnPlugin)", 1)
patch("Views/Components/Theme.swift", 'self.init("i.\\(icon.rawValue)")',
      'self.init("i.\\(icon.rawValue)", bundle: .cloudnPlugin)', 1)
patch("Views/Components/Theme.swift", "Image(mark.asset(style))",
      "Image(mark.asset(style), bundle: .cloudnPlugin)", 2)

print("cloudn patches applied:", total)
