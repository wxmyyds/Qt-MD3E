# SearchBarWidth 搜索应用栏宽度模式

[组件总览](../components.md) · [概览](https://m3.material.io/components/search/overview) · [指南](https://m3.material.io/components/search/guidelines) · [规格](https://m3.material.io/components/search/specs) · [无障碍](https://m3.material.io/components/search/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 声明](../../src/components/SearchBarWidth/SearchBarWidth.h) · [实现](../../src/components/SearchBarWidth/SearchBarWidth.cpp)

[SearchTopAppBar](SearchTopAppBar.md) 的 `searchBarWidth: var` 参数接受 QML 单例 `SearchBarWidth` 提供的两种宽度策略。可用宽度先扣除安全区、内距、导航和尾操作，再扣除两侧各 8 dp。默认居中，`searchBarHorizontalAlignment` 可改为逻辑起始或末端对齐。

- `Bounded`（默认）：取可用宽度与 720 dp 的较小值；不足 360 dp 时允许收窄。
- `M.SearchBarWidth.adaptive(maxWidth)`：不足 312 dp 时用全部可用宽度；否则取 312 dp 与可用宽度一半（四舍五入）中较大者。可选参数 `maxWidth` 进一步限制上限，省略或传 `Infinity` 不限宽，非正数和非数字会抛出 `RangeError`。

![依次为 Bounded、adaptive()、滚动后的 adaptive(260)](../screenshots/SearchBar/AppBar.png)
