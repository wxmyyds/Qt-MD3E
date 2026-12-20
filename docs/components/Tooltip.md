# Tooltip 提示

依据 Material Design 3 的[概览](https://m3.material.io/components/tooltips/overview)、[使用指南](https://m3.material.io/components/tooltips/guidelines)、[规格](https://m3.material.io/components/tooltips/specs) 和[无障碍说明](https://m3.material.io/components/tooltips/accessibility)。`MD3E.Components.Tooltip` 位于 `src/components/Tooltip/Tooltip.qml`，基于 `QtQuick.Templates.Popup`，不使用平台自带的 ToolTip 样式。

## Plain：标注图标

[IconButton](IconButton.md) 和 [FloatingActionButton](FloatingActionButton.md) 已内置 Plain 提示，**只需设置 `text`，不要再嵌套第二个 Tooltip**。组内图标按钮和带徽标的图标按钮也一样。已有可见文字的 Button 不自动重复显示标签。

```qml
import MD3E.Components

IconButton {
    text: "格式设置"
    iconName: "tune"
}
```

需要为其他控件标注时，指定 `target` 和 `text`。例如，宿主已有一个 `id` 为 `tool`、开启了悬停的 Qt Quick Control：

```qml
Tooltip {
    target: tool
    text: "格式设置"
    placement: "below"
}
```

Plain 默认位于目标上方，FAB 优先下方。文字使用 `Typography.bodySmall`，单行超宽时省略。提示不是按钮，不能替代宿主的无障碍名称。

## Rich：提供说明和操作

适合补充解释、介绍新功能，不要把关键信息或必须执行的操作只放在提示中。默认行为与 Plain 一样是临时显示。需要点击后常驻时，设置 `persistent: true`，用宿主状态控制 `requested`，并在 `onClosed` 中同步关闭状态：

```qml
import MD3E.Components

Button {
    id: help
    property bool expanded: false
    text: "编辑帮助"
    onClicked: expanded = !expanded

    Tooltip {
        target: help
        variant: "rich"
        persistent: true
        requested: help.expanded
        onClosed: help.expanded = false
        headline: "快速编辑"
        supportingText: "选中文字后，可调整字号、颜色和对齐方式。"
        action1Text: "了解更多"
        action2Text: "关闭"
        onAction1Triggered: console.log("打开编辑帮助")
    }
}
```

Rich 默认在目标下方水平居中。标题使用 `Typography.titleSmall`，正文使用 `Typography.bodyMedium`，可换行。操作使用本库的文字 Button，优先并排，空间不足时换行。

## 外观与主题

尺寸使用 Qt 逻辑像素。颜色随浅色、深色主题更新；`containerColor`、`contentColor` 可覆盖容器和文字颜色。尺寸、圆角、边距和时长集中在 `Appearance.tooltip`。

| 属性 | Plain | Rich |
| --- | --- | --- |
| 颜色角色 | `inverseSurface` / `inverseOnSurface` | `surfaceContainer` / `onSurfaceVariant`，操作文字 `primary` |
| 最小尺寸 | 宽 40、高 24 | 宽 200、高 60 |
| 内边距 | 水平 8、垂直 4 | 水平 16、上 12、下 8 |
| 圆角 | 4 | 12 |
| 默认最大宽度 | 320 | 320 |
| 标高 | 0 | 3（系统层级 2，阴影色 `shadow`） |

Rich 标题与正文间距 4，文字与操作区间距 12，两个操作间距 8（依次为 `richTextSpacing`、`richActionGap`、`richSpacing`）。操作使用至少 48 高的触控目标，首个操作文字与正文起始侧对齐。

## 接口与交互

- `target: Item` 必填；`variant` 为 `plain`（默认）或 `rich`。Plain 要求非空 `text`。Rich 的 `headline`、`supportingText` 至少提供一项。`action1Text`、`action2Text` 为空时不显示相应操作。`valid` 只读，配置无效、目标隐藏或禁用时不展示。
- `placement` 为 `auto`、`above`、`below`，表示优先位置；空间不足时翻到另一侧，窗口边缘留 8。`gap` 默认 4；没有视觉边界的目标可设为 8。IconButton 内置提示从可见背景边缘计算间距，不叠加透明触控边距；键盘聚焦时从焦点环外缘计算。
- 临时提示的 `requested` 默认跟随 Qt Quick Control 的 `hovered` 和 `visualFocus`。普通 `Item` 可显式绑定 `requested`。默认 `showDelay` 为 500 ms；AbstractButton 的 `pressAndHold` 也可直接触发临时提示，长按释放不执行点击。离开目标与提示且操作无焦点后，默认暂留 `dismissDelay` 1500 ms，再次进入会取消收起。显隐不额外叠加平台动画。
- `persistent` 仅用于 Rich。常驻提示默认立即响应 `requested`，不会因鼠标离开而定时关闭。点击外部、按 Esc 或选择操作可关闭。组件不改写调用方的 `requested` 绑定。激活操作时先关闭，再发出 `action1Triggered()` 或 `action2Triggered()`。
- 同一窗口一次只显示一个提示。出现时不抢焦点；目标聚焦时，Tab 进入 Rich 操作，Shift+Tab 反向移动，空格或 Enter 激活。越过末项后继续到宿主页面，避免焦点陷阱。
- 实际内容项使用 `Accessible.ToolTip`。Plain 名称为 `text`；Rich 有标题时以标题为名称、正文为描述，无标题时正文作为名称。内部文字不重复朗读，操作按钮保留自己的名称和角色。

## 限制与验收

只支持纯文本和最多两个简短文字操作，不解析 HTML 或内嵌超链接。内容过长、两侧都放不下时无法保证避开宿主，应改用页面或对话框。Gallery 的「Tooltip 提示」页可体验图标标签、点击常驻、键盘导航，并切换标题及 0 / 1 / 2 个操作。
