# BottomSheet 标准底部面板

[组件总览](../components.md) · [概览](https://m3.material.io/components/bottom-sheets/overview) · [指南](https://m3.material.io/components/bottom-sheets/guidelines) · [规格](https://m3.material.io/components/bottom-sheets/specs) · [无障碍](https://m3.material.io/components/bottom-sheets/accessibility) · [源码](../../src/components/BottomSheet/BottomSheet.qml)

适合显示与当前页面相关的次要内容，例如在地图上选择目的地。标准面板放在宿主提供的内容区内，不加遮罩，露出的背景仍可操作。需要阻止背景交互时使用 [ModalBottomSheet](ModalBottomSheet.md)。

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 400; height: 600
    M.Button { text: "选择目的地"; onClicked: sheet.state.show() }
    M.BottomSheet {
        id: sheet
        anchors.fill: parent
        content: Column {
            padding: 16
            Text { text: "目的地：杭州"; color: sheet.contentColor }
            M.Button { text: "完成"; onClicked: sheet.state.hide() }
        }
    }
}
```

## 接口

| 参数 | 默认值与用法 |
| --- | --- |
| `state` | 独立的 [SheetState](SheetState.md)，初始隐藏，调用 `show()` 打开 |
| `maxWidth` | 640 dp；宿主决定可用区域，通常使用 `anchors.fill: parent` |
| `gesturesEnabled` | true；控制面板拖动，不禁用按钮和内容滚动 |
| `backHandlerEnabled` | true；处理当前窗口的 Esc / 返回键 |
| `content` | 必填 Component。根项获得内容区宽度，用高度或隐式高度表示完整内容尺寸 |
| `dragHandle` | [BottomSheetDefaults.DragHandle](BottomSheetDefaults.md) 模板；设为 null 可移除 |
| `contentWindowInsets` | `Qt.rect(left, top, right, bottom)`，默认全零；由宿主传入安全边距 |
| `shape` | 顶角半径 28 dp，底角直角 |
| `containerColor` / `contentColor` | `surfaceContainerLow` / `onSurface`。根 Text 使用内容色，复合内容自行绑定颜色与排版。自定义底色时请同时设置合适的内容色 |
| `tonalElevation` / `shadowElevation` | 1 / 0 dp。色调标高只对 `surface` 底色叠加 `surfaceTint`。官网的容器标高不直接转换为可见投影，两款默认均无阴影 |
| `onDismissRequest` | 可选信号处理器。用户关闭并到达隐藏状态时触发一次；程序调用 `hide()` 不触发 |

## 布局、输入与限制

- 两款面板共用布局。可用宽度不超过 640 dp 时默认铺满，顶部至少留 72 dp。更宽时水平居中，左右和顶部至少留 56 dp，默认最大宽度 640 dp。短内容贴底，长内容首次显示半屏，可继续展开。标准款按宿主区域、模态款按所在窗口测量。
- 内容没有固定排版或统一内边距。建议使用 Column 等具有自然高度的布局，由面板提供垂直滚动；不要再嵌套同方向的独立滚动视口。无手柄时注意为顶角留白，矩形滚动区不会给自绘内容附加圆角遮罩。
- 从内容区向上拖动，先展开再滚动；向下拖动先把内容滚回顶部，再收起面板。拖动手柄直接调整高度。滚轮、Page Up / Page Down 滚动内容；Tab 导航时自动露出焦点项。标准款不锁定焦点。
- Esc / 返回先从展开退到不同高度的半展开，再关闭。手柄支持单击、空格、回车和无障碍按下操作；不提供手柄时，宿主须提供等效按钮。尺寸、反馈和键盘行为见[手柄](BottomSheetDefaults.md)，吸附和动画见[状态](SheetState.md)。
- 接口对照 [Compose Material 3](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) 1.5.0 的独立 BottomSheet；Qt 用宿主布局和 Component 插槽表达 Modifier 与内容作用域，不提供 Scaffold。
