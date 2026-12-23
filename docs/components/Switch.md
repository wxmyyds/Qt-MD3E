# Switch 开关

[组件总览](../components.md) · [概览](https://m3.material.io/components/switch/overview) · [指南](https://m3.material.io/components/switch/guidelines) · [规格](https://m3.material.io/components/switch/specs) · [无障碍](https://m3.material.io/components/switch/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [源码](../../src/components/Switch/Switch.qml)

用于立即生效的独立二元设置。相邻标签说明开启后会发生什么，开关内部不放文字。需要保存后才生效的多选项请用 [CheckBox](CheckBox.md)。

```qml
import QtQuick
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Row {
    id: settings
    property bool sound: true
    spacing: 12
    Text {
        id: label
        text: "提示音"
        color: Theme.colors.onSurface
        anchors.verticalCenter: parent.verticalCenter
    }
    M.Switch {
        checked: settings.sound
        onCheckedChange: value => settings.sound = value
        Accessible.name: label.text
        thumbContent: checked ? checkMark : null
        Component {
            id: checkMark
            MaterialSymbol { text: "check" }
        }
    }
}
```

## 接口与状态管理

| 属性 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `checked` | bool，必填 | 由外部持有。修改绑定值不会触发用户回调。 |
| `onCheckedChange` | 函数或 null，必填 | 收到建议的新布尔值。外部不接受时保持原状态；传 null 时由父行接管交互。 |
| `thumbContent` | Component，默认 null | 可不放图标、仅开启时放图标，或使用勾和叉分别表示开与关。 |
| `enabled` | bool，默认 true | 禁用后不响应操作，清除按压与涟漪。 |
| `colors` | [SwitchColors](SwitchColors.md) | 默认使用主题配色，可用 [SwitchDefaults.colors()](SwitchDefaults.md) 覆盖。 |
| `interactionSource` | QtObject，默认 null | 独立开关向对象的可写布尔属性 `hovered`、`focused`、`pressed` 输出状态；父行接管时改为读取这三项。 |

对应 AndroidX Compose Material 3 **1.5.0**。QML 用布局属性表达 modifier，用 Component 表达内容插槽。插槽根项按 16×16 dp 居中，若具有可写的 `iconSize` 和 `color` 属性，开关会分别绑定图标尺寸和状态颜色。图标仅作装饰，不应接收输入。

## 外观与交互

- 轨道始终为 52×32 dp、全圆角，关闭时的 2 dp 描边叠在完整底色上，切换时外缘不收缩。圆形手柄关闭时直径 16 dp，开启或有图标时 24 dp，按下立即增至 28 dp。采用分状态尺寸令牌，不使用通用的 20 dp 手柄。虽然通用令牌列出 Level 1 和 shadow，官方状态图和 Compose 实现均未显示手柄投影，默认不绘制阴影。
- 独立交互区默认 52×48 dp。整行接管时开关只占 52×32 dp，父行应提供至少 48 dp 高的目标、可访问名称、选中状态和键盘操作。相邻标签推荐 Body Large / onSurface，辅助文字用 onSurfaceVariant。
- 点击或轻触切换。按 M3 无障碍指南补充 Compose 1.5.0 尚未实现的横向拖动：释放时按中点确定状态，取消时回到外部值。RTL 同时镜像手柄和拖动方向。位置和尺寸同步使用 Expressive FastSpatial 弹簧（刚度 800、阻尼比 0.6，按 350 ms 采样），颜色使用 FastEffects（150 ms）。
- 悬停、聚焦或按下时，关闭手柄使用 onSurfaceVariant，开启手柄使用 primaryContainer。40 dp 圆形反馈随手柄移动，关闭用 onSurface，开启用 primary；悬停 8%，聚焦及按压 10%，按压时用涟漪而不叠加状态层。
- Tab / Shift+Tab 进出，Space、Enter 或回车切换。键盘焦点环位于轨道外侧，secondary、厚 3 dp、间距 2 dp；鼠标和触摸不显示键盘环。独立开关通过原生 Qt Switch 提供可切换语义，请将 `Accessible.name` 绑定到相邻标签。父行接管时内部输入项不再参与焦点和无障碍导航。

Gallery 的「Switches 开关」展示三种图标配置、父行接管、禁用和 RTL。尺寸、颜色与动效集中在 [Appearance.switchControl](../../src/theme/Appearance.qml)。
