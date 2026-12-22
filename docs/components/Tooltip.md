# Tooltip 工具提示

[返回组件总览](../components.md) · [Tooltip.qml](../../src/components/Tooltip/Tooltip.qml)

Plain 提供简短操作标签，Rich 提供补充说明和最多两个文字操作。不要把关键信息或必做操作只放在提示中。

官方依据（Material Design 3）：[概览](https://m3.material.io/components/tooltips/overview) · [使用指南](https://m3.material.io/components/tooltips/guidelines) · [规格与令牌](https://m3.material.io/components/tooltips/specs) · [无障碍](https://m3.material.io/components/tooltips/accessibility)

## 用法

### Plain：标注图标

[IconButton](IconButton.md) 和 [FloatingActionButton](FloatingActionButton.md) 已内置 Plain 提示，**只需设置 `text`，不要再嵌套第二个 Tooltip**。组内图标按钮和带徽标的图标按钮也一样。已有可见文字的 Button 不自动重复显示标签。

```qml
import MD3E.Components as M

M.IconButton {
    text: "格式设置"
    iconName: "tune"
}
```

需要为其他控件标注时，指定 `target` 和 `text`。例如，为支持悬停的工具按钮添加提示：

```qml
import QtQuick
import QtQuick.Controls
import MD3E.Components as M

ToolButton {
    id: tool
    text: "⚙"
    hoverEnabled: true
    Accessible.name: "格式设置"

    M.Tooltip {
        target: tool
        text: "格式设置"
        placement: "below"
    }
}
```

[ExtendedFloatingActionButton](ExtendedFloatingActionButton.md) 仅在收起时显示提示。提示不能替代宿主的无障碍名称。

### Rich：说明与操作

默认临时显示。需要点击后常驻时，设 `persistent: true`，用宿主状态控制 `requested`，并在 `onClosed` 中同步关闭状态。

```qml
import MD3E.Components as M

M.Button {
    id: help
    property bool expanded: false
    text: "编辑帮助"
    onClicked: expanded = !expanded

    M.Tooltip {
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

## 公开接口

基于 `QtQuick.Templates.Popup`。`target: Item` 必填；`variant` 默认为 `plain`。只读 `valid` 表示配置有效，`available` 还要求目标已接入窗口、可见且启用。目标不可用时提示关闭。

| 接口 | 行为 |
| --- | --- |
| `text` | Plain 必填，不能全为空白。 |
| `headline`、`supportingText` | Rich 至少提供标题或正文之一。 |
| `action1Text`、`action2Text` | Rich 的可选单行操作标签，空字符串隐藏对应操作。激活时先关闭，再发出 `action1Triggered()` 或 `action2Triggered()`。 |
| `placement`、`gap` | `auto`（默认）、`above` 或 `below`。默认间距 4，无视觉边界的目标可设为 8。 |
| `persistent`、`requested` | 仅 Rich 可常驻。`requested` 表示宿主请求显示，不等于实际可见性。组件不会改写调用方的绑定。 |
| `showDelay`、`dismissDelay` | 临时提示默认 500 ms 后显示、1500 ms 后关闭。常驻提示默认立即响应，没有离开倒计时。 |

## 尺寸与配色

尺寸使用 Qt 逻辑像素。颜色随浅色、深色主题更新；`containerColor`、`contentColor` 可覆盖容器和文字颜色。尺寸、圆角、边距和时长集中在 `Appearance.tooltip`。

| 属性 | Plain | Rich |
| --- | --- | --- |
| 颜色角色 | `inverseSurface` / `inverseOnSurface` | `surfaceContainer` / `onSurfaceVariant`，操作文字 `primary` |
| 最小尺寸 | 宽 40、高 24 | 宽 200、高 60 |
| 内边距 | 水平 8、垂直 4 | 水平 16、上 12、下 8 |
| 圆角 | 4 | 12 |
| 默认最大宽度 | 320（官网 Desktop / Mobile 令牌） | 320 |
| 标高 | 0 | 3（系统层级 2，阴影色 `shadow`） |

Rich 标题与正文间距 4，文字与操作区间距 12，两个操作间距 8（依次为 `richTextSpacing`、`richActionGap`、`richSpacing`）。操作使用至少 48 高的触控目标，首个操作文字与正文起始侧对齐。

Plain 默认在目标上方，FAB 优先下方。Rich 默认在目标下方。提示水平居中，空间不足时翻侧，窗口边缘留 8。IconButton 从可见背景或键盘焦点环外缘计算间距，不叠加透明触控留白。

Plain 使用 `Typography.bodySmall`，单行超宽省略。Rich 标题为 `Typography.titleSmall`，正文为 `Typography.bodyMedium`，均可换行。操作使用 `extraSmall` 文字 [Button](Button.md)，优先并排，空间不足时换行。

## 交互与无障碍

- 临时提示默认跟随 Qt Quick Control 的 `hovered` 或 `visualFocus`，按钮按下时暂停该请求。普通 `Item` 需显式绑定 `requested`。`AbstractButton.pressAndHold` 可立即显示临时提示，长按释放不执行点击。
- 离开目标与提示且操作无焦点后开始延迟关闭，重新进入会取消倒计时。点击目标和提示之外、按 Esc 或选择操作均可关闭。显隐不叠加平台动画。
- 同一窗口一次只显示一个提示。出现时不抢焦点；目标聚焦时，Tab 进入 Rich 操作，Shift+Tab 反向移动，空格、Return 或数字键盘 Enter 激活。从首项反向退出时返回目标，越过末项后进入宿主页面的下一焦点项。
- 实际内容项使用 `Accessible.ToolTip`。Plain 名称为 `text`；Rich 有标题时以标题为名称、正文为描述，无标题时正文作为名称。内部文字不重复朗读，操作按钮保留自己的名称和角色。

## Gallery 与限制

Gallery 的「工具提示」页可体验图标标签、点击常驻、键盘导航，并切换标题及 0 / 1 / 2 个操作。

只支持纯文本和最多两个简短文字操作，不解析 HTML 或内嵌超链接。内容过长、两侧都放不下时无法保证避开宿主，应改用页面或对话框。
