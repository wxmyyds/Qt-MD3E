# TimePicker 时间选择器

用于选择一天中的一个时间，精确到分钟。依据 Material Design 3 的 [Overview](https://m3.material.io/components/time-pickers/overview)、[Guidelines](https://m3.material.io/components/time-pickers/guidelines)、[Specs](https://m3.material.io/components/time-pickers/specs) 和 [Accessibility](https://m3.material.io/components/time-pickers/accessibility)，采用 Expressive 的滚轮、手输和表盘，不提供旧版样式或“选择时间”标题。

## 使用

内联显示，调整后读取已提交时间：

```qml
import QtQuick
import MD3E.Components as M

M.TimePicker {
    time: "19:05"
    hourCycle: "h12"
    onAccepted: console.log(time)
}
```

模态表盘由宿主按钮打开；时间选择器本身不占用页面布局：

```qml
import QtQuick
import MD3E.Components as M

Item {
    M.Button {
        text: "提醒时间 " + picker.time
        onClicked: picker.open()
    }
    M.TimePicker {
        id: picker
        variant: "dial"
        modal: true
        time: "07:30"
        confirmText: "确定"
        cancelText: "取消"
    }
}
```

## 接口与提交

| 接口 | 说明 |
| --- | --- |
| `variant` | `"scroll"`（默认）、`"input"` 或 `"dial"`。表示初始形式，内部切换不会改写它。 |
| `modal` | 默认 `false`。表盘必须为 `true`。内联手输可切回滚轮，模态手输可切到表盘；从滚轮或表盘进入手输后再切回原形式。 |
| `time` | 默认 `"00:00"`。只接受 ASCII 数字的 `HH:mm`，从 `00:00` 至 `23:59`，不含时区。12 小时显示不改变存储格式。 |
| `hourCycle` | 默认 `"auto"`，按继承的 `locale` 短时间格式判断；`"h12"`、`"h24"` 强制制式。数字按地区显示；12 小时制的时段按钮固定显示 `AM` 和 `PM`，不随地区翻译。提示翻译使用 `qsTr`。 |
| `confirmText`、`cancelText` | 模态操作文本，默认为可翻译的 OK、Cancel。 |
| `valid`、`opened` | 只读。前者检查配置组合和已提交值，不表示输入草稿合法；后者指模态已展开。非法配置不显示，禁用时不响应输入。 |
| `open()`、`accept()`、`reject()` | 仅模态使用。打开时复制已提交时间，确认有效草稿后写回；取消、Esc、点击遮罩均放弃草稿。 |
| `accepted()`、`rejected()` | 内联有效值发生变化或模态确认时发出前者，模态放弃时发出后者。程序直接设置 `time` 不触发提交。 |

- 滚轮：按住鼠标左键上下拖动、触摸滑动、滚动鼠标滚轮或点相邻值。与 [ScrollField](ScrollField.md) 共用滚轮逻辑。小时和分钟独立循环，吸附后提交。内联滚轮在吸附完成前被禁用或隐藏时，取消本次滚动并恢复已提交时间。在可滚动页面中，从滚轮字段开始的拖动由该字段处理。12 小时制单独选择 AM/PM。
- 手输：时、分各输入一至两位，内联每次有效编辑即时提交，单个数字也可构成有效值。回车或失焦后补零。无效值标红并在下方提示，不允许确认或切换；编辑中的不完整值不写回。
- 表盘：初始选小时，点选或拖动释放后切换到分钟。点击时、分字段可重新选择。24 小时制外圈 00–11，内圈 12–23；点按分钟刻度吸附到最近的 5 分钟（跨整点回到 00）；移动超过系统拖动阈值后可逐分钟选取。RTL 镜像布局，不改变时钟旋转方向。

## 外观、反馈与动效

默认尺寸集中在 `Appearance.timePicker`，单位为 Qt 逻辑像素。时、分等宽，默认各 100，分隔区 16，字段圆角 16。内联不另画容器。官网内联尺寸图标注最低高 140，项目按无障碍图的 48 + 52 + 48 采用 148；模态滚轮也保留该高度。内联时段按钮可见尺寸 40，时段和模式按钮热区至少 48×48。

12 小时模态手输 304×200，竖表盘 304×472，24 小时竖表盘字段宽 132。横表盘 572×376。模态圆角 28，遮罩 32%，不另加投影。表盘直径 256，选择柄 48，中心点 8，指针粗 2，单独开启抗锯齿，不要求宿主窗口启用多重采样。时段未选全圆，选中圆角为 12（内联和横表盘）或 16（其余模态）。大数字和冒号采用加重的 displayLarge，表盘 bodyLarge，时段 titleMedium，选中时加粗。

| 可覆盖颜色 | 默认角色 |
| --- | --- |
| `containerColor`、`fieldColor` | 模态 surfaceContainer；字段、表盘、未选时段 surfaceContainerLowest |
| `contentColor`、`accentColor`、`selectedContentColor` | onSurface、激活字段与指针 primary、柄上文字 onPrimary |
| `periodColor`、`periodContentColor` | 选中时段 primaryContainer、onPrimaryContainer；未选文字 onSurfaceVariant |
| `focusIndicatorColor` | 键盘焦点 secondary，区别于当前编辑字段的 primary 描边 |

悬停和聚焦使用状态层，按下字段与时段按钮有界涟漪，禁用内联内容透明度 38%。错误字段使用 error、errorContainer、onErrorContainer。模态缩放和淡入淡出，切换时调整容器尺寸；表盘有足够空间后显示，拖动时指针跟手。空间和效果动效分别沿用主题默认 350 ms、150 ms，非官网固定时长。

## 键盘、无障碍与限制

- 模态从小时开始，Tab / Shift+Tab 前后移动；左右键切换滚轮或表盘字段，上下键调滚轮，方向键切换时段。手输小时后按回车进入分钟。时间有效时，在分钟按回车会结束内联编辑（不重复提交），或确认并关闭模态。无效分钟保留编辑焦点。滚轮也可用空格。
- 表盘字段用回车或空格进入表盘。右/下顺时针，左/上逆时针，空格或回车选择。焦点游标独立于已选指针。滚轮使用可增减的 SpinBox 角色，手输为文本输入，表盘字段为切换按钮，时段为互斥单选，表盘提供数字名称和选择动作。未使用真实读屏软件验证播报。内圈和分钟刻度密集，按半径与角度判定，不能为每分钟提供互不重叠的 48×48 独立热区，可切到手输精确选择。
- 项目在窗口宽度至少 840 或高度不足竖排、且容得下横排时采用横排；两种表盘都放不下时改用手输，不滚动或截断表盘。宿主仍需为手输、错误信息和自定义操作文字留出空间。
- 不含秒、时间范围、禁选时段和预设步长。限制可选时段时可使用菜单或按钮组。

实现位于 `src/components/TimePicker/`，Gallery 示例在 `tools/gallery/TimePickerExample.qml`。仅 `TimePicker` 为公开类型。
