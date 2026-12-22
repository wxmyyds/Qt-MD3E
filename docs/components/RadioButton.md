# RadioButton 单选按钮

[返回组件总览](../components.md) · [组件源码](../../src/components/RadioButton/RadioButton.qml) · [Gallery 示例](../../tools/gallery/RadioButtonExample.qml)

从一组互斥选项中选择一项。通常竖排，每项配一个可点击的简短标签。官网建议不超过五项；需要多选时用 [CheckBox](CheckBox.md)。

设计依据：[概览](https://m3.material.io/components/radio-button/overview) · [指南](https://m3.material.io/components/radio-button/guidelines) · [规格与令牌](https://m3.material.io/components/radio-button/specs) · [无障碍](https://m3.material.io/components/radio-button/accessibility)。接口和动效参考 [AndroidX Compose Material 3](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) 1.5.0 的 [RadioButton.kt 源码包](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)。

## 用法

用一个值表示整组的选择。图标和标签提交同一请求，宿主更新该值后，原选项自动取消选中。不要在回调中反转布尔值。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

Column {
    id: group
    width: 240
    property int choice: 0
    Accessible.role: Accessible.Grouping
    Accessible.name: "排序方式"
    Repeater {
        model: ["相关度", "最近更新", "最多收藏"]
        M.RadioButton {
            id: option
            required property int index
            required property string modelData
            anchors.left: parent.left
            Accessible.name: modelData
            selected: group.choice === index
            onClick: () => group.choice = index
            Text {
                anchors.left: parent.right
                anchors.leftMargin: 4
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: option.modelData
                color: Theme.colors.onSurface
                font.family: Typography.bodyLarge.family
                font.pixelSize: Typography.bodyLarge.pixelSize
                Accessible.ignored: true
                MouseArea { anchors.fill: parent; onClicked: option.onClick() }
            }
        }
    }
}
```

指南建议预选一项；无障碍说明允许初始未选，例如将上例的 `choice` 初始化为 `-1`。已有选择时，不通过重复激活取消；需要退出选择时提供「无」选项或独立的清空操作。

## 公开接口

| 接口 | 类型与行为 |
| --- | --- |
| `selected` | 必填 `bool`。由调用方绑定，组件不写回；每组至多选中一项由宿主保证。 |
| `onClick` | 必填 `var`，传入无参函数或显式传 `null`。函数接收激活请求，返回值不决定选中状态。传 `null` 时只绘制指示器，不接收输入、不单独播报。 |
| `enabled` | Qt 原生 `bool`，默认 `true`。禁用后不响应，保留选中值。 |
| `colors` | QML 分组属性，分别设置 `selectedColor`、`unselectedColor`、`disabledSelectedColor`、`disabledUnselectedColor`，类型均为 `color`。 |
| `interactionSource` | 可空 `QtObject`，默认 `null`。提供 `hovered`、`focused`、`pressed` 三个布尔属性。独立交互时组件向其写入状态；整行接管时组件读取宿主提供的状态。 |

Qt 适配：用原生尺寸、锚点、布局和 `Accessible` 属性表达 Compose 的 `modifier`。交互源表达当前状态，不是 Compose 的事件流。标签由宿主排版，Gallery 用 `bodyLarge`，启用时固定为 `onSurface`，不随选中或悬停变色。

## 外观与动效

尺寸为 Qt 逻辑像素，样式见 [Appearance.radioButton](../../src/theme/Appearance.qml)。圆形图标外径 20、描边 2、实心点直径 10，状态层直径 40，独立交互目标至少 48 × 48。整行接管时指示器自然尺寸 24 × 24，宿主须提供至少 48 × 48 的命中区域。没有投影。

| 状态 | 未选中 | 已选中 |
| --- | --- | --- |
| 静止 | `onSurfaceVariant` 空心环 | `primary` 圆环和内点 |
| 悬停 / 键盘聚焦 | 图标和状态层用 `onSurface` | 图标和状态层用 `primary` |
| 按下 | 图标用 `onSurface`，涟漪用 `primary` | 图标用 `primary`，涟漪用 `onSurface` |
| 禁用 | 38% `onSurface` 空心环 | 38% `onSurface` 圆环和内点 |

- 悬停和键盘聚焦的[状态层](StateLayer.md)分别为 8% 和 10%。键盘焦点环按官网图示围绕图标，项目采用 `secondary`、间隔 2、线宽 3，外径 30。鼠标点击不显示键盘焦点环。
- 按压颜色按官网令牌区分。10% [无界涟漪](RippleEffect.md)从中心扩散至半径 20，释放后淡出，不叠加状态层。
- 内点缩放使用 FastSpatial，启用态颜色使用 DefaultEffects。项目主题默认分别为 350 和 200 ms，不是官网指定的固定时长。禁用色立即生效。

## 键盘与无障碍

同一父项下的可交互单选按钮按子项顺序组成一个键盘组。不同组使用不同父项。Tab / Shift+Tab 进入已选项；无可用的已选项时分别进入首项或末项。方向键循环移动并请求选择，跳过隐藏和禁用项，RTL 下左右反向。空格选择当前项，已选时无操作。再次按 Tab 或 Shift+Tab 离组。

为组提供标题，为每项设置与标签一致的 `Accessible.name`。交互节点使用 `Accessible.RadioButton` 和受控选中状态。整行接管时由行提供名称、角色、选择和键盘导航，指示器设 `onClick: null`；可将行的悬停、键盘焦点与按下状态绑定到交互源。尚未使用真实读屏软件验证播报。
