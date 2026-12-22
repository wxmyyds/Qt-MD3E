# SheetState 面板状态

[组件总览](../components.md) · [概览](https://m3.material.io/components/bottom-sheets/overview) · [指南](https://m3.material.io/components/bottom-sheets/guidelines) · [规格](https://m3.material.io/components/bottom-sheets/specs) · [无障碍](https://m3.material.io/components/bottom-sheets/accessibility) · [源码](../../src/components/SheetState/SheetState.qml)

[Compose Material 3 1.5.0 的 SheetState](https://developer.android.com/reference/kotlin/androidx/compose/material3/SheetState) 是非可视状态对象。传给 [BottomSheet.state](BottomSheet.md) 或 [ModalBottomSheet.sheetState](ModalBottomSheet.md)，同一实例同一时间只连接一个面板。它不单独绘制、获取焦点或播报。

[SideSheet](SideSheet.md) 和 [ModalSideSheet](ModalSideSheet.md) 也复用这个对象，这是项目的横向适配。侧面板只使用 Hidden 和 Expanded，建议显式设置 `enabledValues: [M.SheetState.Hidden, M.SheetState.Expanded]`。连接侧面板后 `hasPartiallyExpandedState` 恒为 false，`show()` 直接展开，不接受半展开初始值或 `partialExpand()`。若外部状态以半展开目标接入，组件会报错，不显示面板或遮罩。`requireOffset()` 表示距完全展开还需移动的水平距离，展开为 0，隐藏为包含悬离边距的占位宽度，RTL 也用正距离。侧面板没有拖动吸附，退出用 FastSpatial 350 ms。以下半展开、垂直偏移与拖动说明仅适用于底部面板。

```qml
import QtQuick
import MD3E.Components as M

M.BottomSheet {
    width: 400; height: 600
    state: M.SheetState {
        initialValue: M.SheetState.Expanded
        enabledValues: [M.SheetState.Hidden, M.SheetState.Expanded]
    }
    content: Text { text: "只有展开和隐藏两档"; padding: 20 }
}
```

## 接口

- `initialValue` 默认 `M.SheetState.Hidden`，只用于初始化。`enabledValues` 用枚举数组表示集合，默认包含 Hidden、PartiallyExpanded、Expanded，必须包含 Expanded 和初始值。禁止隐藏时应选择非隐藏初始值。
- `confirmValueChange` 接收目标枚举，默认返回 true。返回 false 拒绝变更，拖动后回到已提交位置，不触发关闭通知。若在首次入场期间下拖且关闭被拒绝，则继续到达已获准的显示档位。拖动中更换状态对象会取消原对象的拖动，不会把手势交给新对象。
- `show()` 优先半展开，不允许半展开时直接展开。`expand()`、`partialExpand()`、`hide()` 指定目标档位，程序请求禁用的档位会抛错。Qt 调用不阻塞；用状态变化信号观察完成，不返回协程。
- 只读 `currentValue` 为最近完成的状态，`targetValue` 为拖动候选或动画目标。`isVisible` 表示当前状态不是 Hidden，不等同于动画中已绘制的面积。`isAnimationRunning` 表示正在执行动画。
- 只读 `hasExpandedState`、`hasPartiallyExpandedState` 表示布局后是否有对应锚点。半展开高度为宿主高度的一半与实际展开高度中的较小值；短内容两档可同高，手柄和返回键跳过重复高度。`requireOffset()` 返回从可用区域顶部到面板上沿的实时距离，布局前调用会抛错。

## 动效

显示、展开和拖动吸附复用主题 DefaultSpatial（500 ms），程序收起或隐藏使用 FastEffects（150 ms）。拖动按相邻档位判断，位移阈值为 56 dp 与档距一半中的较小值，快速释放按 125 dp/s 的速度阈值判断方向。动画可从当前位置反向，尺寸改变时重新测量。视觉与输入见对应面板文档。
