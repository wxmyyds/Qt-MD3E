# FilterChip 筛选标签

[Chip](Chip.md) · [FilterChipDefaults](FilterChipDefaults.md) · [C++ 声明](../../src/components/FilterChip/FilterChip.h) · [共享实现](../../src/components/FilterChip/SelectableChipBase.cpp) · [截图](../screenshots/Chip/Variants.png)

`FilterChip` 用于一组筛选条件。必填 `selected`、`onClick`、`label`；可选 `leadingIcon` 与 `trailingIcon`。

![FilterChip](../screenshots/Chip/Variants.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.FilterChip {
    selected: false
    onClick: () => selected = !selected
    label: Component { Text { text: "Photos" } }
    leadingIcon: Component { MaterialSymbol { text: "photo" } }
}
```

默认颜色来自 `FilterChipDefaults.tonalFilterChipColors()`，默认不抬升，形状来自 `ChipShapes`。选中状态由宿主维护。
