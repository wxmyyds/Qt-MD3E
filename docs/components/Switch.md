# Switch 开关

[组件总览](../components.md) · [SwitchDefaults](SwitchDefaults.md) · [SwitchColors](SwitchColors.md) · [源码](../../src/components/Switch/Switch.cpp) · [截图](../screenshots/Switch/States.png)

官方依据：[Switch Overview](https://m3.material.io/components/switch/overview) · [Guidelines](https://m3.material.io/components/switch/guidelines) · [Specs](https://m3.material.io/components/switch/specs) · [Accessibility](https://m3.material.io/components/switch/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

`Switch` 是立即生效的二元设置。它不包含文本标签，标签应由父布局提供。

![Switch 的开启、禁用与标签组合](../screenshots/Switch/States.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.Switch {
    checked: true
    onCheckedChange: value => checked = value
    Accessible.name: "提示音"
    thumbContent: checked ? checkIcon : null
    Component {
        id: checkIcon
        MaterialSymbol { text: "check" }
    }
}
```

`checked`、`onCheckedChange` 必填。回调收到建议的新值，组件不直接写回外部状态；传 null 可由父行接管交互。`thumbContent` 为可空 Component，`colors` 默认来自 `SwitchColors`，`interactionSource` 可观察 hovered/focused/pressed。

## 视觉与交互

轨道 52 × 32 dp、全圆角、2 dp 关闭描边；未选中手柄 16 dp，选中或带图标 24 dp，按下/拖动 28 dp。独立交互目标至少 52 × 48 dp。选中轨道为 `primary`、手柄 `onPrimary`、选中图标 `onPrimaryContainer`；关闭轨道为 `surfaceContainerHighest`、手柄 `outline`。按压使用涟漪，状态层直径 40 dp；焦点环为 `secondary`。

Switch 支持点击、键盘 Space/Enter 和水平拖动，RTL 会镜像位置。位置和手柄尺寸采用快速空间动效；颜色按 Compose 状态语义切换，不把自定义 `SwitchColors` 在交互态强行替换为另一组颜色。禁用后清除交互反馈并使用禁用颜色。

## 无障碍

交互实例以 Qt Switch 语义暴露 `Accessible.checkable` 与 `Accessible.checked`，请绑定相邻标签的 `Accessible.name`。父行接管时，父行负责整行名称、触控目标和键盘导航；图标插槽应忽略无障碍。真实屏幕阅读器尚未在本地离屏环境验证。
