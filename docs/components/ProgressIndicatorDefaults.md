# ProgressIndicatorDefaults

[ProgressIndicator 用法与交互](ProgressIndicator.md) · [M3 规格](https://m3.material.io/components/progress-indicators/specs) · [C++ 声明](../../src/components/ProgressIndicatorDefaults/ProgressIndicatorDefaults.h) · [实现](../../src/components/ProgressIndicatorDefaults/ProgressIndicatorDefaults.cpp) · [示例场景](../../tools/screenshots/ProgressIndicator/Variants.qml)

平直指示器的颜色、笔端、线宽、轨道间隙与终点标记。确定和不确定圆形进度各有轨道及笔端默认值。

![ProgressIndicator · ProgressIndicatorDefaults 的使用场景](../screenshots/ProgressIndicator/Variants.png)

可选值：`Round`、`Butt`。

**只读**

- `color`：`linearColor`、`circularColor`、`linearTrackColor`、`circularDeterminateTrackColor`、`circularIndeterminateTrackColor`
- `real`：`circularStrokeWidth`、`linearTrackStopIndicatorSize`、`linearIndicatorTrackGapSize`、`circularIndicatorTrackGapSize`
- `int`：`linearStrokeCap`、`circularDeterminateStrokeCap`、`circularIndeterminateStrokeCap`
