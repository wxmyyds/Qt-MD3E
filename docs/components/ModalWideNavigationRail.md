# ModalWideNavigationRail 模态宽导航轨

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-rail/overview) · [指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/ModalWideNavigationRail/ModalWideNavigationRail.qml)

折叠时为常驻窄轨，展开时通过 Qt Quick `Popup` 覆盖窗口的起始侧；RTL 时从右侧展开。适合展开后不能为主内容留足横向空间的页面。

![展开的模态导航轨与遮罩，左浅右深](../screenshots/WideNavigationRail/Modal.png)

## API 与行为

`state`、`colors`、`header`、`windowInsets`、`arrangement` 和 `contentPadding` 与 [WideNavigationRail](WideNavigationRail.md) 相同。默认子项列表 `childrenData` 接收 [WideNavigationRailItem](WideNavigationRailItem.md)，在常驻和模态容器间移动同一批项。不要依赖它们的固定 `parent` 路径。

| 属性 | 类型及默认值 | 说明 |
| --- | --- | --- |
| `hideOnCollapse` | `bool`，`false` | 折叠时默认保留 96 dp；为真时布局占宽为 0，须提供外部打开按钮。 |
| `collapsedShape` | `var`，0 | 折叠轨直角。 |
| `expandedShape` | `var`，`WideNavigationRailDefaults.modalContainerShape` | 展开时起始侧直角，末端两角 16 dp。 |
| `expandedHeaderTopPadding` | `real`，0 | 展开时增加的顶部内距。 |
| `expandedProperties` | [ModalWideNavigationRailProperties](ModalWideNavigationRailProperties.md) | 控制 Esc、外部点击关闭，默认均允许。 |

展开宽 220–360 dp，使用 `surfaceContainer`，遮罩为 32% 的 `scrim`，随展开进度淡入。调用 `state.expand()` 打开；选择项不会自动关闭，按需在回调中同时切换页面和调用 `state.collapse()`。模态期间背景不接收输入。上下键移焦，空格或 Enter 激活。请为开关按钮提供 `Accessible.name`。弹窗记录打开前的焦点项及其焦点原因；关闭时恢复同一窗口内仍可见、可用的触发项及其键盘焦点环。若焦点已交给其他控件或弹窗，不会抢回。
