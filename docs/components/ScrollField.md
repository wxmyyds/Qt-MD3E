# ScrollField 滚轮字段

[组件总览](../components.md) · [源码](../../src/components/ScrollField/ScrollField.qml) · [状态对象](ScrollFieldState.md) · [Gallery 示例](../../tools/gallery/ScrollFieldExample.qml)

用于从一组数值或短单位中循环选择一项。尽量内联显示，多个字段分别标注含义。选择时刻用 [TimePicker](TimePicker.md)。

依据：[Overview](https://m3.material.io/components/scroll-fields/overview)、[Guidelines](https://m3.material.io/components/scroll-fields/guidelines)、[Specs](https://m3.material.io/components/scroll-fields/specs)、[Accessibility](https://m3.material.io/components/scroll-fields/accessibility) 和 [AndroidX Compose Material 3 1.5.0 源码包](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 中的 `ScrollField.kt`。

## 用法

```qml
import QtQuick
import MD3E.Components as M

M.ScrollField {
    state: M.ScrollFieldState { itemCount: 60; index: 7 }
    contentDescription: "秒数，0 到 59"
}
```

默认按当前区域显示本地化索引，至少两位，不分组。非数字选项通过 `field` 提供内容，同时给出一致的无障碍描述：

```qml
import QtQuick
import MD3E.Components as M

M.ScrollField {
    id: units
    readonly property var names: ["秒", "分", "时", "天"]
    state: M.ScrollFieldState { itemCount: units.names.length }
    contentDescription: "时长单位"
    fieldAccessibilityDescription: index => names[index]
    field: Text {
        required property int index
        required property bool selected
        text: units.names[index]
        font.pixelSize: selected ? 36 : 28
        color: enabled ? (selected ? units.colors.selectedContentColor : units.colors.contentColor)
                       : (selected ? units.colors.disabledSelectedContentColor : units.colors.disabledContentColor)
    }
}
```

## 公开接口

| 参数 | 类型与行为 |
| --- | --- |
| `state` | 必填 [ScrollFieldState](ScrollFieldState.md)。此处 `state` 表示滚动状态，不是 Qt Quick 的命名状态字符串。 |
| `contentDescription` | 必填 `var`，传字符串或显式传 `null`。说明用途及不明显的取值范围。 |
| `enabled` | 原生 `bool`，默认 `true`。禁用后不可通过输入改变选择，仍可用状态对象定位。 |
| `colors` | 分组属性：`containerColor`、`contentColor`、`selectedContentColor` 及相应的 `disabledContainerColor`、`disabledContentColor`、`disabledSelectedContentColor`，均为 `color`。 |
| `fieldAccessibilityDescription` | `index => string`，默认读出不补零的本地化索引。 |
| `interactionSource` | 可空 `QtObject`，默认 `null`。提供可写的 `hovered`、`focused`、`pressed` 布尔属性，观察悬停、键盘焦点和按压。Qt 适配为当前状态而非事件流。 |
| `field` | `Component` 插槽。根项声明 `index: int`、`selected: bool`，从父项继承 `enabled`。内容由滚轮居中，复用时索引会变化。自定义宽内容请指定足够宽度。 |

Compose 的 `modifier` 用 Qt 原生尺寸、布局、焦点等属性表达。滚轮只显示一种循环列表；官网另有有限列表，Compose 1.5.0 没有对应开关，本库不增加扩展参数。

## 尺寸、颜色与动效

默认值由 [Appearance.scrollField](../../src/theme/Appearance.qml) 提供。尺寸为逻辑像素，无投影。

- 默认高 200、最小高 120、圆角 16。按官网高度令牌取 200；Compose 的参考高度 120 对应 Gallery 紧凑模式。1–2 位、3 位、4 位及以上的最小宽度分别为 100、120、186，两侧各留 16、16、24。三位数指南文字为 144，采用令牌与尺寸图的 120。实际自然宽度还会计入数字测量值。
- 中心槽高 52，邻项上下部分裁切。高 120 时上下点击区各伸出容器 14，让相邻两项各有 48 高的热区。宿主需预留空间，避免裁剪或与其他控件重叠。
- 背景 `surfaceContainerLowest`。中心项 `onSurface`、强调版 displayLarge（57，Medium），其余项 `outline`、displayMedium（45）。禁用背景为 38% `surfaceContainerLowest`，两类文字均为 38% `onSurface`。
- 悬停和聚焦使用 8% 和 10% 的 `onSurface` [状态层](StateLayer.md)。键盘焦点环 `secondary`，外移 2、线宽 3。按下显示有界[涟漪](RippleEffect.md)。
- 默认选项的字级、字重和颜色使用主题 FastSpatial（350 ms）；居中吸附使用项目 FastEffects（150 ms）。自定义内容自行处理选中样式。过高的内容可能与相邻项重叠。

## 交互与无障碍

鼠标或触摸上下拖动，释放后吸附最近一项；滚轮、点击邻项和上下键都可跨首尾。Tab / Shift+Tab 进出整个字段。字段使用单个 `Accessible.SpinBox` 节点，支持增减操作，描述跟随目标项，子项不单独聚焦或播报。

官网要求提供键盘手输途径，Compose 的滚轮没有内置编辑模式。宿主应在附近提供切换按钮或独立输入框。Gallery 同时处理空格和回车切换，输入用 `primary` 文字、光标和 2 像素描边，支持单位前缀补全、字段下方错误提示、回车提交及 Esc 取消。无效草稿不写回滚轮。尚未使用真实读屏软件验证播报。
