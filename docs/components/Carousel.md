# Carousel 轮播

[组件总览](../components.md) · [源码](../../src/components/HorizontalMultiBrowseCarousel/CarouselBase.cpp) · [滚动与吸附](../../src/components/HorizontalMultiBrowseCarousel/CarouselMotion.cpp) · [截图](../screenshots/Carousel/Variants.png)

官方依据：[Carousel Overview](https://m3.material.io/components/carousel/overview) · [Guidelines](https://m3.material.io/components/carousel/guidelines) · [Specs](https://m3.material.io/components/carousel/specs) · [Accessibility](https://m3.material.io/components/carousel/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/carousel/package-summary) · [AndroidX 排列算法](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/carousel/Arrangement.kt) · [关键线与边界](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/carousel/Keylines.kt) · [Compose Material 3 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [Qt Flickable](https://doc.qt.io/qt-6.8/qml-qtquick-flickable.html)

本库只公开 Compose Material 3 Expressive 的三个横向轮播：`HorizontalMultiBrowseCarousel`、`HorizontalUncontainedCarousel` 和 `HorizontalCenteredHeroCarousel`。轮播负责 keyline 排布、滚动、吸附和委托裁剪；委托决定颜色、形状、媒体和是否可点击。

![三种横向 Carousel 效果](../screenshots/Carousel/Variants.png)

## 共同用法

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

M.HorizontalMultiBrowseCarousel {
    width: 480; height: 220
    state: M.CarouselState { itemCount: 5 }
    preferredItemWidth: 220
    content: Component {
        Item {
            id: tile
            readonly property rect mask: parent.carouselItemDrawInfo.maskRect
            readonly property int itemIndex: parent.itemIndex
            Rectangle {
                x: tile.mask.x
                width: tile.mask.width
                height: tile.height
                color: Theme.colors.primaryContainer
                radius: Appearance.carousel.radius
                Text { anchors.centerIn: parent; text: tile.itemIndex + 1; color: Theme.colors.onPrimaryContainer }
            }
        }
    }
}
```

`content` 的根项通过 `parent.itemIndex` 读取索引，通过 `parent.carouselItemDrawInfo` 读取绘制信息（`size`、`minSize`、`maxSize`、`maskRect`）。QML 适配不强制委托必须可点击，也不把媒体解码、详情导航或自动播放放进轮播。

## 变体

| 类型 | 必填参数 | 默认滚动策略 |
| --- | --- | --- |
| `HorizontalMultiBrowseCarousel` | `state`、`preferredItemWidth`、`content` | `CarouselDefaults.singleAdvanceFlingBehavior` |
| `HorizontalUncontainedCarousel` | `state`、`itemWidth`、`content` | `CarouselDefaults.noSnapFlingBehavior` |
| `HorizontalCenteredHeroCarousel` | `state`、`content` | `singleAdvance`，`preferredItemWidth: -1` |

`itemSpacing` 和 `contentPadding` 默认均为 0；MultiBrowse 和 CenteredHero 的 `minSmallItemWidth` / `maxSmallItemWidth` 默认 40 / 56 dp；`userScrollEnabled` 默认 true。MultiBrowse 和 CenteredHero 允许按住连续拖过多项。默认单项限制只作用于松手后的惯性滑动，不会退回按下时的项目。若需要快速甩动后继续滑过多项，可像 Gallery 的“多项浏览”示例一样指定 `flingBehavior: M.CarouselDefaults.multiBrowseFlingBehavior`。

CenteredHero 项目足够时将主项置于两侧预览之间，首项贴起始边，末项贴结束边。显式设置较小的 `preferredItemWidth` 可同时显示多个大项。Uncontained 不拉伸尾项填充空白，滚动距离以内容宽度减去视口宽度为限。

## 状态与输入

`CarouselState` 提供 `initialItem`、`itemCount`、只读 `currentItem`、`currentItemOffsetFraction` 和 `isScrollInProgress`，以及 `scrollToItem(item)`、`animateScrollToItem(item)`。索引由组件限制在有效范围；远距离动画先跳到目标附近再吸附，避免一次创建全部中间项。多个项目可能共用同一停靠位置。在这些项目间显式定位时，`currentItem` 会更新，内容不移动，也不启动滚动动画。

- Tab 进入轮播时，优先聚焦当前项内可通过 Tab 到达的控件。左右键按项目移动，Home / End 定位首尾；RTL 镜像左右方向，不改变模型顺序。鼠标、触摸、滚轮和导航键都遵守 `userScrollEnabled`，程序定位不受此开关限制。
- 键盘定位期间，原项目释放焦点；停稳后，若焦点仍在轮播容器上，则转给目标项内第一个可聚焦控件。目标项没有可用的 Tab 焦点时，焦点留在容器，Enter / Space 不执行操作。委托移出视口后，即使仍在缓存中也不能接收按键。
- 鼠标拖动、触摸或滚轮滚动后转移焦点时，不触发键盘焦点环。Tab 和方向键导航保留控件的[键盘焦点反馈](https://doc.qt.io/qt-6.8/qml-qtquick-controls-control.html#visualFocus-prop)。Gallery 在每个风景项目的 [Card](Card.md) 上设置 `clip: true`，让焦点环画在卡片内侧，避免被项目遮罩截断。

吸附型轮播在慢拖松手时停到最近的布局位置，快速甩动按当前速度减速并以临界阻尼弹簧吸附。滚轮按目标位置累加，精确滚动设备提供的像素增量直接驱动位移。无边界轮播默认保留自由停靠位置。

轮播只实例化可视区及其附近的委托；需持久保存的状态应放在模型中。媒体可按委托的完整尺寸绘制，由轮播的动态遮罩裁剪，避免将图片宽度绑定到 `maskRect.width` 而导致画面挤压。Gallery 的“减少动效”使用等宽的无边界横向轮播，关闭动态变形和视差。

轮播容器使用列表语义，委托内容应有可读名称；应用应提供“查看全部”等替代入口。不要依赖子项宽度变化实现渐变，委托可读取 `carouselItemDrawInfo` 并用自己的裁剪形状。本库不提供 Compose 的 `Modifier.maskClip` 扩展函数。

## 已确认的差异与限制

- 轮播在 C++ 中处理拖动和惯性，按实际滚动距离在关键线之间插值。吸附刚度由 `Appearance.carousel.snapStiffness` 控制，默认 400。Qt 与 Android Pager 的速度采样和惯性衰减不同，滑行距离和中间帧不保证一致。
- [Qt Quick 的 `visible` 属性](https://doc.qt.io/qt-6.8/qml-qtquick-item.html#visible-prop)不会自动清除键盘焦点。轮播在缓存项完全移出视口时同时禁用该项，重新进入时仍遵守委托自身的禁用状态。
- QML 没有 Compose 的作用域委托，`content` 改为 `Component`，由委托的父项通过 `carouselItemDrawInfo` 提供绘制信息。
- 当前实现支持三个官方公开横向类型；全屏纵向轮播和多宽高比变体不作为自定义公共类型。
- `HorizontalMultiBrowseCarousel` 的 keyline 求解和裁剪在 Qt Quick 中实现，默认不绘制内置背景/涟漪；需要交互时请在 `content` 中组合按钮。
