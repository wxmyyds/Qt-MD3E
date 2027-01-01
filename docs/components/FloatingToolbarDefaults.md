# FloatingToolbarDefaults 悬浮工具栏默认值与配套项

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/FloatingToolbarDefaults) · [C++ 实现](../../src/components/FloatingToolbarDefaults/FloatingToolbarDefaults.h) · [组件总览](../components.md)

![横向悬浮工具栏：每个主题内左列展开、右列收起。前两行为标准和鲜明栏，后两行带配套 FAB](../screenshots/Toolbars/Horizontal.png)

采用 Compose Material 3 1.5.0 的名称和语义；QML 值属性采用小写开头，声明式工厂对应独立的原生类型。底层布局、动效和配色令牌来自 Appearance.toolbar，不依赖可选 Animation 模块。

| 属性 / 函数 | 默认值与说明 |
| --- | --- |
| containerSize | 64 dp |
| containerShape | 全圆角，实际取短边一半 |
| contentPadding | {start:8, top:8, end:8, bottom:8} |
| screenOffset | 横向建议外边距 16 dp；纵向按官网至少 24 dp |
| containerExpandedElevation / containerCollapsedElevation | 0 / 0 dp |
| containerExpandedElevationWithFab / containerCollapsedElevationWithFab | 1 / 0 dp，仅栏体 |
| scrollDistanceThreshold | 40 dp |
| animationSpec() | FastSpatial，350 ms |
| standardFloatingToolbarColors(overrides = {}) | [标准配色对象](FloatingToolbarColors.md) |
| vibrantFloatingToolbarColors(overrides = {}) | [鲜明配色对象](FloatingToolbarColors.md) |

## 配套 FAB

FloatingToolbarStandardFloatingActionButton / FloatingToolbarVibrantFloatingActionButton 分别映射 Compose 的 StandardFloatingActionButton / VibrantFloatingActionButton，不改变独立 [FloatingActionButton](FloatingActionButton.md)。onClick 函数和 content（Component）必填；shape 可覆盖圆角；containerColor / contentColor 默认使用相应 FAB 变体的主题色，独立于宿主配色，显式值保留；interactionSource 可传可写 hovered / focused / pressed 的 QtObject。无障碍名称使用 Accessible.name。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.HorizontalFloatingToolbar {
    expanded: true
    floatingActionButton: M.FloatingToolbarStandardFloatingActionButton {
        Accessible.name: "创建"
        onClick: () => console.log("创建")
        content: MaterialSymbol { text: "add" }
    }
    M.IconButton {
        Accessible.name: "撤销"
        onClick: () => {}
        MaterialSymbol { text: "undo" }
    }
    M.IconButton {
        Accessible.name: "重做"
        onClick: () => {}
        MaterialSymbol { text: "redo" }
    }
}
```

展开时 FAB 为 56 dp、圆角 16、图标 24；收起到 80 dp、圆角 20、图标 28。标准色 primaryContainer / onPrimaryContainer；鲜明色 tertiaryContainer / onTertiaryContainer。仅以 MaterialSymbol 为根项时自动设置颜色和图标尺寸。其他自定义内容可绑定 parent.contentColor 和 parent.iconSize，组件不改写其同名属性。自定义 FAB Component 由宿主保证内部内容尺寸和无障碍。

配套 FAB 单独绘制投影：无论展开或收起，静止 / 聚焦 / 按下均为 3 dp，仅悬停时为 6 dp。栏体标高不因按钮状态抬升。禁用无投影，内容 38%、容器 10%；键盘焦点环 3 dp、间隔 2 dp。

**已确认的取舍**：栏体投影和标准 FAB 配色以 [Compose Material 3 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 中的 `FloatingToolbar.kt` 为准。虽然 `FloatingToolbarTokens.ContainerElevation` 为 6 dp，且源码保留读取令牌的 TODO，实际默认值为无 FAB 时 0 dp、带 FAB 展开时 1 dp、收起时 0 dp。标准 FAB 的实际底色是 `primaryContainer`，不同于 `FloatingToolbarFabTokens.StandardContainerColor` 的 `secondaryContainer`。

## 滚动

FloatingToolbarExitAlwaysScrollBehavior { exitDirection: ...; flickable: ... } 映射官方 exitAlwaysScrollBehavior 工厂，见 [FloatingToolbarScrollBehavior](FloatingToolbarScrollBehavior.md)。

FloatingToolbarVerticalNestedScroll 为 Modifier.floatingToolbarVerticalNestedScroll 的 QML 对象适配，不是可视容器：expanded 必填 bool，flickable 默认 null，reverseLayout 默认 false；expandScrollDistanceThreshold / collapseScrollDistanceThreshold 默认 40 dp；expand() / collapse() 信号映射 onExpand / onCollapse。宿主接收请求后更新 expanded，助手不强写外部状态。按实际滚动净位移累计，短暂反向只抵消已累计的位移。列表高度或原点估算变化不重置进度，边界回弹不计入位移。更换滚动源、reverseLayout、阈值或展开状态时重新累计。不要给同一工具栏同时接阈值收起助手和整栏移出行为。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    id: page
    width: 400; height: 480
    property bool showActions: true
    Flickable { id: list; anchors.fill: parent; contentHeight: 1600 }
    M.FloatingToolbarVerticalNestedScroll {
        flickable: list
        expanded: page.showActions
        onExpand: page.showActions = true
        onCollapse: page.showActions = false
    }
    M.HorizontalFloatingToolbar {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        expanded: page.showActions
        leadingContent: M.IconButton {
            Accessible.name: "撤销"
            onClick: () => {}
            MaterialSymbol { text: "undo" }
        }
        M.IconButton {
            Accessible.name: "添加"
            onClick: () => {}
            MaterialSymbol { text: "add" }
        }
    }
}
```

辅助技术启用时宿主应固定显示并保持展开。Qt 6.8 QML 没有 Android 触摸探索服务的等价公共开关，本库不猜测平台状态。仅支持原生纵向 Flickable 实际位移，不模拟 Compose 嵌套事件消费链或独立 flingAnimationSpec。过渡方向由横 / 纵布局决定，不暴露 Compose 专用 EnterTransition / ExitTransition 构造器。
