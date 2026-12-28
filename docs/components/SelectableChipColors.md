# SelectableChipColors

[Chip](Chip.md) · [FilterChipDefaults](FilterChipDefaults.md) · [InputChipDefaults](InputChipDefaults.md) · [截图](../screenshots/Chip/Variants.png)

`SelectableChipColors` 管理未选中、选中和禁用选中/未选中的容器、标签、前置图标和尾部图标颜色，并提供 `resolveContainer`、`resolveLabel`、`resolveLeading`、`resolveTrailing` 与 `copy(overrides)`。

![Chip 颜色](../screenshots/Chip/Variants.png)

默认 Expressive tonal 工厂使用 `onSurfaceVariant` 作为未选中内容色，选中使用 `onSecondaryContainer`。调用方可用工厂 overrides 自定义角色。
