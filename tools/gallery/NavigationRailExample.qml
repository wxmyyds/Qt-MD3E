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

    readonly property bool expanded: currentRail.expanded
    property int playlistCount: 0
    property string statusText: "选择目的地切换页面，重复点击当前项可返回顶部。"
    readonly property var destinations: [
        { text: "首页", iconName: "home", accessibleText: "音乐首页" },
        { text: "电台", iconName: "radio", badge: settings.showBadges ? true : null },
        { text: "资料库", iconName: "library_music", badge: settings.showBadges ? 3 : null },
        { text: "最近播放", iconName: "history", expandedOnly: true, section: "我的音乐" },
        { text: "下载", iconName: "download", expandedOnly: true }
    ]
    readonly property var pages: [
        { title: "为你推荐", tracks: ["清晨的第一首歌", "独立流行新声", "窗边的钢琴曲", "城市漫游", "午后爵士", "沿海公路", "日落时分", "深夜轻音乐"] },
        { title: "正在直播", tracks: ["古典音乐台", "周末摇滚现场", "夜间谈话", "世界音乐之旅", "民谣放送", "电影原声", "爵士现场", "电子乐频道"] },
        { title: "我的歌单", tracks: ["我喜欢的音乐", "跑步节拍", "专注工作", "轻松周末", "旅行回忆", "睡前放松"] },
        { title: "最近播放", tracks: ["沿海公路", "城市漫游", "电影原声", "民谣放送"] },
        { title: "离线下载", tracks: ["窗边的钢琴曲", "深夜轻音乐", "午后爵士"] }
    ]

    function toggle() {
        if (currentRail.expanded)
            currentRail.close();
        else if (visible)
            currentRail.open();
    }

    // 模态轨使用窗口的 Overlay，切走 Gallery 页面时不能只隐藏模拟窗口。
    onVisibleChanged: {
        if (!visible && currentRail?.expanded)
            currentRail.close();
    }

    component DemoWindow: Rectangle {
        id: demo
        default property alias windowContents: viewport.data
        required property M.NavigationRail rail
        required property string prefix
        required property int frameHeight
        required property var pages
        property int newPlaylists: 0
        readonly property var page: pages[rail.currentIndex]

        Layout.fillWidth: true
        implicitHeight: viewport.height * viewport.scale + 32
        radius: Appearance.rounding.large

        Rectangle {
            id: viewport
            objectName: demo.prefix + "Window"
            anchors.centerIn: parent
            width: 660
            height: demo.frameHeight
            scale: Math.max(0, Math.min(1, (parent.width - 32) / width))
            color: Theme.colors.surface
            clip: true

            ColumnLayout {
                x: demo.rail.mirrored ? 0 : demo.rail.width
                width: viewport.width - demo.rail.width
                height: viewport.height
                spacing: 0
                LayoutMirroring.enabled: demo.rail.mirrored
                LayoutMirroring.childrenInherit: true

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 16
                    Layout.rightMargin: 16
                    Layout.preferredHeight: 72
                    spacing: 8
                    M.IconButton {
                        objectName: demo.prefix + "ExternalMenu"
                        visible: !demo.rail.showMenu || (demo.rail.hideOnCollapse && (!demo.rail.expanded || demo.rail.modal))
                        variant: "standard"
                        text: demo.rail.expanded ? "收起导航轨" : "打开导航轨"
                        iconName: "menu"
                        onClicked: {
                            if (demo.rail.expanded)
                                demo.rail.close();
                            else
                                demo.rail.open();
                        }
                    }
                    Text {
                        objectName: demo.prefix + "Title"
                        Layout.fillWidth: true
                        text: demo.page ? demo.page.title : ""
                        color: Theme.colors.onSurface
                        font.family: Typography.titleLarge.family
                        font.pixelSize: Typography.titleLarge.pixelSize
                        elide: Text.ElideRight
                    }
                }

                Flickable {
                    id: pageView
                    objectName: demo.prefix + "Page"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    contentWidth: width
                    contentHeight: tracks.implicitHeight + 16
                    boundsBehavior: Flickable.StopAtBounds

                    Connections {
                        target: demo.rail
                        function onCurrentIndexChanged() { pageView.contentY = 0 }
                        function onReselected() { pageView.contentY = 0 }
                    }

                    ColumnLayout {
                        id: tracks
                        x: 16
                        width: pageView.width - 32
                        spacing: 8
                        Repeater {
                            model: {
                                if (!demo.page) return [];
                                const rows = demo.page.tracks.slice();
                                if (demo.rail.currentIndex === 2) {
                                    for (let i = 1; i <= demo.newPlaylists; ++i)
                                        rows.unshift("新建歌单 " + i);
                                }
                                return rows;
                            }
                            delegate: Rectangle {
                                id: track
                                required property string modelData
                                Layout.fillWidth: true
                                implicitHeight: 60
                                radius: Appearance.rounding.normal
                                color: Theme.colors.surfaceContainerLow

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 12
                                    MaterialSymbol {
                                        iconSize: 24
                                        text: "music_note"
                                        color: Theme.colors.primary
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: track.modelData
                                        elide: Text.ElideRight
                                        color: Theme.colors.onSurface
                                        font.family: Typography.bodyMedium.family
                                        font.pixelSize: Typography.bodyMedium.pixelSize
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: "导航轨在窗口起始侧切换主要目的地。展开菜单可查看次级项。标准模式会推开内容，模态模式覆盖整个画廊窗口。"
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
    }

    DemoWindow {
        prefix: "navigationRail"
        color: root.backdrop
        pages: root.pages
        rail: currentRail
        frameHeight: 560
        newPlaylists: root.playlistCount

        M.NavigationRail {
            id: currentRail
            objectName: "currentNavigationRail"
            height: parent.height
            x: mirrored ? parent.width - width : 0
            items: root.settings.showSecondary ? root.destinations : root.destinations.slice(0, 3)
            modal: root.settings.modal
            hideOnCollapse: root.settings.hideOnCollapse
            narrow: root.settings.narrow
            centered: root.settings.centered
            showMenu: root.settings.showMenu
            dividerVisible: root.settings.dividerVisible
            fullWidthIndicator: root.settings.fullWidthIndicator
            mirrored: root.settings.rtl
            textScale: root.settings.textScale
            fabIconName: root.settings.showFab ? "add" : ""
            fabText: root.settings.showFab ? "新建歌单" : ""
            onActivated: index => root.statusText = "已切换至「" + root.destinations[index].text + "」"
            onReselected: index => root.statusText = "已返回「" + root.destinations[index].text + "」顶部"
            onFabClicked: {
                ++root.playlistCount;
                currentIndex = 2;
                root.statusText = "已在资料库创建「新建歌单 " + root.playlistCount + "」";
            }
        }
    }

    Text {
        objectName: "navigationRailStatus"
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: root.statusText
        color: Theme.colors.onSurface
        font.family: Typography.labelLarge.family
        font.pixelSize: Typography.labelLarge.pixelSize
    }

    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: "声明式子项 · 预选电台，展开后可见次级项与禁用项"
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
    }

    DemoWindow {
        prefix: "declarativeRail"
        color: root.backdrop
        pages: root.pages
        rail: declaredRail
        frameHeight: 480

        M.NavigationRail {
            id: declaredRail
            objectName: "declarativeNavigationRail"
            height: parent.height
            x: mirrored ? parent.width - width : 0
            M.NavigationRailItem { text: "首页"; iconName: "home" }
            M.NavigationRailItem { text: "电台"; iconName: "radio"; checked: true; badge: true }
            M.NavigationRailItem { text: "资料库"; iconName: "library_music"; badge: 3 }
            M.NavigationRailItem { text: "最近播放"; iconName: "history"; expandedOnly: true; section: "我的音乐" }
            M.NavigationRailItem { text: "下载"; iconName: "download"; expandedOnly: true; enabled: false }
        }
    }
}
