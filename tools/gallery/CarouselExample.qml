pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property bool portrait: settings.layout === "fullScreen"
    readonly property int position: browseState.currentItem
    property bool expanded: false
    readonly property string initialResult: "尚未选择"
    property string result: initialResult
    function canRelease() {
        return !expanded && result === initialResult && !position && !browseState.isScrollInProgress
            && !browseState.currentItemOffsetFraction && !(strip.item instanceof ListView);
    }
    spacing: 16
    onPortraitChanged: expanded = false
    readonly property var landscapes: [
        { prefix: "落日", place: "海湾", aspectRatio: 16/9, sky: "#ef916d", haze: "#ffdaa0", hill: "#ad515d", lake: "#4b314e" },
        { prefix: "松林", place: "晨雾", aspectRatio: 9/16, sky: "#65aaa2", haze: "#e1efca", hill: "#357477", lake: "#123d4d" },
        { prefix: "蓝色", place: "山脊", aspectRatio: 1, sky: "#6794cc", haze: "#d8ecff", hill: "#426497", lake: "#162c54" },
        { prefix: "紫霞", place: "群岛", aspectRatio: 3/4, sky: "#8665a5", haze: "#f5b6b3", hill: "#745087", lake: "#352453" },
        { prefix: "金色", place: "沙丘", aspectRatio: 4/3, sky: "#efa956", haze: "#fff1bb", hill: "#c17b39", lake: "#633b30" },
        { prefix: "月下", place: "雪峰", aspectRatio: 1, sky: "#365079", haze: "#a8cfdd", hill: "#436083", lake: "#192940" }
    ]
    readonly property var scenes: {
        const places = ["山谷", "湖畔", "峡湾", "草甸", "远山", "海岸", "溪流", "林间", "山口"];
        const scenes = [];
        for (let group = 0; group <= places.length; ++group) {
            for (let i = 0; i < landscapes.length; ++i) {
                const palette = landscapes[i];
                scenes.push({
                    text: palette.prefix + (group ? places[group - 1] : palette.place),
                    aspectRatio: landscapes[(i + group) % landscapes.length].aspectRatio,
                    sky: palette.sky, haze: palette.haze, hill: palette.hill, lake: palette.lake
                });
            }
        }
        return scenes;
    }

    function goTo(index) {
        if (strip.item instanceof ListView) {
            strip.item.currentIndex = index;
            strip.item.positionViewAtIndex(index, ListView.Beginning);
        } else if (settings.reducedMotion) {
            browseState.scrollToItem(index);
        } else {
            browseState.animateScrollToItem(index);
        }
    }

    M.CarouselState {
        id: browseState
        itemCount: example.scenes.length
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        color: Theme.colors.onSurfaceVariant
        text: example.portrait ? "竖屏预览 · 上下滑动逐页浏览" : "左右拖动、滚动滚轮或使用方向键浏览风景"
    }
    Loader {
        id: strip
        objectName: "carouselPreview"
        Layout.alignment: Qt.AlignHCenter
        Layout.fillWidth: !example.portrait
        Layout.preferredWidth: example.portrait ? Math.min(234, example.width) : example.width
        Layout.preferredHeight: example.portrait ? 416 : 220
        Layout.minimumWidth: 0
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true
        enabled: example.settings.enabled && example.visible
        Rectangle { anchors.fill: parent; z: -1; color: example.backdrop }
        sourceComponent: {
            if (example.settings.reducedMotion && !example.portrait && example.settings.layout !== "uncontainedMultiAspectRatio")
                return uncontained;
            switch (example.settings.layout) {
            case "uncontained": return uncontained;
            case "centerAlignedHero": return centered;
            case "uncontainedMultiAspectRatio": return multiAspect;
            case "fullScreen": return fullScreen;
            default: return browse;
            }
        }
    }
    Component {
        id: browse
        M.HorizontalMultiBrowseCarousel {
            objectName: "currentCarousel"
            Accessible.name: "自然风景"
            state: browseState
            flingBehavior: example.settings.layout === "hero" ? M.CarouselDefaults.singleAdvanceFlingBehavior
                                                             : M.CarouselDefaults.multiBrowseFlingBehavior
            preferredItemWidth: example.settings.layout === "hero"
                ? Math.max(1, width - Appearance.carousel.smallWidth - itemSpacing) : example.settings.preferredItemWidth
            itemSpacing: example.settings.itemSpacing
            userScrollEnabled: example.settings.userScrollEnabled
            content: landscape
        }
    }
    Component {
        id: uncontained
        M.HorizontalUncontainedCarousel {
            objectName: "currentCarousel"
            Accessible.name: "自然风景"
            state: browseState
            itemWidth: example.settings.layout === "hero" || example.settings.layout === "centerAlignedHero"
                ? Math.max(1, width - Appearance.carousel.smallWidth - itemSpacing) : example.settings.preferredItemWidth
            itemSpacing: example.settings.itemSpacing
            userScrollEnabled: example.settings.userScrollEnabled
            content: landscape
        }
    }
    Component {
        id: centered
        M.HorizontalCenteredHeroCarousel {
            objectName: "currentCarousel"
            Accessible.name: "自然风景"
            state: browseState
            preferredItemWidth: example.settings.preferredItemWidth
            itemSpacing: example.settings.itemSpacing
            userScrollEnabled: example.settings.userScrollEnabled
            content: landscape
        }
    }
    Component {
        id: landscape
        Item {
            id: tile
            readonly property rect mask: parent.carouselItemDrawInfo.maskRect
            Landscape {
                sceneIndex: tile.parent.itemIndex
                imageWidth: tile.width
                x: tile.mask.x
                width: tile.mask.width
                height: tile.height
            }
        }
    }

    // Compose 没有独立的竖向全屏或多宽高比组件，使用原生列表复用同一份内容。
    Component { id: fullScreen; GalleryList { orientation: ListView.Vertical } }
    Component { id: multiAspect; GalleryList { orientation: ListView.Horizontal } }
    component GalleryList: ListView {
        id: view
        objectName: "currentCarousel"
        Accessible.name: "自然风景"
        readonly property bool vertical: orientation === ListView.Vertical
        model: example.scenes.length
        cacheBuffer: 0
        spacing: example.settings.itemSpacing
        interactive: example.settings.userScrollEnabled
        keyNavigationEnabled: interactive
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        snapMode: vertical ? ListView.SnapOneItem : ListView.NoSnap
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: 0
        preferredHighlightEnd: 0
        highlightMoveDuration: example.settings.reducedMotion ? 0 : Appearance.carousel.snapDuration
        currentIndex: example.position
        onCurrentIndexChanged: {
            if (strip.item === view && currentIndex >= 0
                    && example.settings.layout === (vertical ? "fullScreen" : "uncontainedMultiAspectRatio"))
                browseState.scrollToItem(currentIndex);
        }
        delegate: Landscape {
            required property int index
            sceneIndex: index
            width: view.vertical ? view.width : Math.round(height * scene.aspectRatio)
            height: view.height
        }
    }

    component Landscape: Item {
        id: art
        required property int sceneIndex
        property real imageWidth: width
        readonly property var scene: example.scenes[sceneIndex]
        readonly property real corner: Math.min(Appearance.carousel.radius, width / 2, height / 2)
        enabled: sceneIndex !== 1 || !example.settings.disableSecond
        clip: true
        // Keep the illustration at its natural layout size. The moving mask
        // reveals a slice of the same texture instead of rescaling the artwork.
        Canvas {
            objectName: "carouselArtwork-" + art.sceneIndex
            anchors.centerIn: parent
            width: art.imageWidth
            height: art.height
            opacity: art.enabled ? 1 : Appearance.carousel.disabledOpacity
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.clearRect(0, 0, width, height);
                const sky = ctx.createLinearGradient(0, 0, 0, height * 0.65);
                sky.addColorStop(0, art.scene.sky);
                sky.addColorStop(1, art.scene.haze);
                ctx.fillStyle = sky;
                ctx.fillRect(0, 0, width, height);
                ctx.fillStyle = "#fff4d4";
                ctx.beginPath();
                ctx.arc(width * (art.sceneIndex % 2 ? 0.35 : 0.62), height * 0.3,
                        Math.min(height * 0.125, width * 0.15), 0, Math.PI * 2);
                ctx.fill();
                for (let layer = 0; layer < 3; ++layer) {
                    ctx.fillStyle = layer === 0 ? art.scene.hill : art.scene.lake;
                    ctx.globalAlpha = layer === 2 ? 1 : 0.65;
                    ctx.beginPath();
                    ctx.moveTo(0, height);
                    for (let j = 0; j <= 9; ++j) {
                        const wave = Math.sin(j * 1.1 + art.sceneIndex + layer * 2) * 0.11 + (j % 2) * 0.045;
                        ctx.lineTo(width * j / 9, height * (0.47 + wave + 0.13 * layer));
                    }
                    ctx.lineTo(width, height);
                    ctx.closePath();
                    ctx.fill();
                }
            }
        }
        // The inner edge of this border cuts out just the four corners.
        // It works with both the scene graph and the Qt software renderer.
        Rectangle {
            anchors.fill: parent
            anchors.margins: -Appearance.carousel.radius
            color: "transparent"
            border.color: example.backdrop
            border.width: Appearance.carousel.radius
            radius: art.corner + border.width
            antialiasing: true
        }
        M.Card {
            objectName: "carouselItem-" + art.sceneIndex
            anchors.fill: parent
            clip: art.clip
            shape: art.corner
            Accessible.name: art.scene.text
            colors: M.CardColors {
                containerColor: "transparent"
                disabledContainerColor: "transparent"
                contentColor: "white"
            }
            border: example.settings.outlined ? { width: Appearance.carousel.outlineWidth, color: Theme.colors.outline } : null
            onClick: () => example.result = "已打开 · " + art.scene.text
        }
        Text {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: 18
            visible: art.width >= 78
            opacity: art.enabled ? 1 : Appearance.carousel.disabledOpacity
            text: art.width >= 116 ? art.scene.text : art.scene.text.slice(-2)
            color: "white"
            font.family: Typography.labelLarge.family
            font.pixelSize: Typography.labelLarge.pixelSize
            Accessible.ignored: true
        }
    }
    RowLayout {
        Layout.fillWidth: true
        M.FilledTonalButton {
            objectName: "carouselPrevious"
            enabled: strip.enabled && example.position > 0
            onClick: () => example.goTo(example.position - 1)
            Text { text: "上一项" }
        }
        Text {
            objectName: "carouselCounter"
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: (example.position + 1) + " / " + example.scenes.length
            color: Theme.colors.onSurface
        }
        M.FilledTonalButton {
            objectName: "carouselNext"
            enabled: strip.enabled && example.position < example.scenes.length - 1
            onClick: () => example.goTo(example.position + 1)
            Text { text: "下一项" }
        }
    }
    Text {
        objectName: "carouselStatus"
        text: example.result
        color: Theme.colors.onSurfaceVariant
    }
    M.TextButton {
        id: showAll
        objectName: "carouselShowAll"
        visible: !example.portrait
        enabled: strip.enabled
        onClick: () => example.expanded = !example.expanded
        Text { text: example.expanded ? "收起列表" : "查看全部" }
    }
    ListView {
        id: choices
        objectName: "carouselChoices"
        Layout.fillWidth: true
        Layout.preferredHeight: 240
        visible: example.expanded
        clip: true
        cacheBuffer: 0
        model: example.expanded ? example.scenes : []
        onCountChanged: if (count) Qt.callLater(revealCurrent)
        function revealCurrent() {
            if (count) positionViewAtIndex(example.position, ListView.Center);
        }
        delegate: M.TextButton {
            id: choice
            required property int index
            required property var modelData
            objectName: "carouselChoice-" + index
            width: choices.width
            enabled: strip.enabled && (index !== 1 || !example.settings.disableSecond)
            colors: index === example.position ? M.ButtonDefaults.filledTonalButtonColors() : M.ButtonDefaults.textButtonColors()
            onClick: () => {
                example.goTo(index);
                example.result = "已打开 · " + modelData.text;
                showAll.forceActiveFocus(Qt.TabFocusReason);
                example.expanded = false;
            }
            Text { text: (choice.index + 1) + " · " + choice.modelData.text }
        }
    }
}
