# ContainedLoadingIndicator

[LoadingIndicator 用法与交互](LoadingIndicator.md) · [M3 规格](https://m3.material.io/components/loading-indicator/specs) · [C++ 声明](../../src/components/ContainedLoadingIndicator/ContainedLoadingIndicator.h) · [实现](../../src/components/ContainedLoadingIndicator/ContainedLoadingIndicator.cpp) · [示例场景](../../tools/screenshots/LoadingIndicator/Variants.qml)

为加载形变图标提供独立容器，在复杂背景上提高对比度。`progress` 省略时持续播放，传入 0–1 时按进度驱动。

![LoadingIndicator · ContainedLoadingIndicator 的使用场景](../screenshots/LoadingIndicator/Variants.png)

**属性**

- `real`：`progress`、`containerShape`
- `color`：`indicatorColor`、`containerColor`
- `var`：`polygons`（当前仅绘制内置形状，详见[限制](LoadingIndicator.md#无障碍与限制)）
