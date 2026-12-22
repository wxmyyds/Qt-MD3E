import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property var pages
    signal pageRequested(string pageId)
    property bool reversed: false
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
                y: !bar.item ? 0 : bar.item instanceof M.AppBarWithSearch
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
            sourceComponent: ({ small: smallBar, medium: mediumBar, large: largeBar,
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
            variant: "standard"
            text: "打开设计令牌"
            iconName: "home"
            onClicked: example.pageRequested("tokens")
        }
    }
    Component {
        id: sortAction
        M.IconButton {
            objectName: "appBarSort"
            variant: "standard"
            text: "反转目录顺序"
            iconName: "sort"
            checkable: true
            checked: example.reversed
            onToggled: example.reversed = checked
        }
    }
    Component {
        id: smallBar
        M.TopAppBar {
            title: heading
            subtitle: example.settings.subtitle ? subheading : null
            titleHorizontalAlignment: example.alignment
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
        M.AppBarWithSearch {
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
                    variant: "standard"
                    text: "关闭搜索"
                    iconName: example.settings.rtl ? "arrow_forward" : "arrow_back"
                    onClicked: searchState.animateToCollapsed()
                }
            }
            M.ExpandedDockedSearchBarWithGap {
                state: searchState
                inputField: editor
                content: M.List {
                    id: results
                    objectName: "appBarResults"
                    implicitHeight: Math.max(Appearance.list.oneLineHeight, contentHeight)
                    Accessible.name: "匹配页面 · " + count + " 个"
                    model: example.entries.filter(page => (page.name + " " + page.label).toLowerCase()
                        .includes(query.text.trim().toLowerCase()))
                    delegate: M.ListItem {
                        required property var modelData
                        text: modelData.name + " · " + modelData.label
                        containerColor: "transparent"
                    }
                    onActivated: index => {
                        const pageId = model[index].id;
                        searchState.animateToCollapsed();
                        example.pageRequested(pageId);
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
