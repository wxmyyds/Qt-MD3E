pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

ColumnLayout {
    id: root
    required property QtObject settings
    required property color backdrop
    spacing: 16

    readonly property bool isHorizontal: settings.itemOrientation === "horizontal"
    readonly property bool centered: settings.arrangement === "centered"
        || (settings.arrangement === "auto" && isHorizontal)
    readonly property real frameWidth: isHorizontal
        ? 720 + (settings.textScale - 1) * 320 : 412 + (settings.textScale - 1) * 140
    property int current: 0
    readonly property string initialStatus: "当前目的地：首页 · 点击其它项切换页面，重复点击当前选中项可将内容滚动回顶部"
    property string statusText: initialStatus
    function canRelease() {
        return statusText === initialStatus && pageFlick.atYBeginning && !pageFlick.moving && !scrollPage.running
            && compact.current === 2 && medium.current === 1;
    }
    property int reselectCount: 0

    readonly property var allDestinations: [
        { text: "首页", iconName: "home", accessibleText: "音乐首页", badge: null, headline: "为你推荐", subtitle: "根据你最近收听的古典与独立流行精选每日歌单。" },
        { text: "浏览", iconName: "explore", accessibleText: "浏览分类", badge: settings.showBadges ? true : null, headline: "发现新音乐", subtitle: "按心情、流派与全球排行榜探索最新发行的专辑。" },
        { text: "电台", iconName: "radio", accessibleText: "实时电台", badge: null, headline: "精选电台", subtitle: "24 小时不间断播放主播精选节目与现场演出录音。" },
        { text: "资料库", iconName: "library_music", accessibleText: "音乐资料库", badge: settings.showBadges ? 3 : null, headline: "个人资料库", subtitle: "管理已收藏的歌单、已下载专辑与关注音乐人。" },
        { text: "搜索", iconName: "search", accessibleText: "搜索曲库", badge: settings.showBadges ? 99 : null, headline: "全曲库搜索", subtitle: "快速查找歌曲、歌词、播客节目与演出资讯。" },
        { text: "动态", iconName: "notifications", accessibleText: "好友与音乐人动态", badge: settings.showBadges ? 1200 : null, headline: "关注动态", subtitle: "查看关注的创作者新歌发布与演出开票提醒。" }
    ]

    readonly property int effectiveCount: Math.min(
        settings.destinationCount,
        isHorizontal ? 6 : 5
    )

    onEffectiveCountChanged: if (current >= effectiveCount) activate(0)
    onCurrentChanged: {
        scrollPage.stop();
        fadeIn.stop();
        fadeOut.restart();
    }

    function activate(index) {
        const title = allDestinations[index].text;
        if (current === index) {
            ++reselectCount;
            scrollPage.to = 0;
            scrollPage.restart();
            statusText = "重复点击当前目的地「" + title + "」× " + reselectCount + " · 已将页面内容滚回顶部";
        } else {
            current = index;
            statusText = "已切换至「" + title + "」（索引 " + index + "）";
        }
    }

    component Destination: M.ShortNavigationBarItem {
        id: destination
        required property var entry
        property real labelScale: 1
        property real badgeOverhang: 0
        Accessible.name: (entry.accessibleText || entry.text)
            + (entry.badge === true ? "，有更新" : entry.badge ? "，" + entry.badge + " 条更新" : "")
        icon: M.BadgedBox {
            id: box
            readonly property color ink: parent.contentColor
            readonly property real overhang: Math.max(0, childrenRect.width - width)
            MaterialSymbol {
                text: destination.entry.iconName
                iconSize: Appearance.navigationBar.iconSize
                color: box.ink
                fill: destination.selected ? 1 : 0
            }
            badge: M.Badge {
                id: badge
                objectName: "navItemBadge"
                visible: !!destination.entry.badge
                content: typeof destination.entry.badge === "number" ? badgeNumber : null
                Component {
                    id: badgeNumber
                    Text {
                        objectName: "navBadgeCount"
                        text: destination.entry.badge > 999 ? "999+" : String(destination.entry.badge)
                    }
                }
                // 为图标外的徽标留位，保留图标与标签之间的间距。
                Binding {
                    target: destination
                    property: "badgeOverhang"
                    value: badge.visible ? box.overhang : 0
                }
            }
        }
        label: Item {
            id: caption
            readonly property real inset: destination.iconPosition === M.NavigationItemIconPosition.Start
                ? destination.badgeOverhang : 0
            implicitWidth: captionText.implicitWidth + inset
            implicitHeight: captionText.implicitHeight
            Text {
                id: captionText
                objectName: "navItemLabel"
                anchors.right: parent.right
                text: destination.entry.text
                width: Math.max(0, parent.width - caption.inset)
                font.family: Typography.labelMedium.family
                font.pixelSize: Typography.labelMedium.pixelSize * destination.labelScale
                font.weight: Typography.labelMedium.weight
                font.letterSpacing: Typography.labelMedium.letterSpacing
                color: caption.parent.contentColor
                elide: Text.ElideRight
                Accessible.ignored: true
            }
        }
    }

    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: "导航栏固定在紧凑或中等窗口底部，提供 3–5 个（中等窗口水平布局最多 6 个）同等重要的顶层目的地切换。紧凑窗口默认采用垂直堆叠等宽分布，中等窗口推荐采用水平并排居中分布。"
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: deviceFrame.implicitHeight * deviceFrame.scale + 48
        radius: Appearance.rounding.large
        color: root.backdrop

        Rectangle {
            id: deviceFrame
            anchors.centerIn: parent
            width: root.frameWidth
            scale: Math.max(0, Math.min(1, (parent.width - 32) / width))
            implicitHeight: pageViewport.height + currentBar.height
            radius: Appearance.rounding.normal
            color: Theme.colors.surface
            border.width: 1
            border.color: Theme.colors.outlineVariant
            clip: true
            LayoutMirroring.enabled: root.settings.rtl
            LayoutMirroring.childrenInherit: true

            Column {
                width: parent.width

                Item {
                    id: pageViewport
                    width: parent.width
                    height: 204
                    clip: true

                    Flickable {
                        id: pageFlick
                        objectName: "navDemoFlickable"
                        anchors.fill: parent
                        contentWidth: width
                        contentHeight: pageColumn.implicitHeight + 28
                        boundsBehavior: Flickable.StopAtBounds

                        property int displayedIndex: 0
                        NumberAnimation {
                            id: scrollPage
                            target: pageFlick
                            property: "contentY"
                            duration: Appearance.durations.expressiveDefaultSpatial
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Appearance.curves.standard
                        }
                        NumberAnimation {
                            id: fadeOut
                            target: pageFlick
                            property: "opacity"
                            to: 0
                            duration: Appearance.fastEffects.duration
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Appearance.fastEffects.curve
                            onFinished: {
                                pageFlick.displayedIndex = root.current;
                                pageFlick.contentY = 0;
                                fadeIn.restart();
                            }
                        }
                        NumberAnimation {
                            id: fadeIn
                            target: pageFlick
                            property: "opacity"
                            to: 1
                            duration: Appearance.slowEffects.duration
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Appearance.slowEffects.curve
                        }

                        ColumnLayout {
                            id: pageColumn
                            x: 20
                            y: 16
                            width: pageFlick.width - 40
                            spacing: 10

                            readonly property var dest: root.allDestinations[pageFlick.displayedIndex]

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10
                                MaterialSymbol {
                                    iconSize: 28
                                    text: pageColumn.dest.iconName
                                    fill: 1
                                    color: Theme.colors.primary
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: pageColumn.dest.headline
                                    color: Theme.colors.onSurface
                                    font.family: Typography.titleLarge.family
                                    font.pixelSize: Typography.titleLarge.pixelSize
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                wrapMode: Text.Wrap
                                text: pageColumn.dest.subtitle
                                color: Theme.colors.onSurfaceVariant
                                font.family: Typography.bodyMedium.family
                                font.pixelSize: Typography.bodyMedium.pixelSize
                            }

                            Repeater {
                                model: 4
                                delegate: Rectangle {
                                    id: track
                                    required property int index
                                    Layout.fillWidth: true
                                    implicitHeight: 44
                                    radius: Appearance.rounding.small
                                    color: Theme.colors.surfaceContainerLow

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10
                                        MaterialSymbol {
                                            iconSize: 20
                                            text: "music_note"
                                            fill: 0
                                            color: Theme.colors.secondary
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: pageColumn.dest.text + " · 精选内容 #" + (track.index + 1)
                                            color: Theme.colors.onSurface
                                            font.family: Typography.bodyMedium.family
                                            font.pixelSize: Typography.bodyMedium.pixelSize
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                            }
                        }
                    }

                    M.FloatingActionButton {
                        objectName: "navPlayAll"
                        visible: root.settings.showFab
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 16
                        containerColor: Theme.colors.secondaryContainer
                        Accessible.name: "播放全部"
                        onClick: () => root.statusText = "正在播放「" + pageColumn.dest.text + "」全部曲目"
                        MaterialSymbol { text: "play_arrow" }
                    }
                }

                M.ShortNavigationBar {
                    id: currentBar
                    objectName: "currentNavigationBar"
                    width: parent.width
                    height: implicitHeight + (root.isHorizontal ? 0 : (root.settings.textScale - 1) * Typography.labelMedium.lineHeight)
                    arrangement: root.centered ? M.ShortNavigationBarArrangement.Centered : M.ShortNavigationBarArrangement.EqualWeight
                    enabled: root.settings.enabled
                    Repeater {
                        model: root.effectiveCount
                        delegate: Destination {
                            required property int index
                            objectName: "navDestination-" + index
                            entry: root.allDestinations[index]
                            enabled: index !== 2 || !root.settings.disableThird
                            iconPosition: root.isHorizontal ? M.NavigationItemIconPosition.Start : M.NavigationItemIconPosition.Top
                            labelScale: root.settings.textScale
                            selected: root.current === index
                            onClick: () => root.activate(index)
                        }
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 12
        Text {
            objectName: "navigationBarStatus"
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: root.statusText
            color: Theme.colors.onSurface
            font.family: Typography.labelLarge.family
            font.pixelSize: Typography.labelLarge.pixelSize
        }
        M.FilledTonalButton {
            objectName: "scrollDownDemoButton"
            minContainerHeight: M.ButtonDefaults.extraSmallContainerHeight
            shapes: M.ButtonDefaults.shapesFor(minContainerHeight)
            Text { text: "向下滚动内容" }
            onClick: () => {
                scrollPage.to = Math.max(0, pageFlick.contentHeight - pageFlick.height);
                scrollPage.restart();
            }
        }
    }

    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: "紧凑窗口（垂直堆叠）与中等窗口（水平并排）子组件声明示例"
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: compareCol.implicitHeight + 40
        radius: Appearance.rounding.large
        color: root.backdrop

        ColumnLayout {
            id: compareCol
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    text: "紧凑窗口 · 垂直导航项（圆点与数字徽标）"
                    color: Theme.colors.onSurfaceVariant
                    font.family: Typography.labelMedium.family
                    font.pixelSize: Typography.labelMedium.pixelSize
                }
                Item {
                    Layout.fillWidth: true
                    implicitHeight: compact.implicitHeight * compact.scale
                    M.ShortNavigationBar {
                        id: compact
                        objectName: "declarativeVerticalBar"
                        anchors.centerIn: parent
                        width: 380
                        scale: Math.max(0, Math.min(1, parent.width / width))
                        property int current: 2
                        Repeater {
                            model: [
                                { text: "首页", iconName: "home" }, { text: "出行", iconName: "commute", badge: true },
                                { text: "已保存", iconName: "bookmark", badge: 3 }, { text: "个人", iconName: "person" }
                            ]
                            delegate: Destination {
                                required property int index
                                required property var modelData
                                entry: modelData
                                selected: compact.current === index
                                onClick: () => compact.current = index
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    text: "中等窗口 · 水平导航项（居中排列，胶囊包裹图标与文字）"
                    color: Theme.colors.onSurfaceVariant
                    font.family: Typography.labelMedium.family
                    font.pixelSize: Typography.labelMedium.pixelSize
                }
                Item {
                    Layout.fillWidth: true
                    implicitHeight: medium.implicitHeight * medium.scale
                    M.ShortNavigationBar {
                        id: medium
                        objectName: "declarativeHorizontalBar"
                        anchors.centerIn: parent
                        width: Math.max(640, parent.width)
                        scale: Math.max(0, Math.min(1, parent.width / width))
                        property int current: 1
                        arrangement: M.ShortNavigationBarArrangement.Centered
                        Repeater {
                            model: [
                                { text: "收件箱", iconName: "mail", badge: 8 }, { text: "聊天", iconName: "chat", badge: true },
                                { text: "空间", iconName: "groups" }, { text: "会议", iconName: "videocam" }
                            ]
                            delegate: Destination {
                                required property int index
                                required property var modelData
                                iconPosition: M.NavigationItemIconPosition.Start
                                entry: modelData
                                selected: medium.current === index
                                onClick: () => medium.current = index
                            }
                        }
                    }
                }
            }
        }
    }
}
