import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property bool portrait: settings.layout === "fullScreen"
    property bool expanded: false
    property string result: "尚未选择"
    spacing: 16
    onPortraitChanged: expanded = false

    Text {
        text: "Carousel 轮播"
        color: Theme.colors.onSurface
        font.family: Typography.headlineSmall.family
        font.pixelSize: Typography.headlineSmall.pixelSize
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        color: Theme.colors.onSurfaceVariant
        text: example.portrait ? "竖屏预览 · 上下滑动逐页浏览" : "左右拖动、滚动滚轮或使用方向键浏览风景"
    }
    M.Carousel {
        id: strip
        objectName: "currentCarousel"
        Layout.alignment: Qt.AlignHCenter
        Layout.fillWidth: !example.portrait
        Layout.preferredWidth: example.portrait ? Math.min(234, example.width) : example.width
        Layout.preferredHeight: example.portrait ? 416 : 220
        Layout.minimumWidth: 0
        LayoutMirroring.enabled: example.settings.rtl
        Accessible.name: "自然风景"
        color: example.backdrop
        enabled: example.settings.enabled
        layout: example.settings.layout
        preferredItemWidth: example.settings.preferredItemWidth
        itemSpacing: example.settings.itemSpacing
        outlined: example.settings.outlined
        reducedMotion: example.settings.reducedMotion
        model: [
            { text: "落日海湾", aspectRatio: 16/9, sky: "#ef916d", haze: "#ffdaa0", hill: "#ad515d", lake: "#4b314e" },
            { text: "松林晨雾", aspectRatio: 9/16, sky: "#65aaa2", haze: "#e1efca", hill: "#357477", lake: "#123d4d", enabled: !example.settings.disableSecond },
            { text: "蓝色山脊", aspectRatio: 1, sky: "#6794cc", haze: "#d8ecff", hill: "#426497", lake: "#162c54" },
            { text: "紫霞群岛", aspectRatio: 3/4, sky: "#8665a5", haze: "#f5b6b3", hill: "#745087", lake: "#352453" },
            { text: "金色沙丘", aspectRatio: 4/3, sky: "#efa956", haze: "#fff1bb", hill: "#c17b39", lake: "#633b30" },
            { text: "月下雪峰", aspectRatio: 1, sky: "#365079", haze: "#a8cfdd", hill: "#436083", lake: "#192940" }
        ]
        onActivated: index => example.result = "已打开 · " + model[index].text
        delegate: Rectangle {
            id: art
            gradient: Gradient {
                GradientStop { position: 0; color: modelData.sky }
                GradientStop { position: 0.65; color: modelData.haze }
            }
            Rectangle {
                width: Math.min(art.height * 0.25, art.width * 0.3)
                height: width
                radius: width / 2
                x: (parent.width - width) * (index % 2 ? 0.35 : 0.62)
                y: parent.height * 0.19
                color: "#fff4d4"
            }
            Canvas {
                anchors.fill: parent
                readonly property var scene: modelData
                onSceneChanged: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    ctx.clearRect(0, 0, width, height);
                    for (let layer = 0; layer < 3; ++layer) {
                        ctx.fillStyle = layer === 0 ? scene.hill : scene.lake;
                        ctx.globalAlpha = layer === 2 ? 1 : 0.65;
                        ctx.beginPath();
                        ctx.moveTo(0, height);
                        for (let j = 0; j <= 9; ++j) {
                            const wave = Math.sin(j * 1.1 + index + layer * 2) * 0.11 + (j % 2) * 0.045;
                            ctx.lineTo(width * j / 9, height * (0.47 + wave + 0.13 * layer));
                        }
                        ctx.lineTo(width, height);
                        ctx.closePath();
                        ctx.fill();
                    }
                }
            }
            Text {
                x: -art.parent.x + 18
                y: -art.parent.y + visibleHeight - height - 18
                visible: visibleWidth >= 78
                text: visibleWidth >= 116 ? modelData.text : modelData.text.slice(-2)
                color: "white"
                font.family: Typography.labelLarge.family
                font.pixelSize: Typography.labelLarge.pixelSize
                Accessible.ignored: true
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        M.Button {
            objectName: "carouselPrevious"
            text: "上一项"
            variant: "tonal"
            enabled: strip.enabled && strip.currentIndex > 0
            onClicked: strip.previous()
        }
        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: (strip.currentIndex + 1) + " / " + strip.count
            color: Theme.colors.onSurface
        }
        M.Button {
            objectName: "carouselNext"
            text: "下一项"
            variant: "tonal"
            enabled: strip.enabled && strip.currentIndex < strip.count - 1
            onClicked: strip.next()
        }
    }
    Text {
        objectName: "carouselStatus"
        text: example.result
        color: Theme.colors.onSurfaceVariant
    }
    M.Button {
        id: showAll
        objectName: "carouselShowAll"
        text: example.expanded ? "收起列表" : "查看全部"
        visible: !example.portrait
        enabled: strip.enabled
        variant: "text"
        onClicked: example.expanded = !example.expanded
    }
    Repeater {
        model: example.expanded ? strip.model : []
        delegate: M.Button {
            required property int index
            required property var modelData
            objectName: "carouselChoice-" + index
            Layout.fillWidth: true
            text: modelData.text
            enabled: strip.enabled && modelData.enabled !== false
            variant: index === strip.currentIndex ? "tonal" : "text"
            onClicked: {
                strip.positionViewAtIndex(index);
                example.result = "已打开 · " + modelData.text;
                showAll.forceActiveFocus(Qt.TabFocusReason);
                example.expanded = false;
            }
        }
    }
}
