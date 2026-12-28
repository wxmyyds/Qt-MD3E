# ShortNavigationBarItem 短导航栏项

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-bar/overview) · [指南](https://m3.material.io/components/navigation-bar/guidelines) · [规格](https://m3.material.io/components/navigation-bar/specs) · [无障碍](https://m3.material.io/components/navigation-bar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/ShortNavigationBarItem/ShortNavigationBarItem.qml)

[短导航栏](ShortNavigationBar.md)的受控目的地。以下从上到下分别为图标在上、图标在起始侧和只显示图标。

![等宽排列、居中排列和无标签的短导航栏，左浅右深](../screenshots/ShortNavigationBar/Arrangements.png)

| 参数 | 类型 | 默认值与行为 |
| --- | --- | --- |
| `selected` | `bool` | 必填。决定选中语义和胶囊指示器。 |
| `onClick` | `var` | 必填，零参数函数；是否选中由宿主决定。 |
| `icon` | `Component` | 必填，建议用 24 dp 的 `MaterialSymbol`。 |
| `label` | `Component` | `null`；直接使用 `Text` 时按 `labelMedium` 排版，单行省略。 |
| `enabled` | `bool` | `true`；禁用时不响应输入。 |
| `iconPosition` | `int` | [NavigationItemIconPosition.Top](NavigationItemIconPosition.md)，可选 `Start`。 |
| `colors` | [NavigationItemColors](NavigationItemColors.md) | [ShortNavigationBarItemDefaults.colors()](ShortNavigationBarItemDefaults.md)。 |
| `interactionSource` | `QtObject` | `null`；传入时须有可写的布尔属性 `hovered`、`focused`、`pressed`。 |

项高 64 dp。`Top` 的 56 × 32 dp 指示器仅包住图标，与标签相隔 4 dp；`Start` 的胶囊高 40 dp，水平内距各 16 dp，图文间隔 4 dp。未选图文为 `onSurfaceVariant`，选中时使用 `secondaryContainer` 底色。选中指示器用 `Appearance.fastSpatial` 改变宽度与透明度，悬停与键盘聚焦显示状态层，按下显示涟漪。焦点环宽 3 dp。

点击、空格和 Enter 触发 `onClick`。按钮向无障碍服务提供 `PageTab` 和选中状态；名称优先取 `Accessible.name`，其次取直接传入的 `Text` 标签。无标签或复合内容请显式设置名称。
