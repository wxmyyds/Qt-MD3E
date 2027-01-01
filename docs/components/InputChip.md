# InputChip 输入标签

[Chip](Chip.md) · [InputChipDefaults](InputChipDefaults.md) · [C++ 声明](../../src/components/InputChip/InputChip.h) · [共享实现](../../src/components/FilterChip/SelectableChipBase.cpp) · [截图](../screenshots/Chip/Variants.png)

`InputChip` 表示已输入的实体，例如收件人。必填 `selected`、`onClick`、`label`；可选 `avatar`、`leadingIcon` 和 `trailingIcon`。删除动作不是组件内置的字符串操作，建议在 `trailingIcon` 中提供图标并在父级回调中移除数据。

![InputChip](../screenshots/Chip/Variants.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.InputChip {
    selected: false
    onClick: () => {}
    label: Component { Text { text: "Alex" } }
    avatar: Component { Rectangle { width: 24; height: 24; radius: 12 } }
    trailingIcon: Component { MaterialSymbol { text: "close" } }
}
```

未选中容器仍为 12 dp，不会因为 avatar 自动变为胶囊；只有 avatar 本身是圆形。内边距由 `InputChipDefaults` 根据 avatar、图标和尾部内容组合。
