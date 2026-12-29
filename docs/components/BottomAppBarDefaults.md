# BottomAppBarDefaults 停靠工具栏默认值

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/BottomAppBarDefaults) · [源码](../../src/components/BottomAppBarDefaults/BottomAppBarDefaults.qml) · [组件总览](../components.md)

![宿主示例：停靠工具栏的两种排列](../screenshots/Toolbars/Docked.png)

用于 [FlexibleBottomAppBar](FlexibleBottomAppBar.md)，采用 Compose Material 3 1.5.0。QML 值属性必须小写开头，因此 Compose 的大写值属性在此采用 lowerCamelCase；不另设别名。

| 属性 | 默认值 |
| --- | --- |
| containerColor | surfaceContainer |
| containerElevation | 0 dp，无可见投影 |
| flexibleBottomAppBarHeight | 64 dp，不含安全区 |
| flexibleContentPadding | {start:16, top:0, end:16, bottom:0} |
| flexibleHorizontalArrangement | spaceBetween |
| flexibleFixedHorizontalArrangement | {spacing:32, alignment:Qt.AlignHCenter} |
| windowInsets | Qt.rect(0,0,0,0)，由宿主传入 |
| snapAnimationSpec | FastSpatial 350 ms |

ExitAlwaysScrollBehavior 为 Compose exitAlwaysScrollBehavior 工厂的 QML 内联类型，直接赋给 scrollBehavior。状态自动创建，也可传入 [BottomAppBarState](BottomAppBarState.md)。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    width: 400; height: 480
    Flickable { id: list; anchors.fill: parent; contentHeight: 1600 }
    M.FlexibleBottomAppBar {
        width: parent.width
        anchors.bottom: parent.bottom
        scrollBehavior: M.BottomAppBarDefaults.ExitAlwaysScrollBehavior { flickable: list }
        M.IconButton {
            Accessible.name: "添加"
            onClick: () => {}
            MaterialSymbol { text: "add" }
        }
        M.IconButton {
            Accessible.name: "分享"
            onClick: () => {}
            MaterialSymbol { text: "share" }
        }
    }
}
```

正文应预留完整栏高与安全区，收起时不要让正文原点追随变化。Qt 接入实际 Flickable 位移、排除边界回弹，释放后半程吸附；原生惯性只运行一次。滚动及无障碍限制见 [BottomAppBarScrollBehavior](BottomAppBarScrollBehavior.md)。
