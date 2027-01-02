# SearchBarColors 搜索条配色

[组件总览](../components.md) · [概览](https://m3.material.io/components/search/overview) · [指南](https://m3.material.io/components/search/guidelines) · [规格](https://m3.material.io/components/search/specs) · [无障碍](https://m3.material.io/components/search/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 源码](../../src/components/SearchBarColors/SearchBarColors.cpp)

![宿主示例：独立胶囊和全屏背景的配色](../screenshots/SearchBar/Contained.png)

[SearchBarDefaults.colors()](SearchBarDefaults.md) 与 `containedColors()` 创建此对象。`copy(overrides = {})` 默认深复制 `inputFieldColors`，修改原调色板不会影响副本。若调用 `copy({ inputFieldColors: custom })`，副本直接引用传入的 `custom` 对象。

| 字段 | 默认值 |
| --- | --- |
| `containerColor: color` | `surfaceContainerHigh`；`containedColors()` 用 `surfaceContainerLow` 作为全屏背景，独立胶囊仍为 `surfaceContainerHigh`。 |
| `dividerColor: color` | `outlineVariant`，用于一体式停靠和分隔式全屏布局。 |
| `inputFieldColors: TextFieldColors` | `SearchBarDefaults.inputFieldColors()`，容器和指示线透明。 |

[搜索条](SearchBar.md)的输入模板独立实例化。如需共享覆盖后的配色，请将同一对象传给搜索条和展开布局，并将其 `inputFieldColors` 显式绑定到 `SearchBarInputField.colors`。
