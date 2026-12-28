pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Column {
    id: example
    required property QtObject settings
    readonly property QtObject spec: Appearance.toolbar
    readonly property M.FloatingToolbarColors standard: M.FloatingToolbarDefaults.standardFloatingToolbarColors()
    readonly property M.FloatingToolbarColors vibrant: M.FloatingToolbarDefaults.vibrantFloatingToolbarColors()
    readonly property bool isVibrant: settings.variant === "vibrant"
    readonly property bool exitOnScroll: settings.scrollMode === "exit"
    enabled: settings.enabled
    spacing: 12

    component Heading: Text {
        width: example.width
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
        font.weight: Typography.titleMedium.weight
        wrapMode: Text.Wrap
    }

    component PlaybackOptions: M.HorizontalFloatingToolbar {
        expanded: true
        M.IconButton { text: "随机播放"; iconName: "shuffle"; variant: "standard"; checkable: true }
        M.IconButton { text: "循环播放"; iconName: "repeat"; variant: "standard"; checkable: true }
        M.IconButton { text: "收藏"; iconName: "favorite"; variant: "standard"; checkable: true; checked: true }
    }

    Heading { text: "标准与鲜明 · 点击切换播放选项" }
    Rectangle {
        width: parent.width
        implicitHeight: options.implicitHeight
        color: Theme.colors.surface
        Flow {
            id: options
            width: parent.width
            padding: example.spec.horizontalMargin
            topPadding: example.spec.verticalMargin
            bottomPadding: example.spec.verticalMargin
            spacing: example.spec.horizontalMargin
            PlaybackOptions { objectName: "toolbarStandard"; colors: example.standard }
            PlaybackOptions { objectName: "toolbarVibrant"; colors: example.vibrant }
        }
    }

    Heading { text: "停靠 · 窄屏时将尾部操作移入菜单" }
    Rectangle {
        width: parent.width
        implicitHeight: status.implicitHeight + docked.height
        color: Theme.colors.surface
        Text {
            id: status
            objectName: "toolbarStatus"
            width: parent.width
            padding: 16
            text: "请选择一项歌单操作"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.bodyMedium.family
            font.pixelSize: Typography.bodyMedium.pixelSize
        }
        M.FlexibleBottomAppBar {
            id: docked
            objectName: "toolbarDocked"
            width: parent.width
            anchors.bottom: parent.bottom
            readonly property var actions: [
                { text: "播放全部", iconName: "play_arrow" }, { text: "加入队列", iconName: "playlist_add" },
                { text: "分享", iconName: "share" }, { text: "下载", iconName: "download" },
                { text: "编辑歌单", iconName: "edit" }, { text: "复制链接", iconName: "link" },
                { text: "查看详情", iconName: "info" }
            ]
            // 预留“更多”按钮，按宿主宽度分配其余操作。
            readonly property int directCount: Math.max(0, Math.min(actions.length - 2,
                Math.floor((width - contentPadding.start - contentPadding.end - more.implicitWidth)
                           / (more.implicitWidth + example.spec.dockedSpacing))))
            Repeater {
                model: docked.actions.slice(0, docked.directCount)
                delegate: M.IconButton {
                    required property var modelData
                    variant: "standard"
                    text: modelData.text
                    iconName: modelData.iconName
                    onClicked: status.text = "最近操作 · " + text
                }
            }
            M.IconButton {
                id: more
                objectName: "toolbarMore"
                text: "更多操作"
                iconName: "more_vert"
                variant: "standard"
                down: pressed || overflow.visible
                onClicked: overflow.open()
                M.Menu {
                    id: overflow
                    objectName: "toolbarOverflow"
                    target: more
                    items: docked.actions.slice(docked.directCount)
                    onTriggered: path => status.text = "最近操作 · " + items[path[0]].text
                }
            }
        }
    }

    Heading { text: "播放队列 · 用属性面板切换工具栏，在列表内滚动" }
    Rectangle {
        id: player
        objectName: "toolbarPlayer"
        width: parent.width
        implicitHeight: 336
        color: Theme.colors.surface
        clip: true
        property var tracks: ["晴空", "落日大道", "河岸", "夜航", "风吹麦浪", "山间小径", "初雪", "晨光",
                              "空谷", "远方来信", "星月", "海边车站", "漫步", "薄雾", "夏夜", "归途"]
        property int current: 0
        property bool playing: false
        property int added: 0
        function addTrack() {
            tracks = ["新曲目 " + (++added)].concat(tracks);
            current = 0;
            example.resetScroll();
        }
        Flickable {
            id: list
            objectName: "toolbarFlickable"
            anchors.fill: parent
            contentWidth: width
            contentHeight: songs.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            Column {
                id: songs
                width: list.width
                bottomPadding: vertical.visible ? 0 : example.spec.mediumFabSize + example.spec.verticalMargin
                Repeater {
                    model: player.tracks
                    delegate: Text {
                        required property int index
                        required property string modelData
                        width: songs.width - (vertical.visible ? vertical.width + example.spec.horizontalMargin : 0)
                        padding: 14
                        text: (index + 1) + "    " + modelData + (index === player.current ? player.playing ? " · 正在播放" : " · 已暂停" : "")
                        elide: Text.ElideRight
                        color: index === player.current ? Theme.colors.primary : Theme.colors.onSurface
                        font.family: Typography.bodyLarge.family
                        font.pixelSize: Typography.bodyLarge.pixelSize
                    }
                }
            }
        }

        M.HorizontalFloatingToolbar {
            id: horizontal
            objectName: "toolbarHorizontal"
            visible: example.settings.direction === "horizontal"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: example.spec.verticalMargin
            expanded: example.settings.expanded
            colors: example.isVibrant ? example.vibrant : example.standard
            floatingActionButton: example.addButton
            leadingContent: example.settings.showFab ? null : previous
            trailingContent: example.settings.showFab ? null : next
            readonly property M.FloatingToolbarScrollBehavior exitBehavior: M.FloatingToolbarDefaults.ExitAlwaysScrollBehavior {
                flickable: list
                exitDirection: M.FloatingToolbarExitDirection.Bottom
            }
            scrollBehavior: visible && example.exitOnScroll ? exitBehavior : null
            Previous { visible: example.settings.showFab }
            Play {}
            Next { visible: example.settings.showFab }
        }
        M.VerticalFloatingToolbar {
            id: vertical
            objectName: "toolbarVertical"
            visible: example.settings.direction === "vertical"
            anchors.right: parent.right
            anchors.rightMargin: example.spec.verticalMargin
            anchors.bottom: parent.bottom
            anchors.bottomMargin: example.spec.verticalMargin
            expanded: example.settings.expanded
            colors: example.isVibrant ? example.vibrant : example.standard
            floatingActionButton: example.addButton
            leadingContent: example.settings.showFab ? null : previous
            trailingContent: example.settings.showFab ? null : next
            readonly property M.FloatingToolbarScrollBehavior exitBehavior: M.FloatingToolbarDefaults.ExitAlwaysScrollBehavior {
                flickable: list
                exitDirection: M.FloatingToolbarExitDirection.End
            }
            scrollBehavior: visible && example.exitOnScroll ? exitBehavior : null
            Previous { visible: example.settings.showFab }
            Play {}
            Next { visible: example.settings.showFab }
        }
        M.FlexibleBottomAppBar {
            id: bottom
            objectName: "toolbarBottom"
            visible: example.settings.direction === "docked"
            containerColor: example.isVibrant ? example.vibrant.toolbarContainerColor : example.standard.toolbarContainerColor
            width: parent.width
            anchors.bottom: parent.bottom
            readonly property M.BottomAppBarScrollBehavior exitBehavior: M.BottomAppBarDefaults.ExitAlwaysScrollBehavior { flickable: list }
            scrollBehavior: visible && example.exitOnScroll ? exitBehavior : null
            Previous {}
            Play {}
            Next {}
        }
    }

    component Previous: M.IconButton {
        text: "上一首"
        iconName: "skip_previous"
        variant: "standard"
        onClicked: player.current = (player.current + player.tracks.length - 1) % player.tracks.length
    }
    component Play: M.IconButton {
        objectName: "toolbarPlay"
        text: player.playing ? "暂停" : "播放"
        iconName: player.playing ? "pause" : "play_arrow"
        variant: "standard"
        onClicked: player.playing = !player.playing
    }
    component Next: M.IconButton {
        text: "下一首"
        iconName: "skip_next"
        variant: "standard"
        onClicked: player.current = (player.current + 1) % player.tracks.length
    }
    Component { id: previous; Previous {} }
    Component { id: next; Next {} }
    readonly property Component addButton: !settings.showFab ? null : isVibrant ? vibrantFab : standardFab
    Component {
        id: standardFab
        M.FloatingToolbarDefaults.StandardFloatingActionButton {
            objectName: "toolbarAdd"
            Accessible.name: "添加曲目"
            onClick: () => player.addTrack()
            content: MaterialSymbol { text: "add" }
        }
    }
    Component {
        id: vibrantFab
        M.FloatingToolbarDefaults.VibrantFloatingActionButton {
            objectName: "toolbarAdd"
            Accessible.name: "添加曲目"
            onClick: () => player.addTrack()
            content: MaterialSymbol { text: "add" }
        }
    }

    M.FloatingToolbarDefaults.VerticalNestedScroll {
        expanded: example.settings.expanded
        flickable: example.settings.scrollMode === "collapse" && !bottom.visible ? list : null
        onExpand: example.settings.expanded = true
        onCollapse: example.settings.expanded = false
    }
    function resetScroll() {
        list.cancelFlick();
        list.contentY = 0;
    }
    Connections {
        target: example.settings
        function onDirectionChanged() { example.resetScroll(); }
        function onScrollModeChanged() { example.resetScroll(); }
    }
}
