# FloatingToolbarScrollBehavior 悬浮栏出屏行为

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/FloatingToolbarScrollBehavior) · [源码](../../src/components/FloatingToolbarScrollBehavior/FloatingToolbarScrollBehavior.qml) · [组件总览](../components.md)

![宿主示例：横向悬浮栏的展开与收起，整栏出屏是独立行为](../screenshots/Toolbars/Horizontal.png)

使用 FloatingToolbarDefaults.ExitAlwaysScrollBehavior {} 声明，映射 Compose Material 3 1.5.0 的 exitAlwaysScrollBehavior。正文向后滚动使整栏向指定边缘移出，反向立即恢复。与 expanded 收缩内容互为备选，不能同时使用自动收起与出屏。

| 属性 | 默认值与说明 |
| --- | --- |
| exitDirection | 必填，[FloatingToolbarExitDirection](FloatingToolbarExitDirection.md) 枚举 |
| state | 自动创建 [FloatingToolbarState](FloatingToolbarState.md)，可替换 |
| flickable | 原生纵向 Flickable，null |
| canScroll | bool，true，控制是否消费观察到的实际位移 |
| reverseLayout | bool，false，反向列表从底端计算 |
| snapAnimationSpec | 非空 QtObject，DefaultEffects 200 ms；传入 null 会报告参数错误并恢复默认值 |

边界回弹排除在位移之外。继承项目共用 AppBarScrollBehavior；正文的惯性和减速交给 Flickable，不额外启动一轮惯性。直接拖动栏时仅沿 exitDirection 的轴运动，释放按半程吸附。滚动结束时若位移不足行程的 1%，直接归零并恢复交互。QML 通过属性绑定状态与 transform，不暴露 Compose Modifier / nestedScrollConnection，也不提供无效的 flingAnimationSpec。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    width: 400; height: 480
    Flickable { id: list; anchors.fill: parent; contentHeight: 1800 }
    M.HorizontalFloatingToolbar {
        x: 16
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        expanded: true
        scrollBehavior: M.FloatingToolbarDefaults.ExitAlwaysScrollBehavior {
            flickable: list
            exitDirection: M.FloatingToolbarExitDirection.Bottom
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
}
```

父 Item 是定位和出屏边界；不要把栏嵌入正文的滚动内容项中。仅移动到边距内时仍可交互；栏体开始越过出屏边界后，操作退出输入及无障碍焦点链，现有焦点移出。恢复不主动夺取焦点。辅助技术启用时由宿主移除行为并保持 expanded，保证操作可达。Qt 不模拟 Android 触摸探索服务，未用真实读屏验证。
