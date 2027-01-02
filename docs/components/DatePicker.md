# DatePicker 日期选择器

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/date-pickers/overview) · [Guidelines](https://m3.material.io/components/date-pickers/guidelines) · [Specs](https://m3.material.io/components/date-pickers/specs) · [Accessibility](https://m3.material.io/components/date-pickers/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

本组按 AndroidX Compose Material 3 的公开类型拆分为 `DatePicker`、`DateRangePicker` 和 `DatePickerDialog`。日历面板本身不创建弹窗；需要模态形态时由 `DatePickerDialog` 包裹。项目没有另造公开的 `DockedDatePicker`：停靠形态应由宿主把 `DatePicker` 放在 Popup 或其它容器中组合。

![DatePicker 与 DateRangePicker](../screenshots/DatePicker/Variants.png)

![单日与日期范围的输入模式](../screenshots/DatePicker/Input.png)

## DatePicker 与 DateRangePicker

```qml
import QtQuick
import MD3E.Components as M

Row {
    spacing: 16
    M.DatePicker {
        width: 360
        state: M.DatePickerState {
            initialSelectedDateMillis: Date.UTC(2025, 4, 16)
            initialDisplayedMonthMillis: Date.UTC(2025, 4, 1)
            locale: Qt.locale("zh_CN")
        }
    }

    M.DateRangePicker {
        width: 360
        state: M.DateRangePickerState {
            initialSelectedStartDateMillis: Date.UTC(2025, 4, 12)
            initialSelectedEndDateMillis: Date.UTC(2025, 4, 18)
        }
    }
}
```

两者都要求 `state`，分别接收 `DatePickerState` 和 `DateRangePickerState`。日期使用 UTC 当日的 Unix 毫秒值，而不是 ISO 字符串；日历和输入框提交 UTC 当日零点，不受本地时区的午夜偏移影响。

两个面板共享原生 `DateCalendarBase` 及以下可选属性：`dateFormatter: DatePickerFormatter`、`colors: DatePickerColors`、`title: Component`、`headline: Component`、`showModeToggle: bool`。默认创建各自的格式器和配色对象。`title`、`headline` 为 `null` 时显示默认内容；提供组件时由插槽实例化，调用方可在其中绑定选择状态。

| 类型 | 用途 |
| --- | --- |
| `DatePicker` | 单日选择；`state.selectedDateMillis` 保存结果。 |
| `DateRangePicker` | 连续范围选择；`state.selectedStartDateMillis`、`selectedEndDateMillis` 保存两端。 |
| `DatePickerState` | 单日状态，含显示月份、显示模式、年份范围、地区和可选日期规则。 |
| `DateRangePickerState` | 范围状态；`setSelection(startDateMillis, endDateMillis)` 要求开始值不晚于结束值。 |

### 状态与辅助类型

- `initialSelectedDateMillis`、`initialSelectedStartDateMillis`、`initialSelectedEndDateMillis`、`initialDisplayedMonthMillis` 是状态的初始化参数；创建完成后直接写入单日或范围端点时，状态将时间戳归一到 UTC 当日零点；写入 `displayedMonthMillis` 时归一到 UTC 当月首日零点。
- `displayMode` 使用 `DisplayMode.Picker` 或 `DisplayMode.Input`。`showModeToggle` 默认 `true`。切换模式时，如已有单日选择或范围起点，则定位到该日期所在月；未选择时保留浏览月份。范围日历滚动时，`displayedMonthMillis` 跟随首个可见月份；外部写入该属性也会定位列表。
- 输入以 `YYYY-MM-DD` 为提示格式。无效日期、未完成的输入和不可选的日期不会保留上一个有效值。编辑期间输入框保留草稿，`yearRange` 或 `selectableDates` 规则变更时会重新校验。草稿无效时，单日选择置为 `null`，范围起点无效时两端均为 `null`，终点无效时只清空终点。重新进入输入模式时，输入框按当前选择重新填值，不恢复未提交的无效文本。确认按钮应根据所需日期是否齐全决定能否提交。
- `yearRange` 是形如 `{ first: 1900, last: 2100 }` 的对象，默认范围与 Compose 一致。
- `SelectableDates` 提供 `isSelectableDateFn` 和 `isSelectableYearFn` 两个可选函数；函数返回 `false` 的日期或年份不可选。
- `DatePickerFormatter` 提供 `formatDate(dateMillis, locale, forContentDescription)` 与 `formatMonthYear(monthMillis, locale)`。区域设置决定周起始日；摘要显示短日期，日期按钮的无障碍名称使用长日期。
- `DatePickerColors` 可由 `DatePickerDefaults.colors({ ... })` 创建，覆盖容器、标题、日期、范围、导航和输入框等颜色。标题和摘要是 `MD3E.Components` 中的独立类型：[DatePickerTitle、DatePickerHeadline](DatePickerDefaults.md) 和 [DateRangePickerTitle、DateRangePickerHeadline](DateRangePickerDefaults.md)。

## DatePickerDialog

![DatePickerDialog 模态容器](../screenshots/DatePicker/DatePickerDialog.png)

```qml
import QtQuick
import MD3E.Components as M

M.DatePickerDialog {
    id: dialog
    visibleInOverlay: true
    confirmButton: M.TextButton {
        enabled: picker.state.selectedDateMillis !== null
        onClick: () => dialog.close()
        Text { text: qsTr("OK") }
    }
    dismissButton: M.TextButton {
        onClick: () => dialog.close()
        Text { text: qsTr("Cancel") }
    }
    M.DatePicker {
        id: picker
        state: M.DatePickerState {}
    }
}
```

`confirmButton` 必填，`dismissButton` 可选，内容使用默认插槽放置 `DatePicker` 或 `DateRangePicker`。`open()`/`close()` 控制弹层；也可绑定 `visibleInOverlay`，`opened` 只读表示弹层是否打开。确认按钮由调用方关闭并读取状态；绑定方式与 [Dialog](Dialog.md#显示绑定与关闭策略) 一致。按 Esc 或点击外部关闭时，在 `onDismissRequest` 中更新宿主的显示状态。

`properties` 是 Qt 对 `DialogProperties` 的适配对象，支持 `dismissOnBackPress` 和 `dismissOnClickOutside`。`shape` 默认 28dp，`tonalElevation` 默认 0，模态遮罩使用主题 `scrim` 角色。单日、范围和输入模式共用对话框的圆角表面。面板指定独立背景色时，顶部两角仍跟随对话框的 `shape`。弹窗的 `visibleInOverlay` 只控制显示；选择结果保存在日历面板的 `state` 中。

## 尺寸、状态与无障碍

内嵌面板不强制宿主形状。停靠形态由宿主的 `Popup` 提供 `surfaceContainerHigh` 背景和 `Appearance.datePicker.dockedRadius`（默认 16dp）圆角，内部 `DatePicker` 指定 `colors: M.DatePickerDefaults.colors({ containerColor: "transparent" })`，让面板滚动时仍保留弹窗轮廓。

默认面板宽 360dp；头部单日 120dp、范围 128dp，日期单元格热区 48dp，选中指示器为 40dp 圆形。容器、选中、范围、今日和禁用状态均由 `DatePickerColors` 控制；组件不额外为日期选择器创建一套私有输入框，而是复用库内 `OutlinedTextField`。

以输入模式打开时，面板要到首次进入日历模式才创建星期行、月份导航和日期按钮。单日日历网格在切换模式时复用；范围日历的月份仍由滚动列表按需创建。面板会预先创建所需的原生输入框（单日一个、范围两个），在切换到输入模式前准备好编辑器和描边。日历正文直接切换，不创建隐藏月份的整套控件。

窗口高度不足时，对话框固定底部操作区，正文可滚动。范围月份列表和年份网格使用各自的滚动区域。键盘焦点移到视口外的日期时，日历自动滚动使它可见。

日期单元格获焦后，左右键逐日移动（RTL 下反向），上下键逐周移动，方向键跳过不可选日期。Home/End 定位月初或月末，Page Up/Down 切换月份，Shift+Page Up/Down 切换年份，目标月没有对应日时取月末。移动焦点不改变选择；Enter/Space 选择，Esc 按关闭策略退出弹层。日历按钮、月份导航、年份网格和输入框应有清晰的 `Accessible.name` 或由可见文本推导名称。实际屏幕阅读器播报仍需在目标平台验证。

## 官方对照与限制

状态和输入校验依据 [Compose Material 3 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 中的 `DateInput.kt`、`DateRangeInput.kt`、`DatePicker.kt`、`DateRangePicker.kt`。模式切换以 [DatePickerState](https://developer.android.com/reference/kotlin/androidx/compose/material3/DatePickerState) 和 [DateRangePickerState](https://developer.android.com/reference/kotlin/androidx/compose/material3/DateRangePickerState) 的 `displayMode` 实现为准，不总是返回滚动前的位置。Compose 的 `SwitchableDateEntryContent` 分别使用滑动淡入淡出和交叉淡化；Qt 版直接切换正文，输入框保留自身的浮动标签动效。对话框参考 [Android 端实现](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3-android/1.5.0/material3-android-1.5.0-sources.jar) 保留操作区，Qt 用可滚动视口容纳超高正文。桌面键盘操作参照 M3 Accessibility；确认操作仍由宿主负责。

实现对照 AndroidX Compose Material 3 的 `DatePicker`、`DateRangePicker`、`DatePickerDialog`、`DatePickerState`、`DateRangePickerState`、`SelectableDates`、`DisplayMode`、`DatePickerDefaults` 和 `DateRangePickerDefaults`。Compose 中没有独立的公开 `DockedDatePicker`；停靠弹窗、全屏编辑或额外操作栏应由应用使用基础组件组合。当前只处理公历日期，不内置时区、农历、日期范围快捷预设或平台级读屏服务。

源码：[DatePicker](../../src/components/DatePicker/DatePicker.h) · [DateRangePicker](../../src/components/DateRangePicker/DateRangePicker.h) · [共享日历](../../src/components/DatePicker/DateCalendarBase.cpp) · [日期输入](../../src/components/DatePicker/DateInput.cpp) · [DatePickerDialog](DatePickerDialog.md) · [DatePickerDefaults](../../src/components/DatePickerDefaults/DatePickerDefaults.h)
