# Carousel 轮播

[组件总览](../components.md) · [源码](../../src/components/HorizontalMultiBrowseCarousel/CarouselBase.qml) · [截图](../screenshots/Carousel/Variants.png)

官方依据：[Carousel Overview](https://m3.material.io/components/carousel/overview) · [Guidelines](https://m3.material.io/components/carousel/guidelines) · [Specs](https://m3.material.io/components/carousel/specs) · [Accessibility](https://m3.material.io/components/carousel/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/carousel/package-summary) · [AndroidX 排列算法](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/carousel/Arrangement.kt) · [关键线与边界](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/carousel/Keylines.kt)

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

`itemSpacing` 和 `contentPadding` 默认均为 0；MultiBrowse 和 CenteredHero 的 `minSmallItemWidth` / `maxSmallItemWidth` 默认 40 / 56 dp；`userScrollEnabled` 默认 true。MultiBrowse 和 CenteredHero 默认一次最多前进一项，需显式选择 `CarouselDefaults.multiBrowseFlingBehavior` 才允许多项惯性浏览。

CenteredHero 项目足够时将主项置于两侧预览之间，首项贴起始边，末项贴结束边。显式设置较小的 `preferredItemWidth` 可同时显示多个大项。Uncontained 不拉伸尾项填充空白，滚动距离以内容宽度减去视口宽度为限。

## 状态与输入

`CarouselState` 提供 `initialItem`、`itemCount`、只读 `currentItem`、`currentItemOffsetFraction` 和 `isScrollInProgress`，以及 `scrollToItem(item)`、`animateScrollToItem(item)`。索引由组件限制在有效范围；远距离动画先跳到目标附近再吸附，避免一次创建全部中间项。Tab 可聚焦轮播，Home / End 定位首尾。鼠标、触摸、滚轮和方向键均尊重 `userScrollEnabled`，RTL 只镜像视觉方向，不改变模型顺序。

轮播容器使用列表语义，委托内容应有可读名称；应用应提供“查看全部”等替代入口。不要依赖子项宽度变化实现渐变，委托可读取 `carouselItemDrawInfo` 并用自己的裁剪形状。项目的 Qt 适配使用 Loader 作为委托上下文，不提供 Compose 的 `Modifier.maskClip` 扩展函数。

## 已确认的差异与限制

- Qt 通过相邻停靠位置之间的插值计算裁剪区，使用主题动效而非 Android Pager 的物理引擎；自由滑动的减速距离和中间帧可能不同。
- QML 没有 Compose 的作用域委托，`content` 改为 `Component`，并通过 Loader 属性传递绘制信息。
- 当前实现支持三个官方公开横向类型；全屏纵向轮播和多宽高比变体不作为自定义公共类型。
- `HorizontalMultiBrowseCarousel` 的 keyline 求解和裁剪在 Qt Quick 中实现，默认不绘制内置背景/涟漪；需要交互时请在 `content` 中组合按钮。
