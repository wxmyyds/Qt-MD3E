# CenterAlignedTopAppBar 居中顶部应用栏

[组件总览](../components.md) · [概览](https://m3.material.io/components/app-bars/overview) · [指南](https://m3.material.io/components/app-bars/guidelines) · [规格](https://m3.material.io/components/app-bars/specs) · [无障碍](https://m3.material.io/components/app-bars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 声明](../../src/components/CenterAlignedTopAppBar/CenterAlignedTopAppBar.h) · [共享实现](../../src/components/TopAppBar/TitleAppBar.cpp)

用于标题较短的页面。参数及操作行为同 [TopAppBar](TopAppBar.md)；`titleHorizontalAlignment` 默认 `Qt.AlignHCenter`，`colors` 默认由 [TopAppBarDefaults.centerAlignedTopAppBarColors()](TopAppBarDefaults.md) 创建。标题相对于整栏居中，若一侧操作占用过多空间，标题先移位再省略。

![顶部应用栏：起始对齐、居中、内容滚动后的固定栏](../screenshots/TopAppBar/Compact.png)

默认高 64 dp，直角，无静止阴影。标题 `titleLarge`、副标题 `labelMedium`，滚动时由 `surface` 过渡到 `surfaceContainer`。`title` 插槽必填，直接用 `Text` 会自动提供标题语义。图标按钮使用 Tab 键移焦、空格或 Enter 激活，需提供可读名称。

```qml
import QtQuick
import MD3E.Components as M

M.CenterAlignedTopAppBar {
    width: 400
    title: Text { text: "旅行手记" }
    subtitle: Text { text: "12 篇笔记" }
}
```
