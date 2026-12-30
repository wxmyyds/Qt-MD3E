pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Icons
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property var pages
    signal pageRequested(string pageId)
    property bool reversed: false
    function canRelease() {
        return !settings.withSearch && !reversed && list.atYBeginning && !list.moving
            && bar.item && bar.item.height === bar.item.expandedHeight;
    }
    readonly property var entries: reversed ? pages.slice().reverse() : pages
    readonly property int alignment: settings.centered ? Qt.AlignHCenter : Qt.AlignLeft
    spacing: 16

    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: "在目录内滚动，观察应用栏的变化。点击主页图标打开设计令牌，点击排序图标反转目录顺序。"
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
    }

    Rectangle {
        objectName: "appBarPreview"
        Layout.fillWidth: true
        implicitHeight: 420
        color: Theme.colors.surface
        clip: true
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true

        Flickable {
            id: list
            objectName: "appBarFlickable"
            anchors.fill: parent
            contentWidth: width
            contentHeight: directory.y + directory.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick

            // The inset describes the expanded layout, not the moving edge of the bar.
            Column {
                id: directory
                objectName: "appBarDirectory"
                width: list.width
                y: !bar.item ? 0 : bar.item instanceof M.SearchTopAppBar
                    ? Appearance.appBar.smallHeight : bar.item.expandedHeight
                Repeater {
                    objectName: "appBarRows"
                    model: example.entries
                    delegate: Text {
                        required property var modelData
                        width: directory.width
                        padding: 16
                        text: modelData.name + " · " + modelData.label
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        color: Theme.colors.onSurface
                        font.family: Typography.bodyLarge.family
                        font.pixelSize: Typography.bodyLarge.pixelSize
                    }
                }
            }
        }
        Loader {
            id: bar
            objectName: "appBarLoader"
            width: parent.width
            sourceComponent: ({ small: example.settings.centered ? centeredBar : smallBar,
                                medium: mediumBar, large: largeBar,
                                search: searchBar })[example.settings.variant]
        }
    }

    Connections {
        target: example.settings
        function onVariantChanged() { example.resetScroll(); }
        function onScrollModeChanged() { example.resetScroll(); }
    }
    function resetScroll() {
        list.cancelFlick();
        list.contentY = 0;
    }

    Loader {
        id: behavior
        active: !example.settings.withSearch
        sourceComponent: ({ pinned: pinned, enterAlways: enterAlways,
                            exitUntilCollapsed: exitUntilCollapsed })[example.settings.scrollMode]
    }
    Component {
        id: pinned
        M.TopAppBarDefaults.PinnedScrollBehavior { flickable: list }
    }
    Component {
        id: enterAlways
        M.TopAppBarDefaults.EnterAlwaysScrollBehavior { flickable: list }
    }
    Component {
        id: exitUntilCollapsed
        M.TopAppBarDefaults.ExitUntilCollapsedScrollBehavior { flickable: list }
    }
    Component {
        id: heading
        Text { objectName: "appBarHeading"; text: "组件目录" }
    }
    Component {
        id: subheading
        Text { objectName: "appBarSubheading"; text: example.pages.length + " 个页面" }
    }
    Component {
        id: home
        M.IconButton {
            objectName: "appBarHome"
            Accessible.name: "打开设计令牌"
            onClick: () => example.pageRequested("tokens")
            MaterialSymbol { text: "home" }
        }
    }
    Component {
        id: sortAction
        M.IconToggleButton {
            objectName: "appBarSort"
            Accessible.name: "反转目录顺序"
            checked: example.reversed
            onCheckedChange: value => example.reversed = value
            MaterialSymbol { text: "sort"; rotation: example.reversed ? 180 : 0 }
        }
    }
    Component {
        id: smallBar
        M.TopAppBar {
            title: heading
            subtitle: example.settings.subtitle ? subheading : null
            navigationIcon: home
            actions: sortAction
            scrollBehavior: behavior.item
        }
    }
    Component {
        id: centeredBar
        M.CenterAlignedTopAppBar {
            title: heading
            subtitle: example.settings.subtitle ? subheading : null
            navigationIcon: home
            actions: sortAction
            scrollBehavior: behavior.item
        }
    }
    Component {
        id: mediumBar
        M.MediumFlexibleTopAppBar {
            title: heading
            subtitle: example.settings.subtitle ? subheading : null
            titleHorizontalAlignment: example.alignment
            navigationIcon: home
            actions: sortAction
            scrollBehavior: behavior.item
        }
    }
    Component {
        id: largeBar
        M.LargeFlexibleTopAppBar {
            title: heading
            subtitle: example.settings.subtitle ? subheading : null
            titleHorizontalAlignment: example.alignment
            navigationIcon: home
            actions: sortAction
            scrollBehavior: behavior.item
        }
    }
    Component {
        id: searchBar
        M.SearchTopAppBar {
            searchBarHorizontalAlignment: example.settings.searchAlignment
            searchBarWidth: example.settings.adaptiveWidth ? M.SearchBarWidth.adaptive() : M.SearchBarWidth.Bounded
            navigationIcon: home
            actions: sortAction
            scrollBehavior: M.SearchBarDefaults.EnterAlwaysSearchBarScrollBehavior { flickable: list }
            state: searchState
            inputField: editor

            M.SearchBarState { id: searchState }
            QtObject { id: query; property string text: "" }
            Component {
                id: editor
                M.SearchBarDefaults.InputField {
                    objectName: "appBarInput"
                    textFieldState: query
                    searchBarState: searchState
                    placeholder: Text { text: "搜索并打开页面" }
                    leadingIcon: searchState.targetValue === M.SearchBarState.Expanded ? back : null
                }
            }
            Component {
                id: back
                M.IconButton {
                    Accessible.name: "关闭搜索"
                    onClick: () => searchState.animateToCollapsed()
                    MaterialSymbol { text: example.settings.rtl ? "arrow_forward" : "arrow_back" }
                }
            }
            M.ExpandedDockedSearchBarWithGap {
                state: searchState
                inputField: editor
                content: ListView {
                    id: results
                    objectName: "appBarResults"
                    implicitHeight: Math.max(1, count) * Appearance.list.oneLineHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    Accessible.name: "匹配页面 · " + count + " 个"
                    model: example.entries.filter(page => (page.name + " " + page.label).toLowerCase()
                        .includes(query.text.trim().toLowerCase()))
                    delegate: M.ListItem {
                        id: result
                        required property var modelData
                        width: results.width
                        content: Text { text: result.modelData.name + " · " + result.modelData.label }
                        colors: M.ListItemDefaults.colors({ containerColor: "transparent" })
                        onClick: () => {
                            searchState.animateToCollapsed();
                            example.pageRequested(result.modelData.id);
                        }
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !results.count
                        text: "未找到匹配的页面"
                        color: Theme.colors.onSurfaceVariant
                        font.family: Typography.bodyMedium.family
                        font.pixelSize: Typography.bodyMedium.pixelSize
                    }
                }
            }
        }
    }
}
