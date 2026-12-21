# CheckBox 复选框

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/checkbox/overview) · [Specs](https://m3.material.io/components/checkbox/specs) · [Guidelines](https://m3.material.io/components/checkbox/guidelines) · [Accessibility](https://m3.material.io/components/checkbox/accessibility)

`MD3E.Components.CheckBox` 用于多选相关项目，也可在桌面端开关单个选项。点击方框或标签立即切换。组件基于 [Qt Quick CheckBox](https://doc.qt.io/qt-6.8/qml-qtquick-controls-checkbox.html)，与 Qt Quick Controls 同名，建议使用模块别名。

## 二态

```qml
import QtQuick
import MD3E.Components as M

M.CheckBox {
    text: "接收活动提醒"
    checked: true
    onToggled: console.log("接收提醒：", checked)
}
```

## 父子联动

用非互斥的 Qt 按钮组汇总子项，父项本身不要加入组。部分子项选中时父项显示横线，点击父项全选，再点一次清空。半选由宿主计算，不是手动切换的中间步骤。

```qml
import QtQuick
import QtQuick.Controls as Controls
import MD3E.Components as M

Column {
    Controls.ButtonGroup { id: options; exclusive: false }
    M.CheckBox {
        text: "全部通知"
        tristate: true
        checkState: options.checkState
        onClicked: options.checkState = checkState
    }
    M.CheckBox {
        text: "活动开始"
        checked: true
        Controls.ButtonGroup.group: options
    }
    M.CheckBox {
        text: "日程变更"
        Controls.ButtonGroup.group: options
    }
}
```

## 接口

| 属性或信号 | 说明 |
| --- | --- |
| `text`、`font` | 单行纯文本，空间不足时省略。无标签时必须指定非空的 `Accessible.name` |
| `checked`、`checkState` | 默认未选。二态用布尔值，三态用 `Qt.Unchecked`、`Qt.PartiallyChecked`、`Qt.Checked`；不要同时绑定两者 |
| `tristate`、`nextCheckState` | 默认二态。启用三态时，默认从未选或半选切换为选中，从选中切换为未选；可以覆盖回调 |
| `clicked`、`toggled` | 普通二态可用 `onToggled`。Qt 通过回调设置三态时不依赖 `toggled`，用 `onClicked` 处理激活，用 `onCheckStateChanged` 观察所有状态变化 |
| `error`、`enabled` | 错误默认关闭，只改变反馈，不阻止选择；禁用时不接受输入 |
| 只读 `selected`、`valid`、`disabledColor` | 选中或半选时 `selected` 为真；无障碍名称为空白时无效且默认隐藏；禁用色由主题生成 |
| 颜色覆盖 | `containerColor`、`markColor`、`outlineColor`、`labelColor`、`stateLayerColor`、`rippleColor`、`focusIndicatorColor` |

## 外观与交互

方框和标记画布为 18×18，圆角 2，空框描边 2，圆形状态层直径 40，默认触控目标至少 48×48。无投影。标签使用 `bodyLarge`，启用时始终为 `onSurface`。RTL 时方框在右，标签靠近方框，勾号方向不变。

| 状态 | 默认反馈 |
| --- | --- |
| 未选 | 透明底，`onSurfaceVariant` 描边，交互时描边改为 `onSurface` |
| 选中或半选 | `primary` 底，无描边，`onPrimary` 勾号或横线 |
| 悬停、键盘聚焦 | 状态层分别为 8%、10%；未选用 `onSurface`，选中或半选用 `primary`。仅键盘聚焦时显示 `secondary` 圆环，厚 3、外距 2 |
| 按下 | 中心扩散的 10% 有界涟漪，未选用 `primary`，选中或半选用 `onSurface`。涟漪期间隐藏状态层 |
| 错误 | 描边或底色、状态层和涟漪改为 `error`，标记为 `onError`；焦点环不变 |
| 禁用 | 优先于错误。描边或底色、标签为 38% 的 `onSurface`，标记为 `surface`，无交互反馈 |

尺寸和动效由 [Appearance.checkBox](../../src/theme/Appearance.qml) 配置。标签排版、底色和标记的 150 ms 快速过渡是项目选择；状态层与涟漪复用库内组件。焦点环外径 50，宿主应为最小目标四周预留至少 1 像素，避免裁切。

## 键盘与无障碍

官方无障碍页的键盘表描述的是 Chip，因此本项目采用 Tab / Shift+Tab 导航，空格、回车和数字键盘回车切换，跳过禁用项。控件作为单个复选框暴露，名称默认取标签，`Accessible.checked` 表示全选，`Accessible.checkStateMixed` 表示半选。错误原因由宿主提供可见说明和 `Accessible.description`，不应仅靠颜色传达。

[Gallery 示例](../../tools/gallery/CheckBoxExample.qml) 可切换三种状态、标签、错误、禁用和 RTL，并提供独立的父子联动示例。已核对无障碍属性，尚未用真实读屏软件验证播报。
