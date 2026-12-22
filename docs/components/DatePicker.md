# DatePicker 日期选择器

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/date-pickers/overview) · [Guidelines](https://m3.material.io/components/date-pickers/guidelines) · [Specs](https://m3.material.io/components/date-pickers/specs) · [Accessibility](https://m3.material.io/components/date-pickers/accessibility)

`MD3E.Components.DatePicker` 使用同一套公历日期校验、选择和提交逻辑。日期值是不带时间和时区的 `YYYY-MM-DD` 字符串，不要传入时间戳。示例中的 `M` 是组件模块别名。

## 停靠式单日

```qml
import QtQuick
import MD3E.Components as M

M.DatePicker {
    label: "活动日期"
    locale: Qt.locale("zh_CN")
    date: "2028-02-29"
    minimumDate: "2028-01-01"
    maximumDate: "2028-12-31"
    onAccepted: console.log(date)
}
```

默认 `variant: "docked"`。输入框和日历按钮是两个独立的 Tab 停靠点。按照官网 Accessibility 的建议，点击输入框仅编辑，点击日历图标展开；这与 Guidelines 中点击字段展开的描述不同。可以通过箭头或年月列表快速跳转。列表替换日历，选择后回到当月。相邻月份的补位日期不可点击。

## 模态日历与手输

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 320; height: 64
    M.Button {
        text: "选择出行日期"
        onClicked: trip.open()
    }
    M.DatePicker {
        id: trip
        variant: "modal"
        selectionMode: "range"
        label: "出行日期"
        confirmText: "保存"
        cancelText: "取消"
        onAccepted: console.log(date, endDate)
    }
}
```

`modal` 从日历打开；改成 `input` 则先打开手输视图，适合相隔较远的日期。两者都需要宿主提供入口，弹层内可用编辑或日历图标切换，不会因切换提交日期。手输内容有误时须先修正。

- `single`（默认）：点选一天，左右滑动或按箭头翻月，点击年月进入纵向滚动的三列年份网格。
- `range`：全屏日历按需加载月份，纵向滚动。先选开始日，再选结束日，可同日。第二次选择更早的日期会重设开始日；完成后再点击会开始新范围。仅两端完整且顺序正确才可保存。

## 接口与校验

| 属性、方法或信号 | 约定 |
| --- | --- |
| `variant`、`selectionMode` | `docked` 仅支持 `single`；`modal` 和 `input` 均支持 `single`、`range` |
| `date`、`endDate` | 已提交的单日或起始日、结束日。空串表示未设置。单日不使用 `endDate` |
| `minimumDate`、`maximumDate` | 含边界；未设置时为 0001-01-01 至 9999-12-31。按公历校验闰年和各月天数 |
| `locale`、`label`、`confirmText`、`cancelText` | 地区控制日期顺序、周起始日和月份、星期名称。文案可覆盖，内置提示使用 `qsTr`，不是随地区自动翻译 |
| `valid`、`opened` | 只读。配置无效时默认隐藏且不能打开；`opened` 表示进入动画已经结束 |
| `open()`、`accept()`、`reject()` | 用公开值初始化草稿、提交合法草稿、放弃草稿。隐藏或禁用时关闭弹层 |
| `accepted()`、`rejected()` | 在 `onAccepted` 中读取最终日期或完整范围；取消、Esc 或点弹层外部不提交草稿。停靠式直接手输在值有效且变化时也发出 `accepted` |
| 样式覆盖 | `containerColor`、`fieldBackgroundColor`、`contentColor`、`accentColor`、`selectedContentColor`、`rangeColor`、`rangeContentColor`、`focusIndicatorColor`。停靠字段的标签底色应与宿主背景一致 |

输入时不会自动插入分隔符。支持按地区顺序的八位数字、斜线、点、短横线或空格分隔的日期，也接受完整 ISO 日期。年份须为四位。回车或失焦后格式化，错误日期显示提示且不提交。停靠式可清空；范围手输支持起止顺序检查。建议在 `onAccepted` 读取数据，不要将单个属性变化当作整段范围已提交。

`headlineColor: color` 控制模态标题区的日期或输入提示，默认 `onSurfaceVariant`。日期文字按端点、范围内部、今日、普通日期的顺序取色；模态年份网格中未选中的当前年份显示强调色描边。

## 默认外观与反馈

标题区底部分隔线复用通栏 [Divider](Divider.md)，默认线厚 1、颜色 `outlineVariant`。

尺寸令牌在 [Appearance.datePicker](../../src/theme/Appearance.qml)。停靠弹层宽 360、圆角 16，随周数调整高度；空间不足时取字段上下可用空间较大的一侧，日期区可滚动。单日模态日历 360×524、圆角 28；六周月份收紧标题留白以保留完整日期热区。手输面板高度随内容收紧。范围日历占满窗口，无圆角。面板不因标高令牌额外绘制阴影。日期和年份为 `bodyLarge`，单日标题 `headlineLarge`，范围标题 `titleLarge`。

| 元素或状态 | 表现 |
| --- | --- |
| 面板与字段 | `surfaceContainerHigh` 面板，模态使用遮罩；输入框高 56，错误使用 `error` |
| 日期 | 48×48 目标、40 圆形状态层；普通文字 `onSurface`，今日 `primary` 文字与 1 像素描边 |
| 选中和范围 | 端点 `primary` / `onPrimary`，中间连续带 `secondaryContainer` / `onSecondaryContainer`；年份选中形状 72×36 |
| 操作反馈 | 悬停 8%、键盘聚焦 10% 和独立焦点环、按下 10% 有界涟漪；禁用与补位文字 38% |

## 动效

- 停靠弹层从字段一侧展开、收起，周数改变时高度和底部操作区一起移动。模态面板居中开合，遮罩同步淡入淡出。窄窗在展开时就定位到焦点日期所在行。
- 用按钮或键盘切月时，新月份按前后方向移入并淡入，RTL 下反向。手势横滑使用原生吸附，不再叠加一次翻月动画。
- 年月列表、年份网格、日历和手输内容先淡出再淡入，退出中的内容不接收操作。范围日历与手输间切换时，面板宽高和圆角随之变化，保留草稿。
- 选中圆形或年份指示器缩放并淡入淡出，文字和范围色带同步过渡。今日描边、选中填充和键盘焦点环彼此独立。

以上参考官方演示。项目将展开、位移和尺寸变化映射到 `expressiveFastSpatial`（350 ms），颜色、透明度和收起使用 `expressiveFastEffects`（150 ms）。这些是项目默认值，不是官网为日期选择器规定的固定时长。

## 键盘、无障碍与限制

鼠标或触摸打开时，选中日（未选择时为范围内最接近今天的日期）保留逻辑焦点，但不显示键盘焦点环。键盘打开或导航时显示焦点环；改用指针时移除。直接调用 `open()` 默认不显示焦点环。

方向键按天或周移动，RTL 时左右翻转。Page Up / Down 切换月份，配合 Shift 切换年份，目标日不存在时取月末。Home / End 在本项目分别定位月初与月末。停靠式 Shift+M 打开月份列表，Shift+Y 打开年份选择，模态单日也支持 Shift+Y。空格选择焦点日，回车确认完整选择，Esc 退出年月列表或取消弹层。

输入框以用途为名称、格式或错误提示为描述。星期列头提供全称提示，日期按钮提供完整日期和选中状态。已验证键盘与部分无障碍属性，尚未验证实际读屏播报。当前仅支持公历；极窄窗口不缩小日期热区，弹层内容可滚动。组件只公开 DatePicker，不单独提供通用输入框或对话框。参见 [Gallery 示例](../../tools/gallery/DatePickerExample.qml)。
