# TimePicker 时间选择器

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/time-pickers/overview) · [Guidelines](https://m3.material.io/components/time-pickers/guidelines) · [Specs](https://m3.material.io/components/time-pickers/specs) · [Accessibility](https://m3.material.io/components/time-pickers/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

本组按公开 API 拆分为表盘 `TimePicker`、文本编辑 `TimeInput`、滚轮 `TimeScroll`、状态 `TimePickerState` 以及标准/鲜明两种对话框。时间以小时和分钟整数保存；组件不保存秒、时区或日期。

![表盘、输入和滚轮](../screenshots/TimePicker/Variants.png)

## 三种显示组件

```qml
import QtQuick
import MD3E.Components as M

Column {
    M.TimePicker {
        state: M.TimePickerState {
            initialHour: 19
            initialMinute: 5
            is24hour: true
        }
    }

    M.TimeInput {
        state: M.TimePickerState { initialHour: 7; initialMinute: 30; is24hour: false }
    }

    M.TimeScroll {
        state: M.TimePickerState { initialHour: 14; initialMinute: 25; is24hour: true }
    }
}
```

三个组件都要求同一个类型的 `state`，可按场景共享状态，但通常每个可见编辑器使用一个状态对象。`TimePicker` 的 `layoutType` 默认由 `TimePickerDefaults.layoutType()` 提供，可选 `TimePickerLayoutType.Vertical` 或 `Horizontal`；`TimeInput` 和 `TimeScroll` 也接受可选的 `toggle: Component` 作为模式切换插槽。

| 组件 | 主要接口 | 视觉形态 |
| --- | --- | --- |
| `TimePicker` | `state`、`colors`、`shapes`、`layoutType` | 小时/分钟选择框、AM/PM 和时钟表盘。 |
| `TimeInput` | `state`、`colors`、`shapes`、`toggle` | 两个数字输入框和可选时段选择。 |
| `TimeScroll` | `state`、`colors`、`shapes`、`toggle` | 复用 `ScrollField` 的小时/分钟循环滚轮。 |

## TimePickerState

`TimePickerState` 的初始化属性为 `initialHour`、`initialMinute` 和 `is24hour`。创建完成后可读写 `hour`、`minute`、`hourInput`、`minuteInput` 和 `selection`；`selection` 是 `TimePickerSelectionMode.Hour` 或 `Minute`。只读属性包括 `isPm`、`isHourInputValid`、`isMinuteInputValid` 和 `isInputValid`。`is24hour` 默认根据 Qt 系统区域的短时间格式判断。输入中的 `hourInput` 也按 24 小时存储；12 小时制下它必须落在所选时段内。有效输入同步到 `hour` / `minute`，无效输入保留在输入值中。

`TimePickerColors`、`TimeInputColors` 和 `TimePickerShapes` 是可传入组件的值对象。使用 `TimePickerDefaults.colors()`/`vibrantColors()`、`TimeInputDefaults.colors()`/`vibrantColors()` 与 `TimePickerDefaults.shapes()` 创建默认对象，再通过对象初始化覆盖颜色或形状；不要在组件内部修改主题单例。

## 对话框

![标准 TimePickerDialog](../screenshots/TimePicker/TimePickerDialog.png)

```qml
import QtQuick
import MD3E.Components as M

M.TimePickerDialog {
    id: dialog
    visibleInOverlay: true
    confirmButton: M.TextButton {
        onClick: () => dialog.close()
        Text { text: qsTr("OK") }
    }
    M.TimePicker { state: M.TimePickerState {} }
}
```

![VibrantTimePickerDialog](../screenshots/TimePicker/VibrantTimePickerDialog.png)

`TimePickerDialog` 与 `VibrantTimePickerDialog` 都要求 `confirmButton`，可选 `dismissButton`、`title` 和 `modeToggleButton`，内容通过默认插槽放置 `TimePicker`、`TimeInput` 或 `TimeScroll`。`visibleInOverlay`、`opened`、`open()`、`close()` 和 `onDismissRequest` 遵循[对话框显示绑定与关闭策略](Dialog.md#显示绑定与关闭策略)；`properties` 支持 `dismissOnBackPress` 与 `dismissOnClickOutside`。Qt 使用 `visibleInOverlay`，不覆盖 `Item.state`。

`TimePickerDialogDefaults` 提供 `shape`、标准/鲜明容器色和 `minHeightForTimePicker`。标准对话框使用 `surfaceContainerHigh`，鲜明对话框使用 `surfaceContainer`；两者都使用主题遮罩和 Level 3 阴影。

## 尺寸、动效与交互

表盘默认使用 80dp 选择框、256dp 左右的表盘和至少 48dp 的操作热区；滚轮字段高 120dp，输入字段高 72dp。选中时段使用 `primaryContainer`/`onPrimaryContainer`，未选中内容使用 `onSurfaceVariant`；禁用和错误颜色来自对应的 `TimePickerColors` 或主题角色。

表盘通过点击或拖动选择小时/分钟，滚轮支持拖动、滚轮和相邻值点击，文本输入按一至两位 ASCII 数字校验。小时输入满两位或在 12 小时制下键入 2–9 时，有效值会将焦点移到分钟。输入超出允许范围时显示错误，不覆盖最后一次有效时间。12 小时显示只影响视图，状态中的 `hour` 始终为 0–23。

焦点、状态层、涟漪、形状和颜色动效使用项目主题的 Expressive motion；这类时长是 Qt 实现映射，不声称为官方平台固定时长。调用方应为组件提供用途明确的无障碍名称；尚未用真实读屏软件验证 AM/PM、表盘刻度和滚轮播报。

源码：[TimePicker](../../src/components/TimePicker/TimePicker.qml) · [TimeInput](../../src/components/TimeInput/TimeInput.qml) · [TimeScroll](../../src/components/TimeScroll/TimeScroll.qml) · [TimePickerDialog](../../src/components/TimePickerDialog/TimePickerDialog.qml) · [VibrantTimePickerDialog](../../src/components/VibrantTimePickerDialog/VibrantTimePickerDialog.qml)
