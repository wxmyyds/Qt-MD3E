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

    // Either demo may own local navigation, focus restoration or scroll state.
    property bool interacted: false
    function canRelease() { return !interacted; }
    readonly property bool expanded: primary.expanded
    property string statusText: "选择目的地切换页面，重复点击当前项可返回顶部。"
    readonly property var destinations: [
        { text: "首页", iconName: "home", accessibleText: "音乐首页" },
        { text: "电台", iconName: "radio", badge: true },
        { text: "资料库", iconName: "library_music", badge: 3 },
        { text: "最近播放", iconName: "history" },
        { text: "下载", iconName: "download" }
    ]
    readonly property var pages: [
        { title: "为你推荐", tracks: ["清晨的第一首歌", "独立流行新声", "窗边的钢琴曲", "城市漫游", "午后爵士", "沿海公路", "日落时分", "深夜轻音乐"] },
        { title: "正在直播", tracks: ["古典音乐台", "周末摇滚现场", "夜间谈话", "世界音乐之旅", "民谣放送", "电影原声", "爵士现场", "电子乐频道"] },
        { title: "我的歌单", tracks: ["我喜欢的音乐", "跑步节拍", "专注工作", "轻松周末", "旅行回忆", "睡前放松"] },
        { title: "最近播放", tracks: ["沿海公路", "城市漫游", "电影原声", "民谣放送"] },
        { title: "离线下载", tracks: ["窗边的钢琴曲", "深夜轻音乐", "午后爵士"] }
    ]

    function toggle() {
        if (visible) primary.railState.toggle();
    }

    component Destinations: Repeater {
        id: destinations
        required property DemoWindow demo
        model: demo.showSecondary ? root.destinations.length : 3
        delegate: M.WideNavigationRailItem {
            id: destination
            required property int index
            readonly property var entry: root.destinations[index]
            readonly property var badgeValue: destinations.demo.showBadges ? entry.badge : null
            objectName: destinations.demo.prefix + "Item-" + index
            Accessible.name: (entry.accessibleText || entry.text)
                + (badgeValue === true ? "，有更新" : badgeValue ? "，" + badgeValue + " 条更新" : "")
            railExpanded: destinations.demo.expanded
            selected: destinations.demo.current === index
            enabled: !destinations.demo.declared || index !== 4
            visible: index < 3 || railExpanded
            onClick: () => destinations.demo.choose(index)
            icon: M.BadgedBox {
                id: box
                readonly property color ink: parent.contentColor
                MaterialSymbol {
                    text: destination.entry.iconName
                    color: box.ink
                    iconSize: Appearance.navigationRail.iconSize
                    fill: destination.selected ? 1 : 0
                }
                badge: M.Badge {
                    objectName: "railBadge"
                    visible: !!destination.badgeValue
                    content: typeof destination.badgeValue === "number" ? badgeNumber : null
                    Component { id: badgeNumber; Text { objectName: "railCount"; text: String(destination.badgeValue) } }
                }
            }
            label: Item {
                id: caption
                readonly property QtObject style: destination.railExpanded ? Typography.labelLarge : Typography.labelMedium
                // 同宽标签使各目的地的指示器填满同一列。
                implicitWidth: destination.railExpanded && destinations.demo.fullWidth
                    ? Math.max(title.implicitWidth, Appearance.navigationRail.expandedWidth / 2) : title.implicitWidth
                implicitHeight: title.implicitHeight
                Text {
                    id: title
                    objectName: "railLabel"
                    width: parent.width
                    text: destination.entry.text
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    font.family: caption.style.family
                    font.pixelSize: caption.style.pixelSize * destinations.demo.textScale
                    font.weight: caption.style.weight
                    font.letterSpacing: caption.style.letterSpacing
                    color: caption.parent.contentColor
                    Accessible.ignored: true
                }
            }
        }
    }

    // 切换内外菜单时，将焦点留在当前演示窗口，避免整页成为焦点。
    component DemoWindow: FocusScope {
        id: demo
        required property string prefix
        required property int frameHeight
        property bool declared: false
        property int current: 0
        property int newPlaylists: 0
        readonly property var page: root.pages[current]
        readonly property M.WideNavigationRailState railState: M.WideNavigationRailState {}
        readonly property bool expanded: railState.targetValue === M.WideNavigationRailValue.Expanded
        readonly property bool rtl: !declared && root.settings.rtl
        readonly property bool modal: !declared && root.settings.modal
        readonly property bool hideCollapsed: !declared && root.settings.hideOnCollapse
        readonly property bool showMenu: declared || root.settings.showMenu
        readonly property bool showFab: !declared && root.settings.showFab
        readonly property bool showBadges: declared || root.settings.showBadges
        readonly property bool showSecondary: declared || root.settings.showSecondary
        readonly property bool fullWidth: !declared && root.settings.fullWidthIndicator
        readonly property real textScale: declared ? 1 : root.settings.textScale
        readonly property int arrangement: !declared && root.settings.centered ? Qt.AlignVCenter : Qt.AlignTop
        readonly property real inlineWidth: rail.visible ? rail.width : 0
        readonly property string railName: declared ? "declarativeNavigationRail" : "currentNavigationRail"

        // 模态轨使用窗口的 Overlay，离开示例时同时撤销展开状态。
        onExpandedChanged: if (expanded) root.interacted = true
        onVisibleChanged: if (!visible && railState) railState.snapTo(M.WideNavigationRailValue.Collapsed)
        onModalChanged: if (railState) railState.snapTo(M.WideNavigationRailValue.Collapsed)
        onShowSecondaryChanged: if (!showSecondary && current >= 3) choose(0)

        function choose(index) {
            root.interacted = true;
            if (!declared) {
                const text = root.destinations[index].text;
                root.statusText = current === index ? "已返回「" + text + "」顶部" : "已切换至「" + text + "」";
            }
            current = index;
            pageView.contentY = 0;
            if (modal) railState.collapse();
        }

        Component {
            id: railHeader
            Column {
                spacing: Appearance.navigationRail.headerGap
                M.IconButton {
                    objectName: demo.prefix + "Menu"
                    visible: demo.showMenu
                    Accessible.name: demo.expanded ? "收起导航轨" : "打开导航轨"
                    onClick: () => demo.railState.toggle()
                    MaterialSymbol { text: demo.expanded ? "menu_open" : "menu" }
                }
                M.SmallExtendedFloatingActionButton {
                    objectName: demo.prefix + "Create"
                    visible: demo.showFab
                    expanded: demo.expanded
                    Accessible.name: "新建歌单"
                    elevation: M.FloatingActionButtonDefaults.bottomAppBarFabElevation()
                    icon: MaterialSymbol { text: "add" }
                    text: Text { text: "新建歌单" }
                    onClick: () => {
                        ++demo.newPlaylists;
                        demo.choose(2);
                        root.statusText = "已在资料库创建「新建歌单 " + demo.newPlaylists + "」";
                    }
                }
            }
        }

        Component {
            id: standardRail
            M.WideNavigationRail {
                objectName: demo.railName
                state: demo.railState
                width: !demo.declared && root.settings.narrow && !demo.expanded
                    ? Appearance.navigationRail.narrowWidth : implicitWidth
                header: demo.showMenu || demo.showFab ? railHeader : null
                arrangement: demo.arrangement
                Destinations { demo: demo }
            }
        }
        Component {
            id: modalRail
            M.ModalWideNavigationRail {
                objectName: demo.railName
                state: demo.railState
                hideOnCollapse: demo.hideCollapsed
                header: demo.showMenu || demo.showFab ? railHeader : null
                arrangement: demo.arrangement
                Destinations { demo: demo }
            }
        }

        Layout.fillWidth: true
        implicitHeight: viewport.height * viewport.scale + 32

        Rectangle {
            anchors.fill: parent
            radius: Appearance.rounding.large
            color: root.backdrop
        }

        Rectangle {
            id: viewport
            objectName: demo.prefix + "Window"
            anchors.centerIn: parent
            width: 660
            height: demo.frameHeight
            scale: Math.max(0, Math.min(1, (parent.width - 32) / width))
            color: Theme.colors.surface
            clip: true

            LayoutMirroring.enabled: demo.rtl
            LayoutMirroring.childrenInherit: true

            Loader {
                id: rail
                x: demo.rtl ? viewport.width - width : 0
                height: viewport.height
                visible: demo.modal || !demo.hideCollapsed || demo.expanded
                sourceComponent: demo.modal ? modalRail : standardRail
            }
            M.VerticalDivider {
                objectName: demo.prefix + "Divider"
                visible: !demo.declared && root.settings.dividerVisible && demo.inlineWidth > 0
                height: viewport.height
                x: demo.rtl ? rail.x : demo.inlineWidth - width
            }
            ColumnLayout {
                x: demo.rtl ? 0 : demo.inlineWidth
                width: viewport.width - demo.inlineWidth
                height: viewport.height
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 16
                    Layout.rightMargin: 16
                    Layout.preferredHeight: 72
                    spacing: 8
                    M.IconButton {
                        objectName: demo.prefix + "ExternalMenu"
                        visible: !demo.showMenu || (demo.hideCollapsed && (!demo.expanded || demo.modal))
                        Accessible.name: demo.expanded ? "收起导航轨" : "打开导航轨"
                        onClick: () => demo.railState.toggle()
                        MaterialSymbol { text: "menu" }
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
                    onContentYChanged: if (contentY !== 0) root.interacted = true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: tracks
                        x: 16
                        width: pageView.width - 32
                        spacing: 8
                        Repeater {
                            model: {
                                if (!demo.page) return [];
                                const rows = demo.page.tracks.slice();
                                if (demo.current === 2) {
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
        id: primary
        prefix: "navigationRail"
        frameHeight: 560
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
        declared: true
        current: 1
        frameHeight: 480
    }
}
