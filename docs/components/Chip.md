# Chip 标签组

[组件总览](../components.md) · [FilterChip](FilterChip.md) · [ElevatedFilterChip](ElevatedFilterChip.md) · [InputChip](InputChip.md) · [截图](../screenshots/Chip/Variants.png)

官方依据：[Chips Overview](https://m3.material.io/components/chips/overview) · [Guidelines](https://m3.material.io/components/chips/guidelines) · [Specs](https://m3.material.io/components/chips/specs) · [Accessibility](https://m3.material.io/components/chips/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

筛选条件使用 `FilterChip` 或 `ElevatedFilterChip`，已输入的实体使用 `InputChip`；一次性辅助操作建议使用 [XS Button](Button.md)。

![FilterChip、ElevatedFilterChip 与 InputChip](../screenshots/Chip/Variants.png)

三个组件都要求 `selected`、`onClick` 和 `label: Component`，并支持 `leadingIcon`、`trailingIcon`、`shapes`、`colors`、`elevation`、`border`、`enabled` 和 `interactionSource`。`horizontalArrangement` 和 `contentPadding` 分别控制内容间距及外围内距。前置图标默认使用 `onSurfaceVariant`。

共同尺寸：容器高 32 dp，最小交互目标 48 dp，图标 18 dp，InputChip avatar 默认 24 dp；静止角 12 dp、选中全圆、按下 8 dp。普通款未选中使用透明底色和 `outlineVariant` 描边，抬升款不带描边；选中使用 `secondaryContainer/onSecondaryContainer`；状态层与涟漪复用 M3 基础交互。

选中和按下的圆角使用 FastSpatial 过渡。Tab 聚焦，Space 或 Enter 激活；禁用时不响应输入，头像不透明度降至 38%。控件向辅助技术报告选中状态与标签，复杂标签应设置 `Accessible.name`。

## Qt 适配

Compose 的 lambda 内容映射为 QML `Component`；`ChipShapes`、`SelectableChipColors` 和 `SelectableChipElevation` 是值对象，工厂参数用对象字面量表达。组件是受控的：`onClick` 只发出选择请求，不替调用方翻转 `selected`。
