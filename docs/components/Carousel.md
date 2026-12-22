# Carousel 轮播

[组件总览](../components.md) · [Overview](https://m3.material.io/components/carousel/overview) · [Guidelines](https://m3.material.io/components/carousel/guidelines) · [Specs](https://m3.material.io/components/carousel/specs) · [Accessibility](https://m3.material.io/components/carousel/accessibility)

`MD3E.Components.Carousel` 用于浏览一组相关内容。每项是一个可激活的目标，委托决定显示什么，轮播负责排布、滚动、焦点和反馈。不自动播放、不循环，不负责媒体解码或打开详情页。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

M.Carousel {
    width: 440
    Accessible.name: "旅行目的地"
    model: [
        { text: "落日海湾", aspectRatio: 16/9 },
        { text: "松林晨雾", aspectRatio: 9/16 },
        { text: "蓝色山脊", aspectRatio: 1 }
    ]
    delegate: Rectangle {
        color: Theme.colors.primaryContainer
        Text {
            anchors.centerIn: parent
            visible: visibleWidth >= 100
            text: modelData.text
            color: Theme.colors.onPrimaryContainer
            font.family: Typography.labelLarge.family
            font.pixelSize: Typography.labelLarge.pixelSize
            Accessible.ignored: true
        }
    }
    onActivated: index => console.log(model[index].text)
}
```

## 布局与尺寸

| `layout` | 排布 | 拖动释放后 |
| --- | --- | --- |
| `multiBrowse`（默认） | 按可用宽度安排大、中、小项；末尾把预览移到起始侧，使末项也能放大 | 可跨多项，吸附到项目 |
| `uncontained` | 等宽，末端允许只显示下一项的一部分 | 自由滚动 |
| `uncontainedMultiAspectRatio` | 等高，按每项的 `aspectRatio`（宽除以高）计算宽度 | 自由滚动 |
| `hero` | 一个主项和一个预览项 | 一次最多切换一项 |
| `centerAlignedHero` | 至少三项时主项居中，两项时从起始侧排布；首尾不循环补位 | 一次最多切换一项 |
| `fullScreen` | 纵向铺满竖屏视口，无外边距、无圆角，页间距 16 | 一次最多切换一页 |

尺寸为 Qt 逻辑像素。横向默认项高 200，上下各留 8，起始留白 16，项间距 8；动态排布的末端也留 16。小项默认宽 48，主题范围 40～56，中项宽度取大小项的平均值。空间或项目数不足时减少预览项。全屏以组件视口判断紧凑或中等宽度竖屏：高大于宽且宽小于 840。宿主负责提供合适的视口。

## 数据和委托

- 必填 `model` 为 JavaScript 对象数组，每项提供非空字符串 `text` 作为可读名称，可设 `enabled: false`。混合宽高比布局还要求数值 `aspectRatio` 在 9:16～16:9 之间（含端点）。可附加任意展示字段。更新数据时赋予新数组，不依赖原地修改通知。
- 必填 `delegate` 是一个以可视对象为根的 QML `Component`。通过加载上下文直接读取 `index`（从 0 开始）、`modelData`、`visibleWidth`、`visibleHeight`、`sizeClass`（`large`、`medium`、`small`）和 `parallaxOffset`（逻辑轴视差）。不要把这些名字声明成委托的 `required` 属性。
- 委托由组件自动扩展并平移，`visibleWidth`、`visibleHeight` 是扩展前的项目尺寸。建议媒体铺满，标签使用 `labelLarge`，空间不足时缩短或隐藏。不要在委托中嵌套独立操作。离开视口后卸载委托，持久状态应保存在模型或宿主中。只有视口附近的项目才创建绘制层、逐帧更新位置。每项仍保留一个按钮对象以维持键盘和无障碍顺序，适用于有限集合。

## 公开接口

| 接口 | 说明 |
| --- | --- |
| `currentIndex`、只读 `count` | 当前定位索引和模型长度；空数组时索引为 -1。定位不等于激活 |
| `previous()`、`next()`、`positionViewAtIndex(index)` | 定位相邻项或指定项；忽略越界调用。禁用项仍占据布局位置 |
| `activated(index)` | 用户激活可用项目时发出；宿主据此执行操作 |
| `userScrollEnabled: bool` | 默认 `true`。关闭后禁用拖动、滚轮和焦点引起的滚动，可见项仍可激活，程序仍可定位。 |
| `minSmallItemWidth`、`maxSmallItemWidth` | `real`，默认 40、56 dp。小预览项的宽度范围，最小值须大于零且不大于最大值。 |
| `preferredItemWidth`、`itemSpacing` | 首选宽度 280，影响多项排布和等宽布局；间距默认横向 8、全屏 16 |
| `padding`、`verticalPadding` | 横向布局的水平留白和上下留白，默认 16、8 |
| `outlined`、`reducedMotion` | 默认均为 `false`。减少动效时关闭视差、动态变宽和定位、圆角过渡，横向使用等宽项且不留水平边距；保留输入反馈 |
| `enabled`、`LayoutMirroring.enabled`、`Accessible.name` | 整体启用、镜像横向布局、描述集合用途的名称 |
| 只读 `valid`、`rtl`、`offset`、`moving` | 配置有效性、实际方向、从起始侧计算的滚动距离、是否正在拖动、连续滚动等待吸附或定位。未知布局、无效数据或不符合要求的全屏视口不生成项目 |

## 外观与反馈

`color` 是轮播背景，`containerColor` 是项目底色，均默认 `surface`。软件渲染下使用背景色覆盖委托四角，**应设置不透明纯色 `color`**，不支持透出图片、渐变或透明背景。横向圆角默认 28，不超过短边的一半。`outlined` 开启时描边宽 1，`outlineColor` 默认 `outline`。

| 状态 | 反馈 |
| --- | --- |
| 静止 | 无状态层、无投影 |
| 悬停 | `stateLayerColor`（`onSurface`）8% 状态层，`shadowColor`（`shadow`）1 级轻投影 |
| 键盘聚焦 | 10% 状态层，可选描边改为 `onSurface`；`focusIndicatorColor`（`secondary`）焦点环厚 3，外距 2。自由滚动、减少动效和全屏时环置于内部，避免视口裁切 |
| 按下 | `rippleColor` 默认跟随状态层颜色，10% 有界涟漪取代状态层；横向圆角向 24 过渡 |
| 禁用 | 委托不透明度 38%，描边 12%，不响应激活 |

仅悬停时显示投影，聚焦、按下和禁用不抬升。采用轻投影、按下圆角 24、视差系数 0.12 和定位时长 350 ms 是本项目的视觉与动效选择，不是官网对各平台的固定数值。视差随项目尺寸限制，圆角使用 Expressive 快速空间动效，定位使用强调减速曲线。默认值见 [Appearance.carousel](../../src/theme/Appearance.qml)。

## 输入与无障碍

支持鼠标和触摸拖动、滚轮。拖动不会同时触发点击。吸附布局下，普通滚轮按格切换，小幅连续输入按位移滚动，停止 100 ms（`Appearance.carousel.wheelIdleDelay`）后吸附。远距离定位直接到达目标，避免在一次动画中加载大量中间项。横向 RTL 镜像位置和左右导航，模型顺序不变。容器是分组，不单独占用 Tab 停靠点；各项是按钮，名称取 `text`，描述为“序号 / 总数”。Tab、Shift+Tab 顺序浏览，跳过禁用项；横向用左右键切换、上下键离开集合，全屏用上下键翻页。空格或回车激活。滚出视口或隐藏时释放焦点。

宿主应为横向轮播提供可纵向浏览的“查看全部”入口，并将额外导航放在媒体外。见 [Gallery 示例](../../tools/gallery/CarouselExample.qml)：可用 60 项风景切换六种布局。“查看全部”按需加载，重新展开时定位当前项。自动化测试核对焦点、名称和描述，尚未用实际读屏软件验证播报。
