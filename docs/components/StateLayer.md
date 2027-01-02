# StateLayer 状态层

[组件总览](../components.md) · 官方 [Interaction states](https://m3.material.io/foundations/interaction/states/overview) · [Applying states](https://m3.material.io/foundations/interaction/states/applying-states) · [State layers](https://m3.material.io/foundations/interaction/states/state-layers) · [Compose Ripple API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

![悬停、聚焦、按下和拖动状态层](../screenshots/StateLayer/Variants.png)

`StateLayer` 是本库保留的公开基础组件。[Compose Material 3 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 的 `Ripple.kt` 通过 Indication 提供反馈，没有同名独立公开 Composable。Qt 版保留单独的 `md3e::StateLayer`，透明度取自 `tokens/StateTokens.kt`。状态优先级、时长和圆角覆盖遵循本库的宿主契约。

## 用法

链接 `Qt-MD3E::md3e_components` 后，C++ 可直接创建状态层，无需 QML 引擎。以下窗口展示悬停态：

```cpp
#include <QGuiApplication>
#include <QQuickWindow>
#include <md3e/StateLayer/StateLayer.h>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    QQuickWindow window;
    window.resize(240, 120);
    window.setColor(Qt::white);
    md3e::StateLayer layer(window.contentItem());
    layer.setPosition({40, 32});
    layer.setSize({160, 56});
    layer.setLayerRadius(16);
    layer.setColor(Qt::black);
    layer.setHovered(true);
    window.show();
    return app.exec();
}
```

QML 直接实例化同一个 C++ 类型：

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    width: 160; height: 56
    radius: 16
    color: Theme.colors.primaryContainer
    M.StateLayer {
        anchors.fill: parent
        layerRadius: parent.radius
        color: Theme.colors.onPrimaryContainer
        hovered: true
    }
    Text {
        anchors.centerIn: parent
        text: qsTr("Hover me")
        color: Theme.colors.onPrimaryContainer
    }
}
```

状态由宿主绑定，StateLayer 不处理鼠标、触摸或键盘。与 [RippleEffect](RippleEffect.md) 组合时，涟漪活动期间应隐藏或停止按下状态层，避免 10% 按下层和涟漪叠加。

## 接口

| 属性 | 默认/说明 |
| --- | --- |
| `hovered`、`focused`、`pressed`、`dragged` | 四个输入状态，默认 `false`。 |
| `color` | 基础内容色，默认 `Theme.colors.onSurface`。四个状态颜色默认跟随它。 |
| `hoverColor`、`focusColor`、`pressedColor`、`draggedColor` | 按状态覆盖内容色。 |
| `hoverOpacity`、`focusOpacity`、`pressedOpacity`、`draggedOpacity` | 默认分别 0.08、0.10、0.10、0.16。 |
| `layerRadius` | 默认 0；`leftRadius`、`rightRadius` 继承统一半径，`topLeftRadius`、`bottomLeftRadius`、`topRightRadius`、`bottomRightRadius` 继承对应侧。可单独覆盖，绘制时上限为短边的一半。 |
| `activeState`、`active`、`activeColor`、`activeOpacity` | 只读生效状态与目标值。 |

多个输入同时为真时，本实现按 **dragged > pressed > focused > hovered** 选择一层，不叠加不透明度。禁用时立即清除层。`activeOpacity` 是目标值，不代表动画中间帧。

## 尺寸、动效与无障碍

状态层没有固定尺寸或命中区域；通常填充视觉表面，而宿主保留至少 48×48dp 的交互目标。无文字或排版。悬停、聚焦、按下、拖动分别在 15、45、15、45 ms 内线性进入；拖动离场 150 ms，其余离场 15 ms。令牌由 [InteractionTokens](../../src/theme/InteractionTokens.h) 定义，与 `Appearance.interaction` 共用。切换状态从当前透明度继续；禁用父项也会立即停止并清零，重新启用时按输入重新计算。状态层通过 `Accessible.ignored` 排除，不替代焦点环，也不负责阴影、选中状态或容器颜色。

圆角填充按窗口的设备像素比栅格化，再由场景图合成。大面积圆角、高 DPI 或连续改变形状会增加临时纹理与上传开销；不同后端的抗锯齿边缘和混色可能存在像素差异。

源码：[StateLayer.h](../../src/components/StateLayer/StateLayer.h) · [StateLayer.cpp](../../src/components/StateLayer/StateLayer.cpp)。
