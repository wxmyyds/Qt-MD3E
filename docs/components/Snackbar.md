# Snackbar 消息条

[组件总览](../components.md) · [概览](https://m3.material.io/components/snackbar/overview) · [指南](https://m3.material.io/components/snackbar/guidelines) · [规格](https://m3.material.io/components/snackbar/specs) · [无障碍](https://m3.material.io/components/snackbar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [源码](../../src/components/Snackbar/Snackbar.qml)

消息条用于告知已发生或即将发生的操作，不阻断页面。必须由用户作出选择时用 [Dialog](Dialog.md)。需要排队、自动消失和返回结果时使用 [SnackbarHost](SnackbarHost.md)。

## 独立使用

```qml
import QtQuick
import MD3E.Components as M

M.Snackbar {
    id: bar
    width: 360
    content: Text { text: "已保存到草稿箱" }
    action: M.Button { variant: "text"; text: "查看"; onClicked: console.log("打开草稿") }
    dismissAction: M.IconButton { text: "关闭"; iconName: "close"; variant: "standard"; onClicked: bar.visible = false }
}
```

## 接口

Compose Material 3 1.5.0 的两种调用形式共用一个 QML 类型。选择以下一种内容来源：

- **插槽**：提供 `content: Component`，通常为简短的 Text。可选 `action` 和 `dismissAction` 均为可空 Component，默认 null。建议用一个文字按钮和一个标准关闭图标按钮。调用方负责点击逻辑、显示时机及播报。
- **数据**：设置 `snackbarData`（默认 null），按 [SnackbarData](SnackbarData.md) 生成正文、文字操作和关闭图标，忽略三个内容插槽。操作调用 `performAction()`，关闭调用 `dismiss()`。默认正文是纯文本，最多两行，超长省略。

| 属性 | 类型与默认行为 |
| --- | --- |
| `actionOnNewLine` | bool，默认 false。为 true 时将操作放在正文下方；横向空间不足时也会换行。请为按钮本身留出足够宽度并使用简短标签。 |
| `shape` | real，默认 4 dp 圆角 |
| `containerColor`、`contentColor` | color，分别为 inverseSurface 和 inverseOnSurface |
| `actionColor`、`actionContentColor` | color，数据生成的操作与插槽文字按钮分别使用，默认 inversePrimary |
| `dismissActionContentColor` | color，关闭图标默认 inverseOnSurface |

## 布局与交互

表面最大宽 600 dp，正文起侧 16 dp，只有文字操作时末侧 8 dp。单行高 48 dp，双行高 68 dp（指南写 64 dp，按 Specs 双行容器令牌及 AndroidX SnackbarTokens 取 68）。操作另起一行时增加按钮行高及 4 dp 底距。正文为 BodyMedium，操作为 LabelLarge，均为 14/20 dp。关闭图标 24 dp，默认按钮触控目标至少 48 dp。RTL 下起止侧镜像。

指南明确要求投影，Compose Surface 也设置 shadowElevation，因此采用 Level 3（6 dp）及主题 shadow。按钮沿用库内悬停、按压、涟漪、禁用和键盘焦点环；鼠标点击不显示键盘焦点环。宿主负责进出动画和 Esc，独立使用不自带动画、计时或焦点限制。
